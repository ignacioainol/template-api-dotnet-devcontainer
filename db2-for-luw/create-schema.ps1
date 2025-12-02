$containerName = "db2_persistent"
$schemaName = "TJCFILE"

Write-Host "Esperando que el contenedor arranque..."

$started = $false
for ($i = 1; $i -le 30; $i++) {
    $status = docker ps --filter "name=$containerName" --format "{{.Status}}"
    if ($status -ne "") {
        Write-Host "Contenedor iniciado: $status"
        $started = $true
        break
    }
    Start-Sleep -Seconds 2
}

if (-not $started) {
    Write-Host "El contenedor no inicio."
    exit 1
}

Write-Host "Esperando 20 segundos para que DB2 termine de iniciar..."
Start-Sleep -Seconds 20

Write-Host "Creando schema $schemaName ..."
$cmd = "db2 connect to testdb; db2 CREATE SCHEMA $schemaName"
docker exec -i $containerName bash -c "su - db2inst1 -c '$cmd'"

Write-Host "Proceso finalizado."
