variable "aws_region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Ambiente de despliegue"
  type        = string
  default     = "prod"
}

variable "dynamodb_table_name" {
  description = "Nombre de la tabla DynamoDB existente"
  type        = string
  default     = "ShortenLinksDB"
}
