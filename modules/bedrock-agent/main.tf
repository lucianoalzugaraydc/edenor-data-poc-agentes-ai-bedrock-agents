terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
    time = {
      source  = "hashicorp/time"
      version = ">= 0.9"
    }
  }
}

############################
# Bedrock Agent
# IAM role is managed by chatbot-security/iam-bedrock-agent
############################
resource "aws_bedrockagent_agent" "this" {
  agent_name               = var.agent_name
  agent_resource_role_arn  = var.role_arn
  foundation_model         = var.foundation_model_id   # ej: "anthropic.claude-v2" o el que uses
  instruction              = var.instruction
  description              = var.description
  idle_session_ttl_in_seconds = var.idle_session_ttl_in_seconds
  prepare_agent = var.prepare_agent

  tags                     = var.tags
  
}

resource "time_sleep" "wait_agent_stable" {
  depends_on      = [aws_bedrockagent_agent.this]
  create_duration = "${var.kb_association_delay_seconds}s"
}

############################
# Optional: Associate KB to Agent
############################
resource "aws_bedrockagent_agent_knowledge_base_association" "kb" {
  count = var.knowledge_base_id != "" ? 1 : 0

  agent_id          = aws_bedrockagent_agent.this.agent_id
  knowledge_base_id = var.knowledge_base_id
  description       = var.knowledge_base_association_description
  knowledge_base_state = var.knowledge_base_state
}


############################
# Agent Alias
############################
resource "aws_bedrockagent_agent_alias" "this" {
  agent_alias_name = var.agent_alias_name
  agent_id         = aws_bedrockagent_agent.this.agent_id
  description      = var.agent_alias_description
  tags             = var.tags

  dynamic "routing_configuration" {
    for_each = var.agent_version_for_alias != null ? [1] : []
    content {
      agent_version = var.agent_version_for_alias
    }
  }
}

