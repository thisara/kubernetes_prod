output "terraform_uninstall_prod_infra_role_arn" {
  description = "ARN of the production infrastructure uninstall role"
  value       = module.iam.terraform_uninstall_prod_infra_role_arn
}

output "terraform_role_arn" {
  description = "ARN of the Terraform production role"
  value       = module.iam.terraform_role_arn
}

output "terraform_eks_policy_arn" {
  description = "ARN of the Terraform EKS policy"
  value       = module.iam.terraform_eks_policy_arn
}

output "terraform_network_policy_arn" {
  description = "ARN of the Terraform network policy"
  value       = module.iam.terraform_network_policy_arn
}

output "terraform_s3_policy_arn" {
  description = "ARN of the Terraform S3 policy"
  value       = module.iam.terraform_s3_policy_arn
}

output "terraform_iam_policy_arn" {
  description = "ARN of the Terraform IAM policy"
  value       = module.iam.terraform_iam_policy_arn
}

output "terraform_cloudwatch_policy_arn" {
  description = "ARN of the Terraform CloudWatch policy"
  value       = module.iam.terraform_cloudwatch_policy_arn
}

output "terraform_execution_policy_attachment_ids" {
  description = "Policy attachment IDs keyed by execution policy name"
  value       = module.iam.terraform_execution_policy_attachment_ids
}

output "terraform_cloudwatch_policy_attachment_id" {
  description = "ID of the Terraform CloudWatch policy attachment"
  value       = module.iam.terraform_cloudwatch_policy_attachment_id
}

output "terraform_assume_role_user_policy_id" {
  description = "ID of the bootstrap user assume-role policy"
  value       = module.iam.terraform_assume_role_user_policy_id
}

output "github_oidc_provider_arn" {
  description = "ARN of the GitHub Actions OIDC provider"
  value       = module.oidc.arn
}

output "github_oidc_provider_url" {
  description = "URL of the GitHub Actions OIDC provider"
  value       = module.oidc.url
}

output "runner_admin_role_arn" {
  description = "Administration CodeBuild IAM service role ARN"
  value       = module.iam.runner_admin_role_arn
}

output "runner_admin_role_name" {
  description = "Administration CodeBuild IAM service role name"
  value       = module.iam.runner_admin_role_name
}

output "runner_controller_name" {
  description = "Administration CodeBuild project name"
  value       = module.runners.runner_controller_name
}

output "admin_runner_arn" {
  description = "Administration CodeBuild project ARN"
  value       = module.runners.admin_runner_arn
}

output "admin_runner_webhook_url" {
  description = "Administration CodeBuild webhook URL"
  value       = module.runners.admin_runner_webhook_url
}
