project_id  = "YOUR-GCP-PROJECT-ID"
region      = "asia-south1"
zone        = "asia-south1-a"
environment = "staging"

network_name = "nexcart-staging-vpc"
subnet_name  = "nexcart-staging-gke-subnet"

subnet_cidr   = "10.100.0.0/20"
pods_cidr     = "10.110.0.0/16"
services_cidr = "10.120.0.0/20"

cluster_name       = "nexcart-staging-gke"
kubernetes_version = null
release_channel    = "REGULAR"

node_machine_type = "e2-standard-4"
node_count        = 2
node_min_count    = 2
node_max_count    = 5

artifact_repositories = [
  "nexcart"
]

master_authorized_networks = []

tags = {
  project     = "nexcart"
  environment = "staging"
  managedby   = "terraform"
}
