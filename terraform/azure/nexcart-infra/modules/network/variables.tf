variable "environment" {
  type        = string
  description = "Environment name"
}

variable "location" {
  type        = string
  description = "Azure region"
}

variable "vnet_address_space" {
  type        = string
  description = "VNet CIDR range"
}

variable "aks_subnet_prefix" {
  type        = string
  description = "AKS subnet CIDR range"
}

variable "private_endpoint_subnet_prefix" {
  type        = string
  description = "Private endpoint subnet CIDR range"
}

variable "tags" {
  type        = map(string)
  description = "Resource tags"
  default     = {}
}

variable "aks_nsg_id" {
  description = "Network Security Group ID for the AKS subnet"
  type        = string
  default     = null
}