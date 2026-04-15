output "role_arn" {
  description = "ARN of the IAM execution role for the Bedrock Agent."
  value       = aws_iam_role.agent.arn
}

output "role_name" {
  description = "Name of the IAM execution role for the Bedrock Agent."
  value       = aws_iam_role.agent.name
}
