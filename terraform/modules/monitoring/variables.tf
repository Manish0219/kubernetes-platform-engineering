variable "name_prefix" {
  description = "Prefix applied to monitoring resources."
  type        = string
}

variable "cluster_name" {
  description = "Cluster name displayed in monitoring assets."
  type        = string
}

variable "create_sns_topic" {
  description = "Whether to create an SNS topic for platform alerts."
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "Retention for CloudWatch log groups."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags applied to monitoring resources."
  type        = map(string)
  default     = {}
}
