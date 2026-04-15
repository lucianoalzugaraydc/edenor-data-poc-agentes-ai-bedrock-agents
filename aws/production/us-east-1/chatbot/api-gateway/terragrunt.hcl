include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../../../modules/api-gateway"
}

dependency "lambda_bedrock_agents" {
  config_path = "../lambda-bedrock-agents"

  mock_outputs = {
    invoke_arn    = "arn:aws:apigateway:us-east-1:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-1:000000000000:function:mock-function/invocations"
    function_name = "mock-bedrock-agents-function"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

# DISABLED: el authorizer Lambda se sigue desplegando como unidad propia
# (chatbot/lambda-authorizer + chatbot-security/iam-lambda-authorizer), pero
# por ahora el API Gateway no lo enchufa. Descomentar este bloque y los inputs
# `authorizer_lambda_*` mas abajo para activarlo, junto con el bloque del
# authorizer en modules/api-gateway/main.tf y modules/api-gateway/outputs.tf.
/*
dependency "lambda_authorizer" {
  config_path = "../lambda-authorizer"

  mock_outputs = {
    invoke_arn    = "arn:aws:apigateway:us-east-1:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-1:000000000000:function:mock-authorizer/invocations"
    function_name = "mock-authorizer-function"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}
*/

inputs = {
  api_name             = "${include.root.locals.name_prefix}-api"
  lambda_invoke_arn    = dependency.lambda_bedrock_agents.outputs.invoke_arn
  lambda_function_name = dependency.lambda_bedrock_agents.outputs.function_name

  # authorizer_lambda_invoke_arn    = dependency.lambda_authorizer.outputs.invoke_arn
  # authorizer_lambda_function_name = dependency.lambda_authorizer.outputs.function_name

  cors_allow_origins = ["*"]
  cors_allow_methods = ["POST", "OPTIONS"]
  cors_allow_headers = ["Content-Type", "Authorization", "X-Amz-Date", "X-Api-Key"]

  tags = include.root.locals.tags
}