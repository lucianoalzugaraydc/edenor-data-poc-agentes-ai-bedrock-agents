include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../../../modules/iam-lambda-bedrock"
}

# All ARNs are deterministic from name_prefix + region + account_id.
# No dependency on infra chatbot/ units required.
#
# Note: Bedrock knowledge-base ARN uses an account-level wildcard because
# the KB ID (UUID) is not known before the KB is deployed. Scope is still
# account-specific. See modules/iam-lambda-bedrock/main.tf for details.
locals {
  name_prefix = include.root.locals.name_prefix
  region      = include.root.locals.region
  account_id  = include.root.locals.account_id
}

inputs = {
  function_name        = "${local.name_prefix}-bedrock-agents-integration"
  s3_assets_bucket_arn = "arn:aws:s3:::${local.name_prefix}-assets"
  aws_region           = local.region
  aws_account_id       = local.account_id
  tags                 = include.root.locals.tags
}
