variable "api_name" {
  description = "Name of the API Gateway"
  type        = string
}

variable "lambda_invoke_arn" {
  description = "Lambda function invoke ARN"
  type        = string
}

variable "lambda_function_name" {
  description = "Lambda function name (for permission)"
  type        = string
}

variable "route_key" {
  description = "Route key for the API (e.g., POST /chat)"
  type        = string
  default     = "POST /chat"
}

variable "cors_allow_origins" {
  description = "Allowed origins for CORS"
  type        = list(string)
  default     = ["*"]
}

variable "cors_allow_methods" {
  description = "Allowed HTTP methods for CORS"
  type        = list(string)
  default     = ["POST", "OPTIONS"]
}

variable "cors_allow_headers" {
  description = "Allowed headers for CORS"
  type        = list(string)
  default     = ["Content-Type", "Authorization", "X-Amz-Date", "X-Api-Key"]
}

variable "cors_max_age" {
  description = "Max age for CORS preflight cache (in seconds)"
  type        = number
  default     = 300
}

variable "authorizer_lambda_invoke_arn" {
  description = "Invoke ARN of the Lambda authorizer function. When set, the route requires a valid Authorization header."
  type        = string
  default     = null
}

variable "authorizer_lambda_function_name" {
  description = "Function name of the Lambda authorizer (for the Lambda permission resource). Must be set when authorizer_lambda_invoke_arn is set."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
