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

variable "domain_name" {
  description = "Root domain name (e.g., example.com)"
  type        = string
}

variable "subject_alternative_names" {
  description = "Additional SANs (e.g., [\"*.example.com\"])"
  type        = list(string)
  default     = []
}

variable "zone_id" {
  description = "Route 53 Hosted Zone ID used for automatic DNS validation"
  type        = string
}
