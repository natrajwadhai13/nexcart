variable "cluster_name" {
  type = string
}

variable "kubernetes_version" {
  type    = string
  default = null
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "node_instance_types" {
  type = list(string)
}

variable "desired_size" {
  type = number
}

variable "min_size" {
  type = number
}

variable "max_size" {
  type = number
}

variable "cluster_role_arn" {
  type = string
}

variable "node_role_arn" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
