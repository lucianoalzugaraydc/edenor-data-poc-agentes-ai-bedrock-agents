locals {
  env_cfg    = read_terragrunt_config(find_in_parent_folders("environment.hcl"))
  region_cfg = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  client      = local.env_cfg.locals.client
  project     = local.env_cfg.locals.project
  environment = local.env_cfg.locals.env
  region      = local.region_cfg.locals.region

  name_prefix = local.env_cfg.locals.name_prefix
}

terraform {
  source = "../../../../modules/tf-backend"
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite"
  contents  = <<EOF
provider "aws" {
  region = "${local.region}"
}
EOF
}

inputs = {
  bucket_name     = "${local.name_prefix}-tf-states-${local.region}"
  dynamodb_table  = "${local.name_prefix}-tf-locks-${local.region}"
}