output "role_arn" {
  description = "ARN of the IAM execution role for the Lambda function."
  value       = aws_iam_role.lambda_exec.arn
}

output "role_name" {
  description = "Name of the IAM execution role for the Lambda function."
  value       = aws_iam_role.lambda_exec.name
}
