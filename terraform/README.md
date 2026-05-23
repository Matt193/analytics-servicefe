# Terraform - Despliegue de Frontend en AWS

Este directorio contiene la configuración de Terraform para desplegar el frontend en AWS S3 + CloudFront.

## 📋 Requisitos previos

1. **AWS CLI** instalado y configurado:
   ```bash
   aws configure
   ```

2. **Terraform** instalado (v1.0+):
   ```bash
   terraform --version
   ```

3. **S3 Bucket para state** (opcional pero recomendado):
   - Crea un bucket para almacenar el state de Terraform
   - Crea una tabla DynamoDB para locks

## 🚀 Pasos de despliegue

### 1. Inicializar Terraform

```bash
cd terraform
terraform init
```

### 2. Revisar el plan

```bash
terraform plan
```

### 3. Aplicar cambios

```bash
terraform apply
```

### 4. Obtener outputs

```bash
terraform output
```

Esto te mostrará:
- `s3_bucket_name`: Nombre del bucket S3
- `cloudfront_distribution_id`: ID de la distribución CloudFront
- `cloudfront_domain_name`: Dominio de CloudFront
- `cloudfront_url`: URL completa de CloudFront

## 📦 Despliegue del código

Una vez que Terraform haya creado los recursos, despliega el código:

### En Windows (PowerShell):

```powershell
# Primero obtén el bucket name y distribution ID de Terraform
$bucketName = terraform output -raw s3_bucket_name
$distributionId = terraform output -raw cloudfront_distribution_id

# Despliega
.\deploy.ps1 -BucketName $bucketName -DistributionId $distributionId
```

### En Linux/Mac:

```bash
# Primero obtén el bucket name y distribution ID de Terraform
bucketName=$(terraform output -raw s3_bucket_name)
distributionId=$(terraform output -raw cloudfront_distribution_id)

# Despliega
chmod +x deploy.sh
./deploy.sh $bucketName $distributionId
```

## 🗑️ Limpiar recursos

Para eliminar todos los recursos creados:

```bash
terraform destroy
```

## 📝 Variables

Puedes personalizar el despliegue modificando las variables en `terraform.tfvars` (créalo si no existe):

```hcl
aws_region   = "us-east-1"
project_name = "url-shortener-frontend"
environment  = "prod"
domain_name  = ""  # Opcional: tu dominio personalizado
```

## 🔧 Notas importantes

1. **CORS**: Asegúrate de que tu API Gateway tenga CORS configurado para permitir peticiones desde CloudFront

2. **Environment Variables**: La URL de la API debe estar en `.env.production` o configurarse durante el build

3. **Static Export**: Next.js está configurado para exportación estática (`output: 'export'` en `next.config.js`)

4. **CloudFront Cache**: La invalidación de caché puede tomar 5-15 minutos en propagarse completamente

## 🌐 Acceso al frontend

Después del despliegue, accede a tu frontend vía:
- URL de CloudFront (recomendado): `https://<cloudfront-domain-name>.cloudfront.net`
- URL directa de S3: `http://<bucket-name>.s3-website-<region>.amazonaws.com`

La URL de CloudFront es preferida por:
- Mejor performance (CDN global)
- HTTPS por defecto
- Mejor SEO
