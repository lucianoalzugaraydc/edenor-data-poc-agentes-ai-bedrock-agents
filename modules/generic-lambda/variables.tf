variable "function_name" {
  description = "Name of the Lambda function"
  type        = string
}

variable "handler" {
  description = "Lambda function handler"
  type        = string
  default     = "index.handler"
}

variable "runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "nodejs20.x"
}

variable "environment_variables" {
  description = "Environment variables for the Lambda"
  type        = map(string)
  default     = {}
}

variable "s3_bucket" {
  type = string
  default = null

}

variable "s3_key" {
  type = string
  default = null

}

variable "s3_object_version" {
  type      = string
  default   = null
}

variable "tags" {
  description = "Tags to apply to the Lambda"
  type        = map(string)
  default     = {}
}

variable "timeout" {
  description = "Lambda function timeout in seconds"
  type        = number
  default     = 60
}

variable "additional_policy_arns" {
  description = "List of additional IAM policy ARNs to attach to the Lambda role"
  type        = list(string)
  default     = []
}

variable "inline_policy" {
  description = "Inline IAM policy document (JSON) for custom permissions"
  type        = string
  default     = null
}

variable "package_from_local" {
  description = "If true, package src_dir into a zip and upload to S3 before creating the Lambda"
  type        = bool
  default     = false
}

variable "src_dir" {
  description = "Local directory containing lambda code (e.g. ./src)"
  type        = string
  default     = null
}

variable "artifact_bucket" {
  description = "S3 bucket where the lambda zip will be uploaded"
  type        = string
  default     = null
}

variable "artifact_key" {
  description = "S3 key where the lambda zip will be uploaded"
  type        = string
  default     = null
}