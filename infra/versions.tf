# Defines the minimum Terraform CLI version and locks the cloud provider plugins needed for this project.
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    # Connects Terraform to Amazon Web Services APIs so we can create and manage cloud resources.
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    # Generates unique random suffixes for resources like S3 buckets that require globally unique names.
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}
