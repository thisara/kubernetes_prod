variable "aws_region" {
  type = string
}

variable "environment" {
  type = string
}

variable "github_repo_url" {
  type = string
}

variable "github_branch" {
  type = string
}

variable "state_bucket" {
  type = string
}

variable "secrets_state_key" {
  type = string
}

variable "permissions_boundary_arn" {
  type = string
}

variable "github_connection_arn" {
  type = string
}

variable "state_kms_key_arn" {
  type    = string
  default = null
}

variable "secrets_kms_key_arn" {
  type    = string
  default = null
}