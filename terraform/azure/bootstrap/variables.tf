variable "location" {
  description = "Azure region for Terraform state resources"
  type        = string
  default     = "centralindia"
}

variable "storage_account_name" {
  description = "Globally unique Azure Storage Account name"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Storage account name must contain only lowercase letters and numbers, with 3 to 24 characters."
  }
}