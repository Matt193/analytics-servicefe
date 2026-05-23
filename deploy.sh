#!/bin/bash

# Script de despliegue para S3 + CloudFront
# Uso: ./deploy.sh [bucket-name]

set -e

# Colores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Despliegue de Frontend a AWS S3${NC}"
echo -e "${BLUE}========================================${NC}"

# Verificar argumentos
if [ -z "$1" ]; then
    echo -e "${RED}Error: Debes especificar el nombre del bucket S3${NC}"
    echo "Uso: ./deploy.sh <bucket-name>"
    echo "Ejemplo: ./deploy.sh url-shortener-frontend-prod-abc123"
    exit 1
fi

BUCKET_NAME=$1

echo -e "${BLUE}Bucket S3: ${GREEN}$BUCKET_NAME${NC}"
echo ""

# Paso 1: Build del proyecto
echo -e "${BLUE}[1/4] Building del proyecto...${NC}"
npm run build
echo -e "${GREEN}✓ Build completado${NC}"
echo ""

# Paso 2: Limpiar bucket (opcional - descomentar si necesitas limpiar antes)
# echo -e "${BLUE}[2/4] Limpiando bucket S3...${NC}"
# aws s3 rm s3://$BUCKET_NAME --recursive
# echo -e "${GREEN}✓ Bucket limpiado${NC}"
# echo ""

# Paso 3: Subir archivos a S3
echo -e "${BLUE}[2/4] Subiendo archivos a S3...${NC}"
aws s3 sync out/ s3://$BUCKET_NAME --delete
echo -e "${GREEN}✓ Archivos subidos a S3${NC}"
echo ""

# Paso 4: Invalidar caché de CloudFront (opcional)
if [ -z "$2" ]; then
    echo -e "${BLUE}[3/4] Saltando invalidación de CloudFront (no se proporcionó Distribution ID)${NC}"
else
    DISTRIBUTION_ID=$2
    echo -e "${BLUE}[3/4] Invalidando caché de CloudFront...${NC}"
    aws cloudfront create-invalidation --distribution-id $DISTRIBUTION_ID --paths "/*"
    echo -e "${GREEN}✓ Caché invalidado${NC}"
fi
echo ""

echo -e "${BLUE}[4/4] Despliegue completado${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  ✓ Frontend desplegado exitosamente${NC}"
echo -e "${GREEN}========================================${NC}"
