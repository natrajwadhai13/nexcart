output "cluster_id" {
  value = google_container_cluster.main.id
}

output "cluster_name" {
  value = google_container_cluster.main.name
}

output "endpoint" {
  value     = google_container_cluster.main.endpoint
  sensitive = true
}

output "node_pool_name" {
  value = google_container_node_pool.main.name
}
