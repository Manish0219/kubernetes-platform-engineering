resource "aws_cloudwatch_log_group" "platform" {
  name              = "/platform/${var.cluster_name}/applications"
  retention_in_days = var.log_retention_days

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-platform-logs"
  })
}

resource "aws_sns_topic" "alerts" {
  count = var.create_sns_topic ? 1 : 0

  name = "${var.name_prefix}-platform-alerts"

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-platform-alerts"
  })
}

resource "aws_cloudwatch_dashboard" "platform" {
  dashboard_name = "${var.name_prefix}-platform-overview"
  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "text"
        x      = 0
        y      = 0
        width  = 24
        height = 3
        properties = {
          markdown = "# ${var.cluster_name} platform overview\nUse this dashboard as the baseline for EKS, Argo CD, ingress, and application telemetry."
        }
      }
    ]
  })
}
