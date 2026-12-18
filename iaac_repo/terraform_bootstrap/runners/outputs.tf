output "runner_controller_name" {

  description = "Administration CodeBuild project name"

  value = aws_codebuild_project.runner_admin.name
}

output "admin_runner_arn" {

  description = "Administration CodeBuild project ARN"

  value = aws_codebuild_project.runner_admin.arn
}

output "admin_runner_webhook_url" {

  description = "Administration CodeBuild webhook URL"

  value = aws_codebuild_webhook.runner_admin.url
}