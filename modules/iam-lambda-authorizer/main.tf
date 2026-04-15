terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}

############################
# IAM Role for Authorizer Lambda
############################
resource "aws_iam_role" "authorizer" {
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

resource "aws_iam_role_policy_attachment" "basic_execution" {
  role       = aws_iam_role.authorizer.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

############################
# Inline policy: read the auth token from SSM
############################
resource "aws_iam_role_policy" "ssm_read" {
  name = "${var.function_name}-ssm-read"
  role = aws_iam_role.authorizer.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "SSMGetAuthToken"
        Effect   = "Allow"
        Action   = ["ssm:GetParameter"]
        Resource = [var.ssm_parameter_arn]
      }
    ]
  })
}
