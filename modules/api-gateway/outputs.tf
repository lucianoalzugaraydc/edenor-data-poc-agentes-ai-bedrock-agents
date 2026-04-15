output "api_endpoint" {
  description = "The API Gateway invoke URL"
  value       = aws_apigatewayv2_api.this.api_endpoint
}

output "api_id" {
  description = "The API Gateway ID"
  value       = aws_apigatewayv2_api.this.id
}

output "execution_arn" {
  description = "The API Gateway execution ARN"
  value       = aws_apigatewayv2_api.this.execution_arn
}

# DISABLED: el recurso aws_apigatewayv2_authorizer.token esta comentado en main.tf,
# asi que este output no compila si se deja activo. Descomentar junto con el
# bloque del authorizer en main.tf para volver a habilitarlo.
/*
output "authorizer_id" {
  description = "ID of the Lambda authorizer (null when no authorizer is configured)"
  value       = length(aws_apigatewayv2_authorizer.token) > 0 ? aws_apigatewayv2_authorizer.token[0].id : null
}
*/
