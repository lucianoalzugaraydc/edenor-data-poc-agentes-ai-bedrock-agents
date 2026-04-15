terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
    awscc = {
      source  = "hashicorp/awscc"
      version = ">= 1.0.0"
    }
  }
}

#############################################
# Bedrock Knowledge Base (VECTOR)
# IAM role is managed by chatbot-security/iam-knowledge-base
#############################################
resource "awscc_bedrock_knowledge_base" "this" {
  name        = var.knowledge_base_name
  description = var.knowledge_base_description != "" ? var.knowledge_base_description : "Knowledge Base for ${var.knowledge_base_name}"
  role_arn    = var.role_arn

  knowledge_base_configuration = {
    type = "VECTOR"
    vector_knowledge_base_configuration = {
      embedding_model_arn = var.embedding_model_arn
    }
  }

  storage_configuration = {
    type = "S3_VECTORS"
    s3_vectors_configuration = {
      vector_bucket_arn = var.s3vectors_vector_bucket_arn

      # Prefer index ARN; if not provided, fall back to name (if awscc schema supports it)
      index_arn  = var.s3vectors_index_arn != "" ? var.s3vectors_index_arn : null
      index_name = var.s3vectors_index_arn == "" && var.s3vectors_index_name != "" ? var.s3vectors_index_name : null
    }
  }

  tags = var.tags
}

#############################################
# Bedrock Data Source (S3 documents)
#############################################
resource "awscc_bedrock_data_source" "this" {
  name              = var.data_source_name != "" ? var.data_source_name : "${var.knowledge_base_name}-s3-data"
  description       = var.data_source_description != "" ? var.data_source_description : "S3 data source for ${var.knowledge_base_name}"
  knowledge_base_id = awscc_bedrock_knowledge_base.this.knowledge_base_id

  data_source_configuration = {
    type = "S3"
    s3_configuration = {
      bucket_arn = var.data_source_bucket_arn
      inclusion_prefixes = length(var.data_source_inclusion_prefixes) > 0 ? var.data_source_inclusion_prefixes : null
    }
  }

  vector_ingestion_configuration = {
    chunking_configuration = {
      chunking_strategy = "FIXED_SIZE"
      fixed_size_chunking_configuration = {
        max_tokens         = 512
        overlap_percentage = 10
      }
    }
  }

}