output "function_name" {
  description = "Name of the authorizer Lambda function"
  value       = aws_lambda_function.this.function_name
}

output "function_arn" {
  description = "ARN of the authorizer Lambda function"
  value       = aws_lambda_function.this.arn
}

output "invoke_arn" {
  description = "Invoke ARN of the authorizer Lambda (for API Gateway authorizer URI)"
  value       = aws_lambda_function.this.invoke_arn
}

output "ssm_parameter_arn" {
  description = "ARN of the SSM parameter storing the auth token"
  value       = aws_ssm_parameter.auth_token.arn
}

output "ssm_parameter_name" {
  description = "Name of the SSM parameter storing the auth token"
  value       = aws_ssm_parameter.auth_token.name
}
