data "aws_caller_identity" "runner_admin" {}

locals {
  runner_admin_account_id = data.aws_caller_identity.runner_admin.account_id

  runner_admin_project_arn = "arn:aws:codebuild:${var.aws_region}:${local.runner_admin_account_id}:project/${var.runner_controller_name}"
}

data "aws_iam_policy_document" "runner_admin_trust" {

  statement {
    sid    = "CodeBuildAssumeRole"
    effect = "Allow"

    actions = [
      "sts:AssumeRole"
    ]

    principals {
      type        = "Service"
      identifiers = ["codebuild.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"

      values = [
        local.runner_admin_account_id
      ]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"

      values = [
        local.runner_admin_project_arn
      ]
    }
  }
}

resource "aws_iam_role" "runner_controller" {

  name = "terraformRunnerAdminRole"
  path = "/terraform-managed/"

  assume_role_policy = data.aws_iam_policy_document.runner_admin_trust.json

  # permissions_boundary = ""

  tags = {
    Name        = "terraformRunnerAdminRole"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "RunnerAdministration"
  }
}
