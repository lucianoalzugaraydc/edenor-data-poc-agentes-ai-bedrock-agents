#############################################
# Variables for VECTOR Bedrock Knowledge Base
# backed by S3 Vectors + S3 Data Source
#############################################

variable "knowledge_base_name" {
  description = "Name of the knowledge base."
  type        = string
}

variable "role_arn" {
  description = "ARN of the IAM role for the Knowledge Base. Managed by chatbot-security/iam-knowledge-base."
  type        = string
}

variable "knowledge_base_description" {
  description = "Description of the knowledge base."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply."
  type        = map(string)
  default     = {}
}

#############################################
# Embeddings
#############################################

variable "embedding_model_arn" {
  description = "ARN of the embedding model used for VECTOR knowledge base."
  type        = string
}

#############################################
# S3 documents data source (where your files live)
#############################################

variable "data_source_bucket_arn" {
  description = "S3 bucket ARN where the documents for ingestion are stored."
  type        = string
}

variable "data_source_inclusion_prefixes" {
  description = "S3 prefixes to include (e.g., [\"kb/\"]). Empty means whole bucket."
  type        = list(string)
  default     = []
}

variable "data_source_name" {
  description = "Optional name for the Bedrock data source."
  type        = string
  default     = ""
}

variable "data_source_description" {
  description = "Optional description for the Bedrock data source."
  type        = string
  default     = ""
}

#############################################
# S3 Vectors storage (vector store)
#############################################

variable "s3vectors_vector_bucket_arn" {
  description = "S3 Vectors vector bucket ARN (arn:aws:s3vectors:...)."
  type        = string
}

# Prefer index ARN if you have it
variable "s3vectors_index_arn" {
  description = "S3 Vectors index ARN (recommended)."
  type        = string
  default     = ""
}

# Or provide index name (if your storage config supports it in your awscc version)
variable "s3vectors_index_name" {
  description = "S3 Vectors index name (optional; use if you don't pass index ARN)."
  type        = string
  default     = ""
}