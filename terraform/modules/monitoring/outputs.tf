output "log_group_name" {
  description = "CloudWatch log group used for platform logs."
  value       = aws_cloudwatch_log_group.platform.name
}

output "alerts_topic_arn" {
  description = "SNS topic ARN for platform alerts."
  value       = var.create_sns_topic ? aws_sns_topic.alerts[0].arn : null
}

output "dashboard_name" {
  description = "Name of the CloudWatch dashboard."
  value       = aws_cloudwatch_dashboard.platform.dashboard_name
}
