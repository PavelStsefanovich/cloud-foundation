# ---------------------------------------------------------------------------------------------------------------------
# ACCOUNT-LEVEL CONFIGURATION (AWS Workloads Account)
# Provide AWS_ACCOUNT_ID and BILLING_ALERT_EMAIL via environment variables (see .env.example) before running Terragrunt.
# ---------------------------------------------------------------------------------------------------------------------

locals {
  account_name        = "workloads"
  aws_account_id      = get_env("AWS_ACCOUNT_ID")
  billing_alert_email = get_env("BILLING_ALERT_EMAIL")
  github_owner        = "PavelStsefanovich"
}
