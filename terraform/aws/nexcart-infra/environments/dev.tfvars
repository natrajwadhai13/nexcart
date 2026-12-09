aws_region              = "ap-south-1"
environment             = "dev"
vpc_cidr                = "10.40.0.0/16"
availability_zones      = ["ap-south-1a", "ap-south-1b"]
public_subnet_cidrs     = ["10.40.1.0/24", "10.40.2.0/24"]
private_subnet_cidrs    = ["10.40.11.0/24", "10.40.12.0/24"]
eks_cluster_name        = "nexcart-dev-eks"
eks_node_instance_types = ["t3.medium"]
eks_node_desired_size   = 2
eks_node_min_size       = 2
eks_node_max_size       = 4
tags                    = { Project = "NexCart", Environment = "dev", ManagedBy = "Terraform" }
