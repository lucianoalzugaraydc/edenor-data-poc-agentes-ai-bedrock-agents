include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../../../modules/iam-lambda-authorizer"
}

# The SSM parameter name is deterministic from name_prefix, so the ARN
# can be computed here without depending on the chatbot/ infra units.
locals {
  name_prefix = include.root.locals.name_prefix
  region      = include.root.locals.region
  account_id  = include.root.locals.account_id
}

inputs = {
  function_name     = "${local.name_prefix}-authorizer"
  ssm_parameter_arn = "arn:aws:ssm:${local.region}:${local.account_id}:parameter/${local.name_prefix}/chatbot/api-auth-token"
  tags              = include.root.locals.tags
}
