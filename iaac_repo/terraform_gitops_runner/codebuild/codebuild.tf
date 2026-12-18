resource "aws_cloudwatch_log_group" "gitops_runner" {
  name              = "/aws/codebuild/eks-gitops-runner"
  retention_in_days = 14
}

resource "aws_codebuild_project" "gitops_runner" {
  name           = "eks-gitops-runner"
  description    = "GitHub Actions runner for private EKS GitOps deployments"
  service_role   = aws_iam_role.gitops_codebuild.arn
  build_timeout  = 30
  queued_timeout = 30

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/standard:7.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"
    privileged_mode             = false
  }

  source {
    type      = "GITHUB"
    location  = "https://github.com/${var.github_org}/${var.github_repo}.git"
    buildspec = ""

    auth {
      type     = "CODECONNECTIONS"
      resource = var.github_connection_arn
    }
  }

  vpc_config {
    vpc_id             = var.vpc_id
    subnets            = var.private_subnet_ids
    security_group_ids = [aws_security_group.gitops_runner.id]
  }

  logs_config {
    cloudwatch_logs {
      status      = "ENABLED"
      group_name  = aws_cloudwatch_log_group.gitops_runner.name
      stream_name = "github-actions"
    }
  }

  tags = {
    Name      = "eks-gitops-runner"
    ManagedBy = "Terraform"
    Purpose   = "EKS GitOps Deployment"
  }

  depends_on = [
    aws_iam_role_policy.gitops_codebuild,
    aws_vpc_security_group_ingress_rule.eks_from_gitops
  ]
}

resource "aws_codebuild_webhook" "gitops_runner" {
  project_name = aws_codebuild_project.gitops_runner.name
  build_type   = "BUILD"

  filter_group {
    filter {
      type    = "EVENT"
      pattern = "WORKFLOW_JOB_QUEUED"
    }
  }
}