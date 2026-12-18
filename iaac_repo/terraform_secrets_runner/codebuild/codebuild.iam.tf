data "aws_iam_role" "secrets_runner" {
  name = local.runner_name
}
