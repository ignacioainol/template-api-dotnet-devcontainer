FROM mcr.microsoft.com/dotnet/sdk:8.0

# Dependencias comunes
RUN apt-get update && apt-get install -y \
    curl wget unzip unixodbc unixodbc-dev libpq5 \
    wkhtmltopdf xvfb libssl3 libgssapi-krb5-2 \
    libxml2 && \
    rm -rf /var/lib/apt/lists/*

# ===== DRIVER IBM i Access (AS/400) =====
RUN wget https://public.dhe.ibm.com/software/ibmi/products/odbc/debs/dists/1.1.0/ibmi-acs-1.1.0.list -O /etc/apt/sources.list.d/ibmi-acs-1.1.0.list \
    && apt-get update \
    && apt-get install -y ibm-iaccess \
    && rm -rf /var/lib/apt/lists/*

RUN echo "[IBM i Access ODBC Driver]" > /etc/odbcinst.ini \
    && echo "Description=IBM i Access ODBC Driver" >> /etc/odbcinst.ini \
    && echo "Driver=/opt/ibm/iaccess/lib64/libcwbodbc.so" >> /etc/odbcinst.ini \
    && echo "Setup=/opt/ibm/iaccess/lib64/libcwbodbc.so" >> /etc/odbcinst.ini
# ===== FIN DRIVER IBM i =====

# ===== DRIVER IBM DB2 (LUW) =====
RUN apt-get update && apt-get install -y wget
COPY v12.1_linuxx64_odbc_cli.tar.gz /tmp/
RUN ls -lh /tmp/v12.1_linuxx64_odbc_cli.tar.gz && \
    mkdir -p /opt/ibm/db2 && \
    tar -xzf /tmp/v12.1_linuxx64_odbc_cli.tar.gz -C /opt/ibm/db2 && \
    rm /tmp/v12.1_linuxx64_odbc_cli.tar.gz && \
    ls -la /opt/ibm/db2/ && \
    echo "[IBM DB2 ODBC DRIVER]" >> /etc/odbcinst.ini && \
    echo "Description=DB2 Driver" >> /etc/odbcinst.ini && \
    echo "Driver=/opt/ibm/db2/odbc_cli/clidriver/lib/libdb2o.so" >> /etc/odbcinst.ini && \
    rm -rf /var/lib/apt/lists/*
# ===== FIN DRIVER IBM DB2 =====

# Usuario vscode para devcontainers
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=$USER_UID

RUN groupadd --gid $USER_GID $USERNAME && \
    useradd --uid $USER_UID --gid $USER_GID -m $USERNAME && \
    apt-get update && apt-get install -y curl git && \
    apt-get clean -y

USER $USERNAME
WORKDIR /workspace

# ===== INSTALAR NGINX =====
USER root

RUN apt-get update && apt-get install -y nginx && \
    rm -rf /var/lib/apt/lists/*

# Copiar configuración de NGINX
COPY nginx.conf /etc/nginx/nginx.conf

# Habilitar puertos 80 y 5000
EXPOSE 80
EXPOSE 5000


