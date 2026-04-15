include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../../../modules/bedrock-agent"
}

dependency "iam_agent" {
  config_path = "../../chatbot-security/iam-bedrock-agent"

  mock_outputs = {
    role_arn = "arn:aws:iam::000000000000:role/AmazonBedrockExecutionRoleForAgents_mock"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

dependency "knowledge_base" {
  config_path = "../knowledge-base"

  mock_outputs = {
    knowledge_base_id = "mock-kb-id"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

inputs = {
  agent_name    = "${include.root.locals.name_prefix}-agent"
  description   = "Bedrock Agent for ${include.root.locals.client} ${include.root.locals.project}"
  tags          = include.root.locals.tags
  prepare_agent = true

  role_arn            = dependency.iam_agent.outputs.role_arn
  foundation_model_id = "anthropic.claude-3-haiku-20240307-v1:0"

  instruction = <<EOT
You are a helpful assistant. Use the knowledge base when needed to answer questions grounded in company documentation.
If information is missing, say you dont know.
EOT

  knowledge_base_id  = dependency.knowledge_base.outputs.knowledge_base_id
  agent_alias_name   = "live"
}