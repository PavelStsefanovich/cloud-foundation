include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  domain_name = "stsefanovich.com"
}

dependency "dns_zone" {
  config_path = "../../dns-zones/stsefanovich-com"

  mock_outputs = {
    zone_id = "Z00000000000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
}

terraform {
  source = "../../../../../../modules/aws/acm-certificate"
}

inputs = {
  domain_name               = local.domain_name
  subject_alternative_names = ["*.${local.domain_name}"]
  zone_id                   = dependency.dns_zone.outputs.zone_id
}
