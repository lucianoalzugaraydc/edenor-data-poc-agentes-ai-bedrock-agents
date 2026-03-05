include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../../../modules/generic-lambda"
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
  runtime  = "python3.12"
  timeout  = 120

  package_from_local = true
  src_dir            = "${get_terragrunt_dir()}/src"

  artifact_bucket = dependency.s3_assets.outputs.bucket_id
  artifact_key    = "chatbot/lambda-bedrock-agents/lambda_artifact.zip"


  environment_variables = {
    BEDROCK_AGENT_ID       = dependency.bedrock_agent.outputs.agent_id,
    BEDROCK_AGENT_ALIAS_ID = dependency.bedrock_agent.outputs.agent_alias_id,

    S3_LOG_BUCKET    = dependency.s3_assets.outputs.bucket_id
    S3_LOG_PREFIX    = "logs/lambda-bedrock-agents/"
    MAX_S3_LOG_BYTES = "524288"
  }

  tags = include.root.locals.tags

  inline_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      # Bedrock KB retrieve
      {
        Effect = "Allow"
        Action = [
          "bedrock:Retrieve",
          "bedrock:RetrieveAndGenerate"
        ]
        Resource = [
          "arn:aws:bedrock:${include.root.locals.region}:${include.root.locals.account_id}:knowledge-base/${dependency.knowledge_base.outputs.knowledge_base_id}"
        ]
      },

      # Foundation models invoke
      {
        Effect = "Allow"
        Action = [
          "bedrock:InvokeModel",
          "bedrock:InvokeModelWithResponseStream"
        ]
        Resource = [
          "arn:aws:bedrock:${include.root.locals.region}::foundation-model/*"
        ]
      },

      # ✅ Logs to S3 
     {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl"
        ]
        Resource = [
          "${dependency.s3_assets.outputs.bucket_arn}/logs/lambda-bedrock-agents/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetBucketLocation"
        ]
        Resource = [
          dependency.s3_assets.outputs.bucket_arn
        ]
      },
    ]
  })
}