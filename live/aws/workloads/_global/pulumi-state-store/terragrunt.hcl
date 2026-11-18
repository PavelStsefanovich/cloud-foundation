include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  account_vars   = read_terragrunt_config(find_in_parent_folders("account.hcl"))
  region_vars    = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  aws_account_id = local.account_vars.locals.aws_account_id
  aws_region     = local.region_vars.locals.aws_region
}

terraform {
  source = "../../../../../modules/aws/pulumi-state-store"
}

inputs = {
  bucket_name = "${local.aws_account_id}-${local.aws_region}-pulumi-state"
}
