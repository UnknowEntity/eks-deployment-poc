# Policy principal for the EKS pods to assume the role
data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }

    actions = [
      "sts:AssumeRole",
      "sts:TagSession"
    ]
  }
}

resource "aws_iam_role" "pod_identity_association" {
  name               = var.role_name
  assume_role_policy = data.aws_iam_policy_document.assume_role.json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "this" {
  for_each   = var.policy_arns # map(string)
  role       = aws_iam_role.pod_identity_association.name
  policy_arn = each.value
}

resource "aws_eks_pod_identity_association" "pod_identity" {
  cluster_name    = var.cluster_name
  namespace       = var.namespace
  service_account = var.service_account_name
  role_arn        = aws_iam_role.pod_identity_association.arn

  depends_on = [aws_iam_role_policy_attachment.this]
}

resource "kubernetes_service_account_v1" "pod_identity" {
  metadata {
    name      = var.service_account_name
    namespace = var.namespace
  }
}