output "role_arn" {
  description = "ARN of the authorizer Lambda IAM role"
  value       = aws_iam_role.authorizer.arn
}

output "role_name" {
  description = "Name of the authorizer Lambda IAM role"
  value       = aws_iam_role.authorizer.name
}
