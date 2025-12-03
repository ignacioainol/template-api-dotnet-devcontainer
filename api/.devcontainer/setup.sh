#!/bin/bash
set -e

PROJECT_NAME="src"

echo "📌 Ejecutando setup..."

if [ ! -d "$PROJECT_NAME" ]; then
    echo "📌 Creando proyecto Web API .NET 8..."
    dotnet new webapi -n $PROJECT_NAME --framework net8.0 --no-https
else
    echo "📁 Proyecto ya existe, no se crea uno nuevo."
fi

echo "📦 Instalando System.Data.Odbc..."
dotnet add $PROJECT_NAME package System.Data.Odbc

echo "✅ Setup completo."