terraform {
  # Forces your local engine to lock onto a reliable, production-tested version
  required_version = ">= 1.5.0"

  # Tells Terraform to fetch the official, verified AWS infrastructure driver
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0" # Automatically pulls the latest secure updates inside the v5.x ecosystem
    }
  }
}

# Configures the global settings for your AWS targets
provider "aws" {
  region = var.aws_region # Dynamically grabs your region (e.g., us-east-1) from your master variables

  # Production Best Practice: Automatically apply unified asset tracking tags to EVERYTHING built
  default_tags {
    tags = {
      Project     = "MultiAZ-Architecture"
      ManagedBy   = "Terraform"
      Environment = var.environment
    }
  }
}
