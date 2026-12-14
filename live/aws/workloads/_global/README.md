# Workloads `_global` Infrastructure (`us-east-1`)

Account-wide and `us-east-1` foundational units for the `workloads` AWS account (`<aws_account_id>`).

> [!NOTE]
> Export `AWS_ACCOUNT_ID` and `BILLING_ALERT_EMAIL` (or `set -a && source .env && set +a` from `.env.example`) before running any `terragrunt` commands.

> [!WARNING]
> **Complete prerequisite manual steps before running `terragrunt run-all apply`.**
> Several units below depend on one-time manual setup or external state. Running `run-all apply` before completing them can create duplicate resources or cause units (such as `certificates/stsefanovich-com`) to hang waiting for DNS validation.

---

## Prerequisites & Child Unit Notes

- **Remote State Bucket (`_tfstate`):**
  Running `terragrunt init` automatically provisions the S3 backend bucket (`<aws_account_id>-us-east-1-tfstate`). See [`_tfstate/README.md`](_tfstate/README.md) for what is created, how to inspect it, and how to remove it cleanly.
- **Domain Registration & Hosted Zone Import (`dns-zones/stsefanovich-com`):**
  If registering `stsefanovich.com` through AWS Route 53 Domains, AWS auto-creates a hosted zone during registration. You must register the domain and `terragrunt import` that hosted zone **before** running `terragrunt run-all apply`, otherwise OpenTofu will create a duplicate hosted zone and `certificates/stsefanovich-com` DNS validation will fail/time out. See [`dns-zones/stsefanovich-com/README.md`](dns-zones/stsefanovich-com/README.md).
