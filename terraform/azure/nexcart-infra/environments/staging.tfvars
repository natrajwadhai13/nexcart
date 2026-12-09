subscription_id = "PLACEHOLDER_SUBSCRIPTION_ID"

environment = "staging"
location    = "centralindia"

vnet_address_space             = "10.20.0.0/16"
aks_subnet_prefix              = "10.20.1.0/24"
private_endpoint_subnet_prefix = "10.20.2.0/24"

tags = {
  Project     = "NexCart"
  Environment = "staging"
  ManagedBy   = "Terraform"
}