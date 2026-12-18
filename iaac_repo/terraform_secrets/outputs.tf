output "aws_s3_enc_secret_arn" {
  description = "ARN of the AWS_S3_ENC secret."
  value       = module.app_secrets.aws_s3_enc_secret_arn
}

output "aws_s3_enc_secret_name" {
  description = "Name of the AWS_S3_ENC secret."
  value       = module.app_secrets.aws_s3_enc_secret_name
}
