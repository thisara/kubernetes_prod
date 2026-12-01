module "codebuild" {
  source = "./codebuild"

  aws_region               = var.aws_region
  account_id               = var.account_id
  project_name             = var.codebuild_project_name
  #permissions_boundary_arn = var.permissions_boundary_arn

  github_repository_url = var.github_repository_url
  github_connection_arn = var.github_connection_arn

  tags = var.tags
}