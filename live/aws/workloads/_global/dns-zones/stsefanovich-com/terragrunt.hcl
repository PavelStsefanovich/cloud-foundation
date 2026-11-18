include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  domain_name = "stsefanovich.com"
}

terraform {
  source = "../../../../../../modules/aws/dns-zone"
}

inputs = {
  domain_name = local.domain_name
  comment     = "Primary Route 53 Hosted Zone for ${local.domain_name} and subdomains (family, pavel, etc.)"
}
