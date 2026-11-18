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

Before running for the first time, ensure `aws_account_id` and `billing_alert_email` in `live/aws/workloads/account.hcl` are set to your real AWS account values.

```bash
cd live/aws/workloads
terragrunt run-all plan
terragrunt run-all apply
```

## 3. Single-Unit Deployment

```bash
cd live/aws/workloads/_global/route53-stsefanovich-com
terragrunt plan
terragrunt apply
```
