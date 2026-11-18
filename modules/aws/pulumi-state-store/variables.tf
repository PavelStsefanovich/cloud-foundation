variable "environment" {
  description = "Environment scope (e.g., global, dev, prod)"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "project_name" {
  description = "Project or repository name for resource and SSM path naming"
  type        = string
  default     = "cloud-foundation"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name following ${aws_account_id}-${aws_region}-<purpose>"
  type        = string
}
