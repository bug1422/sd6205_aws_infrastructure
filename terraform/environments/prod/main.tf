module "vpc" {
  source = "../../modules/vpc"

  project_name = var.project_name
  vpc_cidr     = var.vpc_cidr
  enable_nat_gateway = var.enable_nat_gateway
}

module "ecr" {
  source = "../../modules/ecr"

  project_name = var.project_name
}

module "eks" {
  source = "../../modules/eks"

  project_name       = var.project_name
  cluster_name       = local.cluster_name
  kubernetes_version = var.kubernetes_version

  operator_cidr      = var.operator_cidr
  subnet_ids         = module.vpc.private_subnet_ids
  node_instance_type = var.node_instance_type
  node_count         = var.node_count

  depends_on = [module.vpc]
}

module "jenkins" {
  source = "../../modules/jenkins"

  project_name          = var.project_name
  jenkins_instance_type = var.jenkins_instance_type
  vpc_id                = module.vpc.vpc_id
  private_subnet_ids    = module.vpc.private_subnet_ids
  ecr_repository_arns   = values(module.ecr.repository_arns)

  depends_on = [module.vpc, module.ecr]
}

module "image_updater" {
  source = "../../modules/image-updater"

  project_name            = var.project_name
  cluster_name            = module.eks.cluster_name
  cluster_arn             = module.eks.cluster_arn
  frontend_repository_arn = module.ecr.repository_arns["frontend"]

  depends_on = [module.eks, module.ecr]
}
