include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../../../modules/s3-vectors"
}

inputs = {
  vector_bucket_name = "${include.root.locals.name_prefix}-vectors"
  index_name         = "${include.root.locals.name_prefix}-vectors-index"

  dimension      = include.root.locals.embedding_dimensions

  distance_metric  = "cosine"
  data_type      = "float32"
  kms_key_arn    = null

  tags = include.root.locals.tags
}

remote_state {
  backend = "s3"
  config = {
    bucket         = "${include.root.locals.name_prefix}-tf-states-${include.root.locals.region}"
    key            = "s3-vectors/terraform.tfstate"
    region         = include.root.locals.region
    dynamodb_table = "${include.root.locals.name_prefix}-tf-locks-${include.root.locals.region}"
    encrypt        = true
  }
}