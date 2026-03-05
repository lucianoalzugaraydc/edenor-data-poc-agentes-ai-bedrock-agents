locals {
  env_cfg    = read_terragrunt_config(find_in_parent_folders("environment.hcl"))
  region_cfg = try(read_terragrunt_config(find_in_parent_folders("region.hcl")), null)

  client      = local.env_cfg.locals.client
  project     = local.env_cfg.locals.project
  environment = local.env_cfg.locals.env
  region      = local.region_cfg == null ? "us-east-1" : local.region_cfg.locals.region

  name_prefix = local.env_cfg.locals.name_prefix
  tags        = local.env_cfg.locals.tags

  account_id = trimspace(run_cmd("bash", "-lc", "aws sts get-caller-identity --query Account --output text"))
  
  embedding_model_arn   = local.env_cfg.locals.embedding_model_arn
  embedding_dimensions  = local.env_cfg.locals.embedding_dimensions
}

remote_state {
  backend = "s3"
  config = {
    bucket         = "${local.name_prefix}-tf-states-${local.region}"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = local.region
    dynamodb_table = "${local.name_prefix}-tf-locks-${local.region}"
    encrypt        = true
  }
}


generate "provider" {
  path      = "generated.provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  backend "s3" {}
  required_version = ">= 1.5.0"
}

provider "aws" {
  region = "${local.region}"

  default_tags {
    tags = {
      owner       = "${local.client}"
      project     = "${local.project}"
      environment = "${local.environment}"
      createdBy   = "Terraform"
    }
  }
}

provider "awscc" {
  region = "${local.region}"
}
EOF
}