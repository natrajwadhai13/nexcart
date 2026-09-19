variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR range"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDR ranges"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDR ranges"
  type        = list(string)
}

variable "availability_zones" {
  description = "AWS Availability Zones"
  type        = list(string)
}

variable "tags" {
  description = "Common AWS resource tags"
  type        = map(string)
  default     = {}
}