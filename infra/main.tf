# Configures the AWS provider to deploy resources into our chosen region using your local CLI credentials.
provider "aws" {
  region = var.aws_region
}

# Generates an 8-character random hex string so our S3 bucket name is globally unique across all AWS accounts.
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# Creates a private S3 bucket to store our static frontend files (HTML, CSS, and JavaScript).
resource "aws_s3_bucket" "frontend" {
  bucket        = "${var.project_name}-frontend-${random_id.bucket_suffix.hex}"
  force_destroy = true

  tags = {
    Project = var.project_name
    Managed = "terraform"
  }
}

# Blocks all direct public internet access to the S3 bucket so visitors must go through CloudFront later.
resource "aws_s3_bucket_public_access_block" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Maps each root frontend file to its browser MIME type so S3/CloudFront serves HTML, CSS, and JS properly.
locals {
  frontend_files = {
    "index.html" = "text/html"
    "style.css"  = "text/css"
    "app.js"     = "application/javascript"
    "events.js"  = "application/javascript"
    "utils.js"   = "application/javascript"
  }
}

# Uploads each frontend file from the repo root into our S3 bucket and re-uploads whenever its MD5 hash changes.
resource "aws_s3_object" "frontend_files" {
  for_each = local.frontend_files

  bucket       = aws_s3_bucket.frontend.id
  key          = each.key
  source       = "${path.module}/../${each.key}"
  content_type = each.value
  etag         = filemd5("${path.module}/../${each.key}")
}
