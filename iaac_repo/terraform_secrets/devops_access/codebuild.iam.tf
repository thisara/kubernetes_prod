data "aws_iam_policy_document" "codebuild_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type = "Service"
      identifiers = ["codebuild.amazonaws.com"]
    }
    condition {
      test = "StringEquals"
      variable = "aws:SourceAccount"
      values = [data.aws_caller_identity.current.account_id]
    }
    condition {
      test = "ArnEquals"
      variable = "aws:SourceArn"
      values = ["arn:${data.aws_partition.current.partition}:codebuild:${var.aws_region}:${data.aws_caller_identity.current.account_id}:project/${local.runner_name}"]
    }
  }
}
resource "aws_iam_role" "secrets_runner" {
  name = local.runner_name
  path = "/terraform-managed/"
  assume_role_policy = data.aws_iam_policy_document.codebuild_trust.json
  #permissions_boundary = var.permissions_boundary_arn
  tags = local.tags
}
resource "aws_iam_role_policy" "secrets_runner" {
  name = "secrets-infrastructure"
  role = aws_iam_role.secrets_runner.id
  policy = data.aws_iam_policy_document.secrets_runner.json
}