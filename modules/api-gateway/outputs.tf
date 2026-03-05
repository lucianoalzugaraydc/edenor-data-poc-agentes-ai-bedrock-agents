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
