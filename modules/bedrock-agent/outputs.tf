output "agent_id" {
  description = "Bedrock Agent ID"
  value       = aws_bedrockagent_agent.this.agent_id
}

output "agent_arn" {
  description = "Bedrock Agent ARN"
  value       = aws_bedrockagent_agent.this.agent_arn
}

output "agent_version" {
  description = "Bedrock Agent Version"
  value       = aws_bedrockagent_agent.this.agent_version
}

output "agent_role_arn" {
  description = "IAM role ARN used by the agent"
  value       = aws_iam_role.agent.arn
}

output "agent_alias_id" {
  description = "Bedrock Agent Alias ID"
  value       = aws_bedrockagent_agent_alias.this.agent_alias_id
}

output "agent_alias_arn" {
  description = "Bedrock Agent Alias ARN"
  value       = aws_bedrockagent_agent_alias.this.agent_alias_arn
}