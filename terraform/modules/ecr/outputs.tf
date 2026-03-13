output "repository_names" {
  description = "Names of all ECR repositories."
  value       = { for name, repository in aws_ecr_repository.this : name => repository.name }
}

output "repository_urls" {
  description = "Repository URLs keyed by logical repository name."
  value       = { for name, repository in aws_ecr_repository.this : name => repository.repository_url }
}

output "repository_arns" {
  description = "Repository ARNs keyed by logical repository name."
  value       = { for name, repository in aws_ecr_repository.this : name => repository.arn }
}
