#GHA DEV OPS
variable "github_org" {
  description = "GitHub organisation or username"
  type        = string
}

variable "github_repo" {
  description = "GitHub repository name"
  type        = string
}

variable "github_org_id" {
  description = "GitHub repository owner ID"
  type        = string
}

variable "github_repo_id" {
  description = "GitHub repository ID"
  type        = string
}

variable "github_branch" {
  description = "GitHub branch permitted to deploy"
  type        = string
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "cluster_arn" {
  description = "ARN of the EKS cluster"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the GitOps CodeBuild runner"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnets for GitOps CodeBuild runners"
  type        = list(string)
}

variable "cluster_security_group_id" {
  description = "EKS cluster security group ID"
  type        = string
}

variable "github_connection_arn" {
  description = "Existing AWS CodeConnections GitHub connection ARN"
  type        = string
}