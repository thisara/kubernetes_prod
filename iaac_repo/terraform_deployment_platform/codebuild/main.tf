# ---------------------------------------------------------
# CodeBuild GitHub Actions Runner Project
# ---------------------------------------------------------

resource "aws_codebuild_project" "infrastructure" {
  name        = var.project_name
  description = "Ephemeral GitHub Actions runner for EKS infrastructure"

  service_role = aws_iam_role.codebuild.arn

  build_timeout          = 120
  queued_timeout         = 30
  concurrent_build_limit = 1

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/standard:7.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"

    privileged_mode = false
  }

  source {
    type     = "GITHUB"
    location = var.github_repository_url

    auth {
      type     = "CODECONNECTIONS"
      resource = var.github_connection_arn
    }
  }

  logs_config {
    cloudwatch_logs {
      status     = "ENABLED"
      group_name = aws_cloudwatch_log_group.codebuild.name
    }
  }

  tags = var.tags

  depends_on = [
    aws_iam_role_policy.cloudwatch,
    aws_iam_role_policy.github_connection
  ]
}

# ---------------------------------------------------------
# GitHub Actions Webhook
# ---------------------------------------------------------

resource "aws_codebuild_webhook" "infrastructure" {
  project_name = aws_codebuild_project.infrastructure.name

  build_type = "BUILD"

  filter_group {
    filter {
      type    = "EVENT"
      pattern = "WORKFLOW_JOB_QUEUED"
    }

    filter {
      type    = "WORKFLOW_NAME"
      pattern = "^EKS Infrastructure Deployment$"
    }
  }
}