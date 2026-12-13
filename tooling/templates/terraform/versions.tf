terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.28"
    }

    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.18"
    }

    local = {
      source  = "hashicorp/local"
      version = "2.9.1"
    }
  }

  required_version = ">= 1.2"
}