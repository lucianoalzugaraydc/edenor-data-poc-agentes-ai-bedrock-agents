terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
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
# Trust policy: only Bedrock service can assume this role,
# scoped to this account and to any agent ARN (SourceArn condition).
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
        "arn:${data.aws_partition.current.partition}:bedrock:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:agent/*"
      ]
    }
  }
}

resource "aws_iam_role" "agent" {
  name_prefix        = "AmazonBedrockExecutionRoleForAgents_"
  assume_role_policy = data.aws_iam_policy_document.agent_trust.json
  tags               = var.tags
}

############################
# Base permission: invoke the configured foundation model
# + retrieve from any KB in the account (KB ID is not known at IAM deploy time)
############################
resource "aws_iam_role_policy" "agent_base" {
  name = "${var.agent_name}-invoke-model"
  role = aws_iam_role.agent.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "BedrockInvokeFoundationModel"
        Effect   = "Allow"
        Action   = ["bedrock:InvokeModel"]
        Resource = [local.foundation_model_arn]
      },
      {
        Sid    = "BedrockKBRetrieve"
        Effect = "Allow"
        Action = ["bedrock:Retrieve"]
        Resource = [
          "arn:${data.aws_partition.current.partition}:bedrock:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:knowledge-base/*"
        ]
      }
    ]
  })
}

############################
# Optional extra policy (e.g., action groups, guardrails)
############################
resource "aws_iam_role_policy" "agent_extra" {
  count = var.inline_policy_json != null ? 1 : 0

  name   = "${var.agent_name}-extra"
  role   = aws_iam_role.agent.id
  policy = var.inline_policy_json
}
