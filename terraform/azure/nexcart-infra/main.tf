module "network" {
  source = "./modules/network"

  environment                    = var.environment
  location                       = var.location
  vnet_address_space             = var.vnet_address_space
  aks_subnet_prefix              = var.aks_subnet_prefix
  private_endpoint_subnet_prefix = var.private_endpoint_subnet_prefix

  tags = var.tags
}

module "security" {
  source = "./modules/security"

  environment         = var.environment
  location            = var.location
  resource_group_name = module.network.resource_group_name

  tags = var.tags
}

module "acr" {
  source = "./modules/acr"

  environment         = var.environment
  location            = var.location
  resource_group_name = module.network.resource_group_name

  tags = var.tags
}

module "aks" {
  source = "./modules/aks"

  environment         = var.environment
  location            = var.location
  resource_group_name = module.network.resource_group_name
  aks_subnet_id       = module.network.aks_subnet_id
  acr_id              = module.acr.acr_id

  cluster_name       = "nexcart-${var.environment}-aks"
  kubernetes_version = null
  node_count         = 2
  vm_size            = "Standard_D4s_v5"

  tags = var.tags
}

