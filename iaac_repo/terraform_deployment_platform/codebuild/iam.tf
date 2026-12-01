# ---------------------------------------------------------
# IAM Role for CodeBuild Runner
# ---------------------------------------------------------

resource "aws_iam_role" "codebuild" {
  name = "${var.project_name}-role"
  path = "/terraform-managed/"

  ##  permissions_boundary = var.permissions_boundary_arn

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "codebuild.amazonaws.com"
      }

      Action = "sts:AssumeRole"

      Condition = {
        StringEquals = {
          "aws:SourceAccount" = var.account_id
        }

        ArnEquals = {
          "aws:SourceArn" = "arn:aws:codebuild:${var.aws_region}:${var.account_id}:project/${var.project_name}"
        }
      }
    }]
  })

  tags = var.tags
}

# ---------------------------------------------------------
# CloudWatch Logs Access
# ---------------------------------------------------------

resource "aws_iam_role_policy" "cloudwatch" {
  name = "codebuild-cloudwatch-access"
  role = aws_iam_role.codebuild.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Action = [
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ]

      Resource = "${aws_cloudwatch_log_group.codebuild.arn}:*"
    }]
  })
}

# ---------------------------------------------------------
# GitHub CodeConnections Access
# ---------------------------------------------------------

resource "aws_iam_role_policy" "github_connection" {
  name = "codebuild-github-connection"
  role = aws_iam_role.codebuild.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Action = [
        "codeconnections:GetConnection",
        "codeconnections:GetConnectionToken",
        "codeconnections:UseConnection"
      ]

      Resource = var.github_connection_arn
    }]
  })
}