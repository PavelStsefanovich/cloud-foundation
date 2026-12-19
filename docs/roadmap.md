# Cloud Foundation Roadmap & Milestone Tracker

> **For Humans & Agents:** Update this file whenever foundational modules or live stacks are added or modified.

## Phase 1: Repository & Terragrunt Core Setup
- [x] Create `AGENTS.md`, `README.md`, `docs/architecture.md`, and `docs/roadmap.md`
- [x] Create `.agents/skills/terragrunt-ops/SKILL.md`
- [x] Implement parent `live/aws/root.hcl` with hierarchical config loading (`account.hcl`, `env.hcl`, `region.hcl`) and S3 state backend (`use_lockfile = true`)

## Phase 2: OpenTofu Reusable Module Catalog (`modules/aws/`)
- [x] `modules/aws/dns-zone`: Route 53 public Hosted Zone + `/${env}/${aws_region}/${project}/dns/<domain>/*` SSM exports
- [x] `modules/aws/acm-certificate`: ACM wildcard + apex certificate with automatic Route 53 DNS validation + `/${env}/${aws_region}/${project}/acm/<domain>/wildcard_cert_arn` SSM export
- [x] `modules/aws/pulumi-state-store`: Versioned, KMS-encrypted S3 bucket (`${aws_account_id}-${aws_region}-pulumi-state`) for Pulumi app state + `/${env}/${aws_region}/${project}/pulumi-state/*` SSM exports
- [x] `modules/aws/github-oidc`: GitHub Actions OIDC identity provider + per-repo IAM roles + `/${env}/${aws_region}/${project}/iam/*` SSM exports
- [x] `modules/aws/account-budget`: AWS Budgets monthly cost threshold alert
- [x] `modules/aws/shared-network`: Base VPC module (public/isolated subnets, free S3/DynamoDB Gateway Endpoints, optional NAT toggle) kept in catalog for future use

## Phase 3: Live Account Stack Configurations (`live/aws/workloads/`)
- [x] Configure `account.hcl` and `_global/` units (`dns-zones/stsefanovich-com`, `certificates/stsefanovich-com`, `pulumi-state-store`, `github-oidc`, `account-budget`)
- [x] Configure `prod/` and `dev/` environment hierarchies (without deploying VPC)
- [x] Create GitHub Actions CI/CD workflows (`.github/workflows/ci.yml` and `.github/workflows/deploy.yml`)

## Phase 4: Public-Repo Sanitization & Portfolio Workload Onboarding
- [x] Externalize `aws_account_id` and `billing_alert_email` in `live/aws/workloads/account.hcl` via `get_env()` (`.env.example` + `.gitignore`) and scrub hardcoded account IDs from docs with zero infrastructure drift
- [x] Add `portfolio` GitHub OIDC deploy role (`global-us-east-1-iam-portfolio-deploy`) to `live/aws/workloads/_global/github-oidc/terragrunt.hcl` and update SSM contract docs
- [x] Harden `modules/aws/github-oidc` (`allowed_subjects` + `StringEquals` with no-wildcard validation) and narrow both `portfolio` and `family` OIDC roles to minimal App-CD-only permissions (`environment:prod`, no `iam:*`/Pulumi state/KMS/DNS/Cognito/SES; infra ops stay manual on workstation)
- [ ] Run `terragrunt plan` / `terragrunt apply` in `live/aws/workloads/_global/github-oidc` on workstation (after `aws sso login --profile workloads`) and confirm zero drift on remaining units
