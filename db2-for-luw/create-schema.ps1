$containerName = "db2_persistent"

# Carpeta donde está este script
$root = $PSScriptRoot

# Archivos SQL (rutas absolutas)
$createSql = Join-Path $root "sql\create_tables.sql"
$insertSql = Join-Path $root "sql\insert_products.sql"

Write-Host "Usando rutas SQL:" -ForegroundColor Cyan
Write-Host "  $createSql"
Write-Host "  $insertSql"

# Validar que existen
if (!(Test-Path $createSql)) { Write-Host "ERROR: No existe $createSql" -ForegroundColor Red; exit 1 }
if (!(Test-Path $insertSql)) { Write-Host "ERROR: No existe $insertSql" -ForegroundColor Red; exit 1 }

Write-Host "Esperando que el contenedor arranque..." -ForegroundColor Cyan
$started = $false
for ($i = 1; $i -le 30; $i++) {
    $status = docker ps --filter "name=$containerName" --format "{{.Status}}"
    if ($status -ne "") {
        Write-Host "Contenedor iniciado: $status" -ForegroundColor Green
        $started = $true
        break
    }
    Start-Sleep -Seconds 2
}

if (-not $started) {
    Write-Host "El contenedor no inició." -ForegroundColor Red
    exit 1
}

Write-Host "Esperando que DB2 termine de iniciar..." -ForegroundColor Cyan
Start-Sleep -Seconds 20

# Copiar SQL al contenedor
Write-Host "Copiando scripts SQL..." -ForegroundColor Yellow
docker cp $createSql "$($containerName):/tmp/create_tables.sql"
docker cp $insertSql "$($containerName):/tmp/insert_products.sql"

# Ejecutar SQL dentro del contenedor
Write-Host "Ejecutando creación de tablas..." -ForegroundColor Yellow
docker exec -i $containerName bash -c "su - db2inst1 -c 'db2 -tvf /tmp/create_tables.sql'"

Write-Host "Insertando datos iniciales..." -ForegroundColor Yellow
docker exec -i $containerName bash -c "su - db2inst1 -c 'db2 -tvf /tmp/insert_products.sql'"

# Verificar datos
Write-Host "`nVerificando datos..." -ForegroundColor Yellow
docker exec -i $containerName bash -c "su - db2inst1 -c 'db2 connect to testdb; db2 \"SELECT ID, NAME, PRICE FROM TESTSCHEMA.PRODUCTS\"; db2 terminate'"

Write-Host "`nListo. Todo ejecutado con éxito." -ForegroundColor Green
