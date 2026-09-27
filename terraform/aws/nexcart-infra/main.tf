module "vpc" {
  source = "./modules/vpc"

  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
  tags                 = var.tags
}

module "security" {
  source = "./modules/security"

  environment = var.environment
  vpc_id      = module.vpc.vpc_id
  tags        = var.tags
}

module "ecr" {
  source = "./modules/ecr"

  environment  = var.environment
  repositories = var.ecr_repositories
  tags         = var.tags
}

module "eks" {
  source = "./modules/eks"

  cluster_name        = var.eks_cluster_name
  kubernetes_version  = var.eks_kubernetes_version
  private_subnet_ids  = module.vpc.private_subnet_ids
  node_instance_types = var.eks_node_instance_types
  desired_size        = var.eks_node_desired_size
  min_size            = var.eks_node_min_size
  max_size            = var.eks_node_max_size
  cluster_role_arn    = module.security.eks_cluster_role_arn
  node_role_arn       = module.security.eks_node_role_arn
  tags                = var.tags
}
