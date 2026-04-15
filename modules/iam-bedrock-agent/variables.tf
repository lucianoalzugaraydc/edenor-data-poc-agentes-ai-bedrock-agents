variable "agent_name" {
  description = "Name of the Bedrock Agent (used to name the IAM policies)."
  type        = string
}

variable "foundation_model_id" {
  description = "Foundation model ID the agent role is allowed to invoke (e.g. anthropic.claude-sonnet-4-5-20250929-v1:0)."
  type        = string
}

variable "inline_policy_json" {
  description = "Optional extra inline policy JSON to attach to the agent role (e.g., for action groups or guardrails)."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to IAM resources."
  type        = map(string)
  default     = {}
}
