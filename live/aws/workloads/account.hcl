# ---------------------------------------------------------------------------------------------------------------------
# ACCOUNT-LEVEL CONFIGURATION (AWS Workloads Account)
# Update `aws_account_id`, `billing_alert_email`, and `github_owner` before initial `terragrunt run-all apply`.
# ---------------------------------------------------------------------------------------------------------------------

locals {
  account_name        = "workloads"
  aws_account_id      = "<aws_account_id>"
  billing_alert_email = "alerts@example.com"
  github_owner        = "PavelStsefanovich"
}
