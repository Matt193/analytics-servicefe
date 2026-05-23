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
  #   key            = "frontend/terraform.tfstate"
  #   region         = "us-east-1"
  #   encrypt        = true
  #   dynamodb_table = "url-shortener-terraform-locks"
  # }
}

provider "aws" {
  region = var.aws_region
}

# Random ID para nombres únicos
resource "random_id" "bucket_suffix" {
  byte_length = 4
}
