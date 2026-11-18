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

variable "github_owner" {
  description = "GitHub username or organization name (e.g., pavel)"
  type        = string
}

variable "repository_roles" {
  description = "Map of role logical names to GitHub repository names and policy ARNs"
  type = map(object({
    repo_name          = string
    role_name          = string
    allowed_branches   = optional(list(string), ["main"])
    managed_policy_arn = optional(string, "arn:aws:iam::aws:policy/PowerUserAccess")
  }))
}
