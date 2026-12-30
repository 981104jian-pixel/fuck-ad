resource "aws_apigatewayv2_api" "http" {
  name          = "${local.name}-http-${random_id.suffix.hex}"
  protocol_type = "HTTP"
  description   = "fuckad beacon POST /e + isolated tip POST /tip. CORS origins are CloudFront (and custom domain), never *."

  cors_configuration {
    allow_origins = compact(concat([
      "https://${aws_cloudfront_distribution.site.domain_name}"
    ], local.extra_cors))
    allow_methods = ["POST"]
    allow_headers = ["content-type"]
    max_age       = 3600
  }
}

resource "aws_apigatewayv2_integration" "lambda" {
  api_id                 = aws_apigatewayv2_api.http.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.api.invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "e" {
  api_id    = aws_apigatewayv2_api.http.id
  route_key = "POST /e"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

resource "aws_apigatewayv2_route" "tip" {
  api_id    = aws_apigatewayv2_api.http.id
  route_key = "POST /tip"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

# IAM-only. Not exposed to the frontend. Anonymous calls fail at API Gateway.
resource "aws_apigatewayv2_route" "tips_get" {
  api_id             = aws_apigatewayv2_api.http.id
  route_key          = "GET /tips"
  target             = "integrations/${aws_apigatewayv2_integration.lambda.id}"
  authorization_type = "AWS_IAM"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.http.id
  name        = "$default"
  auto_deploy = true

  default_route_settings {
    throttling_burst_limit = var.api_throttle_burst
    throttling_rate_limit  = var.api_throttle_rate
  }
}

resource "aws_lambda_permission" "apigw" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.api.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http.execution_arn}/*/*"
}
