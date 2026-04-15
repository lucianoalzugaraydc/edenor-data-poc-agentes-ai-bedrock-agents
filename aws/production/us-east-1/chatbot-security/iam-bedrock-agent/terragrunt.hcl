include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../../../modules/iam-bedrock-agent"
}

# No infra dependencies. Foundation model ID is a static config value.
inputs = {
  agent_name          = "${include.root.locals.name_prefix}-agent"
  foundation_model_id = "anthropic.claude-3-haiku-20240307-v1:0"
  tags                = include.root.locals.tags
}
