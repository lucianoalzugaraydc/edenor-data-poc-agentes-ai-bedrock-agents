include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../../../modules/lambda-authorizer"
}

dependency "iam_authorizer" {
  config_path = "../../chatbot-security/iam-lambda-authorizer"

  mock_outputs = {
    role_arn = "arn:aws:iam::000000000000:role/mock-authorizer-role"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

dependency "s3_assets" {
  config_path = "../s3-assets"

  mock_outputs = {
    bucket_id = "mock-assets-bucket"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

inputs = {
  function_name = "${include.root.locals.name_prefix}-authorizer"

  # IAM role provisioned by security team via chatbot-security/iam-lambda-authorizer
  role_arn = dependency.iam_authorizer.outputs.role_arn

  ssm_parameter_name = "/${include.root.locals.name_prefix}/chatbot/api-auth-token"

  artifact_bucket = dependency.s3_assets.outputs.bucket_id
  artifact_key    = "chatbot/lambda-authorizer/lambda_artifact.zip"

  tags = include.root.locals.tags
}
