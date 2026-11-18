# Cloud Foundation (`cloud-foundation`) — Agent Instructions

This repository contains the **multi-cloud, multi-account, and multi-environment foundational infrastructure** managed with **Terragrunt + OpenTofu**.

> **Important Context Links:**
> - Foundation Architecture & SSM Contract: [docs/architecture.md](docs/architecture.md)
> - Foundation Milestone Tracker: [docs/roadmap.md](docs/roadmap.md)
> - Terragrunt Operations Skill: [.agents/skills/terragrunt-ops/SKILL.md](.agents/skills/terragrunt-ops/SKILL.md)

---

## 1. Architectural Invariants (Must Always Be Followed)

1. **Strict Separation of Config, Logic, and Data (Contracts):**
   - **Logic (`modules/<cloud>/<module_name>/`):** Pure, reusable, parameterized OpenTofu modules (`main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`). Never hardcode account IDs, domain names, or environment names inside `modules/`.
   - **Config (`live/<cloud>/<account>/<env>/`):** Declarative Terragrunt configurations (`terragrunt.hcl`, `account.hcl`, `env.hcl`, `region.hcl`) specifying module inputs and DAG `dependency` blocks. Never place raw OpenTofu `resource` blocks inside `live/`.
   - **Cross-Repo Contract (`aws_ssm_parameter` + `outputs.tf`):** Foundational resources consumed by downstream application repositories (such as `/home/pavel/workshop/family` and other future projects) must publish their identifiers to AWS SSM Parameter Store using the standard SSM path convention below.
2. **Resource & SSM Naming Conventions:**
   - **S3 Buckets:** `${aws_account_id}-${aws_region}-<purpose>` (e.g., `${aws_account_id}-${aws_region}-tfstate`, `${aws_account_id}-${aws_region}-pulumi-state`).
   - **Regional / Environment Resources:** `${env}-${aws_region}-<class_or_group>-<project_or_repo>-<purpose_or_name>`.
   - **SSM Parameters:** `/${env}/${aws_region}/<class_or_group>/<project_or_repo>/<purpose_or_name>`.
3. **All-in-One (`run-all`) and Isolated State Design:**
   - Every unit in `live/` must include its per-cloud `live/<cloud>/root.hcl` (e.g., `live/aws/root.hcl`) via `find_in_parent_folders("root.hcl")` so state is stored in an isolated path (`<relative_path>/terraform.tfstate`) with native remote state locking (`use_lockfile = true` on S3 for AWS).
   - Inter-unit dependencies must use explicit Terragrunt `dependency` blocks (with `mock_outputs` for `validate`/`plan` before initial apply) so `terragrunt run-all plan` and `terragrunt run-all apply` execute in the exact Directed Acyclic Graph (DAG) order.
4. **Cost Discipline:**
   - Do not instantiate always-on or paid networking resources (such as NAT Gateways or VPCs) in `live/` unless actively required by a deployed workload. Reusable modules (like `modules/aws/shared-network`) may live in the catalog without being instantiated in `live/`.

---

## 2. Workflow & Progress Tracking Rules for Agents

- Before modifying infrastructure, read [docs/roadmap.md](docs/roadmap.md) and [docs/architecture.md](docs/architecture.md).
- After adding or modifying any OpenTofu module or Terragrunt unit, validate formatting and syntax (`tofu fmt -check -recursive`, `tofu validate`, `terragrunt hclfmt --terragrunt-check`).
- Update [docs/roadmap.md](docs/roadmap.md) checkboxes when milestones are completed.
