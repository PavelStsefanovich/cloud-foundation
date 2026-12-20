include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  account_vars   = read_terragrunt_config(find_in_parent_folders("account.hcl"))
  env_vars       = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars    = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  aws_account_id = local.account_vars.locals.aws_account_id
  github_owner   = local.account_vars.locals.github_owner
  env            = local.env_vars.locals.env
  aws_region     = local.region_vars.locals.aws_region
}

terraform {
  source = "../../../../../modules/aws/github-oidc"
}

inputs = {
  github_owner = local.github_owner

  repository_roles = {
    cloud-foundation = {
      repo_name          = "cloud-foundation"
      role_name          = "${local.env}-${local.aws_region}-iam-cloud-foundation-deploy"
      allowed_branches   = ["main"]
      managed_policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
    }
    family = {
      repo_name         = "family"
      role_name         = "${local.env}-${local.aws_region}-iam-family-deploy"
      allow_any_subject = false
      allowed_subjects  = ["repo:${local.github_owner}@19967996/family@1462292909:environment:prod"]
      inline_policy_json = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Sid    = "SsmReadFamilyConfig"
            Effect = "Allow"
            Action = [
              "ssm:GetParameter",
              "ssm:GetParameters",
            ]
            # Explicit non-secret App-CD allowlist (excludes /cdn/signing_private_key_pem)
            Resource = [
              "arn:aws:ssm:${local.aws_region}:${local.aws_account_id}:parameter/prod/${local.aws_region}/family/storage/web_bucket_name",
              "arn:aws:ssm:${local.aws_region}:${local.aws_account_id}:parameter/prod/${local.aws_region}/family/cdn/distribution_id",
              "arn:aws:ssm:${local.aws_region}:${local.aws_account_id}:parameter/prod/${local.aws_region}/family/auth/cognito_domain",
              "arn:aws:ssm:${local.aws_region}:${local.aws_account_id}:parameter/prod/${local.aws_region}/family/auth/user_pool_client_id",
            ]
          },
          {
            Sid      = "S3WebAssetsList"
            Effect   = "Allow"
            Action   = ["s3:ListBucket"]
            Resource = "arn:aws:s3:::${local.aws_account_id}-${local.aws_region}-prod-family-web-assets"
          },
          {
            Sid    = "S3WebAssetsObjects"
            Effect = "Allow"
            Action = [
              "s3:GetObject",
              "s3:PutObject",
              "s3:DeleteObject",
            ]
            Resource = "arn:aws:s3:::${local.aws_account_id}-${local.aws_region}-prod-family-web-assets/*"
          },
          {
            Sid    = "LambdaUpdateFamilyCode"
            Effect = "Allow"
            Action = [
              "lambda:UpdateFunctionCode",
              "lambda:GetFunction",
              "lambda:GetFunctionConfiguration",
            ]
            Resource = "arn:aws:lambda:${local.aws_region}:${local.aws_account_id}:function:prod-${local.aws_region}-api-family-fastapi"
          },
          {
            Sid    = "CloudFrontInvalidateFamily"
            Effect = "Allow"
            Action = [
              "cloudfront:CreateInvalidation",
              "cloudfront:GetInvalidation",
            ]
            Resource = "arn:aws:cloudfront::${local.aws_account_id}:distribution/*"
            Condition = {
              StringEquals = {
                "aws:ResourceTag/Project"     = "family"
                "aws:ResourceTag/Environment" = "prod"
              }
            }
          },
        ]
      })
    }
    portfolio = {
      repo_name         = "portfolio"
      role_name         = "${local.env}-${local.aws_region}-iam-portfolio-deploy"
      allow_any_subject = false
      allowed_subjects  = ["repo:${local.github_owner}@19967996/portfolio@1495593210:environment:prod"]
      inline_policy_json = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Sid    = "SsmReadPortfolioConfig"
            Effect = "Allow"
            Action = [
              "ssm:GetParameter",
              "ssm:GetParameters",
              "ssm:GetParametersByPath",
            ]
            Resource = "arn:aws:ssm:${local.aws_region}:${local.aws_account_id}:parameter/prod/${local.aws_region}/portfolio/*"
          },
          {
            Sid      = "S3WebAssetsList"
            Effect   = "Allow"
            Action   = ["s3:ListBucket"]
            Resource = "arn:aws:s3:::${local.aws_account_id}-${local.aws_region}-prod-portfolio-web-assets"
          },
          {
            Sid    = "S3WebAssetsObjects"
            Effect = "Allow"
            Action = [
              "s3:GetObject",
              "s3:PutObject",
              "s3:DeleteObject",
            ]
            Resource = "arn:aws:s3:::${local.aws_account_id}-${local.aws_region}-prod-portfolio-web-assets/*"
          },
          {
            Sid    = "LambdaUpdatePortfolioCode"
            Effect = "Allow"
            Action = [
              "lambda:UpdateFunctionCode",
              "lambda:GetFunction",
              "lambda:GetFunctionConfiguration",
            ]
            Resource = "arn:aws:lambda:${local.aws_region}:${local.aws_account_id}:function:prod-${local.aws_region}-api-portfolio-fastapi"
          },
          {
            Sid    = "CloudFrontInvalidatePortfolio"
            Effect = "Allow"
            Action = [
              "cloudfront:CreateInvalidation",
              "cloudfront:GetInvalidation",
            ]
            Resource = "arn:aws:cloudfront::${local.aws_account_id}:distribution/*"
            Condition = {
              StringEquals = {
                "aws:ResourceTag/Project"     = "portfolio"
                "aws:ResourceTag/Environment" = "prod"
              }
            }
          },
        ]
      })
    }
  }
}
