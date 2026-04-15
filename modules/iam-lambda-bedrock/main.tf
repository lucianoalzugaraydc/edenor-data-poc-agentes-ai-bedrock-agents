terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}

############################
# IAM Role for Lambda execution
############################
resource "aws_iam_role" "lambda_exec" {
  name = "${var.function_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = "lambda.amazonaws.com" }
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "additional_policies" {
  for_each   = toset(var.additional_policy_arns)
  role       = aws_iam_role.lambda_exec.name
  policy_arn = each.value
}

############################
# Bedrock + S3 permissions for the chatbot Lambda
#
# Knowledge base ARN uses account-level wildcard because the KB ID
# (a UUID) is not predictable before the KB is deployed.
# Scope is still account-specific via the account_id in the ARN.
############################
resource "aws_iam_role_policy" "bedrock_s3" {
  name = "${var.function_name}-bedrock-s3"
  role = aws_iam_role.lambda_exec.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "BedrockInvokeAgent"
        Effect = "Allow"
        Action = ["bedrock:InvokeAgent"]
        Resource = [
          "arn:aws:bedrock:${var.aws_region}:${var.aws_account_id}:agent-alias/*"
        ]
      },
      {
        Sid    = "BedrockKBRetrieve"
        Effect = "Allow"
        Action = [
          "bedrock:Retrieve",
          "bedrock:RetrieveAndGenerate"
        ]
        Resource = [
          "arn:aws:bedrock:${var.aws_region}:${var.aws_account_id}:knowledge-base/*"
        ]
      },
      {
        Sid    = "BedrockInvokeFoundationModels"
        Effect = "Allow"
        Action = [
          "bedrock:InvokeModel",
          "bedrock:InvokeModelWithResponseStream"
        ]
        Resource = [
          "arn:aws:bedrock:${var.aws_region}::foundation-model/*"
        ]
      },
      {
        Sid    = "S3LogsWrite"
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl"
        ]
        Resource = [
          "${var.s3_assets_bucket_arn}/logs/lambda-bedrock-agents/*"
        ]
      },
      {
        Sid      = "S3BucketLocation"
        Effect   = "Allow"
        Action   = ["s3:GetBucketLocation"]
        Resource = [var.s3_assets_bucket_arn]
      }
    ]
  })
}
