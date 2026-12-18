variable "aws_region" {
  type = string
}

variable "account_id" {
  type = string
}

variable "bootstrap_user" {
  type = string
}

variable "role_name" {
  type = string
}

variable "resource_prefix" {
  type = string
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
variable "github_oidc_url" {
  description = "URL of the GitHub Actions OIDC provider"
  type        = string
}

variable "github_oidc_client_ids" {
  description = "Audience values accepted by the GitHub Actions OIDC provider"
  type        = list(string)
}

variable "github_oidc_tags" {
  description = "Tags applied to the GitHub Actions OIDC provider"
  type        = map(string)
}

variable "environment" {
  type = string
}

variable "runner_controller_name" {
  type = string
}

variable "state_bucket" {
  type = string
}

variable "state_kms_key_arn" {
  type = string
}

variable "workload_runner_names" {
  type = list(string)
}

variable "workload_runner_role_arns" {
  type = list(string)
}

variable "runner_state_keys" {
  type = list(string)
}

variable "compute_type" {
  type = string
}

variable "build_image" {
  type = string
}

variable "build_timeout" {
  type = number
}

variable "queued_timeout" {
  type = number
}

variable "allowed_workflow_pattern" {
  type = string
}
