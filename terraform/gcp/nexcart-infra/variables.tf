variable "project_id" {
  description = "Google Cloud project ID"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "Google Cloud region"
  type        = string
  default     = "asia-south1"
}

variable "zone" {
  description = "Default Google Cloud zone"
  type        = string
  default     = "asia-south1-a"
}

variable "environment" {
  description = "Deployment environment"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "network_name" {
  description = "VPC network name"
  type        = string
}

variable "subnet_name" {
  description = "GKE subnet name"
  type        = string
}

variable "subnet_cidr" {
  description = "Primary subnet CIDR"
  type        = string
}

variable "pods_cidr" {
  description = "GKE pod secondary range"
  type        = string
}

variable "services_cidr" {
  description = "GKE service secondary range"
  type        = string
}

variable "cluster_name" {
  description = "GKE cluster name"
  type        = string
}

variable "kubernetes_version" {
  description = "GKE control plane version. Null lets GKE select a supported version."
  type        = string
  default     = null
}

variable "release_channel" {
  description = "GKE release channel"
  type        = string
  default     = "REGULAR"

  validation {
    condition     = contains(["RAPID", "REGULAR", "STABLE"], var.release_channel)
    error_message = "release_channel must be RAPID, REGULAR, or STABLE."
  }
}

variable "node_machine_type" {
  description = "GKE node machine type"
  type        = string
  default     = "e2-standard-4"
}

variable "node_count" {
  description = "Initial node count per zone"
  type        = number
  default     = 1
}

variable "node_min_count" {
  description = "Minimum nodes per zone"
  type        = number
  default     = 1
}

variable "node_max_count" {
  description = "Maximum nodes per zone"
  type        = number
  default     = 3
}

variable "artifact_repositories" {
  description = "Artifact Registry repository names"
  type        = list(string)
  default = [
    "nexcart"
  ]
}

variable "tags" {
  description = "Common labels"
  type        = map(string)
  default     = {}
}

variable "master_authorized_networks" {
  description = "CIDRs allowed to reach the GKE control plane public endpoint"
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}
