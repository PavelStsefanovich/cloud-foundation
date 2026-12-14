# Cloud Foundation (`cloud-foundation`)

Multi-cloud, multi-account, and multi-environment foundational infrastructure managed with **Terragrunt + OpenTofu**.

## Purpose

This repository provisions and manages shared, account-level and environment-level cloud prerequisites consumed by multiple independent downstream repositories and projects (such as the `family` repository and other future workloads):

- **Route 53 Hosted Zones** (e.g., `dns-zones/stsefanovich-com` for `stsefanovich.com`)
- **Shared Wildcard ACM Certificates** (e.g., `certificates/stsefanovich-com` for `*.stsefanovich.com` + `stsefanovich.com` in `us-east-1`)
- **Application Remote State Storage (S3 + KMS for Pulumi stacks)**
- **GitHub Actions AWS OIDC Provider & Per-Repository Least-Privilege IAM Roles**
- **Account Cost Guardrails (AWS Budgets Alerts)**
- **Reusable Catalog Modules (including `shared-network` VPC module kept ready for future workloads)**

## Repository Layout (Separation of Logic, Config & Contracts)

```text
cloud-foundation/
├── AGENTS.md                        # Agent instructions & architectural invariants
├── docs/                            # Detailed architecture, SSM contract & roadmap
├── .agents/skills/                  # Agent operational runbooks
├── modules/                         # LAYER 1: LOGIC (Reusable OpenTofu modules by provider)
│   ├── aws/
│   │   ├── dns-zone/
│   │   ├── acm-certificate/
│   │   ├── pulumi-state-store/
│   │   ├── github-oidc/
│   │   ├── account-budget/
│   │   └── shared-network/          # Base VPC module (catalog only; not instantiated in live/)
│   └── gcp/
└── live/                            # LAYER 2: CONFIG (Declarative Terragrunt stacks)
    ├── aws/
    │   ├── root.hcl                 # Parent AWS Terragrunt config (S3 state + AWS provider generation)
    │   └── workloads/
    │       ├── account.hcl
    │       ├── _global/             # Account-wide shared resources (Route53, ACM, OIDC, State, Budget)
    │       ├── prod/                # Production environment scope
    │       └── dev/                 # Development environment scope
    └── gcp/
```

## Quickstart Commands

> **Prerequisite:** Copy `.env.example` to `.env` (gitignored), populate `AWS_ACCOUNT_ID` and `BILLING_ALERT_EMAIL`, and export them (`set -a && source .env && set +a`) before running Terragrunt.

### 1. Apply All Account Resources in One Go (DAG Order)
Terragrunt resolves dependencies automatically (e.g., applying `dns-zones/stsefanovich-com` before `certificates/stsefanovich-com`):

```bash
cd live/aws/workloads
terragrunt run-all plan
terragrunt run-all apply
```

### 2. Apply a Single Resource Unit
```bash
cd live/aws/workloads/_global/dns-zones/stsefanovich-com
terragrunt plan
terragrunt apply
```
