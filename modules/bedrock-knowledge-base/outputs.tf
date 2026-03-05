output "knowledge_base_id" {
  description = "Bedrock Knowledge Base ID"
  value       = awscc_bedrock_knowledge_base.this.knowledge_base_id
}

output "data_source_id" {
  description = "Bedrock Data Source ID"
  value       = awscc_bedrock_data_source.this.data_source_id
}