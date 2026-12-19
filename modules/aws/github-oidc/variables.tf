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
  description = "GitHub username or organization name (e.g., PavelStsefanovich)"
  type        = string
}

variable "repository_roles" {
  description = "Map of role logical names to GitHub repository names, OIDC subject constraints, and IAM policies"
  type = map(object({
    repo_name          = string
    role_name          = string
    allowed_branches   = optional(list(string), ["main"])
    allowed_subjects   = optional(list(string), [])
    allow_any_subject  = optional(bool, false)
    managed_policy_arn = optional(string, null)
    inline_policy_json = optional(string, null)
  }))

  validation {
    condition = alltrue([
      for _, role in var.repository_roles : (
        role.allow_any_subject || alltrue([
          for sub in role.allowed_subjects :
          startswith(sub, "repo:") && !can(regex("[*?]", sub))
        ])
      )
    ])
    error_message = "When allow_any_subject is false, allowed_subjects entries must start with 'repo:' and must not contain wildcards (* or ?)."
  }
}
