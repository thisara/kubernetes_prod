data "aws_iam_policy_document" "secrets_runner" {
  statement {
    sid = "ManageSecretMetadata"
    actions = ["secretsmanager:CreateSecret", "secretsmanager:DescribeSecret", "secretsmanager:TagResource", "secretsmanager:UntagResource", "secretsmanager:GetResourcePolicy"]
    resources = [local.secret_arn]
  }
  statement {
    sid = "DenySecretValueAccessAndDeletion"
    effect = "Deny"
    actions = ["secretsmanager:GetSecretValue", "secretsmanager:BatchGetSecretValue", "secretsmanager:PutSecretValue", "secretsmanager:UpdateSecret", "secretsmanager:DeleteSecret", "secretsmanager:ReplicateSecretToRegions"]
    resources = ["*"]
  }
  statement {
    sid = "ListStatePrefix"
    actions = ["s3:ListBucket"]
    resources = ["arn:${data.aws_partition.current.partition}:s3:::${var.state_bucket}"]
    condition {
      test = "StringLike"
      variable = "s3:prefix"
      values = [var.secrets_state_key, "${var.secrets_state_key}.tflock"]
    }
  }
  statement {
    sid = "ReadWriteState"
    actions = ["s3:GetObject", "s3:PutObject"]
    resources = [local.state_arn]
  }
  statement {
    sid = "StateLock"
    actions = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${local.state_arn}.tflock"]
  }
  statement {
    sid = "BuildLogs"
    actions = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.secrets_runner.arn}:*"]
  }
  statement {
    sid = "GitHubConnection"
    actions = ["codeconnections:UseConnection", "codeconnections:GetConnection", "codeconnections:GetConnectionToken"]
    resources = [var.github_connection_arn]
  }
  dynamic "statement" {
    for_each = var.state_kms_key_arn == null ? [] : [var.state_kms_key_arn]
    content {
      sid = "StateEncryption"
      actions = ["kms:Decrypt", "kms:GenerateDataKey", "kms:DescribeKey"]
      resources = [statement.value]
    }
  }
  dynamic "statement" {
    for_each = var.secrets_kms_key_arn == null ? [] : [var.secrets_kms_key_arn]
    content {
      sid = "SecretEncryption"
      actions = ["kms:GenerateDataKey", "kms:Decrypt", "kms:DescribeKey"]
      resources = [statement.value]
      condition {
        test = "StringEquals"
        variable = "kms:ViaService"
        values = ["secretsmanager.${var.aws_region}.${data.aws_partition.current.dns_suffix}"]
      }
    }
  }
}