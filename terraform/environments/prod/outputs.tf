output "cluster_name" {
  description = "EKS cluster name."
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS cluster endpoint."
  value       = module.eks.cluster_endpoint
}

output "ecr_repository_urls" {
  description = "Application repository URLs."
  value       = module.ecr.repository_urls
}

output "irsa_role_arns" {
  description = "IRSA roles for platform services."
  value       = module.iam.irsa_role_arns
}

output "monitoring_log_group_name" {
  description = "CloudWatch log group name for platform logs."
  value       = module.monitoring.log_group_name
}
