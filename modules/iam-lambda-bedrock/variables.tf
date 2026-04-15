variable "function_name" {
  description = "Name of the Lambda function (used to name the IAM role and policies)."
  type        = string
}

variable "s3_assets_bucket_arn" {
  description = "ARN of the S3 assets bucket (used to scope S3 log-write permissions)."
  type        = string
}

variable "aws_region" {
  description = "AWS region where resources are deployed (used to construct Bedrock ARNs)."
  type        = string
}

variable "aws_account_id" {
  description = "AWS account ID (used to construct Bedrock ARNs)."
  type        = string
}

variable "additional_policy_arns" {
  description = "List of additional IAM managed policy ARNs to attach to the Lambda role."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to IAM resources."
  type        = map(string)
  default     = {}
}
