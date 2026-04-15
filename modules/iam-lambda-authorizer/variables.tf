variable "function_name" {
  description = "Name of the authorizer Lambda function (used to name the IAM role)"
  type        = string
}

variable "ssm_parameter_arn" {
  description = "ARN of the SSM SecureString parameter storing the API auth token"
  type        = string
}

variable "tags" {
  description = "Tags to apply to IAM resources"
  type        = map(string)
  default     = {}
}
