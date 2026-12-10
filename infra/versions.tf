# Defines the minimum Terraform CLI version and locks the cloud provider plugins needed for this project.
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    # Connects Terraform to Amazon Web Services APIs so we can create and manage cloud resources.
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    # Generates unique random suffixes and database passwords without hardcoding secrets.
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    # Packages our Node.js backend code and node_modules into a deployment .zip file for AWS Lambda.
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.7"
    }
  }
}
