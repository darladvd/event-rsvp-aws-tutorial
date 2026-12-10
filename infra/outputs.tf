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

# Prints the RDS instance identifier used in AWS CLI/SDK checks.
output "rds_identifier" {
  description = "RDS MySQL DB instance identifier"
  value       = aws_db_instance.events.identifier
}

# Prints the RDS MySQL hostname and port (e.g., host:3306).
output "rds_endpoint" {
  description = "RDS MySQL connection endpoint (host:port)"
  value       = aws_db_instance.events.endpoint
}

# Prints the initial MySQL database name created inside RDS.
output "rds_db_name" {
  description = "Initial MySQL database name"
  value       = aws_db_instance.events.db_name
}

# Prints the deployed AWS Lambda function name used by API Gateway and Vitest smoke tests.
output "lambda_function_name" {
  description = "Name of the backend API Lambda function"
  value       = aws_lambda_function.api.function_name
}

# Prints the live HTTPS base URL of our API Gateway HTTP API for utils.js and Vitest integration tests.
output "api_gateway_url" {
  description = "Public HTTPS invoke URL for the API Gateway HTTP API"
  value       = aws_apigatewayv2_api.http.api_endpoint
}

