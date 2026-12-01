resource "aws_iam_role_policy" "invoke_runner_token_broker" {
  name = "invoke-runner-token-broker"
  role = aws_iam_role.eks_access_host.name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"
      Action = "lambda:InvokeFunction"
      Resource = var.runner_token_lambda_arn
    }]
  })
}