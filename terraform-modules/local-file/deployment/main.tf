locals {
  config_path = "${path.module}/../../config/project.config.yaml"
  repo_config = yamldecode(file(local.config_path)).git
  cluster_config = yamldecode(file(local.config_path)).infrastructure
  application_name = var.application_name
  target_directory = "${var.current_directory}/deploy"
}

resource "local_file" "argo_cd" {
  content = templatefile("${path.module}/templates/argo-template.yaml", {
    # Project config info
    repository_url        = local.repo_config["repository_url"]
    repository_target_revision = local.repo_config["repository_target_revision"]
    cluster_name                = local.cluster_config["cluster_name"]

    # Application deployment info
    application_deployment_path = "modules/${local.application_name}/deploy/helm"
    application_name            = local.application_name
  })
  filename = "${local.target_directory}/argo-cd.yaml"
}

resource "local_file" "helm_value_file_metadata" {
  content  = templatefile("${path.module}/templates/values.metadata.yaml", {
    application_name = var.application_name
  })
  filename = "${local.target_directory}/values.metadata.yaml"
}