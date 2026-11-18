locals {
  ssm_base = "/${var.environment}/${var.aws_region}/state/${var.project_name}"
}

resource "aws_kms_key" "pulumi_state" {
  description             = "KMS Key for encrypting Pulumi application state and secrets"
  deletion_window_in_days = 14
  enable_key_rotation     = true
}

resource "aws_kms_alias" "pulumi_state" {
  name          = "alias/${var.environment}-${var.aws_region}-state-${var.project_name}-pulumi"
  target_key_id = aws_kms_key.pulumi_state.key_id
}

resource "aws_s3_bucket" "pulumi_state" {
  bucket = var.bucket_name
}

resource "aws_s3_bucket_versioning" "pulumi_state" {
  bucket = aws_s3_bucket.pulumi_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "pulumi_state" {
  bucket = aws_s3_bucket.pulumi_state.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.pulumi_state.arn
      sse_algorithm     = "aws:kms"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "pulumi_state" {
  bucket                  = aws_s3_bucket.pulumi_state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_ssm_parameter" "pulumi_bucket_name" {
  name        = "${local.ssm_base}/pulumi_bucket_name"
  description = "S3 Bucket Name for Pulumi Application Remote State"
  type        = "String"
  value       = aws_s3_bucket.pulumi_state.id
}

resource "aws_ssm_parameter" "pulumi_kms_key_arn" {
  name        = "${local.ssm_base}/pulumi_kms_key_arn"
  description = "KMS Key ARN for Pulumi Application State and Secrets"
  type        = "String"
  value       = aws_kms_key.pulumi_state.arn
}
