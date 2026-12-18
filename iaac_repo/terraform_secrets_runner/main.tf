terraform {
  required_version = ">= 1.10.0"
  backend "s3" {
    bucket       = "file-api-bootstrap-tf-state"
    key          = "runners/secrets/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region              = "ap-southeast-2"
  allowed_account_ids = ["731770490737"]
}

module "codebuild" {
  source                   = "./codebuild"
  aws_region               = "ap-southeast-2"
  environment              = "prod"
  github_repo_url          = "https://github.com/thisara/kubernetes_prod"
  github_branch            = "master"
  github_connection_arn    = "arn:aws:codeconnections:ap-southeast-2:731770490737:connection/4013da43-3bd4-46f4-a3e7-29ec9057da66"
  state_bucket             = "s3-secret-tf-state"
  secrets_state_key        = "s3-secrets/prod/app-secrets.tfstate"
  permissions_boundary_arn = ""
}
