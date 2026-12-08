module "network" {
  source = "../../modules/network"

  environment                    = var.environment
  location                       = var.location
  vnet_address_space             = var.vnet_address_space
  aks_subnet_prefix              = var.aks_subnet_prefix
  private_endpoint_subnet_prefix = var.private_endpoint_subnet_prefix

  tags = var.tags
}