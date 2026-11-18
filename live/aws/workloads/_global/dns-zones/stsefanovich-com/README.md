# `dns-zones/stsefanovich-com`

Manages the Route 53 Public Hosted Zone for `stsefanovich.com` and publishes its `zone_id` and `name_servers` to AWS SSM Parameter Store for downstream units (such as `../../certificates/stsefanovich-com`) and application repositories.

---

## Prerequisite: Register Domain & Import Auto-Created Hosted Zone

When you register `stsefanovich.com` directly through **AWS Route 53 Domains**, AWS automatically creates a Public Hosted Zone and configures the domain's registrar NS records to point to it.

To avoid creating a **second, duplicate** hosted zone (which would cost an extra \$0.50/month and break DNS validation for `certificates/stsefanovich-com`), import the AWS-created hosted zone into OpenTofu state **before** running `terragrunt apply` or `terragrunt run-all apply`:

1. **Register the domain in AWS:**
   - Open **AWS Console → Route 53 → Registered domains → Register domains** and register `stsefanovich.com`.
   - Complete the registrant email verification link AWS sends to your contact email.
2. **Find the auto-created Hosted Zone ID:**
   - Go to **Route 53 → Hosted zones** (or run `aws route53 list-hosted-zones-by-name --dns-name stsefanovich.com`) and copy the Hosted Zone ID (e.g., `Z0123456789ABCDEFGHIJ`).
3. **Import the zone into this unit:**
   ```bash
   cd live/aws/workloads/_global/dns-zones/stsefanovich-com
   terragrunt import aws_route53_zone.this <AUTO_CREATED_ZONE_ID>
   ```
4. **Apply to adopt tags/comment and publish SSM parameters:**
   ```bash
   terragrunt apply
   ```
   This adopts the existing hosted zone and creates:
   - `/global/us-east-1/cloud-foundation/dns/stsefanovich.com/zone_id`
   - `/global/us-east-1/cloud-foundation/dns/stsefanovich.com/name_servers`
