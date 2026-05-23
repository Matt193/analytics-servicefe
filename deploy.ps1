# Script de despliegue para S3 + CloudFront (PowerShell)
# Uso: .\deploy.ps1 -BucketName <bucket-name> [-DistributionId <distribution-id>]

param(
    [Parameter(Mandatory=$true)]
    [string]$BucketName,

    [Parameter(Mandatory=$false)]
    [string]$DistributionId
)

Write-Host "========================================"
Write-Host "  Despliegue de Frontend a AWS S3"
Write-Host "========================================"
Write-Host ""

Write-Host "Bucket S3: $BucketName"
Write-Host ""

# Paso 1: Build del proyecto
Write-Host "[1/4] Building del proyecto..."
npm run build
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: El build falló"
    exit 1
}
Write-Host "✓ Build completado"
Write-Host ""

# Paso 2: Subir archivos a S3
Write-Host "[2/4] Subiendo archivos a S3..."
aws s3 sync out/ s3://$BucketName --delete
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Falló la subida a S3"
    exit 1
}
Write-Host "✓ Archivos subidos a S3"
Write-Host ""

# Paso 3: Invalidar caché de CloudFront (opcional)
if ([string]::IsNullOrEmpty($DistributionId)) {
    Write-Host "[3/4] Saltando invalidación de CloudFront (no se proporcionó Distribution ID)"
} else {
    Write-Host "[3/4] Invalidando caché de CloudFront..."
    aws cloudfront create-invalidation --distribution-id $DistributionId --paths "/*"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Error: Falló la invalidación de CloudFront"
        exit 1
    }
    Write-Host "✓ Caché invalidado"
}
Write-Host ""

Write-Host "[4/4] Despliegue completado"
Write-Host "========================================"
Write-Host "  ✓ Frontend desplegado exitosamente"
Write-Host "========================================"
