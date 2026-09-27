output "network_name" {
  value = module.network.network_name
}

output "subnet_name" {
  value = module.network.subnet_name
}

output "artifact_registry_urls" {
  value = module.artifact_registry.repository_urls
}

output "gke_cluster_name" {
  value = module.gke.cluster_name
}

output "gke_endpoint" {
  value     = module.gke.endpoint
  sensitive = true
}

output "gke_node_service_account" {
  value = module.security.gke_node_service_account_email
}
