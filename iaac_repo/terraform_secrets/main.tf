provider "aws" {
  region = var.aws_region
}

module "devops_access" {
  source = "./devops_access"

  aws_region  = var.aws_region
  environment = var.environment

  github_repo_url       = var.github_repo_url
  github_branch         = var.github_branch
  github_connection_arn = var.github_connection_arn

  state_bucket      = var.state_bucket
  secrets_state_key = var.secrets_state_key

  permissions_boundary_arn = var.permissions_boundary_arn

  state_kms_key_arn   = var.state_kms_key_arn
  secrets_kms_key_arn = var.secrets_kms_key_arn
}

output "codebuild_project_name" {
  value = module.devops_access.codebuild_project_name
}

output "codebuild_role_arn" {
  value = module.devops_access.codebuild_role_arn
}
