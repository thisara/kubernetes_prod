variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "runner_controller_name" {
  description = "Administration CodeBuild project name"
  type        = string
}

variable "runner_admin_role_arn" {
  description = "IAM service role ARN provisioned by the IAM module"
  type        = string
}

variable "github_repo_url" {
  description = "GitHub repository containing runner creation workflows"
  type        = string
}

variable "github_connection_arn" {
  description = "Existing GitHub CodeConnections connection ARN"
  type        = string
}

variable "github_branch" {
  description = "Default GitHub repository branch"
  type        = string
}

variable "compute_type" {
  description = "CodeBuild compute type"
  type        = string
}

variable "build_image" {
  description = "CodeBuild managed build image"
  type        = string
}

variable "build_timeout" {
  description = "Maximum build execution time in minutes"
  type        = number
}

variable "queued_timeout" {
  description = "Maximum build queue time in minutes"
  type        = number
}

variable "allowed_workflow_pattern" {
  description = "Optional regular expression restricting approved workflow names"
  type        = string
}