# Cloud Foundation Architecture & Cross-Repo SSM Contract

## 1. Design Principles

1. **Logic vs. Config Separation:**
   - **`modules/<provider>/<module>/`**: Pure parameterized OpenTofu modules. Contains no hardcoded account IDs, regions, or domain names.
   - **`live/<provider>/<account>/<env>/`**: Declarative Terragrunt `.hcl` configurations defining inputs and dependencies.
2. **Naming Conventions:**
   - **S3 Buckets:** `${aws_account_id}-${aws_region}-<purpose>` (e.g., `${aws_account_id}-${aws_region}-tfstate`, `${aws_account_id}-${aws_region}-pulumi-state`).
   - **Regional / Environment Resources:** `${env}-${aws_region}-<class_or_group>-<project_or_repo>-<purpose_or_name>`.
   - **SSM Parameters:** `/${env}/${aws_region}/${project_name}/<category>/<additional_identifiers_as_needed>/<parameter_name>`.
3. **Per-Cloud `live/<provider>/root.hcl` + DAG Execution (`terragrunt run-all`):**
   - Each cloud root (such as `live/aws/root.hcl`) dynamically reads `account.hcl`, `env.hcl`, and `region.hcl` from the directory hierarchy.
   - Automatically generates `provider.tf` and `backend.tf` (using S3 native state locking `use_lockfile = true`).
   - Child units declare `dependency` blocks so `terragrunt run-all apply` executes the Directed Acyclic Graph (DAG) in the exact dependency order while keeping each unit's `.tfstate` isolated in S3.
4. **Loosely Coupled Cross-Repo Contract via AWS SSM Parameter Store:**
   - Every foundational resource needed by downstream Pulumi or OpenTofu application repos exports its identifier to AWS SSM Parameter Store following `/${env}/${aws_region}/${project_name}/<category>/<additional_identifiers_as_needed>/<parameter_name>`.

---

## 2. SSM Parameter Store Contract

Downstream application repositories (such as the `family` repo and other future projects) read these parameters at deploy time:

| SSM Parameter Path | Type | Description | Producer Unit |
| :--- | :--- | :--- | :--- |
| `/global/us-east-1/cloud-foundation/dns/<domain>/zone_id` | `String` | Route 53 Hosted Zone ID (e.g., for `stsefanovich.com`) | `_global/dns-zones/stsefanovich-com` |
| `/global/us-east-1/cloud-foundation/dns/<domain>/name_servers` | `StringList` | Authoritative NS records for domain registrar | `_global/dns-zones/stsefanovich-com` |
| `/global/us-east-1/cloud-foundation/acm/<domain>/wildcard_cert_arn` | `String` | `us-east-1` ACM Certificate ARN covering `<domain>` + `*.<domain>` | `_global/certificates/stsefanovich-com` |
| `/global/us-east-1/cloud-foundation/pulumi-state/bucket_name` | `String` | S3 bucket name (`${aws_account_id}-us-east-1-pulumi-state`) for Pulumi app state | `_global/pulumi-state-store` |
| `/global/us-east-1/cloud-foundation/pulumi-state/kms_key_arn` | `String` | KMS Key ARN for encrypting Pulumi secrets and state | `_global/pulumi-state-store` |
| `/global/us-east-1/cloud-foundation/iam/github_oidc_provider_arn` | `String` | IAM OIDC Provider ARN for `token.actions.githubusercontent.com` | `_global/github-oidc` |
| `/global/us-east-1/cloud-foundation/iam/family/deploy_role_arn` | `String` | App-CD-only OIDC Role ARN (`environment:prod`, `StringEquals`) for the `family` repository (infra ops run manually on workstation) | `_global/github-oidc` |
| `/global/us-east-1/cloud-foundation/iam/portfolio/deploy_role_arn` | `String` | App-CD-only OIDC Role ARN (`environment:prod`, `StringEquals`) for the `portfolio` repository (infra ops run manually on workstation) | `_global/github-oidc` |
