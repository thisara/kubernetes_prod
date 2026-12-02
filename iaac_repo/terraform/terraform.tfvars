bucket_name = "file-api-files-2026"
aws_region = "ap-southeast-2"
s3_iam_user = "s3-file-user"

vpc_name = "file-api-vpc"
vpc_cidr = "10.0.0.0/16"

public_subnet_cidrs = [
  "10.0.1.0/24",
  "10.0.2.0/24"
]

private_subnet_cidrs = [
  "10.0.3.0/24",
  "10.0.4.0/24"
]

availability_zones = [
  "ap-southeast-2a",
  "ap-southeast-2b"
]

cluster_name    = "file-api-eks"
cluster_version = "1.36"

node_group_name = "file-api-managed-nodes"

node_instance_types = [
  "t3.small"
]

node_capacity_type = "ON_DEMAND"

node_min_size     = 2
node_desired_size = 6
node_max_size     = 8

node_disk_size = 50

endpoint_private_access = true
endpoint_public_access  = false

cluster_log_retention_days = 30

tags = {
  Project     = "file-api"
  Environment = "production"
  ManagedBy   = "Terraform"
  Owner       = "PlatformEngineering"
}

#DEVOPS
github_org = "thisara"
github_org_id  = "477071"
github_repo = "kubernetes_prod_gitops"
github_repo_id = "1454766450"
github_branch = "master"

github_connection_arn = "arn:aws:codeconnections:ap-southeast-2:731770490737:connection/4013da43-3bd4-46f4-a3e7-29ec9057da66"