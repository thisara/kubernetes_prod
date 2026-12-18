output "project_name" {
  value = aws_codebuild_project.infrastructure.name
}

output "project_arn" {
  value = aws_codebuild_project.infrastructure.arn
}

output "service_role_arn" {
  value = data.aws_iam_role.codebuild.arn
}
