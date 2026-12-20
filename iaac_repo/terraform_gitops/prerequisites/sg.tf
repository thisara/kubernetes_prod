resource "aws_security_group" "gitops_runner" {
  name        = "eks-gitops-runner-sg"
  description = "Security group for GitOps CodeBuild runners"
  vpc_id      = var.vpc_id

  tags = {
    Name      = "eks-gitops-runner-sg"
    ManagedBy = "Terraform"
  }
}

resource "aws_vpc_security_group_egress_rule" "gitops_runner" {
  security_group_id = aws_security_group.gitops_runner.id

  description = "Allow outbound connectivity"
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}

resource "aws_vpc_security_group_ingress_rule" "eks_from_gitops" {
  security_group_id = var.cluster_security_group_id

  description                  = "Allow GitOps runner to access EKS API"
  referenced_security_group_id = aws_security_group.gitops_runner.id

  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
}