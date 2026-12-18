variable "url" {
  description = "URL of the GitHub Actions OIDC provider"
  type        = string
}

variable "client_id_list" {
  description = "Audience values accepted by the OIDC provider"
  type        = list(string)
}

variable "tags" {
  description = "Tags applied to the OIDC provider"
  type        = map(string)
}
