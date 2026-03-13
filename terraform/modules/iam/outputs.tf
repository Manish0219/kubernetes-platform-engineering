output "irsa_role_arns" {
  description = "IAM role ARNs keyed by logical IRSA role name."
  value       = { for name, role in aws_iam_role.irsa : name => role.arn }
}

output "irsa_role_names" {
  description = "IAM role names keyed by logical IRSA role name."
  value       = { for name, role in aws_iam_role.irsa : name => role.name }
}
