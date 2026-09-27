module "network" {
  source = "./modules/network"

  project_id    = var.project_id
  environment   = var.environment
  region        = var.region
  network_name  = var.network_name
  subnet_name   = var.subnet_name
  subnet_cidr   = var.subnet_cidr
  pods_cidr     = var.pods_cidr
  services_cidr = var.services_cidr
}

module "security" {
  source = "./modules/security"

  project_id  = var.project_id
  environment = var.environment
  network_id  = module.network.network_id
  tags        = var.tags
}

module "artifact_registry" {
  source = "./modules/artifact-registry"

  project_id   = var.project_id
  location     = var.region
  environment  = var.environment
  repositories = var.artifact_repositories
  tags         = var.tags
}

module "gke" {
  source = "./modules/gke"

  project_id                  = var.project_id
  environment                 = var.environment
  region                      = var.region
  cluster_name                = var.cluster_name
  kubernetes_version          = var.kubernetes_version
  release_channel             = var.release_channel
  network_id                  = module.network.network_id
  subnet_id                   = module.network.subnet_id
  pods_range_name             = module.network.pods_range_name
  services_range_name         = module.network.services_range_name
  node_machine_type           = var.node_machine_type
  node_count                  = var.node_count
  node_min_count              = var.node_min_count
  node_max_count              = var.node_max_count
  node_service_account_email  = module.security.gke_node_service_account_email
  master_authorized_networks  = var.master_authorized_networks
  labels                      = var.tags
}
