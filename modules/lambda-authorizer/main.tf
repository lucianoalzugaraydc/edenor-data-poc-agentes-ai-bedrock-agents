terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = ">= 2.4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.0"
    }
  }
}

############################
# SSM SecureString — API auth token
# A random token is generated on first apply and stored encrypted.
# The lifecycle block prevents Terraform from overwriting a manually
# rotated value on subsequent applies.
############################
resource "random_password" "auth_token" {
  length  = 48
  special = false
}

resource "aws_ssm_parameter" "auth_token" {
  name        = var.ssm_parameter_name
  description = "API Gateway auth token for ${var.function_name}"
  type        = "SecureString"
  value       = random_password.auth_token.result

  lifecycle {
    ignore_changes = [value]
  }

  tags = var.tags
}

############################
# Lambda package — zip source dir and upload to S3
############################
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "${path.module}/src"
  output_path = "${path.module}/.build/${var.function_name}.zip"
}

resource "aws_s3_object" "lambda_artifact" {
  bucket = var.artifact_bucket
  key    = var.artifact_key

  source       = data.archive_file.lambda_zip.output_path
  content_type = "application/zip"

  etag = filemd5(data.archive_file.lambda_zip.output_path)
}

############################
# Lambda function
# IAM role is managed by chatbot-security/iam-lambda-authorizer
############################
resource "aws_lambda_function" "this" {
  function_name = var.function_name
  role          = var.role_arn
  handler       = "index.lambda_handler"
  runtime       = "python3.12"
  timeout       = 10

  s3_bucket        = aws_s3_object.lambda_artifact.bucket
  s3_key           = aws_s3_object.lambda_artifact.key
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  environment {
    variables = {
      AUTH_TOKEN_PARAMETER = var.ssm_parameter_name
    }
  }

  tags = var.tags

  depends_on = [aws_s3_object.lambda_artifact]
}

resource "aws_cloudwatch_log_group" "this" {
  name              = "/aws/lambda/${var.function_name}"
  retention_in_days = 14

  tags = var.tags
}
