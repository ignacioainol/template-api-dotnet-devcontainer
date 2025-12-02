#!/bin/bash
set -e

echo '⏳ Verificando entorno DB2...'

 # Limpiar archivos problemáticos de intentos anteriores
if [ -f /database/config/db2inst1/sqllib/adm/fencedid ]; then
    echo '🧹 Limpiando archivos de configuración corruptos...';
    rm -f /database/config/db2inst1/sqllib/adm/fencedid;
    rm -f /database/config/db2inst1/sqllib/adm/dasid;
fi;

# Verificar si es primera ejecución
if [ ! -f /database/.db2_initialized ]; then
    echo '🆕 Primera inicialización detectada';
    
    # Ejecutar setup inicial de DB2
    /var/db2_setup/lib/setup_db2_instance.sh;
    
    # Corregir permisos del archivo fencedid después de la creación
    if [ -f /database/config/db2inst1/sqllib/adm/fencedid ]; then
    echo '🔧 Corrigiendo permisos de fencedid...';
    chown root:db2iadm1 /database/config/db2inst1/sqllib/adm/fencedid;
    chmod 644 /database/config/db2inst1/sqllib/adm/fencedid;
    fi;
    
    # Marcar como inicializado
    touch /database/.db2_initialized;
    echo '✅ Inicialización completada';
else
    echo '♻️ Reinicio detectado - validando archivos';
    
    # Corregir permisos en reinicios
    if [ -f /database/config/db2inst1/sqllib/adm/fencedid ]; then
    echo '🔧 Corrigiendo permisos de fencedid en reinicio...';
    chown root:db2iadm1 /database/config/db2inst1/sqllib/adm/fencedid;
    chmod 644 /database/config/db2inst1/sqllib/adm/fencedid;
    fi;
fi;

# Corregir permisos generales
echo '🔧 Corrigiendo permisos de /database...';
chown -R db2inst1:db2iadm1 /database 2>/dev/null || true;
chmod -R 755 /database 2>/dev/null || true;

# Corregir permisos de sqllib si existe
if [ -d /database/config/db2inst1/sqllib ]; then
    echo '🔐 Ajustando permisos de sqllib...';
    chown -R db2inst1:db2iadm1 /database/config/db2inst1/sqllib;
    find /database/config/db2inst1/sqllib -type d -exec chmod 755 {} \\; 2>/dev/null || true;
    find /database/config/db2inst1/sqllib -type f -exec chmod 644 {} \\; 2>/dev/null || true;
fi;

# Permisos especiales para carpeta security
if [ -d /database/config/db2inst1/sqllib/security ]; then
    echo '🔒 Aplicando permisos restrictivos a security...';
    chmod 700 /database/config/db2inst1/sqllib/security;
    find /database/config/db2inst1/sqllib/security -type f -exec chmod 600 {} \\; 2>/dev/null || true;
fi;

# Iniciar DB2
echo '🚀 Iniciando DB2...';
su - db2inst1 -c 'db2start' 2>&1 | grep -v 'SQL1026N' || true;

# Esperar a que DB2 esté listo
echo '⏳ Esperando a que DB2 esté listo...';
for i in {1..30}; do
    if su - db2inst1 -c 'db2 get instance' >/dev/null 2>&1; then
    echo '✅ DB2 está listo';
    break;
    fi;
    echo \"Intento \$i/30...\";
    sleep 2;
done;

# Verificar/crear base de datos
if ! su - db2inst1 -c 'db2 list db directory' | grep -q TESTDB; then
    echo '📦 Creando base de datos TESTDB...';
    su - db2inst1 -c 'db2 create database TESTDB using codeset UTF-8 territory US';
    su - db2inst1 -c 'db2 activate database TESTDB';
else
    echo '✓ Base de datos TESTDB ya existe';
fi;

echo '🎉 DB2 completamente operativo';
tail -f /dev/null