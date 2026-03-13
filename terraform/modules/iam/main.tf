locals {
  oidc_subjects = {
    for name, config in var.service_account_roles :
    name => "system:serviceaccount:${config.namespace}:${config.service_account}"
  }

  policy_attachments = flatten([
    for role_name, config in var.service_account_roles : [
      for policy_arn in config.policy_arns : {
        role_name   = role_name
        policy_arn  = policy_arn
        attachment  = "${role_name}-${replace(policy_arn, ":", "_")}"
      }
    ]
  ])
}

data "aws_iam_policy_document" "irsa_assume_role" {
  for_each = var.service_account_roles

  statement {
    effect = "Allow"

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    actions = ["sts:AssumeRoleWithWebIdentity"]

    condition {
      test     = "StringEquals"
      variable = "${replace(var.oidc_provider_url, "https://", "")}:sub"
      values   = [local.oidc_subjects[each.key]]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(var.oidc_provider_url, "https://", "")}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "irsa" {
  for_each = var.service_account_roles

  name               = "${var.name_prefix}-${each.key}"
  assume_role_policy = data.aws_iam_policy_document.irsa_assume_role[each.key].json

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-${each.key}"
  })
}

resource "aws_iam_role_policy_attachment" "irsa" {
  for_each = {
    for attachment in local.policy_attachments : attachment.attachment => attachment
  }

  role       = aws_iam_role.irsa[each.value.role_name].name
  policy_arn = each.value.policy_arn
}
