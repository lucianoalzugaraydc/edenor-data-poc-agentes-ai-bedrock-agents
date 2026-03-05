locals {
  client        = "edenor"
  project       = "poc-agente-ai"
  env           = "dev"
  provider      = "dinocloud"
  provider_team = "Data"

  name_prefix = "${local.client}-${local.project}-${local.env}"
  
  embedding_model_arn = "arn:aws:bedrock:us-east-1::foundation-model/amazon.titan-embed-text-v2:0"
  embedding_dimensions = 1024

  tags = {
    owner         = local.client
    project       = local.project
    environment   = local.env
    provider      = local.provider
    provider_team = local.provider_team
  }
}