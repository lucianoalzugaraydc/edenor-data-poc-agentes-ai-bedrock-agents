include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../../../modules/s3-bucket"
}

inputs = {
  bucket_name        = "${include.root.locals.name_prefix}-assets"
  versioning_enabled = true
  tags               = include.root.locals.tags
}