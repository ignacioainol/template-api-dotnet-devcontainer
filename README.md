# 🚀 .NET API + DB2 for LUW – Entorno Local con Docker

Este proyecto proporciona un entorno completo de desarrollo con:

- ✅ Instancia persistente de IBM DB2 for LUW usando Docker
- ✅ API .NET 8 con devcontainer pre-configurado
- ✅ NGINX como reverse proxy
- ✅ Conexión automática entre la API y DB2
- ✅ Endpoints CRUD para gestión de productos

---

## 📦 1. Requisitos previos

- Docker Desktop instalado
- Visual Studio Code con extensión **Dev Containers**
- PowerShell (Windows)
- Git (opcional)

---

## 🗂️ 2. Estructura del proyecto

```
template-api-and-db2-docker/
├── db2-for-luw/
│   ├── docker-compose.yml
│   ├── entrypoint.sh
│   ├── create-schema.ps1
│   └── README.md
│
└── api/
    ├── .devcontainer/
    │   ├── devcontainer.json
    │   ├── Dockerfile
    │   ├── setup.sh
    │   ├── start.sh
    │   └── nginx.conf
    └── src/
        └── (proyecto .NET generado automáticamente)
```

---

## 🏗️ 3. Paso 1: Levantar DB2

### 3.1 Crear el contenedor DB2

Abre PowerShell y navega a la carpeta del proyecto:

```powershell
cd .\db2-for-luw\
```

Ejecuta el contenedor:

```powershell
docker compose up -d
```

Esto:

- ✅ Crea un contenedor DB2 persistente llamado `db2_persistent`
- ✅ Monta un volumen permanente `db2-for-luw_db2data`
- ✅ Inicializa DB2 y crea la base de datos `TESTDB`
- ✅ Crea la red `db2_net` para comunicación con la API

### 3.2 Esperar a que DB2 esté listo

La inicialización puede tomar entre **30 a 120 segundos**. Verifica el estado:

```powershell
docker logs -f db2_persistent
```

Cuando veas:

```
DB2START processing was successful.
TESTDB ACTIVATED
```

DB2 está listo para usarse.

### 3.3 Crear el schema y tabla de productos

Ejecuta el script de inicialización:

```powershell
.\create-schema.ps1
```

Este script crea:

- ✅ Schema `TESTSCHEMA`
- ✅ Tabla `PRODUCTS` con los campos:
  - `ID` (INT, PRIMARY KEY)
  - `NAME` (VARCHAR)
  - `DESCRIPTION` (VARCHAR, opcional)
  - `PRICE` (DECIMAL)
  - `STOCK` (INT)
  - `CREATED_DATE` (DATE)

---

## 🚀 4. Paso 2: Levantar la API .NET

### 4.1 Abrir el proyecto en VS Code

```powershell
cd ..\api
code .
```

### 4.2 Abrir en Dev Container

1. VS Code te preguntará: **"Reopen in Container"** → Click en **"Reopen in Container"**
2. Espera a que el contenedor se construya (primera vez puede tomar 3-5 minutos)
3. El devcontainer ejecutará automáticamente:
   - ✅ `setup.sh` → Crea el proyecto .NET y configura la conexión a DB2
   - ✅ `start.sh` → Inicia NGINX (puerto 80) y la API (puerto 5000)

### 4.3 Verificar que todo funciona

Abre tu navegador en:

- **Swagger UI**: http://localhost/swagger
- **API directa**: http://localhost:5000/products

---

## 📡 5. Endpoints disponibles

### 🔹 GET `/products`

Obtiene todos los productos de la base de datos.

**Ejemplo:**

```bash
curl http://localhost/products
```

**Respuesta:**

```json
[
  {
    "ID": 1,
    "NAME": "Laptop Dell",
    "DESCRIPTION": "Laptop de alta gama",
    "PRICE": 1299.99,
    "STOCK": 10,
    "CREATED_DATE": "2025-12-05"
  }
]
```

