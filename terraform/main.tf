locals {
  lb_controller_service_account_name = "aws-load-balancer-controller"

  config = yamldecode(file("${path.module}/../config/project.config.yaml"))
}

module "aws" {
  source = "./aws"
  tags = local.config.infrastructure.tags

  cluster_name                       = local.config.infrastructure.cluster_name
  namespace                         = local.config.infrastructure.namespace
  lb_controller_service_account_name = local.lb_controller_service_account_name
  github_oidc_provider_url           = local.config.git.openid_connect_provider_url

  # Sensitive information
  admin_cidrs              = var.admin_cidrs
  provider_assume_role_arn = var.provider_assume_role_arn
}