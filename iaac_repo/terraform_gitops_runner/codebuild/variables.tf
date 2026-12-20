variable "github_org" { type = string }
variable "github_repo" { type = string }
variable "github_connection_arn" { type = string }
variable "vpc_id" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "gitops_runner_security_group_id" { type = string }
