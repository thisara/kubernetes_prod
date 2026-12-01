variable "function_name" {
  type    = string
  default = "github-runner-token-broker"
}

variable "github_owner" {
  type = string
}

variable "github_repo" {
  type = string
}

variable "github_app_secret_name" {
  type    = string
  default = "github/runner/app-credentials"
}

#variable "permissions_boundary_arn" {
#  type = string
#}

variable "tags" {
  type    = map(string)
  default = {}
}