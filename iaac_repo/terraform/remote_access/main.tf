data "aws_region" "current" {}

# ---------------------------------------------------------
# IAM Role for EKS Access Host
# ---------------------------------------------------------

resource "aws_iam_role" "eks_access_host" {
  name = "${var.cluster_name}AccessHostRole"
  path = "/terraform-managed/"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = var.tags
}

# ---------------------------------------------------------
# Attach AWS Systems Manager Policy
# ---------------------------------------------------------

resource "aws_iam_role_policy_attachment" "eks_access_host_ssm" {
  role       = aws_iam_role.eks_access_host.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# ---------------------------------------------------------
# IAM Policy for EKS Cluster Discovery
# ---------------------------------------------------------

resource "aws_iam_role_policy" "eks_access_host_eks" {
  name = "eks-describe-cluster"
  role = aws_iam_role.eks_access_host.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "eks:DescribeCluster"
        ]
        Resource = var.eks_cluster_arn
      }
    ]
  })
}

# ---------------------------------------------------------
# IAM Instance Profile
# ---------------------------------------------------------

resource "aws_iam_instance_profile" "eks_access_host" {
  name = "${var.cluster_name}-access-host"
  path = "/terraform-managed/"
  role = aws_iam_role.eks_access_host.name
}

# ---------------------------------------------------------
# Security Group for EKS Access Host
# ---------------------------------------------------------

