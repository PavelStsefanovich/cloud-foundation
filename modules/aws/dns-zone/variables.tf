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
  description = "Primary domain name for the Route 53 public hosted zone (e.g., example.com)"
  type        = string
}

variable "comment" {
  description = "Description comment for the hosted zone"
  type        = string
  default     = "Managed by cloud-foundation (Terragrunt + OpenTofu)"
}
