output "gitops_runner_name" {
  value = aws_codebuild_project.gitops_runner.name
}

output "gitops_runner_arn" {
  value = aws_codebuild_project.gitops_runner.arn
}
