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
  }
}

# IAM role is managed externally by chatbot-security/iam-lambda
resource "aws_lambda_function" "this" {
  function_name = var.function_name
  role          = var.role_arn
  handler       = var.handler
  runtime       = var.runtime
  timeout       = var.timeout

 
  s3_bucket = var.package_from_local ? aws_s3_object.lambda_artifact[0].bucket : var.s3_bucket
  s3_key    = var.package_from_local ? aws_s3_object.lambda_artifact[0].key    : var.s3_key

  source_code_hash = var.package_from_local ? data.archive_file.lambda_zip[0].output_base64sha256 : null


  environment {
    variables = var.environment_variables
  }

  tags = var.tags
}


resource "aws_cloudwatch_log_group" "this" {
  name              = "/aws/lambda/${var.function_name}"
  retention_in_days = 14
}

data "archive_file" "lambda_zip" {
  count       = var.package_from_local ? 1 : 0
  type        = "zip"
  source_dir  = var.src_dir
  output_path = "${path.module}/.build/${var.function_name}.zip"
}

resource "aws_s3_object" "lambda_artifact" {
  count  = var.package_from_local ? 1 : 0
  bucket = var.artifact_bucket
  key    = var.artifact_key

  source       = data.archive_file.lambda_zip[0].output_path
  content_type = "application/zip"

  etag = filemd5(data.archive_file.lambda_zip[0].output_path)
}