project_id  = "YOUR-GCP-PROJECT-ID"
region      = "asia-south1"
zone        = "asia-south1-a"
environment = "prod"

network_name = "nexcart-prod-vpc"
subnet_name  = "nexcart-prod-gke-subnet"

subnet_cidr   = "10.130.0.0/20"
pods_cidr     = "10.140.0.0/16"
services_cidr = "10.150.0.0/20"

cluster_name       = "nexcart-prod-gke"
kubernetes_version = null
release_channel    = "STABLE"

node_machine_type = "e2-standard-4"
node_count        = 3
node_min_count    = 3
node_max_count    = 9

artifact_repositories = [
  "nexcart"
]

# Add your office/VPN/CI CIDRs before production apply.
master_authorized_networks = []

tags = {
  project     = "nexcart"
  environment = "prod"
  managedby   = "terraform"
}
