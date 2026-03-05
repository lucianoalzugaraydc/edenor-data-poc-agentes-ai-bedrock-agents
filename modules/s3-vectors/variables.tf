variable "vector_bucket_name" {
  description = "Name of the S3 Vectors vector bucket."
  type        = string
}

variable "index_name" {
  description = "Name of the vector index inside the vector bucket."
  type        = string
}

variable "dimension" {
  description = "Embedding dimension (must match the embedding model output)."
  type        = number
}

variable "distance_metric" {
  type    = string
  default = "cosine"
}

variable "data_type" {
  description = "Vector data type (e.g., float32)."
  type        = string
  default     = "float32"
}

variable "kms_key_arn" {
  description = "Optional KMS key ARN for SSE-KMS encryption. If null/empty, service uses SSE-S3."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply."
  type        = map(string)
  default     = {}
} 