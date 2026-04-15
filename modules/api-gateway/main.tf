resource "aws_apigatewayv2_api" "this" {
  name          = var.api_name
  protocol_type = "HTTP"

  cors_configuration {
    allow_origins = var.cors_allow_origins
    allow_methods = var.cors_allow_methods
    allow_headers = var.cors_allow_headers
    max_age       = var.cors_max_age
  }

  tags = var.tags
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.this.id
  name        = "$default"
  auto_deploy = true

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_logs.arn
    format = jsonencode({
      requestId        = "$context.requestId"
      ip               = "$context.identity.sourceIp"
      requestTime      = "$context.requestTime"
      httpMethod       = "$context.httpMethod"
      routeKey         = "$context.routeKey"
      status           = "$context.status"
      responseLength   = "$context.responseLength"
      integrationError = "$context.integrationErrorMessage"
    })
  }

  tags = var.tags
}

resource "aws_cloudwatch_log_group" "api_logs" {
  name              = "/aws/apigateway/${var.api_name}"
  retention_in_days = 14

  tags = var.tags
}

resource "aws_apigatewayv2_integration" "lambda" {
  api_id                 = aws_apigatewayv2_api.this.id
  integration_type       = "AWS_PROXY"
  integration_uri        = var.lambda_invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
}

############################
# Optional Lambda Authorizer (REQUEST type, simple response, payload v2.0)
#
# DISABLED: descomentar el bloque /* ... */ siguiente y la rama
# `authorization_type` / `authorizer_id` en aws_apigatewayv2_route.this para
# habilitar el authorizer. Tambien hay que descomentar la dependencia y los
# inputs en aws/.../chatbot/api-gateway/terragrunt.hcl y los terragrunt.hcl
# de chatbot-security/iam-lambda-authorizer y chatbot/lambda-authorizer.
############################
/*
resource "aws_apigatewayv2_authorizer" "token" {
  count = var.authorizer_lambda_invoke_arn != null ? 1 : 0

  api_id          = aws_apigatewayv2_api.this.id
  authorizer_type = "REQUEST"
  name            = "${var.api_name}-token-authorizer"

  authorizer_uri                    = var.authorizer_lambda_invoke_arn
  authorizer_payload_format_version = "2.0"
  enable_simple_responses           = true

  # Cache authorization result for 300 s to reduce SSM GetParameter calls
  authorizer_result_ttl_in_seconds = 300

  identity_sources = ["$request.header.Authorization"]
}

resource "aws_lambda_permission" "authorizer" {
  count = var.authorizer_lambda_function_name != null ? 1 : 0

  statement_id  = "AllowAPIGatewayInvokeAuthorizer"
  action        = "lambda:InvokeFunction"
  function_name = var.authorizer_lambda_function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.this.execution_arn}/authorizers/*"
}
*/

resource "aws_apigatewayv2_route" "this" {
  api_id    = aws_apigatewayv2_api.this.id
  route_key = var.route_key

  # Cuando se habilite el authorizer, descomentar las dos lineas siguientes:
  # authorization_type = var.authorizer_lambda_invoke_arn != null ? "CUSTOM" : "NONE"
  # authorizer_id      = var.authorizer_lambda_invoke_arn != null ? aws_apigatewayv2_authorizer.token[0].id : null

  target = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

resource "aws_lambda_permission" "api_gateway" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = var.lambda_function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.this.execution_arn}/*/*"
}
