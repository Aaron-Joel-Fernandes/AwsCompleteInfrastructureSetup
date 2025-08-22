terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.95"   # pick a single compatible version
    }
  }

  required_version = ">= 1.5.7"
}


provider "aws" {
  # Configuration options
  region= var.region
}



