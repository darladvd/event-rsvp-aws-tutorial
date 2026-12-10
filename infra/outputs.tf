# Prints the generated S3 bucket name after `terraform apply` so you can find it quickly in the AWS Console.
output "frontend_bucket_name" {
  description = "Name of the S3 bucket hosting static frontend files"
  value       = aws_s3_bucket.frontend.id
}

# Prints the public HTTPS CloudFront domain name where visitors access the web app.
output "cloudfront_domain_name" {
  description = "Public HTTPS domain name of the CloudFront frontend distribution"
  value       = aws_cloudfront_distribution.frontend.domain_name
}

