removed {
  from = module.devops_access
  lifecycle {
    destroy = false
  }
}

module "app_secrets" {
  source = "./app_secrets"
}
