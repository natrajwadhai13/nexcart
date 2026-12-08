variable "project_id" { type = string }
variable "environment" { type = string }
variable "network_id" { type = string }

variable "tags" {
  type    = map(string)
  default = {}
}
