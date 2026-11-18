output "oidc_provider_arn" {
  description = "ARN of the GitHub Actions OIDC Provider"
  value       = aws_iam_openid_connect_provider.github.arn
}

output "deploy_role_arns" {
  description = "Map of logical repository keys to IAM Role ARNs"
  value       = { for k, r in aws_iam_role.repo_deploy : k => r.arn }
}
