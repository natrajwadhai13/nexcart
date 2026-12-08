# GCP Network Module — NexCart

Now we will create the **GCP VPC networking module** for NexCart.

## 1. Module Structure

Create these files:

```text
terraform/gcp/nexcart-infra/modules/network/
├── main.tf
├── variables.tf
└── outputs.tf
```

### Why do we need a VPC?

A **VPC (Virtual Private Cloud)** provides private networking for GCP resources such as:

* GKE cluster
* GKE worker nodes
* Internal application services
* Private databases
* Load Balancers

Our design:

```text
GCP VPC
│
├── Subnet: GKE
│
└── Cloud Router
    └── Cloud NAT
        └── Private nodes outbound internet access
```

> Unlike AWS, GCP VPC networks are global, while subnets are regional.

---

# 2. `main.tf`

File:

```text
terraform/gcp/nexcart-infra/modules/network/main.tf
```

```hcl
resource "google_compute_network" "main" {
  name                    = "vpc-nexcart-${var.environment}"
  project                 = var.project_id
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "gke" {
  name          = "snet-gke-${var.environment}"
  project       = var.project_id
  region        = var.region
  network       = google_compute_network.main.id
  ip_cidr_range = var.subnet_cidr

  secondary_ip_range {
    range_name    = "gke-pods"
    ip_cidr_range = var.pods_cidr
  }

  secondary_ip_range {
    range_name    = "gke-services"
    ip_cidr_range = var.services_cidr
  }

  private_ip_google_access = true
}

resource "google_compute_router" "main" {
  name    = "router-nexcart-${var.environment}"
  project = var.project_id
  region  = var.region
  network = google_compute_network.main.id
}

resource "google_compute_router_nat" "main" {
  name                               = "nat-nexcart-${var.environment}"
  project                            = var.project_id
  region                             = var.region
  router                             = google_compute_router.main.name
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetworks {
    name                    = google_compute_subnetwork.gke.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
}
```

---

# 3. `variables.tf`

File:

```text
terraform/gcp/nexcart-infra/modules/network/variables.tf
```

```hcl
variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
}

variable "subnet_cidr" {
  description = "Primary subnet CIDR range"
  type        = string
}

variable "pods_cidr" {
  description = "Secondary CIDR range for GKE pods"
  type        = string
}

variable "services_cidr" {
  description = "Secondary CIDR range for GKE services"
  type        = string
}
```

---

# 4. `outputs.tf`

File:

```text
terraform/gcp/nexcart-infra/modules/network/outputs.tf
```

```hcl
output "network_id" {
  description = "VPC network ID"
  value       = google_compute_network.main.id
}

output "network_name" {
  description = "VPC network name"
  value       = google_compute_network.main.name
}

output "subnet_id" {
  description = "GKE subnet ID"
  value       = google_compute_subnetwork.gke.id
}

output "subnet_name" {
  description = "GKE subnet name"
  value       = google_compute_subnetwork.gke.name
}

output "router_name" {
  description = "Cloud Router name"
  value       = google_compute_router.main.name
}
```

---

# 5. Example Network Design

For the `dev` environment:

```text
VPC: vpc-nexcart-dev
│
└── GKE Subnet: 10.30.0.0/20
    │
    ├── Primary Range
    │   └── 10.30.0.0/20
    │
    ├── GKE Pods
    │   └── 10.40.0.0/16
    │
    └── GKE Services
        └── 10.50.0.0/20
```

Cloud NAT provides outbound internet access for private GKE nodes without assigning public IP addresses.

---

# 6. File Responsibilities

| File           | Purpose                                                            |
| -------------- | ------------------------------------------------------------------ |
| `main.tf`      | Creates VPC, subnet, secondary ranges, Cloud Router, and Cloud NAT |
| `variables.tf` | Defines project, region, and CIDR inputs                           |
| `outputs.tf`   | Exposes network and subnet details to the GKE module               |

## Important Production Note

This is the initial GCP networking foundation. Later, we will add:

* Private GKE cluster configuration
* Firewall rules
* VPC Service Controls, where required
* Private Google Access design
* Environment-specific CIDR planning
* Workload Identity
* Additional subnet and secondary-range controls

Create the three files and run:

```powershell
terraform fmt -recursive
terraform validate
```

Expected result:

```text
Success! The configuration is valid.
```
