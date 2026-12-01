output "lambda_function_arn" {
  value = aws_lambda_function.token_broker.arn
}

output "lambda_function_name" {
  value = aws_lambda_function.token_broker.function_name
}

output "github_app_secret_arn" {
  value = aws_secretsmanager_secret.github_app.arn
}
