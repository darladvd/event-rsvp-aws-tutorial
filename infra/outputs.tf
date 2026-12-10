# Prints the generated S3 bucket name after `terraform apply` so you can find it quickly in the AWS Console.
output "frontend_bucket_name" {
  description = "Name of the S3 bucket hosting static frontend files"
  value       = aws_s3_bucket.frontend.id
}
