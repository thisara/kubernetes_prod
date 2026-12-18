terraform {
  required_version = ">= 1.10.0"

  backend "s3" {
    bucket       = "s3-file-api-tf-state"
    key          = "s3-file-api/prod/terraform.tfstate"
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
  region = "ap-southeast-2"
}