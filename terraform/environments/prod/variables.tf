variable "aws_region" {
  description = "AWS region for the environment."
  type        = string
  default     = "us-west-2"
}

variable "admin_role_arns" {
  description = "IAM role ARNs that should get cluster admin access outside Terraform-managed bootstrap."
  type        = list(string)
  default     = []
}
