terraform {
  required_version = ">= 1.10.0"
  backend "s3" {
    bucket       = "file-api-bootstrap-tf-state"
    key          = "runners/gitops/terraform.tfstate"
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

variable "vpc_id" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "gitops_runner_security_group_id" { type = string }

module "devops_access" {
  source = "./codebuild"

  github_org                      = "thisara"
  github_repo                     = "kubernetes_prod_gitops"
  github_connection_arn           = "arn:aws:codeconnections:ap-southeast-2:731770490737:connection/4013da43-3bd4-46f4-a3e7-29ec9057da66"
  vpc_id                          = var.vpc_id
  private_subnet_ids              = var.private_subnet_ids
  gitops_runner_security_group_id = var.gitops_runner_security_group_id
}
