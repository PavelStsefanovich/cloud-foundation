locals {
  ssm_base = "/${var.environment}/${var.aws_region}/dns/${var.project_name}/${var.domain_name}"
}

resource "aws_route53_zone" "this" {
  name    = var.domain_name
  comment = var.comment
}

resource "aws_ssm_parameter" "zone_id" {
  name        = "${local.ssm_base}/zone_id"
  description = "Route 53 Hosted Zone ID for ${var.domain_name}"
  type        = "String"
  value       = aws_route53_zone.this.zone_id
}

resource "aws_ssm_parameter" "name_servers" {
  name        = "${local.ssm_base}/name_servers"
  description = "Authoritative name servers for ${var.domain_name}"
  type        = "StringList"
  value       = join(",", aws_route53_zone.this.name_servers)
}
