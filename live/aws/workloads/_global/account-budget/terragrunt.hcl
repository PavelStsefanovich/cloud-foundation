include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  account_vars = read_terragrunt_config(find_in_parent_folders("account.hcl"))
  env_vars     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars  = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  alert_email  = local.account_vars.locals.billing_alert_email
  env          = local.env_vars.locals.env
  aws_region   = local.region_vars.locals.aws_region
}

terraform {
  source = "../../../../../modules/aws/account-budget"
}

inputs = {
  budget_name       = "${local.env}-${local.aws_region}-budget-cloud-foundation-monthly-cost-guardrail"
  limit_amount_usd  = "5.0"
  subscriber_emails = [local.alert_email]
}
