resource "google_service_account" "gke_nodes" {
  account_id   = "nexcart-${var.environment}-gke"
  display_name = "NexCart ${var.environment} GKE node service account"
  project      = var.project_id
}

resource "google_project_iam_member" "gke_log_writer" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.gke_nodes.email}"
}

resource "google_project_iam_member" "gke_metric_writer" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.gke_nodes.email}"
}

resource "google_compute_firewall" "internal" {
  name    = "nexcart-${var.environment}-allow-internal"
  project = var.project_id
  network = var.network_id

  direction = "INGRESS"
  priority  = 1000

  source_ranges = [
    "10.0.0.0/8"
  ]

  allow {
    protocol = "tcp"
  }

  allow {
    protocol = "udp"
  }

  allow {
    protocol = "icmp"
  }
}
