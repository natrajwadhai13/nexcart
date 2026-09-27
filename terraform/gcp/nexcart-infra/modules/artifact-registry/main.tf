resource "google_artifact_registry_repository" "main" {
  for_each = toset(var.repositories)

  project       = var.project_id
  location      = var.location
  repository_id = "${each.value}-${var.environment}"
  description   = "NexCart ${var.environment} container images"
  format        = "DOCKER"

  labels = var.tags
}
