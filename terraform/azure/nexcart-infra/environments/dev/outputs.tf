output "resource_group_name" {
  description = "Azure Resource Group name"
  value       = module.network.resource_group_name
}

output "vnet_name" {
  description = "Azure VNet name"
  value       = module.network.vnet_name
}

output "aks_subnet_id" {
  description = "AKS subnet ID"
  value       = module.network.aks_subnet_id
}

output "private_endpoint_subnet_id" {
  description = "Private Endpoint subnet ID"
  value       = module.network.private_endpoint_subnet_id
}