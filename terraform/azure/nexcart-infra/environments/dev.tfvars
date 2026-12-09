subscription_id = "1e3a79f9-3cf6-47fb-a248-5eb1a83ca36c"

environment = "dev"
location    = "centralindia"

vnet_address_space             = "10.10.0.0/16"
aks_subnet_prefix              = "10.10.1.0/24"
private_endpoint_subnet_prefix = "10.10.2.0/24"

tags = {
  Project     = "NexCart"
  Environment = "dev"
  ManagedBy   = "Terraform"
}
