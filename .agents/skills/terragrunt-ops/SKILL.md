---
name: terragrunt-ops
description: >-
  Validate, plan, and apply foundational infrastructure in cloud-foundation using
  Terragrunt and OpenTofu, either across all units (run-all) or for a single unit.
---

# Terragrunt + OpenTofu Operations Runbook

## 1. Formatting & Static Validation (No AWS Credentials Needed)

1. Check OpenTofu formatting across all modules:
   ```bash
   tofu fmt -check -recursive modules/
   ```
2. Check Terragrunt HCL formatting:
   ```bash
   terragrunt hclfmt --terragrunt-check
   ```
3. Validate each OpenTofu module in `modules/aws/`:
   ```bash
   for dir in modules/aws/*/; do
     (cd "$dir" && tofu init -backend=false && tofu validate)
   done
   ```

## 2. All-in-One Deployment (`terragrunt run-all`)

Before running for the first time:
1. Ensure `AWS_ACCOUNT_ID` and `BILLING_ALERT_EMAIL` are exported in your environment (for example via `.env` copied from `.env.example` — `set -a && source .env && set +a`), and confirm `github_owner` in `live/aws/workloads/account.hcl` matches your GitHub account.
2. Check `live/aws/workloads/_global/README.md` and unit `README.md` files for manual prerequisites (for example, registering `stsefanovich.com` in AWS Route 53 Domains and importing the auto-created hosted zone in `dns-zones/stsefanovich-com` before `run-all apply` so no duplicate zone is created and ACM DNS validation does not time out).

```bash
cd live/aws/workloads
terragrunt run-all plan
terragrunt run-all apply
```

## 3. Single-Unit Deployment

```bash
cd live/aws/workloads/_global/dns-zones/stsefanovich-com
terragrunt plan
terragrunt apply
```
