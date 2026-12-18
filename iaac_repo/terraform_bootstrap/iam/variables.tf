variable "role_name" {
  type = string
}

variable "bootstrap_user" {
  type = string
}

variable "account_id" {
  type = string
}

variable "github_repository_owner" {
  type = string
}

variable "github_repository_owner_id" {
  type = string
}

variable "github_repository_name" {
  type = string
}

variable "github_repository_id" {
  type = string
}

variable "github_branch" {
  type = string
}

variable "oidc_provider_arn" {
  type = string
}

variable "aws_region" {
  description = "AWS deployment region"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "runner_controller_name" {
  description = "Administration CodeBuild project name"
  type        = string
}

variable "github_connection_arn" {
  description = "Existing GitHub CodeConnections connection ARN"
  type        = string
}

variable "state_bucket" {
  description = "Terraform remote state S3 bucket"
  type        = string
}

variable "state_kms_key_arn" {
  description = "Optional KMS key ARN for Terraform state encryption"
  type        = string
}

variable "workload_runner_names" {
  description = "CodeBuild projects the administration runner can manage"
  type        = list(string)

  validation {
    condition     = length(var.workload_runner_names) > 0
    error_message = "At least one workload runner name must be provided."
  }
}

variable "workload_runner_role_arns" {
  description = "Existing IAM roles that can be passed to workload CodeBuild projects"
  type        = list(string)

  validation {
    condition     = length(var.workload_runner_role_arns) > 0
    error_message = "At least one workload runner role ARN must be provided."
  }

  validation {
    condition     = alltrue([for arn in var.workload_runner_role_arns : !endswith(arn, "/terraformRunnerAdminRole")])
    error_message = "The administration runner role must not be passed to workload runners."
  }
}

variable "runner_state_keys" {
  description = "Terraform state keys for workload runner provisioning"
  type        = list(string)

  validation {
    condition     = length(var.runner_state_keys) > 0
    error_message = "At least one runner Terraform state key must be provided."
  }
}
