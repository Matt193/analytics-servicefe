variable "aws_region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
  default     = "url-shortener-frontend"
}

variable "environment" {
  description = "Ambiente de despliegue"
  type        = string
  default     = "prod"
}

variable "domain_name" {
  description = "Nombre de dominio opcional (ej: mi-dominio.com)"
  type        = string
  default     = ""
}
