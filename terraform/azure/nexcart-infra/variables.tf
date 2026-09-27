variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
  sensitive   = true
}

variable "environment" {
  description = "Deployment environment"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "centralindia"
}

variable "vnet_address_space" {
  description = "VNet address space"
  type        = string
}

variable "aks_subnet_prefix" {
  description = "AKS subnet CIDR"
  type        = string
}

variable "private_endpoint_subnet_prefix" {
  description = "Private endpoint subnet CIDR"
  type        = string
}

variable "tags" {
  description = "Common Azure resource tags"
  type        = map(string)
  default     = {}
}