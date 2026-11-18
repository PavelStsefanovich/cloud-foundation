# ---------------------------------------------------------------------------------------------------------------------
# AWS ROOT TERRAGRUNT CONFIGURATION
# Automatically inherited by all units in `live/aws/` via `include "root" { path = find_in_parent_folders("root.hcl") }`
# Enforces strict separation between declarative environment config (`live/aws/`) and OpenTofu module logic (`modules/aws/`).
# ---------------------------------------------------------------------------------------------------------------------

locals {
  # Automatically load hierarchical configuration files from parent directories
  account_vars = read_terragrunt_config(find_in_parent_folders("account.hcl"))
  env_vars     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars  = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  account_name   = local.account_vars.locals.account_name
  aws_account_id = local.account_vars.locals.aws_account_id
  env            = local.env_vars.locals.env
  aws_region     = local.region_vars.locals.aws_region
  project_name   = "cloud-foundation"

  default_tags = {
    ManagedBy   = "Terragrunt-OpenTofu"
    Repository  = "cloud-foundation"
    Environment = local.env
  }
}

# Generate the AWS provider configuration dynamically for each unit
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region              = "${local.aws_region}"
  allowed_account_ids = ["${local.aws_account_id}"]

  default_tags {
    tags = ${jsonencode(local.default_tags)}
  }
}
EOF
}

# Configure isolated S3 remote state per unit with OpenTofu 1.10+ native S3 state locking (use_lockfile = true)
remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    bucket       = "${local.aws_account_id}-${local.aws_region}-tfstate"
    key          = "${path_relative_to_include()}/terraform.tfstate"
    region       = local.aws_region
    encrypt      = true
    use_lockfile = true
  }
}

# Pass common context variables to all child modules automatically
inputs = {
  aws_region     = local.aws_region
  aws_account_id = local.aws_account_id
  environment    = local.env
  project_name   = local.project_name
}
