project_id  = "YOUR-GCP-PROJECT-ID"
region      = "asia-south1"
zone        = "asia-south1-a"
environment = "dev"

network_name = "nexcart-dev-vpc"
subnet_name  = "nexcart-dev-gke-subnet"

subnet_cidr   = "10.70.0.0/20"
pods_cidr     = "10.80.0.0/16"
services_cidr = "10.90.0.0/20"

cluster_name       = "nexcart-dev-gke"
kubernetes_version = null
release_channel    = "REGULAR"

node_machine_type = "e2-standard-4"
node_count        = 1
node_min_count    = 1
node_max_count    = 3

artifact_repositories = [
  "nexcart"
]

master_authorized_networks = []

tags = {
  project     = "nexcart"
  environment = "dev"
  managedby   = "terraform"
}
