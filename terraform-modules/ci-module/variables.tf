variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
}

variable "repo_name" {
  description = "Name of the ECR repository"
  type        = string
}

variable "github_oidc_provider_arn" {
  description = "ARN of the OIDC GitHub provider"
  type        = string
}

# GitHub variables
variable "github_username" {
  description = "The GitHub username"
  type        = string
}

variable "github_user_id" {
  description = "The GitHub user ID (use curl -s https://api.github.com/users/<username> | jq .id)"
  type        = string
}

variable "github_repository" {
  description = "The GitHub repository name"
  type        = string
}

variable "github_repository_id" {
  description = "The GitHub repository ID (use curl -s https://api.github.com/repos/<username>/<repository> | jq .id)"
  type        = string
}

variable "environment_name" {
  description = "The GitHub environment name"
  type        = string
}