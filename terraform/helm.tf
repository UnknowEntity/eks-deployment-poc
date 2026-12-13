resource "helm_release" "lb_controller" {
  name       = "aws-load-balancer-controller"
  namespace  = local.cluster_config.namespace
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  version    = "3.5.0"

  set = [
    {
      name  = "clusterName"
      value = local.cluster_config.cluster_name
    },
    {
      name  = "serviceAccount.name"
      value = local.lb_controller_service_account_name
    },
    {
      name  = "serviceAccount.create"
      value = "false"
    },
    {
      name  = "region"
      value = var.region
    },
    {
      name  = "vpcId"
      value = module.aws.vpc_id
    }
  ]

  depends_on = [kubernetes_service_account_v1.aws-load-balancer-controller, module.aws]
}

resource "helm_release" "secrets-store-csi-driver" {
  name       = "csi-secrets-store"
  namespace  = local.cluster_config.namespace
  repository = "https://kubernetes-sigs.github.io/secrets-store-csi-driver/charts"
  chart      = "secrets-store-csi-driver"
  version    = "1.6.1"

  depends_on = [ module.aws ]
}

resource "helm_release" "secrets-provider-aws" {
  name       = "secrets-provider-aws"
  namespace  = local.cluster_config.namespace
  repository = "https://aws.github.io/secrets-store-csi-driver-provider-aws"
  chart      = "secrets-store-csi-driver-provider-aws"
  version    = "3.1.4"

  depends_on = [ module.aws ]
}