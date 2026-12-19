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

dependency "pulumi_state" {
  config_path = "../pulumi-state-store"

  mock_outputs = {
    bucket_arn  = "arn:aws:s3:::000000000000-us-east-1-pulumi-state"
    kms_key_arn = "arn:aws:kms:us-east-1:000000000000:key/00000000-0000-0000-0000-000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
}

dependency "dns_zone" {
  config_path = "../dns-zones/stsefanovich-com"

  mock_outputs = {
    zone_id = "Z00000000000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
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
      allow_any_subject = true
      inline_policy_json = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Sid      = "PulumiStateBucket"
            Effect   = "Allow"
            Action   = ["s3:ListBucket", "s3:GetBucketLocation"]
            Resource = dependency.pulumi_state.outputs.bucket_arn
          },
          {
            Sid      = "PulumiStateObjects"
            Effect   = "Allow"
            Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
            Resource = "${dependency.pulumi_state.outputs.bucket_arn}/family/*"
          },
          {
            Sid      = "PulumiStateKms"
            Effect   = "Allow"
            Action   = ["kms:Decrypt", "kms:Encrypt", "kms:GenerateDataKey*", "kms:ReEncrypt*", "kms:DescribeKey"]
            Resource = dependency.pulumi_state.outputs.kms_key_arn
          },
          {
            Sid      = "SsmReadFoundation"
            Effect   = "Allow"
            Action   = ["ssm:GetParameter", "ssm:GetParameters", "ssm:GetParametersByPath"]
            Resource = "arn:aws:ssm:${local.aws_region}:${local.aws_account_id}:parameter/global/${local.aws_region}/cloud-foundation/*"
          },
          {
            Sid    = "SsmManageFamily"
            Effect = "Allow"
            Action = [
              "ssm:PutParameter",
              "ssm:DeleteParameter",
              "ssm:GetParameter",
              "ssm:GetParameters",
              "ssm:GetParametersByPath",
              "ssm:AddTagsToResource",
              "ssm:RemoveTagsFromResource",
              "ssm:ListTagsForResource",
            ]
            Resource = "arn:aws:ssm:${local.aws_region}:${local.aws_account_id}:parameter/*/${local.aws_region}/family/*"
          },
          {
            Sid    = "S3AppBuckets"
            Effect = "Allow"
            Action = "s3:*"
            Resource = [
              "arn:aws:s3:::${local.aws_account_id}-${local.aws_region}-*-family-*",
              "arn:aws:s3:::${local.aws_account_id}-${local.aws_region}-*-family-*/*",
            ]
          },
          {
            Sid    = "DynamoDbFamilyTables"
            Effect = "Allow"
            Action = "dynamodb:*"
            Resource = [
              "arn:aws:dynamodb:${local.aws_region}:${local.aws_account_id}:table/*-${local.aws_region}-db-family-*",
              "arn:aws:dynamodb:${local.aws_region}:${local.aws_account_id}:table/*-${local.aws_region}-db-family-*/index/*",
            ]
          },
          {
            Sid      = "LambdaFamilyFunctions"
            Effect   = "Allow"
            Action   = "lambda:*"
            Resource = "arn:aws:lambda:${local.aws_region}:${local.aws_account_id}:function:*-${local.aws_region}-api-family-*"
          },
          {
            Sid      = "ApiGatewayV2"
            Effect   = "Allow"
            Action   = "apigateway:*"
            Resource = "arn:aws:apigateway:${local.aws_region}::/*"
          },
          {
            Sid      = "CloudFront"
            Effect   = "Allow"
            Action   = "cloudfront:*"
            Resource = "*"
          },
          {
            Sid      = "AcmDescribeCert"
            Effect   = "Allow"
            Action   = ["acm:DescribeCertificate", "acm:ListCertificates"]
            Resource = "*"
          },
          {
            Sid      = "Cognito"
            Effect   = "Allow"
            Action   = "cognito-idp:*"
            Resource = "*"
          },
          {
            Sid      = "Route53Zone"
            Effect   = "Allow"
            Action   = ["route53:ChangeResourceRecordSets", "route53:ListResourceRecordSets", "route53:GetHostedZone"]
            Resource = "arn:aws:route53:::hostedzone/${dependency.dns_zone.outputs.zone_id}"
          },
          {
            Sid      = "Route53Changes"
            Effect   = "Allow"
            Action   = "route53:GetChange"
            Resource = "arn:aws:route53:::change/*"
          },
          {
            Sid    = "CloudWatchLogsFamily"
            Effect = "Allow"
            Action = [
              "logs:CreateLogGroup",
              "logs:DeleteLogGroup",
              "logs:PutRetentionPolicy",
              "logs:TagResource",
              "logs:UntagResource",
              "logs:ListTagsForResource",
            ]
            Resource = "arn:aws:logs:${local.aws_region}:${local.aws_account_id}:log-group:/aws/lambda/*-family-*"
          },
          {
            Sid      = "CloudWatchLogsDescribe"
            Effect   = "Allow"
            Action   = "logs:DescribeLogGroups"
            Resource = "arn:aws:logs:${local.aws_region}:${local.aws_account_id}:log-group:*"
          },
          {
            Sid    = "IamManageFamilyRoles"
            Effect = "Allow"
            Action = [
              "iam:CreateRole",
              "iam:DeleteRole",
              "iam:GetRole",
              "iam:UpdateRole",
              "iam:UpdateRoleDescription",
              "iam:UpdateAssumeRolePolicy",
              "iam:TagRole",
              "iam:UntagRole",
              "iam:ListRoleTags",
              "iam:PutRolePolicy",
              "iam:GetRolePolicy",
              "iam:DeleteRolePolicy",
              "iam:ListRolePolicies",
              "iam:AttachRolePolicy",
              "iam:DetachRolePolicy",
              "iam:ListAttachedRolePolicies",
              "iam:ListInstanceProfilesForRole",
              "iam:CreatePolicy",
              "iam:DeletePolicy",
              "iam:GetPolicy",
              "iam:GetPolicyVersion",
              "iam:ListPolicyVersions",
              "iam:CreatePolicyVersion",
              "iam:DeletePolicyVersion",
              "iam:TagPolicy",
              "iam:UntagPolicy",
            ]
            Resource = [
              "arn:aws:iam::${local.aws_account_id}:role/*-family-*",
              "arn:aws:iam::${local.aws_account_id}:policy/*-family-*",
            ]
          },
          {
            Sid      = "IamPassFamilyLambdaRole"
            Effect   = "Allow"
            Action   = "iam:PassRole"
            Resource = "arn:aws:iam::${local.aws_account_id}:role/*-family-*"
            Condition = {
              StringEquals = {
                "iam:PassedToService" = "lambda.amazonaws.com"
              }
            }
          },
        ]
      })
    }
    portfolio = {
      repo_name         = "portfolio"
      role_name         = "${local.env}-${local.aws_region}-iam-portfolio-deploy"
      allow_any_subject = true
      inline_policy_json = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Sid      = "PulumiStateBucket"
            Effect   = "Allow"
            Action   = ["s3:ListBucket", "s3:GetBucketLocation"]
            Resource = dependency.pulumi_state.outputs.bucket_arn
          },
          {
            Sid      = "PulumiStateObjects"
            Effect   = "Allow"
            Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
            Resource = "${dependency.pulumi_state.outputs.bucket_arn}/portfolio/*"
          },
          {
            Sid      = "PulumiStateKms"
            Effect   = "Allow"
            Action   = ["kms:Decrypt", "kms:Encrypt", "kms:GenerateDataKey*", "kms:ReEncrypt*", "kms:DescribeKey"]
            Resource = dependency.pulumi_state.outputs.kms_key_arn
          },
          {
            Sid      = "SsmReadFoundation"
            Effect   = "Allow"
            Action   = ["ssm:GetParameter", "ssm:GetParameters", "ssm:GetParametersByPath"]
            Resource = "arn:aws:ssm:${local.aws_region}:${local.aws_account_id}:parameter/global/${local.aws_region}/cloud-foundation/*"
          },
          {
            Sid    = "SsmManagePortfolio"
            Effect = "Allow"
            Action = [
              "ssm:PutParameter",
              "ssm:DeleteParameter",
              "ssm:GetParameter",
              "ssm:GetParameters",
              "ssm:GetParametersByPath",
              "ssm:AddTagsToResource",
              "ssm:RemoveTagsFromResource",
              "ssm:ListTagsForResource",
            ]
            Resource = "arn:aws:ssm:${local.aws_region}:${local.aws_account_id}:parameter/*/${local.aws_region}/portfolio/*"
          },
          {
            Sid    = "S3PortfolioBuckets"
            Effect = "Allow"
            Action = "s3:*"
            Resource = [
              "arn:aws:s3:::${local.aws_account_id}-${local.aws_region}-*-portfolio-*",
              "arn:aws:s3:::${local.aws_account_id}-${local.aws_region}-*-portfolio-*/*",
            ]
          },
          {
            Sid      = "LambdaPortfolioFunctions"
            Effect   = "Allow"
            Action   = "lambda:*"
            Resource = "arn:aws:lambda:${local.aws_region}:${local.aws_account_id}:function:*-${local.aws_region}-api-portfolio-*"
          },
          {
            Sid      = "ApiGatewayV2"
            Effect   = "Allow"
            Action   = "apigateway:*"
            Resource = "arn:aws:apigateway:${local.aws_region}::/*"
          },
          {
            Sid      = "CloudFront"
            Effect   = "Allow"
            Action   = "cloudfront:*"
            Resource = "*"
          },
          {
            Sid      = "AcmDescribeCert"
            Effect   = "Allow"
            Action   = ["acm:DescribeCertificate", "acm:ListCertificates"]
            Resource = "*"
          },
          {
            Sid      = "Cognito"
            Effect   = "Allow"
            Action   = "cognito-idp:*"
            Resource = "*"
          },
          {
            Sid    = "SesDomainIdentity"
            Effect = "Allow"
            Action = [
              "ses:VerifyDomainIdentity",
              "ses:VerifyDomainDkim",
              "ses:DeleteIdentity",
              "ses:GetIdentityVerificationAttributes",
              "ses:GetIdentityDkimAttributes",
              "ses:GetIdentityMailFromDomainAttributes",
              "ses:SetIdentityMailFromDomain",
              "ses:CreateEmailIdentity",
              "ses:DeleteEmailIdentity",
              "ses:GetEmailIdentity",
              "ses:PutEmailIdentityDkimAttributes",
              "ses:PutEmailIdentityMailFromAttributes",
              "ses:TagResource",
              "ses:UntagResource",
              "ses:ListTagsForResource",
            ]
            Resource = "*"
          },
          {
            Sid      = "Route53Zone"
            Effect   = "Allow"
            Action   = ["route53:ChangeResourceRecordSets", "route53:ListResourceRecordSets", "route53:GetHostedZone"]
            Resource = "arn:aws:route53:::hostedzone/${dependency.dns_zone.outputs.zone_id}"
          },
          {
            Sid      = "Route53Changes"
            Effect   = "Allow"
            Action   = "route53:GetChange"
            Resource = "arn:aws:route53:::change/*"
          },
          {
            Sid    = "CloudWatchLogsPortfolio"
            Effect = "Allow"
            Action = [
              "logs:CreateLogGroup",
              "logs:DeleteLogGroup",
              "logs:PutRetentionPolicy",
              "logs:TagResource",
              "logs:UntagResource",
              "logs:ListTagsForResource",
            ]
            Resource = [
              "arn:aws:logs:${local.aws_region}:${local.aws_account_id}:log-group:/aws/lambda/*-portfolio-*",
              "arn:aws:logs:${local.aws_region}:${local.aws_account_id}:log-group:/aws/apigateway/*-portfolio-*",
              "arn:aws:logs:${local.aws_region}:${local.aws_account_id}:log-group:/aws/cloudfront/function/*-portfolio-*",
            ]
          },
          {
            Sid      = "CloudWatchLogsDescribe"
            Effect   = "Allow"
            Action   = "logs:DescribeLogGroups"
            Resource = "arn:aws:logs:${local.aws_region}:${local.aws_account_id}:log-group:*"
          },
          {
            Sid    = "CloudWatchLogsDelivery"
            Effect = "Allow"
            Action = [
              "logs:CreateLogDelivery",
              "logs:GetLogDelivery",
              "logs:UpdateLogDelivery",
              "logs:DeleteLogDelivery",
              "logs:ListLogDeliveries",
              "logs:PutResourcePolicy",
              "logs:DescribeResourcePolicies",
            ]
            Resource = "*"
          },
          {
            Sid    = "IamManagePortfolioRoles"
            Effect = "Allow"
            Action = [
              "iam:CreateRole",
              "iam:DeleteRole",
              "iam:GetRole",
              "iam:UpdateRole",
              "iam:UpdateRoleDescription",
              "iam:UpdateAssumeRolePolicy",
              "iam:TagRole",
              "iam:UntagRole",
              "iam:ListRoleTags",
              "iam:PutRolePolicy",
              "iam:GetRolePolicy",
              "iam:DeleteRolePolicy",
              "iam:ListRolePolicies",
              "iam:AttachRolePolicy",
              "iam:DetachRolePolicy",
              "iam:ListAttachedRolePolicies",
              "iam:ListInstanceProfilesForRole",
              "iam:CreatePolicy",
              "iam:DeletePolicy",
              "iam:GetPolicy",
              "iam:GetPolicyVersion",
              "iam:ListPolicyVersions",
              "iam:CreatePolicyVersion",
              "iam:DeletePolicyVersion",
              "iam:TagPolicy",
              "iam:UntagPolicy",
            ]
            Resource = [
              "arn:aws:iam::${local.aws_account_id}:role/*-portfolio-*",
              "arn:aws:iam::${local.aws_account_id}:policy/*-portfolio-*",
            ]
          },
          {
            Sid      = "IamPassPortfolioLambdaRole"
            Effect   = "Allow"
            Action   = "iam:PassRole"
            Resource = "arn:aws:iam::${local.aws_account_id}:role/*-portfolio-*"
            Condition = {
              StringEquals = {
                "iam:PassedToService" = "lambda.amazonaws.com"
              }
            }
          },
        ]
      })
    }
  }
}
