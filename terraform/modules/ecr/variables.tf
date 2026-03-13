variable "name_prefix" {
  description = "Prefix prepended to all ECR repository names."
  type        = string
}

variable "repositories" {
  description = "ECR repositories to create."
  type = list(object({
    name                      = string
    image_tag_mutability      = optional(string, "MUTABLE")
    scan_on_push              = optional(bool, true)
    max_image_count           = optional(number, 30)
    force_delete              = optional(bool, false)
    encryption_type           = optional(string, "AES256")
  }))
}

variable "tags" {
  description = "Tags applied to all ECR repositories."
  type        = map(string)
  default     = {}
}
