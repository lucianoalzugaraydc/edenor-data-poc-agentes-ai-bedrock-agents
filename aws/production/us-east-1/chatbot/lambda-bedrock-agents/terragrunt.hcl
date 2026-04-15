include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../../../modules/generic-lambda"
}

dependency "iam_lambda" {
  config_path = "../../chatbot-security/iam-lambda"

  mock_outputs = {
    role_arn = "arn:aws:iam::000000000000:role/mock-lambda-role"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

dependency "knowledge_base" {
  config_path = "../knowledge-base"

  mock_outputs = {
    knowledge_base_id = "mock-kb-XXXXXXXXXX"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

dependency "s3_assets" {
  config_path = "../s3-assets"

  mock_outputs = {
    bucket_id = "mock-assets-bucket"
    bucket_arn  = "arn:aws:s3:::mock-assets-bucket"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

dependency "bedrock_agent" {
  config_path = "../bedrock-agent"

  mock_outputs = {
    prepared_agent_id = "mock-agent-id"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

inputs = {
  function_name = "${include.root.locals.name_prefix}-bedrock-agents-integration"

  handler = "index.lambda_handler"
  runtime = "python3.12"
  timeout = 120

  # IAM role provisioned by security team via chatbot-security/iam-lambda
  role_arn = dependency.iam_lambda.outputs.role_arn

  package_from_local = true
  src_dir            = "${get_terragrunt_dir()}/src"

  artifact_bucket = dependency.s3_assets.outputs.bucket_id
  artifact_key    = "chatbot/lambda-bedrock-agents/lambda_artifact.zip"

  environment_variables = {
    BEDROCK_AGENT_ID       = dependency.bedrock_agent.outputs.agent_id
    BEDROCK_AGENT_ALIAS_ID = dependency.bedrock_agent.outputs.agent_alias_id

    S3_LOG_BUCKET    = dependency.s3_assets.outputs.bucket_id
    S3_LOG_PREFIX    = "logs/lambda-bedrock-agents/"
    MAX_S3_LOG_BYTES = "524288"
  }

  tags = include.root.locals.tags
}