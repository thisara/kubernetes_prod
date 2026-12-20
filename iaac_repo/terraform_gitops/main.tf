terraform {
  required_version = ">= 1.10.0"
  backend "s3" {
    bucket       = "file-api-bootstrap-tf-state"
    key          = "gitops/prerequisites/terraform.tfstate"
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

data "aws_eks_cluster" "cluster" {
  name = "file-api-eks"
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_eks_cluster.cluster.vpc_config[0].vpc_id]
  }
  filter {
    name   = "tag:Type"
    values = ["Private"]
  }
}

module "devops_access" {
  source = "./prerequisites"

  github_org                = "thisara"
  github_org_id             = "477071"
  github_repo               = "kubernetes_prod_gitops"
  github_repo_id            = "1454766450"
  github_branch             = "master"
  github_connection_arn     = "arn:aws:codeconnections:ap-southeast-2:731770490737:connection/4013da43-3bd4-46f4-a3e7-29ec9057da66"
  cluster_name              = data.aws_eks_cluster.cluster.name
  cluster_arn               = data.aws_eks_cluster.cluster.arn
  vpc_id                    = data.aws_eks_cluster.cluster.vpc_config[0].vpc_id
  private_subnet_ids        = data.aws_subnets.private.ids
  cluster_security_group_id = data.aws_eks_cluster.cluster.vpc_config[0].cluster_security_group_id
}
