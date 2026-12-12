# Deployment Environment

variable "environment" {
  description = "Deployment environment"
  type        = string
}

# Azure Region

variable "location" {
  description = "Azure region"
  type        = string
}

# Resource Group

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

# Resource Tags

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}