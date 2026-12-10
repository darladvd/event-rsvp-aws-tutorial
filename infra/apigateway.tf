# Provisions an API Gateway HTTP API (v2) with CORS enabled so our CloudFront frontend can call backend endpoints.
resource "aws_apigatewayv2_api" "http" {
  name          = "${var.project_name}-http-api"
  protocol_type = "HTTP"

  cors_configuration {
    allow_origins = ["*"]
    allow_methods = ["GET", "POST", "OPTIONS"]
    allow_headers = ["Content-Type", "Authorization"]
    max_age       = 3600
  }

  tags = {
    Project = var.project_name
    Managed = "terraform"
  }
}

# Creates the default auto-deploying stage so route updates go live immediately without manual stage deployments.
resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.http.id
  name        = "$default"
  auto_deploy = true

  tags = {
    Project = var.project_name
    Managed = "terraform"
  }
}

# Connects API Gateway to our Node.js Lambda function using payload format 2.0 (event.requestContext.http).
resource "aws_apigatewayv2_integration" "lambda" {
  api_id                 = aws_apigatewayv2_api.http.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.api.invoke_arn
  payload_format_version = "2.0"
}

# Defines all 5 HTTP routes expected by index.js and attaches each route to our Lambda integration.
resource "aws_apigatewayv2_route" "routes" {
  for_each = toset([
    "GET /events",
    "GET /event/{event_id}",
    "GET /stats/{event_id}",
    "GET /attendees/{event_id}",
    "POST /rsvp",
  ])

  api_id    = aws_apigatewayv2_api.http.id
  route_key = each.key
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

# Grants API Gateway permission to invoke our Lambda function whenever an incoming HTTP route matches.
resource "aws_lambda_permission" "apigw" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.api.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http.execution_arn}/*/*"
}
