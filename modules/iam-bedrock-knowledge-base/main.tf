terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}

#############################################
# IAM Role for Bedrock Knowledge Base
#############################################
resource "aws_iam_role" "bedrock_kb" {
  name = "${var.knowledge_base_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "bedrock.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = var.tags
}

#############################################
# IAM Permissions for KB:
# - read documents from S3
# - access S3 Vectors (vector bucket + index)
# - invoke embedding model
#############################################
resource "aws_iam_role_policy" "bedrock_kb" {
  name = "${var.knowledge_base_name}-policy"
  role = aws_iam_role.bedrock_kb.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "S3ReadSourceDocs"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          var.data_source_bucket_arn,
          "${var.data_source_bucket_arn}/*"
        ]
      },
      {
        Sid    = "BedrockInvokeEmbeddingModel"
        Effect = "Allow"
        Action = ["bedrock:InvokeModel"]
        Resource = [var.embedding_model_arn]
      },
      {
        Sid    = "S3VectorsAccess"
        Effect = "Allow"
        Action = [
          "s3vectors:GetVectors",
          "s3vectors:QueryVectors",
          "s3vectors:PutVectors",
          "s3vectors:DeleteVectors",
          "s3vectors:GetIndex",
          "s3vectors:ListIndexes",
          "s3vectors:GetVectorBucket",
          "s3vectors:ListVectorBuckets"
        ]
        Resource = compact([
          var.s3vectors_index_arn,
          var.s3vectors_vector_bucket_arn
        ])
      }
    ]
  })
}
