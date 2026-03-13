variable "name_prefix" {
  description = "Prefix applied to IAM role names."
  type        = string
}

variable "oidc_provider_arn" {
  description = "ARN of the cluster OIDC provider."
  type        = string
}

variable "oidc_provider_url" {
  description = "URL of the cluster OIDC provider."
  type        = string
}

variable "service_account_roles" {
  description = "Map of IRSA roles keyed by logical role name."
  type = map(object({
    namespace       = string
    service_account = string
    policy_arns     = list(string)
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to IAM resources."
  type        = map(string)
  default     = {}
}
