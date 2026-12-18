locals {

  workload_runner_project_arns = [
    for name in var.workload_runner_names :
    "arn:aws:codebuild:${var.aws_region}:${local.runner_admin_account_id}:project/${name}"
  ]

  runner_state_object_arns = [
    for key in var.runner_state_keys :
    "arn:aws:s3:::${var.state_bucket}/${key}"
  ]

  runner_state_lock_arns = [
    for key in var.runner_state_keys :
    "arn:aws:s3:::${var.state_bucket}/${key}.tflock"
  ]

  runner_admin_log_group_arn = "arn:aws:logs:${var.aws_region}:${local.runner_admin_account_id}:log-group:/aws/codebuild/${var.runner_controller_name}"
}

data "aws_iam_policy_document" "runner_admin_permissions" {

  # --------------------------------------------------
  # CodeBuild project administration
  # --------------------------------------------------

  statement {
    sid    = "ManageWorkloadCodeBuildProjects"
    effect = "Allow"

    actions = [
      "codebuild:CreateProject",
      "codebuild:UpdateProject",
      "codebuild:DeleteProject",
      "codebuild:BatchGetProjects",
      "codebuild:TagResource",
      "codebuild:UntagResource"
    ]

    resources = local.workload_runner_project_arns
  }

  # --------------------------------------------------
  # CodeBuild webhook administration
  # --------------------------------------------------

  statement {
    sid    = "ManageWorkloadCodeBuildWebhooks"
    effect = "Allow"

    actions = [
      "codebuild:CreateWebhook",
      "codebuild:UpdateWebhook",
      "codebuild:DeleteWebhook"
    ]

    resources = local.workload_runner_project_arns
  }

  statement {
    sid    = "ListCodeBuildProjects"
    effect = "Allow"

    actions = [
      "codebuild:ListProjects"
    ]

    resources = ["*"]
  }

  # --------------------------------------------------
  # Pass existing workload runner IAM roles
  # --------------------------------------------------

  statement {
    sid    = "PassApprovedWorkloadRunnerRoles"
    effect = "Allow"

    actions = [
      "iam:PassRole"
    ]

    resources = var.workload_runner_role_arns

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"

      values = [
        "codebuild.amazonaws.com"
      ]
    }
  }

  statement {
    sid    = "ReadWorkloadRunnerRoles"
    effect = "Allow"

    actions = [
      "iam:GetRole"
    ]

    resources = var.workload_runner_role_arns
  }

  # --------------------------------------------------
  # GitHub CodeConnections
  # --------------------------------------------------

  statement {
    sid    = "UseGitHubConnection"
    effect = "Allow"

    actions = [
      "codeconnections:GetConnection",
      "codeconnections:GetConnectionToken",
      "codeconnections:UseConnection"
    ]

    resources = [
      var.github_connection_arn
    ]
  }

  # --------------------------------------------------
  # Terraform state bucket
  # --------------------------------------------------

  statement {
    sid    = "GetStateBucketLocation"
    effect = "Allow"

    actions = [
      "s3:GetBucketLocation"
    ]

    resources = [
      "arn:aws:s3:::${var.state_bucket}"
    ]
  }

  statement {
    sid    = "ListRunnerStateObjects"
    effect = "Allow"

    actions = [
      "s3:ListBucket"
    ]

    resources = [
      "arn:aws:s3:::${var.state_bucket}"
    ]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"

      values = concat(
        var.runner_state_keys,
        [
          for key in var.runner_state_keys :
          "${key}.tflock"
        ]
      )
    }
  }

  # --------------------------------------------------
  # Runner Terraform state read and write
  # --------------------------------------------------

  statement {
    sid    = "ManageRunnerTerraformState"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]

    resources = local.runner_state_object_arns
  }

  # --------------------------------------------------
  # Terraform S3 state locking
  # --------------------------------------------------

  statement {
    sid    = "ManageRunnerTerraformStateLocks"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]

    resources = local.runner_state_lock_arns
  }

  # --------------------------------------------------
  # Optional KMS encryption for Terraform state
  # --------------------------------------------------

  dynamic "statement" {

    for_each = var.state_kms_key_arn != null ? [1] : []

    content {
      sid    = "UseTerraformStateKMSKey"
      effect = "Allow"

      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:GenerateDataKey",
        "kms:DescribeKey"
      ]

      resources = [
        var.state_kms_key_arn
      ]
    }
  }

  # --------------------------------------------------
  # Administration runner CloudWatch logs
  # --------------------------------------------------

  statement {
    sid    = "CreateAdministrationLogGroup"
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup"
    ]

    resources = [
      local.runner_admin_log_group_arn
    ]
  }

  statement {
    sid    = "WriteAdministrationLogs"
    effect = "Allow"

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]

    resources = [
      "${local.runner_admin_log_group_arn}:*"
    ]
  }

  statement {
    sid       = "DescribeWorkloadLogGroups"
    effect    = "Allow"
    actions   = ["logs:DescribeLogGroups"]
    resources = ["*"]
  }

  statement {
    sid    = "ManageWorkloadLogGroups"
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup", "logs:DeleteLogGroup", "logs:PutRetentionPolicy",
      "logs:DeleteRetentionPolicy", "logs:ListTagsLogGroup", "logs:ListTagsForResource",
      "logs:TagLogGroup", "logs:UntagLogGroup", "logs:TagResource", "logs:UntagResource"
    ]
    resources = flatten([for name in var.workload_runner_names : [
      "arn:aws:logs:${var.aws_region}:${local.runner_admin_account_id}:log-group:/aws/codebuild/${name}",
      "arn:aws:logs:${var.aws_region}:${local.runner_admin_account_id}:log-group:/aws/codebuild/${name}:*"
    ]])
  }

  # --------------------------------------------------
  # Prevent administration runner self-modification
  # --------------------------------------------------

  statement {
    sid    = "ProtectAdministrationRunner"
    effect = "Deny"

    actions = [
      "codebuild:UpdateProject",
      "codebuild:DeleteProject",
      "codebuild:UpdateWebhook",
      "codebuild:DeleteWebhook"
    ]

    resources = [
      local.runner_admin_project_arn
    ]
  }

  # --------------------------------------------------
  # Prevent IAM privilege modification
  # --------------------------------------------------

  statement {
    sid    = "PreventIAMPrivilegeModification"
    effect = "Deny"

    actions = [
      "iam:CreateRole",
      "iam:DeleteRole",
      "iam:UpdateRole",
      "iam:UpdateAssumeRolePolicy",
      "iam:PutRolePolicy",
      "iam:DeleteRolePolicy",
      "iam:AttachRolePolicy",
      "iam:DetachRolePolicy",
      "iam:CreatePolicy",
      "iam:DeletePolicy",
      "iam:CreatePolicyVersion",
      "iam:DeletePolicyVersion",
      "iam:SetDefaultPolicyVersion",
      "iam:PutRolePermissionsBoundary",
      "iam:DeleteRolePermissionsBoundary"
    ]

    resources = ["*"]
  }

  # --------------------------------------------------
  # Prevent direct secret value access
  # --------------------------------------------------

  statement {
    sid    = "PreventSecretAccess"
    effect = "Deny"

    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:BatchGetSecretValue",
      "secretsmanager:PutSecretValue",
      "secretsmanager:CreateSecret",
      "secretsmanager:UpdateSecret",
      "secretsmanager:DeleteSecret"
    ]

    resources = ["*"]
  }

  # --------------------------------------------------
  # Protect Terraform state from deletion
  # --------------------------------------------------

  statement {
    sid    = "ProtectRunnerTerraformState"
    effect = "Deny"

    actions = [
      "s3:DeleteObject",
      "s3:DeleteObjectVersion"
    ]

    resources = local.runner_state_object_arns
  }
}

resource "aws_iam_role_policy" "runner_admin" {

  name = "terraformRunnerAdminPolicy"

  role   = aws_iam_role.runner_controller.id
  policy = data.aws_iam_policy_document.runner_admin_permissions.json
}
