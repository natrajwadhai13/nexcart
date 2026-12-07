output "resource_group_name" {
  value = module.network.resource_group_name
}

output "aks_cluster_name" {
  value = "nexcart-${var.environment}-aks"
}

output "acr_name" {
  value = "nexcart${var.environment}acr"
}

output "aks_subnet_id" {
  value = module.network.aks_subnet_id
}

output "acr_id" {
  value = module.acr.acr_id
}

output "aks_nsg_id" {
  value = module.security.aks_nsg_id
}