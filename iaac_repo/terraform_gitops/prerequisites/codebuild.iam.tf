data "aws_caller_identity" "gitops_runner" {}

data "aws_region" "gitops_runner" {}

data "aws_iam_policy_document" "gitops_codebuild_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["codebuild.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"

      values = [
        data.aws_caller_identity.gitops_runner.account_id
      ]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"

      values = [
        "arn:aws:codebuild:${data.aws_region.gitops_runner.name}:${data.aws_caller_identity.gitops_runner.account_id}:project/eks-gitops-runner"
      ]
    }
  }
}

resource "aws_iam_role" "gitops_codebuild" {
  name               = "eks-gitops-codebuild-role"
  path               = "/terraform-managed/"
  assume_role_policy = data.aws_iam_policy_document.gitops_codebuild_trust.json

  tags = {
    Name      = "eks-gitops-codebuild-role"
    ManagedBy = "Terraform"
  }
}

#mirror 

data "aws_iam_policy_document" "gitops_codebuild" {

  # CloudWatch logging
  statement {
    sid    = "CloudWatchLogs"
    effect = "Allow"

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]

    resources = [
      "arn:aws:logs:${data.aws_region.gitops_runner.name}:${data.aws_caller_identity.gitops_runner.account_id}:log-group:/aws/codebuild/eks-gitops-runner:*"
    ]
  }

  # GitHub CodeConnections
  statement {
    sid    = "GitHubConnection"
    effect = "Allow"

    actions = [
      "codeconnections:UseConnection",
      "codeconnections:GetConnection",
      "codeconnections:GetConnectionToken"
    ]

    resources = [
      var.github_connection_arn
    ]
  }

  # VPC network interface management
  statement {
    sid    = "VpcNetworkInterfaces"
    effect = "Allow"

    actions = [
      "ec2:CreateNetworkInterface",
      "ec2:DeleteNetworkInterface",
      "ec2:DescribeNetworkInterfaces",
      "ec2:DescribeSubnets",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeVpcs",
      "ec2:DescribeDhcpOptions"
    ]

    resources = ["*"]
  }

  # Allow CodeBuild to attach network interfaces
  statement {
    sid    = "VpcNetworkInterfacePermission"
    effect = "Allow"

    actions = [
      "ec2:CreateNetworkInterfacePermission"
    ]

    resources = [
      "arn:aws:ec2:${data.aws_region.gitops_runner.name}:${data.aws_caller_identity.gitops_runner.account_id}:network-interface/*"
    ]

    condition {
      test     = "StringEquals"
      variable = "ec2:AuthorizedService"
      values   = ["codebuild.amazonaws.com"]
    }

    condition {
      test     = "ArnEquals"
      variable = "ec2:Subnet"

      values = [
        for subnet_id in var.private_subnet_ids :
        "arn:aws:ec2:${data.aws_region.gitops_runner.name}:${data.aws_caller_identity.gitops_runner.account_id}:subnet/${subnet_id}"
      ]
    }
  }
}

resource "aws_iam_role_policy" "gitops_codebuild" {
  name   = "eks-gitops-codebuild-policy"
  role   = aws_iam_role.gitops_codebuild.id
  policy = data.aws_iam_policy_document.gitops_codebuild.json
}