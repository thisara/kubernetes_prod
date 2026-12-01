variable "aws_region" {
  type = string
}

variable "account_id" {
  type = string
}

variable "project_name" {
  type = string
}

#variable "permissions_boundary_arn" {
#  type = string
#}

variable "github_repository_url" {
  type = string
}

variable "github_connection_arn" {
  type = string
}

variable "tags" {
  type = map(string)
}