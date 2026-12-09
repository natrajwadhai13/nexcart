aws_region              = "ap-south-1"
environment             = "prod"
vpc_cidr                = "10.60.0.0/16"
availability_zones      = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
public_subnet_cidrs     = ["10.60.1.0/24", "10.60.2.0/24", "10.60.3.0/24"]
private_subnet_cidrs    = ["10.60.11.0/24", "10.60.12.0/24", "10.60.13.0/24"]
eks_cluster_name        = "nexcart-prod-eks"
eks_node_instance_types = ["t3.large"]
eks_node_desired_size   = 3
eks_node_min_size       = 3
eks_node_max_size       = 9
tags                    = { Project = "NexCart", Environment = "prod", ManagedBy = "Terraform" }
