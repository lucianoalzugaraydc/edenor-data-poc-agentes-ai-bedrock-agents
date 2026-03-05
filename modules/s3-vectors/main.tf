terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.24.0"
    }
  }
}

#####################################
# Vector Bucket (S3 Vectors)
#####################################
resource "aws_s3vectors_vector_bucket" "this" {
  vector_bucket_name = var.vector_bucket_name
 
  encryption_configuration {
    sse_type = "AES256"
  }

  lifecycle {
    ignore_changes = [
      encryption_configuration
    ]
  }


  tags = var.tags
}

#####################################
# Vector Index (S3 Vectors)
#####################################
resource "aws_s3vectors_index" "this" {
  vector_bucket_name = aws_s3vectors_vector_bucket.this.vector_bucket_name
  index_name         = var.index_name

  dimension       = var.dimension
  data_type       = var.data_type
  distance_metric = var.distance_metric

  metadata_configuration {
    non_filterable_metadata_keys = [
      "AMAZON_BEDROCK_TEXT",
      "AMAZON_BEDROCK_METADATA",
    ]
  }

  tags = var.tags
}