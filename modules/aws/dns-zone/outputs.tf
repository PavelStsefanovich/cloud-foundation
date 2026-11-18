output "zone_id" {
  description = "The Route 53 Hosted Zone ID"
  value       = aws_route53_zone.this.zone_id
}

output "domain_name" {
  description = "The domain name of the Route 53 Hosted Zone"
  value       = aws_route53_zone.this.name
}

output "name_servers" {
  description = "List of authoritative name servers for the Hosted Zone"
  value       = aws_route53_zone.this.name_servers
}
