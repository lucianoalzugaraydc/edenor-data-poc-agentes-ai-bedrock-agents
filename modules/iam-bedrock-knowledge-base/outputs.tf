output "role_arn" {
  description = "ARN of the IAM role for Bedrock Knowledge Base."
  value       = aws_iam_role.bedrock_kb.arn
}

output "role_name" {
  description = "Name of the IAM role for Bedrock Knowledge Base."
  value       = aws_iam_role.bedrock_kb.name
}
