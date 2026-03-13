data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  platform_name = "kpe"
  environment   = "stage"
  aws_account   = "shared"
  region        = var.aws_region

  name_prefix  = "${local.platform_name}-${local.environment}"
  cluster_name = "${local.name_prefix}-eks"
  vpc_cidr     = "10.20.0.0/16"

  availability_zones = slice(data.aws_availability_zones.available.names, 0, 2)
  public_subnets     = [for idx in range(length(local.availability_zones)) : cidrsubnet(local.vpc_cidr, 4, idx)]
  private_subnets    = [for idx in range(length(local.availability_zones)) : cidrsubnet(local.vpc_cidr, 4, idx + 8)]

  ecr_repositories = [
    { name = "platform-api", max_image_count = 40 },
    { name = "platform-worker", max_image_count = 40 },
    { name = "platform-web", max_image_count = 40 }
  ]

  irsa_roles = {
    aws-load-balancer-controller = {
      namespace       = "kube-system"
      service_account = "aws-load-balancer-controller"
      policy_arns     = ["arn:aws:iam::aws:policy/ElasticLoadBalancingFullAccess"]
    }
    external-dns = {
      namespace       = "networking"
      service_account = "external-dns"
      policy_arns     = ["arn:aws:iam::aws:policy/AmazonRoute53FullAccess"]
    }
    cert-manager = {
      namespace       = "security"
      service_account = "cert-manager"
      policy_arns     = ["arn:aws:iam::aws:policy/AWSCertificateManagerFullAccess"]
    }
    cluster-autoscaler = {
      namespace       = "kube-system"
      service_account = "cluster-autoscaler"
      policy_arns     = ["arn:aws:iam::aws:policy/AutoScalingFullAccess"]
    }
  }

  tags = {
    Project     = "kubernetes-platform-engineering"
    Environment = local.environment
    ManagedBy   = "terraform"
    Repository  = "kubernetes-platform-engineering"
    Platform    = local.platform_name
  }
}
