provider "aws" {
  region = var.region
  default_tags {
    tags = {
      GithubRepo = var.github_repository
      GithubOrg  = var.github_username
    }
  }
  assume_role {
    role_arn     = var.provider_assume_role_arn
    session_name = "terraform-session-temporary"
  }
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.this.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.this.certificate_authority[0].data)
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    args        = ["eks", "get-token", "--cluster-name", local.cluster_config.cluster_name, "--region", var.region, "--role-arn", var.provider_assume_role_arn, "--profile", var.aws_profile]
    command     = "aws"
  }
}

provider "local" {
  # Configuration options
}