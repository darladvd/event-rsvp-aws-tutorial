# Provisions a serverless DynamoDB table to store attendee RSVPs and atomic Yes/No vote counts per event.
resource "aws_dynamodb_table" "rsvp_counts" {
  name         = "${var.project_name}-counts"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "pk"
  range_key    = "sk"

  # Defines the partition key (e.g., "EVENT#aws-meetup-manila-2025") as a String.
  attribute {
    name = "pk"
    type = "S"
  }

  # Defines the sort key (e.g., "RESPONSE#Yes" or "RSVP#user@example.com") as a String.
  attribute {
    name = "sk"
    type = "S"
  }

  # Enables AWS-managed server-side encryption at rest at no additional cost.
  server_side_encryption {
    enabled = true
  }

  tags = {
    Project = var.project_name
    Managed = "terraform"
  }
}
