# 🚀 DB2 for LUW – Entorno Local con Docker

### Este proyecto permite levantar una instancia persistente de IBM DB2 for LUW usando Docker, junto con un script automatizado para crear el schema inicial requerido por la aplicación.

## 📦 1. Requisitos previos

Docker Desktop instalado

PowerShell (Windows)

Git (opcional)

## 🏗️ 2. Crear el contenedor DB2

Abre una terminal en Windows (PowerShell).

Navega a la carpeta del proyecto:

cd .\db2-for-luw\

Ejecuta el contenedor:

docker compose up -d

Esto:

Crea un contenedor DB2 persistente

Monta un volumen permanente llamado db2-for-luw_db2data

Ejecuta el entrypoint que inicializa DB2 y crea la base de datos TESTDB

## 🕒 3. Esperar a que DB2 esté listo

La inicialización de DB2 puede tomar entre 30 a 120 segundos, dependiendo del equipo.

Puedes verificar el estado con:

docker logs -f db2_persistent

Cuando veas algo como:

DB2START processing was successful.
TESTDB ACTIVATED

ya puedes continuar.

## 🗂️ 4. Crear el schema inicial

Después de que el contenedor esté completamente operativo, ejecuta el script:

.\create-schema.ps1

Este script:

Espera a que DB2 esté 100% listo

Ingresa al contenedor

Crea el schema TJCFILE si no existe

Muestra un mensaje de éxito o error

# 📚 5. Estructura del proyecto

```
template-api-and-db2-docker
    db2-for-luw/
    │
    ├── docker-compose.yml
    ├── entrypoint.sh
    ├── create-schema.ps1
    └── README.md
```

♻️ 6. Reiniciar o eliminar el entorno (opcional)
Detener el contenedor
docker compose down

Eliminar el volumen persistente (partir desde cero)
docker volume rm db2-for-luw_db2data

## ✅ Estado final

Una vez que completes los pasos anteriores, tendrás:

Una base de datos DB2 persistente con TESTDB

Un schema inicial llamado TJCFILE

El entorno listo para conectar tu API o aplicación
