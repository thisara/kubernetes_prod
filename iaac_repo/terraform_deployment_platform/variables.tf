variable "aws_region" {
  type    = string
  default = "ap-southeast-2"
}

variable "account_id" {
  type = string
}

variable "terraform_role_arn" {
  type = string
}

#variable "permissions_boundary_arn" {
#  type = string
#}

variable "codebuild_project_name" {
  type = string
}

variable "github_repository_url" {
  type = string
}

variable "github_connection_arn" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}