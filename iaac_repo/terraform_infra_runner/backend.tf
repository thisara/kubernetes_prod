terraform {
  backend "s3" {
    bucket       = "file-api-bootstrap-tf-state"
    key          = "deployment-platform/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}