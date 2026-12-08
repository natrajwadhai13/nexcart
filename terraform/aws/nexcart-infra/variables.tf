variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "environment" {
  type = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "vpc_cidr" {
  type = string
}

variable "public_subnet_cidrs" {
  type = list(string)
}

variable "private_subnet_cidrs" {
  type = list(string)
}

variable "availability_zones" {
  type = list(string)
}

variable "eks_cluster_name" {
  type = string
}

variable "eks_kubernetes_version" {
  type    = string
  default = null
}

variable "eks_node_instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}

variable "eks_node_desired_size" {
  type    = number
  default = 2
}

variable "eks_node_min_size" {
  type    = number
  default = 2
}

variable "eks_node_max_size" {
  type    = number
  default = 4
}

variable "ecr_repositories" {
  type = list(string)

  default = [
    "nexcart-frontend",
    "nexcart-api-gateway",
    "nexcart-user-service",
    "nexcart-product-service",
    "nexcart-order-service",
    "nexcart-payment-service",
    "nexcart-notification-service"
  ]
}

variable "tags" {
  type    = map(string)
  default = {}
}
