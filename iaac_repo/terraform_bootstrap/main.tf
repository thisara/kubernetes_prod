module "iam" {
  source = "./iam"

  role_name                      = var.role_name
  bootstrap_user                 = var.bootstrap_user
  account_id                     = var.account_id
  aws_region                     = var.aws_region
  github_repository_owner        = var.github_repository_owner
  github_repository_owner_id     = var.github_repository_owner_id
  github_repository_name         = var.github_repository_name
  github_repository_id           = var.github_repository_id
  github_branch                  = var.github_branch
  github_connection_arn          = var.github_connection_arn
  oidc_provider_arn              = module.oidc.arn
  environment                    = var.environment
  runner_controller_name         = var.runner_controller_name
  state_bucket                   = var.state_bucket
  state_kms_key_arn              = var.state_kms_key_arn
  workload_runner_names          = var.workload_runner_names
  workload_runner_role_arns      = var.workload_runner_role_arns
  runner_state_keys              = var.runner_state_keys
}

module "oidc" {
  source = "./oidc"

  url            = var.github_oidc_url
  client_id_list = var.github_oidc_client_ids
  tags           = var.github_oidc_tags
}

module "runners" {
  source = "./runners"

  environment              = var.environment
  runner_controller_name   = var.runner_controller_name
  runner_admin_role_arn    = module.iam.runner_admin_role_arn
  github_repo_url          = "https://github.com/${var.github_repository_owner}/${var.github_repository_name}.git"
  github_connection_arn    = var.github_connection_arn
  github_branch            = var.github_branch
  compute_type             = var.compute_type
  build_image              = var.build_image
  build_timeout            = var.build_timeout
  queued_timeout           = var.queued_timeout
  allowed_workflow_pattern = var.allowed_workflow_pattern
}

