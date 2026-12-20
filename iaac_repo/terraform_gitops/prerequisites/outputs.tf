output "gitops_runner_security_group_id" {
  value = aws_security_group.gitops_runner.id
}

output "github_eks_platform_deployer_role_arn" {
  value = aws_iam_role.github_eks_platform_deployer.arn
}

output "gitops_runner_role_arn" {
  value = aws_iam_role.gitops_codebuild.arn
}
