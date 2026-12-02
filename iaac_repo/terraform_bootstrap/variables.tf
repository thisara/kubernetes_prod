variable "aws_region" {
  type    = string
  default = "ap-southeast-2"
}

variable "account_id" {
  type = string
}

variable "bootstrap_user" {
  type    = string
  default = "infra_user"
}

variable "role_name" {
  type    = string
  default = "terraformProdRole"
}

variable "resource_prefix" {
  type    = string
  default = "file-api-"
}

variable "github_connection_arn" {
  type = string
}

variable "github_repository_owner" {
  type = string
}

variable "github_repository_name" {
  type = string
}

variable "github_branch" {
  type = string
}

variable "github_repository_id" {
  type = string
}

variable "github_repository_owner_id" {
  description = "GitHub repository owner immutable ID"
  type        = string
}