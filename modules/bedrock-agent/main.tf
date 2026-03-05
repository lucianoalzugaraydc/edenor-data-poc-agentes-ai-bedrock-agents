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


data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}
data "aws_region" "current" {}

locals {
  foundation_model_arn = "arn:aws:bedrock:${data.aws_region.current.name}::foundation-model/${var.foundation_model_id}"
}

############################
# IAM Role for Bedrock Agent
############################
data "aws_iam_policy_document" "agent_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["bedrock.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "AWS:SourceArn"
      values = [
        "arn:${data.aws_partition.current.partition}:bedrock:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:agent/*"
      ]
    }
  }
}

resource "aws_iam_role" "agent" {
  name_prefix        = "AmazonBedrockExecutionRoleForAgents_"
  assume_role_policy = data.aws_iam_policy_document.agent_trust.json
  tags               = var.tags
}

data "aws_iam_policy_document" "agent_permissions" {
  statement {
    effect  = "Allow"
    actions = ["bedrock:InvokeModel"]
    resources = [
      local.foundation_model_arn
    ]
  }

  dynamic "statement" {
    for_each = var.inline_policy_json != null ? [1] : []
    content {
      sid       = "ExtraPermissions"
      effect    = "Allow"
      actions   = []
      resources = []
    }
  }
}

resource "aws_iam_role_policy" "agent_base" {
  name = "${var.agent_name}-base"
  role = aws_iam_role.agent.id

  policy = data.aws_iam_policy_document.agent_permissions.json
}

resource "aws_iam_role_policy" "agent_extra" {
  count = var.inline_policy_json != null ? 1 : 0

  name   = "${var.agent_name}-extra"
  role   = aws_iam_role.agent.id
  policy = var.inline_policy_json
}

############################
# Bedrock Agent
############################
resource "aws_bedrockagent_agent" "this" {
  agent_name               = var.agent_name
  agent_resource_role_arn  = aws_iam_role.agent.arn
  foundation_model         = var.foundation_model_id   # ej: "anthropic.claude-v2" o el que uses
  instruction              = var.instruction
  description              = var.description
  idle_session_ttl_in_seconds = var.idle_session_ttl_in_seconds
  prepare_agent = false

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

