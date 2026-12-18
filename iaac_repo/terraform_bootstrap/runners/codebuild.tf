resource "aws_codebuild_project" "runner_admin" {

  name = var.runner_controller_name

  description = "GitHub Actions runner for provisioning module level CodeBuild runners"

  service_role = var.runner_admin_role_arn

  build_timeout  = var.build_timeout
  queued_timeout = var.queued_timeout

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {

    compute_type = var.compute_type

    image = var.build_image

    type = "LINUX_CONTAINER"

    image_pull_credentials_type = "CODEBUILD"

    privileged_mode = false

    environment_variable {
      name  = "TF_IN_AUTOMATION"
      value = "true"
      type  = "PLAINTEXT"
    }

    environment_variable {
      name  = "TF_INPUT"
      value = "false"
      type  = "PLAINTEXT"
    }
  }

  source {

    type     = "GITHUB"
    location = var.github_repo_url

    git_clone_depth = 1

    auth {
      type     = "CODECONNECTIONS"
      resource = var.github_connection_arn
    }
  }

  source_version = var.github_branch

  logs_config {

    cloudwatch_logs {

      status = "ENABLED"

      group_name = "/aws/codebuild/${var.runner_controller_name}"

      stream_name = "runner-administration"
    }
  }

  tags = {
    Name        = var.runner_controller_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "RunnerAdministration"
    Lifecycle   = "Bootstrap"
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_codebuild_webhook" "runner_admin" {

  project_name = aws_codebuild_project.runner_admin.name

  build_type = "BUILD"

  filter_group {

    filter {
      type    = "EVENT"
      pattern = "WORKFLOW_JOB_QUEUED"
    }

    dynamic "filter" {

      for_each = var.allowed_workflow_pattern != null ? [
        var.allowed_workflow_pattern
      ] : []

      content {
        type    = "WORKFLOW_NAME"
        pattern = filter.value
      }
    }
  }
}