resource "azurerm_network_security_group" "aks" {
  name                = "nsg-nexcart-${var.environment}-aks"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = var.tags
}