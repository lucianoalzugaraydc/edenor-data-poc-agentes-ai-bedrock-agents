include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../../../modules/bedrock-knowledge-base"
}

dependency "iam_kb" {
  config_path = "../../chatbot-security/iam-knowledge-base"

  mock_outputs = {
    role_arn = "arn:aws:iam::000000000000:role/mock-kb-role"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

dependency "s3_data" {
  config_path = "../s3-data"

  mock_outputs = {
    bucket_id  = "mock-data-bucket"
    bucket_arn = "arn:aws:s3:::mock-data-bucket"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

dependency "s3_vectors" {
  config_path = "../s3-vectors"

  mock_outputs = {
    vector_bucket_name = "mock-vectors-bucket"
    vector_bucket_arn  = "arn:aws:s3vectors:us-east-1:000000000000:vector-bucket/mock-vectors-bucket"
    index_name         = "mock-index"
    index_arn          = "arn:aws:s3vectors:us-east-1:000000000000:index/mock-vectors-bucket/mock-index"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

inputs = {
  knowledge_base_name        = "${include.root.locals.name_prefix}-kb"
  knowledge_base_description = "KB for ${include.root.locals.client} ${include.root.locals.project}"
  tags                       = include.root.locals.tags

  role_arn = dependency.iam_kb.outputs.role_arn

  embedding_model_arn = include.root.locals.embedding_model_arn

  data_source_bucket_arn         = dependency.s3_data.outputs.bucket_arn
  data_source_inclusion_prefixes = ["kb/"]

  s3vectors_vector_bucket_arn = dependency.s3_vectors.outputs.vector_bucket_arn
  s3vectors_index_arn         = dependency.s3_vectors.outputs.index_arn
  # s3vectors_index_name      = dependency.s3_vectors.outputs.index_name  # opcional
}