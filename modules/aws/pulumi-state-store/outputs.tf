output "bucket_name" {
  description = "The S3 bucket name for Pulumi state"
  value       = aws_s3_bucket.pulumi_state.id
}

output "bucket_arn" {
  description = "The S3 bucket ARN for Pulumi state"
  value       = aws_s3_bucket.pulumi_state.arn
}

output "kms_key_arn" {
  description = "The KMS key ARN for Pulumi state encryption"
  value       = aws_kms_key.pulumi_state.arn
}
