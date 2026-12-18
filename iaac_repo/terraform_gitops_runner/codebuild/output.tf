output "github_eks_platform_deployer_role" {
  description = "IAM role used by GitHub to deploy the EKS platform"
  value       = aws_iam_role.github_eks_platform_deployer
}

output "github_eks_platform_deployer_role_policy" {
  description = "Inline IAM policy for the GitHub EKS platform deployer role"
  value       = aws_iam_role_policy.github_eks_platform_deployer
}

output "gitops_runner_name" {
  description = "GitOps CodeBuild project name"
  value       = aws_codebuild_project.gitops_runner.name
}

output "gitops_runner_arn" {
  description = "GitOps CodeBuild project ARN"
  value       = aws_codebuild_project.gitops_runner.arn
}

output "gitops_runner_role_arn" {
  description = "GitOps CodeBuild service role ARN"
  value       = aws_iam_role.gitops_codebuild.arn
}

output "gitops_runner_security_group_id" {
  value = aws_security_group.gitops_runner.id
}