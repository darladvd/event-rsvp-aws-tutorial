# Sets the default AWS data center region where all infrastructure will be deployed.
variable "aws_region" {
  description = "AWS region for all resources"
  type        = string
  # default     = "ap-southeast-1" # Singapore (used in the video tutorial)
  default = "us-east-2"
}

# Defines a consistent naming prefix so every AWS resource is easy to identify in the console.
variable "project_name" {
  description = "Prefix for resource naming"
  type        = string
  default     = "event-rsvp"
}
