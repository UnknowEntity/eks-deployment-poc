variable "role_name" {
  description = "Name of the IAM role for the pod identity association"
  type        = string
}

variable "tags" {
  description = "Tags to apply to the IAM role"
  type        = map(string)
}

variable "policy_arns" {
  type        = map(string)
  description = "List of policy ARNs to attach to the IAM role"
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "namespace" {
  description = "Namespace of the service account"
  type        = string
}

variable "service_account_name" {
  description = "Name of the service account"
  type        = string
}