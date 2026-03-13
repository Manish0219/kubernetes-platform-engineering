module "vpc" {
  source = "../../modules/vpc"

  name_prefix          = local.name_prefix
  vpc_cidr             = local.vpc_cidr
  availability_zones   = local.availability_zones
  public_subnet_cidrs  = local.public_subnets
  private_subnet_cidrs = local.private_subnets
  single_nat_gateway   = false
  tags                 = local.tags
}

module "ecr" {
  source = "../../modules/ecr"

  name_prefix  = local.name_prefix
  repositories = local.ecr_repositories
  tags         = local.tags
}

module "eks" {
  source = "../../modules/eks"

  cluster_name            = local.cluster_name
  cluster_version         = "1.30"
  vpc_id                  = module.vpc.vpc_id
  subnet_ids              = module.vpc.private_subnet_ids
  node_subnet_ids         = module.vpc.private_subnet_ids
  endpoint_private_access = true
  endpoint_public_access  = true
  public_access_cidrs     = ["0.0.0.0/0"]
  node_group_name         = "system"
  node_desired_size       = 4
  node_min_size           = 3
  node_max_size           = 8
  node_instance_types     = ["m6i.large"]
  node_capacity_type      = "ON_DEMAND"
  tags                    = local.tags
}

module "iam" {
  source = "../../modules/iam"

  name_prefix           = local.name_prefix
  oidc_provider_arn     = module.eks.oidc_provider_arn
  oidc_provider_url     = module.eks.oidc_provider_url
  service_account_roles = local.irsa_roles
  tags                  = local.tags
}

module "monitoring" {
  source = "../../modules/monitoring"

  name_prefix        = local.name_prefix
  cluster_name       = module.eks.cluster_name
  create_sns_topic   = true
  log_retention_days = 90
  tags               = local.tags
}
