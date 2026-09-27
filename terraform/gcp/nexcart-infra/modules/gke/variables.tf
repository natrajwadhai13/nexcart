variable "project_id" { type = string }
variable "environment" { type = string }
variable "region" { type = string }
variable "cluster_name" { type = string }

variable "kubernetes_version" {
  type    = string
  default = null
}

variable "release_channel" {
  type = string
}

variable "network_id" { type = string }
variable "subnet_id" { type = string }
variable "pods_range_name" { type = string }
variable "services_range_name" { type = string }

variable "node_machine_type" { type = string }
variable "node_count" { type = number }
variable "node_min_count" { type = number }
variable "node_max_count" { type = number }

variable "node_service_account_email" {
  type = string
}

variable "master_authorized_networks" {
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

variable "labels" {
  type    = map(string)
  default = {}
}
