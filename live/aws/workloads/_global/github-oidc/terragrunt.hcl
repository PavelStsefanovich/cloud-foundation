include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  account_vars = read_terragrunt_config(find_in_parent_folders("account.hcl"))
  env_vars     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars  = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  github_owner = local.account_vars.locals.github_owner
  env          = local.env_vars.locals.env
  aws_region   = local.region_vars.locals.aws_region
}

terraform {
  source = "../../../../../modules/aws/github-oidc"
}

inputs = {
  github_owner = local.github_owner

  repository_roles = {
    cloud-foundation = {
      repo_name          = "cloud-foundation"
      role_name          = "${local.env}-${local.aws_region}-iam-cloud-foundation-deploy"
      allowed_branches   = ["main"]
      managed_policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
    }
    family = {
      repo_name          = "family"
      role_name          = "${local.env}-${local.aws_region}-iam-family-deploy"
      allowed_branches   = ["main"]
      managed_policy_arn = "arn:aws:iam::aws:policy/PowerUserAccess"
    }
  }
}
