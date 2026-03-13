variable "aws_region" {
  description = "AWS region used for Terraform state infrastructure."
  type        = string
  default     = "us-west-2"
}

variable "state_bucket_name" {
  description = "Globally unique S3 bucket name for Terraform remote state."
  type        = string
}

variable "lock_table_name" {
  description = "DynamoDB table name used for Terraform state locking."
  type        = string
  default     = "kpe-terraform-locks"
}

variable "kms_alias" {
  description = "Alias for the KMS key used to encrypt the state bucket."
  type        = string
  default     = "alias/kpe-terraform-state"
}

variable "tags" {
  description = "Common tags applied to all bootstrap resources."
  type        = map(string)
  default = {
    Project     = "kubernetes-platform-engineering"
    ManagedBy   = "terraform"
    Layer       = "bootstrap"
    Repository  = "kubernetes-platform-engineering"
  }
}
