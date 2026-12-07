output "network_security_group_id" {
  description = "ID of the AKS Network Security Group"
  value       = azurerm_network_security_group.aks.id
}

output "network_security_group_name" {
  description = "Name of the AKS Network Security Group"
  value       = azurerm_network_security_group.aks.name
}

output "aks_nsg_id" {
  description = "AKS Network Security Group ID"
  value       = azurerm_network_security_group.aks.id
}