---

### 🔹 GET `/products/{id}`

Obtiene un producto específico por su ID.

**Ejemplo:**

```bash
curl http://localhost/products/1
```

---

### 🔹 POST `/products`

Crea un nuevo producto en la base de datos.

**Body (JSON):**

```json
{
  "name": "Teclado Mecánico",
  "description": "RGB con switches azules",
  "price": 89.99,
  "stock": 25
}
```

**Ejemplo con cURL:**

```bash
curl -X POST http://localhost/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Mouse Logitech",
    "description": "Mouse inalámbrico",
    "price": 29.99,
    "stock": 50
  }'
```

**Respuesta:**

```json
{
  "message": "Producto creado exitosamente",
  "id": 2,
  "name": "Mouse Logitech",
  "price": 29.99
}
```

---

## 🔧 6. Arquitectura del sistema

```
┌─────────────────┐
│   Usuario       │
└────────┬────────┘
         │
         │ HTTP (puerto 80)
         ▼
┌─────────────────┐
│     NGINX       │  ← Reverse Proxy
│  (puerto 80)    │
└────────┬────────┘
         │
         │ proxy_pass
         ▼
┌─────────────────┐
│   .NET API      │  ← Web API
│  (puerto 5000)  │
└────────┬────────┘
         │
         │ ODBC Connection
         ▼
┌─────────────────┐
│   DB2 LUW       │  ← Base de datos
│  (puerto 50000) │
└─────────────────┘
```

---

## 🛠️ 7. Comandos útiles

### DB2

```powershell
# Ver logs de DB2
docker logs -f db2_persistent

# Conectarse al contenedor DB2
docker exec -it db2_persistent bash

# Ejecutar SQL directamente
docker exec -it db2_persistent su - db2inst1 -c "db2 connect to TESTDB && db2 'SELECT * FROM TESTSCHEMA.PRODUCTS'"
```

### API

```bash
# Ver logs del devcontainer
# (dentro de VS Code, ve a la terminal integrada)

# Reiniciar NGINX
nginx -s reload

# Reiniciar la API
# Ctrl+C en la terminal y ejecutar:
dotnet run --project src --urls=http://0.0.0.0:5000
```

---

## ♻️ 8. Reiniciar o eliminar el entorno

### Detener todo

```powershell
# Detener DB2
cd db2-for-luw
docker compose down

# Detener devcontainer
# En VS Code: Command Palette (Ctrl+Shift+P) → "Dev Containers: Reopen Folder Locally"
```

### Eliminar volúmenes (partir desde cero)

```powershell
# Eliminar datos de DB2 (CUIDADO: se pierden todos los datos)
docker volume rm db2-for-luw_db2data

# Reconstruir devcontainer desde cero
# En VS Code: Command Palette → "Dev Containers: Rebuild Container"
```

---

## ✅ 9. Estado final

Después de completar todos los pasos, tendrás:

- ✅ Base de datos DB2 persistente con `TESTDB`
- ✅ Schema `TESTSCHEMA` con tabla `PRODUCTS`
- ✅ API .NET 8 con endpoints CRUD funcionales
- ✅ NGINX configurado como reverse proxy
- ✅ Swagger UI para probar los endpoints
- ✅ Conexión automática entre API y DB2 via ODBC

---

## 🎯 10. Próximos pasos

- Agregar endpoints PUT y DELETE
- Implementar validaciones de datos
- Agregar manejo de transacciones
- Configurar logging estructurado
- Agregar tests unitarios e integración

---

## 📞 Soporte

Si encuentras problemas:

1. Verifica que DB2 esté corriendo: `docker ps`
2. Revisa los logs: `docker logs db2_persistent`
3. Verifica la red: `docker network ls | grep db2_net`
4. Asegúrate que el devcontainer esté conectado a `db2_net`

---

**¡Feliz desarrollo! 🚀**
