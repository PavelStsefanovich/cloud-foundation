resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

data "aws_iam_policy_document" "assume_role" {
  for_each = var.repository_roles

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = each.value.allow_any_subject ? "StringLike" : "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values = each.value.allow_any_subject ? tolist([
        "repo:${var.github_owner}/${each.value.repo_name}:*"
        ]) : (
        length(each.value.allowed_subjects) > 0 ? tolist(each.value.allowed_subjects) : tolist([
          for branch in each.value.allowed_branches :
          "repo:${var.github_owner}/${each.value.repo_name}:ref:refs/heads/${branch}"
        ])
      )
    }
  }
}

resource "aws_iam_role" "repo_deploy" {
  for_each           = var.repository_roles
  name               = each.value.role_name
  assume_role_policy = data.aws_iam_policy_document.assume_role[each.key].json
}

resource "aws_iam_role_policy_attachment" "repo_deploy" {
  for_each   = { for k, v in var.repository_roles : k => v if v.managed_policy_arn != null }
  role       = aws_iam_role.repo_deploy[each.key].name
  policy_arn = each.value.managed_policy_arn
}

resource "aws_iam_role_policy" "repo_deploy_inline" {
  for_each = { for k, v in var.repository_roles : k => v if v.inline_policy_json != null }
  name     = "${each.value.role_name}-inline"
  role     = aws_iam_role.repo_deploy[each.key].id
  policy   = each.value.inline_policy_json
}

locals {
  ssm_base = "/${var.environment}/${var.aws_region}/${var.project_name}/iam"
}

resource "aws_ssm_parameter" "oidc_provider_arn" {
  name        = "${local.ssm_base}/github_oidc_provider_arn"
  description = "GitHub Actions OIDC Identity Provider ARN"
  type        = "String"
  value       = aws_iam_openid_connect_provider.github.arn
}

resource "aws_ssm_parameter" "role_arns" {
  for_each    = var.repository_roles
  name        = "${local.ssm_base}/${each.key}/deploy_role_arn"
  description = "GitHub Actions deploy IAM Role ARN for ${each.key}"
  type        = "String"
  value       = aws_iam_role.repo_deploy[each.key].arn
}
