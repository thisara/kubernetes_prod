data "aws_iam_role" "codebuild" {
  name = "${var.project_name}-role"
}

# Retain the existing role and policies when removing them from this state.
# Bootstrap administrators must take over their management separately.
removed {
  from = aws_iam_role.codebuild
  lifecycle {
    destroy = false
  }
}

removed {
  from = aws_iam_role_policy.cloudwatch
  lifecycle {
    destroy = false
  }
}

removed {
  from = aws_iam_role_policy.github_connection
  lifecycle {
    destroy = false
  }
}
