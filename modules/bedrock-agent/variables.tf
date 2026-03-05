variable "agent_name" {
  description = "Name of the Bedrock Agent."
  type        = string
}

variable "instruction" {
  description = "Agent instructions (what it should do/how to behave)."
  type        = string
}

variable "description" {
  description = "Optional description for the agent."
  type        = string
  default     = null
}

variable "idle_session_ttl_in_seconds" {
  description = "TTL in seconds for agent sessions."
  type        = number
  default     = 500
}

# Para el resource (ej: "anthropic.claude-v2")
variable "foundation_model_id" {
  description = "Foundation model ID used by the agent for orchestration (e.g., anthropic.claude-v2)."
  type        = string
}

variable "inline_policy_json" {
  description = "Optional extra inline policy JSON to attach to the agent role."
  type        = string
  default     = null
}

############################
# Knowledge Base association
############################
variable "knowledge_base_id" {
  description = "Optional knowledge base ID to associate with the agent."
  type        = string
  default     = ""
}

variable "knowledge_base_association_description" {
  description = "Description for the KB association."
  type        = string
  default     = "Knowledge Base association"
}

variable "knowledge_base_state" {
  description = "State of the KB association."
  type        = string
  default     = "ENABLED"
}

############################
# Alias
############################
variable "agent_alias_name" {
  description = "Alias name for the agent."
  type        = string
  default     = "live"
}

variable "agent_alias_description" {
  description = "Optional description for the alias."
  type        = string
  default     = null
}

variable "agent_version_for_alias" {
  description = "Optional agent version to route the alias to. If null, AWS default routing is used."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply."
  type        = map(string)
  default     = {}
}

variable "prepare_agent" {
  description = "Whether to prepare the agent after create/update."
  type        = bool
  default     = true
}

variable "kb_association_delay_seconds" {
  type    = number
  default = 45
}