variable "policy_name" {
  description = "Name of the IAM policy"
  type        = string
}

variable "policy_document" {
  description = "IAM policy document in JSON format"
  type        = string
}

variable "policy_description" {
  description = "Description of the IAM policy"
  type        = string
}