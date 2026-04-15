variable "knowledge_base_name" {
  description = "Name of the knowledge base (used to name the IAM role and policy)."
  type        = string
}

variable "embedding_model_arn" {
  description = "ARN of the embedding model the KB role is allowed to invoke."
  type        = string
}

variable "data_source_bucket_arn" {
  description = "S3 bucket ARN where the source documents for the KB are stored."
  type        = string
}

variable "s3vectors_vector_bucket_arn" {
  description = "S3 Vectors vector bucket ARN (arn:aws:s3vectors:...)."
  type        = string
}

variable "s3vectors_index_arn" {
  description = "S3 Vectors index ARN. Required for least-privilege scoping."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to IAM resources."
  type        = map(string)
  default     = {}
}
