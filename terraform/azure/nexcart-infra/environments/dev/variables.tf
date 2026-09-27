variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
  sensitive   = true
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "vnet_address_space" {
  description = "VNet CIDR range"
  type        = string
}

variable "aks_subnet_prefix" {
  description = "AKS subnet CIDR range"
  type        = string
}

variable "private_endpoint_subnet_prefix" {
  description = "Private Endpoint subnet CIDR range"
  type        = string
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}