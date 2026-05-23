# URL Shortener - Analytics Dashboard

Dashboard de analíticas para URLs acortadas desplegado en AWS.

## 📌 Función

Permite consultar estadísticas de URLs acortadas mediante un código corto.

Información mostrada:

* URL original
* Total de clics
* Fecha de creación
* Datos de analíticas

## ⚙️ Arquitectura

```txt
Usuario → Frontend (CloudFront) → API Gateway → Lambda → DynamoDB
```

### Servicios AWS

* **Lambda:** lógica backend serverless
* **API Gateway:** endpoints HTTP
* **DynamoDB:** almacenamiento de datos
* **S3 + CloudFront:** hosting y CDN del frontend

## 🚀 Tecnologías

### Frontend

* Next.js 14
* React
* TypeScript
* TailwindCSS

### Backend

* Node.js 20
* AWS Lambda
* AWS SDK v3
* DynamoDB

### Infraestructura

* Terraform
* AWS CLI

## 🔗 Endpoints

### API

```txt
GET /stats/{shortCode}
```

### Frontend

```txt
/
```

## 📁 Estructura

```txt
backend/       # Lambda
src/           # Frontend Next.js
terraform/     # Infraestructura AWS
utils/         # Utilidades compartidas
```

## 🔧 Despliegue

### Backend

```bash
cd backend
npm install
npm run build

cd ../terraform/backend
terraform init
terraform apply -auto-approve
```

### Frontend

```bash
npm install
npm run build

cd terraform
terraform init
terraform apply -auto-approve
```

## 📊 Variables de Entorno

### Frontend

```env
NEXT_PUBLIC_API_URL=https://4u8uzuxnb1.execute-api.us-east-1.amazonaws.com
```

### Backend

* `TABLE_NAME`
* `AWS_REGION`

## 🔒 Seguridad

* CORS configurado
* IAM con permisos mínimos
* CloudFront OAC para proteger S3

## 📝 Scripts

### Frontend

```bash
npm run dev
npm run build
```

### Backend

```bash
npm run build
```
