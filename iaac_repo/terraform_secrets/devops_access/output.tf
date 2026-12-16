output "codebuild_project_name" {
  value = aws_codebuild_project.secrets_runner.name
}

output "codebuild_project_arn" {
  value = aws_codebuild_project.secrets_runner.arn
}

output "codebuild_role_arn" {
  value = aws_iam_role.secrets_runner.arn
}

output "codebuild_role_policy_name" {
  value = aws_iam_role_policy.secrets_runner.name
}

output "codebuild_log_group_name" {
  value = aws_cloudwatch_log_group.secrets_runner.name
}
