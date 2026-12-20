output "vpc_id" {
  value = data.aws_eks_cluster.cluster.vpc_config[0].vpc_id
}

output "private_subnet_ids" {
  value = data.aws_subnets.private.ids
}

output "gitops_runner_security_group_id" {
  value = module.devops_access.gitops_runner_security_group_id
}

output "gitops_runner_role_arn" {
  value = module.devops_access.gitops_runner_role_arn
}

output "github_eks_platform_deployer_role_arn" {
  value = module.devops_access.github_eks_platform_deployer_role_arn
}
