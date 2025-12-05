#!/bin/bash
set -e

# Navegar al directorio correcto
cd "$(dirname "$0")/.."

echo "🚀 Iniciando NGINX..."
nginx -g 'daemon off;' &

echo "🚀 Esperando a que la API esté lista..."
sleep 3

echo "🚀 Iniciando .NET API..."
dotnet run --project src --urls=http://0.0.0.0:5000 &

# Mantener el contenedor corriendo
wait -n
exit $?