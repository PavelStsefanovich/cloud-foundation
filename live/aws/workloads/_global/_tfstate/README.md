# Terragrunt Remote State Bucket (`<aws_account_id>-us-east-1-tfstate`)

This directory documents the S3 backend bucket auto-provisioned by Terragrunt on `terragrunt init` for the `workloads` AWS account (`<aws_account_id>`).

It intentionally contains no `terragrunt.hcl` file so `terragrunt run-all` ignores it. The backend configuration itself is defined in [`live/aws/root.hcl`](../../../root.hcl).

---

## Resources Auto-Created on `terragrunt init`

When `remote_state` uses `backend = "s3"` and the target bucket does not yet exist, Terragrunt automatically creates and configures:

| Resource / Setting | Details |
| :--- | :--- |
| **S3 Bucket** | `<aws_account_id>-us-east-1-tfstate` (region: `us-east-1`) |
| **Versioning** | Enabled (retains state history and delete markers) |
| **Encryption** | Server-side encryption (`AES256` / SSE-S3, via `encrypt = true`) |
| **Public Access Block** | All four public access block settings enabled |
| **Bucket Policy** | Denies non-TLS (`aws:SecureTransport = false`) requests |
| **State Locking** | Native S3 `.tflock` objects (`use_lockfile = true` in `root.hcl`); **no DynamoDB table** is created |

State files are stored under `<relative_unit_path>/terraform.tfstate` (e.g., `workloads/_global/dns-zones/stsefanovich-com/terraform.tfstate`).

---

## Inspecting the Bucket

Ensure `AWS_ACCOUNT_ID` is exported in your shell (e.g. `set -a && source .env && set +a`), then run the following read-only AWS CLI commands to verify the bucket's configuration and contents:

```bash
aws s3api get-bucket-versioning --bucket "${AWS_ACCOUNT_ID}-us-east-1-tfstate"
aws s3api get-bucket-encryption --bucket "${AWS_ACCOUNT_ID}-us-east-1-tfstate"
aws s3api get-public-access-block --bucket "${AWS_ACCOUNT_ID}-us-east-1-tfstate"
aws s3api get-bucket-policy --bucket "${AWS_ACCOUNT_ID}-us-east-1-tfstate"
aws s3api get-bucket-tagging --bucket "${AWS_ACCOUNT_ID}-us-east-1-tfstate"
aws s3api list-object-versions --bucket "${AWS_ACCOUNT_ID}-us-east-1-tfstate"
```

---

## Clean Removal

> **Warning:** Deleting the state bucket removes all OpenTofu state and history. Always destroy any managed AWS resources first so they are not orphaned.

### 1. Destroy all managed Terragrunt units

From the relevant directory (e.g., `live/aws/workloads`):

```bash
terragrunt run-all destroy
```

### 2. Delete all object versions and delete markers

Because bucket versioning is enabled, `aws s3 rb --force` will fail if any object versions or delete markers remain. Remove them first:

```bash
# 1. List and delete all object versions (skip delete-objects if Versions is null)
aws s3api list-object-versions --bucket "${AWS_ACCOUNT_ID}-us-east-1-tfstate" \
  --query '{Objects: Versions[].{Key:Key,VersionId:VersionId}}' --output json > /tmp/tfstate-versions.json
aws s3api delete-objects --bucket "${AWS_ACCOUNT_ID}-us-east-1-tfstate" --delete file:///tmp/tfstate-versions.json

# 2. List and delete all delete markers (skip delete-objects if DeleteMarkers is null)
aws s3api list-object-versions --bucket "${AWS_ACCOUNT_ID}-us-east-1-tfstate" \
  --query '{Objects: DeleteMarkers[].{Key:Key,VersionId:VersionId}}' --output json > /tmp/tfstate-markers.json
aws s3api delete-objects --bucket "${AWS_ACCOUNT_ID}-us-east-1-tfstate" --delete file:///tmp/tfstate-markers.json

rm -f /tmp/tfstate-versions.json /tmp/tfstate-markers.json
```

### 3. Delete the bucket

```bash
aws s3api delete-bucket --bucket "${AWS_ACCOUNT_ID}-us-east-1-tfstate" --region us-east-1
```

### 4. (Optional) Clean local Terragrunt caches

```bash
find live/aws/workloads -type d -name ".terragrunt-cache" -exec rm -rf {} +
```
