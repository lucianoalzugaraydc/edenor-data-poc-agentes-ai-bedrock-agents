include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../../../modules/bedrock-agent"
}

dependency "knowledge_base" {
  config_path = "../knowledge-base"

  mock_outputs = {
    knowledge_base_id = "mock-kb-id"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

inputs = {
  agent_name        = "${include.root.locals.name_prefix}-agent"
  description = "Bedrock Agent for ${include.root.locals.client} ${include.root.locals.project}"
  tags              = include.root.locals.tags
  prepare_agent = false

  foundation_model_id = "anthropic.claude-3-5-sonnet-20240620-v1:0"

  instruction = <<EOT
You are a helpful assistant. Use the knowledge base when needed to answer questions grounded in company documentation.
If information is missing, say you dont know.
EOT

  knowledge_base_id  = dependency.knowledge_base.outputs.knowledge_base_id
  agent_alias_name   = "live"
}