variable "function_name" {
  description = "Name of the authorizer Lambda function"
  type        = string
}

variable "role_arn" {
  description = "ARN of the IAM execution role. Managed by chatbot-security/iam-lambda-authorizer."
  type        = string
}

variable "ssm_parameter_name" {
  description = "SSM Parameter Store path for the API auth token (e.g. /{name_prefix}/chatbot/api-auth-token)"
  type        = string
}

variable "artifact_bucket" {
  description = "S3 bucket where the Lambda zip artifact will be uploaded"
  type        = string
}

variable "artifact_key" {
  description = "S3 key for the Lambda zip artifact"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
