# Terraform - Backend (Lambda + API Gateway)

Este directorio contiene la configuración de Terraform para desplegar el backend en AWS Lambda + API Gateway.

## 📋 Requisitos previos

1. **AWS CLI** instalado y configurado
2. **Terraform** instalado (v1.0+)
3. **Código de Lambda compilado** en la carpeta `dist/` (compilado desde TypeScript)

## 🚀 Pasos de despliegue

### 1. Compilar el código de Lambda

```bash
# Desde la raíz del proyecto
npm run build
```

Esto generará la carpeta `dist/` con el código compilado.

### 2. Inicializar Terraform

```bash
cd terraform/backend
terraform init
```

### 3. Revisar el plan

```bash
terraform plan
```

### 4. Aplicar cambios

```bash
terraform apply
```

### 5. Obtener outputs

```bash
terraform output
```

Esto te mostrará:
- `lambda_function_name`: Nombre de la función Lambda
- `api_gateway_endpoint`: Endpoint del API Gateway
- `api_url`: URL completa del API

## 📝 Variables

Puedes personalizar el despliegue modificando las variables:

```hcl
aws_region          = "us-east-1"
environment         = "prod"
dynamodb_table_name = "url-shortener-table"
```

## 🔗 Integración con Frontend

Después del despliegue, actualiza la variable de entorno del frontend:

```env
NEXT_PUBLIC_API_URL=https://<api-gateway-id>.execute-api.us-east-1.amazonaws.com
```

## 🗑️ Limpiar recursos

```bash
terraform destroy
```

## 📝 Notas importantes

1. **DynamoDB**: Asegúrate de que la tabla DynamoDB exista antes de desplegar
2. **CORS**: El handler de Lambda debe tener CORS configurado para permitir peticiones desde CloudFront
3. **Build**: El código de Lambda debe estar compilado en `dist/` antes de ejecutar Terraform
