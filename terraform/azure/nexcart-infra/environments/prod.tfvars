subscription_id = "PLACEHOLDER_SUBSCRIPTION_ID"

environment = "prod"
location    = "centralindia"

vnet_address_space             = "10.30.0.0/16"
aks_subnet_prefix              = "10.30.1.0/24"
private_endpoint_subnet_prefix = "10.30.2.0/24"

tags = {
  Project     = "NexCart"
  Environment = "prod"
  ManagedBy   = "Terraform"
}