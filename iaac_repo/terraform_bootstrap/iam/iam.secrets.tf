data "aws_iam_policy_document" "secrets_deployer_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_repository_owner}@${var.github_repository_owner_id}/${var.github_repository_name}@${var.github_repository_id}:ref:refs/heads/${var.github_branch}"]
    }
  }
}

resource "aws_iam_role" "terraform_secrets" {
  name               = "terraformSecretsRole"
  assume_role_policy = data.aws_iam_policy_document.secrets_deployer_trust.json
}

resource "aws_iam_role_policy" "terraform_secrets" {
  name = "terraform-secrets-deployment"
  role = aws_iam_role.terraform_secrets.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["secretsmanager:CreateSecret", "secretsmanager:DescribeSecret", "secretsmanager:UpdateSecret", "secretsmanager:PutSecretValue", "secretsmanager:GetSecretValue", "secretsmanager:ListSecretVersionIds", "secretsmanager:TagResource", "secretsmanager:UntagResource", "secretsmanager:GetResourcePolicy"]
        Resource = "arn:aws:secretsmanager:${var.aws_region}:${var.account_id}:secret:AWS_S3_ENC-*"
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetBucketLocation", "s3:ListBucket"]
        Resource = "arn:aws:s3:::s3-secret-tf-state"
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject"]
        Resource = "arn:aws:s3:::s3-secret-tf-state/s3-secrets/prod/app-secrets.tfstate"
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
        Resource = "arn:aws:s3:::s3-secret-tf-state/s3-secrets/prod/app-secrets.tfstate.tflock"
      }
    ]
  })
}

data "aws_iam_policy_document" "secrets_runner_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["codebuild.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [var.account_id]
    }
    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = ["arn:aws:codebuild:${var.aws_region}:${var.account_id}:project/prod-terraform-secrets-runner"]
    }
  }
}

resource "aws_iam_role" "secrets_runner" {
  name               = "prod-terraform-secrets-runner"
  path               = "/terraform-managed/"
  assume_role_policy = data.aws_iam_policy_document.secrets_runner_trust.json
}

resource "aws_iam_role_policy" "secrets_runner" {
  name = "secrets-runner-execution"
  role = aws_iam_role.secrets_runner.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "arn:aws:logs:${var.aws_region}:${var.account_id}:log-group:/aws/codebuild/prod-terraform-secrets-runner:*"
      },
      {
        Effect   = "Allow"
        Action   = ["codeconnections:UseConnection", "codeconnections:GetConnection", "codeconnections:GetConnectionToken"]
        Resource = var.github_connection_arn
      }
    ]
  })
}
