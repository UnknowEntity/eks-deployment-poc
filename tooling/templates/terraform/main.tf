locals {
  project_config = yamldecode(file("${path.module}/../../../../config/project.config.yaml"))
  repo_config    = yamldecode(file("${path.module}/../../metadata.yaml"))
  repository_name = local.repo_config["application_name"]
  cluster_config = jsondecode(file("${path.module}/../../../../terraform/cluster.config.json"))
}

data "aws_eks_cluster" "this" {
  name = local.cluster_config.cluster_name
}

data "aws_iam_openid_connect_provider" "this" {
  url = local.cluster_config.openid_connect_provider_url
}


module "ci" {
  source = "../../../terraform-modules/ci-module"

  github_oidc_provider_arn = data.aws_iam_openid_connect_provider.this.arn

  github_username      = local.repo_config["github_username"]
  github_user_id       = local.repo_config["github_user_id"]
  github_repository    = local.repo_config["github_repository"]
  github_repository_id = local.repo_config["github_repository_id"]
  environment_name     = local.cluster_config.environment_name

  repo_name = local.repository_name
  tags      = local.project_config["infrastructure"]["tags"]
}


module "eks-pod-identity" {
  source = "../../../terraform-modules/eks-pod-identity"

  role_name = "${local.repository_name}-eks-pod-identity-role"
  tags      = local.project_config["infrastructure"]["tags"]
  policy_arns = {
    ci_module_policy_arn = module.ci.aws_config
  }

  cluster_name         = local.cluster_config.cluster_name
  namespace            = local.repository_name
  service_account_name = local.repo_config["application_name"]
}