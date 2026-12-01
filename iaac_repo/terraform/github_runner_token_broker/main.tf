resource "aws_secretsmanager_secret" "github_app" {
  name = var.github_app_secret_name

  recovery_window_in_days = 7

  lifecycle {
    prevent_destroy = true
  }

  tags = var.tags
}

data "archive_file" "lambda" {
  type = "zip"

  source_dir  = "${path.module}/build"
  output_path = "${path.module}/lambda.zip"
}

resource "aws_lambda_function" "token_broker" {
  function_name = var.function_name

  role    = aws_iam_role.lambda.arn
  handler = "lambda_function.lambda_handler"
  runtime = "python3.12"

  filename         = data.archive_file.lambda.output_path
  source_code_hash = data.archive_file.lambda.output_base64sha256

  timeout     = 30
  memory_size = 256

  environment {
    variables = {
      GITHUB_SECRET_ARN = aws_secretsmanager_secret.github_app.arn
      GITHUB_OWNER      = var.github_owner
      GITHUB_REPO       = var.github_repo
    }
  }

  depends_on = [
    aws_iam_role_policy.lambda_secret_access,
    aws_iam_role_policy_attachment.lambda_logging
  ]

  tags = var.tags
}