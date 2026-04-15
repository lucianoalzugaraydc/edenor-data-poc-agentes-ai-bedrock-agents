include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../../../modules/iam-bedrock-knowledge-base"
}

# All ARNs are deterministic from name_prefix + region + account_id.
# No dependency on infra chatbot/ units required.
locals {
  name_prefix = include.root.locals.name_prefix
  region      = include.root.locals.region
  account_id  = include.root.locals.account_id
}

inputs = {
  knowledge_base_name = "${local.name_prefix}-kb"
  tags                = include.root.locals.tags

  embedding_model_arn    = include.root.locals.embedding_model_arn
  data_source_bucket_arn = "arn:aws:s3:::${local.name_prefix}-data"

  # S3 Vectors ARNs follow predictable format: bucket/<bucket-name> / bucket/<bucket-name>/index/<index-name>
  s3vectors_vector_bucket_arn = "arn:aws:s3vectors:${local.region}:${local.account_id}:bucket/${local.name_prefix}-vectors"
  s3vectors_index_arn         = "arn:aws:s3vectors:${local.region}:${local.account_id}:bucket/${local.name_prefix}-vectors/index/${local.name_prefix}-vectors-index"
}
