output "lambda_function_name" {
  description = "Nombre de la función Lambda"
  value       = aws_lambda_function.analytics_lambda.function_name
}

output "lambda_function_arn" {
  description = "ARN de la función Lambda"
  value       = aws_lambda_function.analytics_lambda.arn
}

output "api_gateway_endpoint" {
  description = "Endpoint del API Gateway"
  value       = aws_apigatewayv2_api.http_api.api_endpoint
}

output "api_gateway_id" {
  description = "ID del API Gateway"
  value       = aws_apigatewayv2_api.http_api.id
}

output "api_url" {
  description = "URL completa del API"
  value       = "${aws_apigatewayv2_api.http_api.api_endpoint}/stats/{shortCode}"
}
