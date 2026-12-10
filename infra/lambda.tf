# Allows the AWS Lambda service to assume our execution role when running backend code.
data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

# Creates the IAM execution role that defines what AWS services our Lambda function is allowed to call.
resource "aws_iam_role" "lambda_exec" {
  name               = "${var.project_name}-lambda-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json

  tags = {
    Project = var.project_name
    Managed = "terraform"
  }
}

# Attaches AWS's managed basic execution policy so Lambda can write logs to Amazon CloudWatch.
resource "aws_iam_role_policy_attachment" "lambda_basic_logs" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Grants Lambda least-privilege read/write access strictly to our event-rsvp-counts DynamoDB table.
data "aws_iam_policy_document" "lambda_dynamodb" {
  statement {
    sid    = "AllowEventRsvpDynamoDBAccess"
    effect = "Allow"
    actions = [
      "dynamodb:BatchGetItem",
      "dynamodb:Query",
      "dynamodb:PutItem",
      "dynamodb:UpdateItem",
    ]
    resources = [aws_dynamodb_table.rsvp_counts.arn]
  }
}

# Attaches the inline DynamoDB permissions policy to our Lambda execution role.
resource "aws_iam_role_policy" "lambda_dynamodb" {
  name   = "${var.project_name}-lambda-dynamodb"
  role   = aws_iam_role.lambda_exec.id
  policy = data.aws_iam_policy_document.lambda_dynamodb.json
}

# Bundles our staged Lambda folder (index.js, package.json, and production node_modules) into a .zip archive.
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "${path.module}/.build/lambda"
  output_path = "${path.module}/.build/lambda.zip"
}

# Provisions the Node.js 22.x Lambda function that handles all API routes and connects to RDS and DynamoDB.
resource "aws_lambda_function" "api" {
  function_name    = "${var.project_name}-api"
  role             = aws_iam_role.lambda_exec.arn
  runtime          = "nodejs22.x"
  handler          = "index.handler"
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  timeout          = 15
  memory_size      = 256

  # Injects database connection credentials and AWS region into process.env for index.js.
  environment {
    variables = {
      REGION  = var.aws_region
      DB_HOST = aws_db_instance.events.address
      DB_USER = aws_db_instance.events.username
      DB_PASS = random_password.db_password.result
      DB_NAME = aws_db_instance.events.db_name
    }
  }

  tags = {
    Project = var.project_name
    Managed = "terraform"
  }
}

