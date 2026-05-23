terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Backend local por ahora (para desarrollo)
  # Para producción, descomenta y configura el backend S3
  # backend "s3" {
  #   bucket         = "url-shortener-terraform-state"
  #   key            = "backend/terraform.tfstate"
  #   region         = "us-east-1"
  #   encrypt        = true
  #   dynamodb_table = "url-shortener-terraform-locks"
  # }
}

provider "aws" {
  region = var.aws_region
}

# 1. Archivo ZIP automático
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "${path.module}/../../backend/dist"
  output_path = "${path.module}/lambda_function.zip"
}

# 2. Rol de IAM e IAM Policy (Solo lectura GetItem)
resource "aws_iam_role" "lambda_role" {
  name = "url-analytics-lambda-role-${var.environment}"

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
}

resource "aws_iam_policy" "lambda_policy" {
  name        = "url-analytics-policy-${var.environment}"
  description = "Permisos para leer estadísticas de DynamoDB y escribir logs"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem"
        ]
        Resource = "arn:aws:dynamodb:*:*:table/${var.dynamodb_table_name}"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_policy_attach" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# 3. Definición de la Lambda de Analíticas
resource "aws_lambda_function" "analytics_lambda" {
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  function_name    = "url-analytics-${var.environment}"
  role             = aws_iam_role.lambda_role.arn
  handler          = "handlers/stats.handler"
  runtime          = "nodejs20.x"
  timeout          = 10

  environment {
    variables = {
      TABLE_NAME = var.dynamodb_table_name
    }
  }
}

resource "aws_cloudwatch_log_group" "lambda_logs" {
  name              = "/aws/lambda/${aws_lambda_function.analytics_lambda.function_name}"
  retention_in_days = 7
}

# 4. Configuración del API Gateway (HTTP API)
resource "aws_apigatewayv2_api" "http_api" {
  name          = "url-analytics-api-${var.environment}"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_stage" "api_stage" {
  api_id      = aws_apigatewayv2_api.http_api.id
  name        = "$default"
  auto_deploy = true
}

resource "aws_apigatewayv2_integration" "lambda_integration" {
  api_id           = aws_apigatewayv2_api.http_api.id
  integration_type = "AWS_PROXY"
  integration_uri  = aws_lambda_function.analytics_lambda.invoke_arn
}

# Ruta requerida: GET /stats/{shortCode}
resource "aws_apigatewayv2_route" "analytics_route" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "GET /stats/{shortCode}"
  target    = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
}

resource "aws_lambda_permission" "api_gateway_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.analytics_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http_api.execution_arn}/*/*"
}
