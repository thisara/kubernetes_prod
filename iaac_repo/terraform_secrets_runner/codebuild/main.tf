terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

locals {
  runner_name = "${var.environment}-terraform-secrets-runner"

  secret_arn = "arn:${data.aws_partition.current.partition}:secretsmanager:${var.aws_region}:${data.aws_caller_identity.current.account_id}:secret:${var.environment}/*"

  state_arn = "arn:${data.aws_partition.current.partition}:s3:::${var.state_bucket}/${var.secrets_state_key}"

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "SecretsManagement"
  }
}

