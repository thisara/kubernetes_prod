resource "aws_cloudwatch_log_group" "secrets_runner" {
  name = "/aws/codebuild/${local.runner_name}"
  retention_in_days = 30
  tags = local.tags
}

resource "aws_codebuild_project" "secrets_runner" {
  name = local.runner_name
  description = "Terraform deployment of secret infrastructure"
  service_role = aws_iam_role.secrets_runner.arn
  build_timeout = 30
  queued_timeout = 30
  concurrent_build_limit = 1

  artifacts { 
    type = "NO_ARTIFACTS" 
  }

  environment {
    compute_type = "BUILD_GENERAL1_SMALL"
    image = "aws/codebuild/standard:7.0"
    type = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"
    privileged_mode = false
  }

  source {
    type = "GITHUB"
    location = var.github_repo_url
    git_clone_depth = 1
    buildspec = "buildspec.yml"
    auth {
      type = "CODECONNECTIONS"
      resource = var.github_connection_arn
    }
  }

  source_version = "refs/heads/${var.github_branch}"

  logs_config {
    cloudwatch_logs {
      group_name = aws_cloudwatch_log_group.secrets_runner.name
      status = "ENABLED"
    }
  }
  
  tags = local.tags
  depends_on = [aws_iam_role_policy.secrets_runner]
}