resource "aws_security_group" "eks_access_host" {
  name        = "${var.cluster_name}-access-host"
  description = "Private EKS management host accessed through SSM"
  vpc_id      = var.file_api_vpc

  # No inbound rules required.
  # Access is provided through AWS SSM Session Manager.

  egress {
    description = "HTTPS to EKS, SSM, and tool repositories"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.tags
}

# ---------------------------------------------------------
# Allow Access Host to Connect to Private EKS API
# ---------------------------------------------------------

resource "aws_vpc_security_group_ingress_rule" "eks_from_access_host" {
  security_group_id = var.eks_cluster_security_group_id

  description                  = "Private EKS API access from management host"
  referenced_security_group_id = aws_security_group.eks_access_host.id

  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443
}

# ---------------------------------------------------------
# EKS Access Entry for EC2 Management Host
# ---------------------------------------------------------

resource "aws_eks_access_entry" "eks_access_host" {
  cluster_name  = var.cluster_name
  principal_arn = aws_iam_role.eks_access_host.arn
  type          = "STANDARD"

  tags = var.tags
}

# ---------------------------------------------------------
# EKS Access Policy Association
# Grants Cluster Administrator Permissions
# ---------------------------------------------------------

resource "aws_eks_access_policy_association" "eks_access_host" {
  cluster_name  = var.cluster_name
  principal_arn = aws_iam_role.eks_access_host.arn

  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [
    aws_eks_access_entry.eks_access_host
  ]
}

# ---------------------------------------------------------
# EC2 Management Host
# ---------------------------------------------------------

resource "aws_instance" "eks_access_host" {
  ami                         = var.eks_access_host_ami_id
  instance_type               = "t3.small"
  subnet_id                   = var.aws_private_subnet_0
  associate_public_ip_address = false

  iam_instance_profile   = aws_iam_instance_profile.eks_access_host.name
  vpc_security_group_ids = [aws_security_group.eks_access_host.id]

  user_data = <<-EOF
    #!/bin/bash
    set -euo pipefail

    work_dir=$(mktemp -d)
    trap 'rm -rf "$work_dir"' EXIT
    cd "$work_dir"

    # Install system dependencies
    dnf install -y \
      unzip \
      glibc \
      libgcc \
      ca-certificates \
      openssl-libs \
      libstdc++ \
      libicu \
      tzdata \
      krb5-libs \
      zlib

    # Install AWS CLI v2
    curl -fsSL https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip \
      -o awscliv2.zip
    unzip -q awscliv2.zip
    ./aws/install --update
    export PATH="/usr/local/bin:$PATH"

    # Install Terraform
    curl -fsSL https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo \
      -o /etc/yum.repos.d/hashicorp.repo
    dnf install -y terraform

    # Retrieve EKS cluster version
    cluster_version=$(aws eks describe-cluster \
      --name '${var.cluster_name}' \
      --region '${data.aws_region.current.region}' \
      --query 'cluster.version' --output text)

    # Install matching kubectl version
    kubectl_version=$(curl -fsSL "https://dl.k8s.io/release/stable-$${cluster_version}.txt")

    curl -fsSLO "https://dl.k8s.io/release/$${kubectl_version}/bin/linux/amd64/kubectl"
    curl -fsSLO "https://dl.k8s.io/release/$${kubectl_version}/bin/linux/amd64/kubectl.sha256"

    echo "$(cat kubectl.sha256)  kubectl" | sha256sum --check
    install -m 0755 kubectl /usr/local/bin/kubectl

    # Configure EKS connectivity
    mkdir -p /etc/kubernetes

    aws eks update-kubeconfig \
      --name '${var.cluster_name}' \
      --region '${data.aws_region.current.region}' \
      --kubeconfig /etc/kubernetes/eks-config

    chmod 644 /etc/kubernetes/eks-config

    if ! id ssm-user >/dev/null 2>&1; then
      useradd --create-home --shell /bin/bash ssm-user
    fi

    mkdir -p /home/ssm-user/.kube

    ln -sfn /etc/kubernetes/eks-config \
      /home/ssm-user/.kube/config

    chown -R ssm-user:ssm-user /home/ssm-user/.kube

    kubectl --kubeconfig=/etc/kubernetes/eks-config get nodes

    # Install Helm
    curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 \
      -o get-helm-3
    bash get-helm-3

    # Install .NET 10 SDK
    dnf install -y dotnet-sdk-10.0

    # Install ASP.NET Core 10 Runtime
    dnf install -y aspnetcore-runtime-10.0

    # Install jq
    dnf install -y jq

    # Install GHA Runner
    mkdir -p /opt/actions-runner
    curl -fsSL https://github.com/actions/runner/releases/download/v2.338.2/actions-runner-linux-x64-2.338.2.tar.gz \
      -o actions-runner-linux-x64-2.338.2.tar.gz
    tar -xzf actions-runner-linux-x64-2.338.2.tar.gz -C /opt/actions-runner

    useradd --create-home --shell /bin/bash actions-runner
    chown -R actions-runner:actions-runner /opt/actions-runner
    
    #--token-retrieve-start

    umask 077

    response_file=$(mktemp /tmp/runner-token.XXXXXX)

    invocation=$(aws lambda invoke \
      --function-name "${var.runner_token_lambda_arn}" \
      --region ap-southeast-2 \
      --cli-binary-format raw-in-base64-out \
      --payload '{}' \
      "$response_file")

    if ! echo "$invocation" | jq -e \
      '(.StatusCode == 200) and (has("FunctionError") | not)' >/dev/null; then
      rm -f "$response_file"
      echo "Lambda invocation failed"
      exit 1
    fi

    runner_token=$(jq -er '.token | select(type == "string" and length > 0)' "$response_file")

    rm -f "$response_file"

    if [ -z "$runner_token" ]; then
      echo "Failed to retrieve GitHub runner token"
      exit 1
    fi

    #--token-retrieve-end

    runner_url=$(printf '%s' '${base64encode(var.github_runner_url)}' | base64 --decode)
    cd /opt/actions-runner
    runuser -u actions-runner -- ./config.sh \
      --unattended \
      --url "$runner_url" \
      --token "$runner_token" \
      --name "${var.cluster_name}-access-host" \
      --labels "eks-platform" \
      --work _work \
      --replace

    unset runner_token
    ./svc.sh install actions-runner
    ./svc.sh start

    # Verify installations
    aws --version
    terraform version
    kubectl version --client
    helm version
    dotnet --info
    dotnet --list-sdks
    dotnet --list-runtimes

    echo "EC2 bootstrap completed successfully."
  EOF

  # Enforce IMDSv2
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  # Encrypted EBS Root Volume
  root_block_device {
    volume_size           = 10
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  tags = merge(var.tags, {
    Name = "${var.cluster_name}-access-host"
  })

  depends_on = [
    var.private_rt_association,
    aws_iam_role_policy_attachment.eks_access_host_ssm,
    aws_iam_role_policy.eks_access_host_eks,
    aws_eks_access_policy_association.eks_access_host
  ]
}
