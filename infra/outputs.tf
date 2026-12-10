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

# Prints the DynamoDB table name used by our Lambda function to read and write RSVP counts.
output "dynamodb_table_name" {
  description = "Name of the DynamoDB table storing RSVP counts and records"
  value       = aws_dynamodb_table.rsvp_counts.name
}
