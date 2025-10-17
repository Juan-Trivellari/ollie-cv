#!/bin/bash
# Script de despliegue para Ollie CV en EC2
# Uso: bash deploy.sh

set -e  # Salir si hay error

echo "=========================================="
echo "Despliegue Ollie CV en EC2"
echo "=========================================="

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 1. Actualizar sistema
echo -e "${YELLOW}[1/8] Actualizando sistema...${NC}"
sudo yum update -y > /dev/null 2>&1

# 2. Instalar dependencias
echo -e "${YELLOW}[2/8] Instalando dependencias (Git, Node.js, npm, Nginx)...${NC}"
sudo yum install -y git nodejs npm nginx > /dev/null 2>&1

# 3. Crear directorio
echo -e "${YELLOW}[3/8] Creando directorio de aplicación...${NC}"
sudo mkdir -p /var/www/ollie
sudo chown ec2-user:ec2-user /var/www/ollie

# 4. Clonar repositorio
echo -e "${YELLOW}[4/8] Clonando repositorio...${NC}"
cd /var/www/ollie
if [ -d ".git" ]; then
    echo "Repositorio ya existe, haciendo pull..."
    git pull origin main
else
    echo "Clonando nuevo repositorio..."
    read -p "Ingresa la URL del repositorio: " REPO_URL
    git clone "$REPO_URL" .
fi

# 5. Instalar dependencias npm
echo -e "${YELLOW}[5/8] Instalando dependencias npm...${NC}"
npm install --legacy-peer-deps > /dev/null 2>&1

# 6. Compilar SCSS
echo -e "${YELLOW}[6/8] Compilando SCSS...${NC}"
npm run build > /dev/null 2>&1

# 7. Configurar Nginx
echo -e "${YELLOW}[7/8] Configurando Nginx...${NC}"
sudo tee /etc/nginx/conf.d/ollie.conf > /dev/null << 'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    
    server_name _;
    root /var/www/ollie/public_html;
    index index.html;
    
    # Logging
    access_log /var/log/nginx/ollie_access.log;
    error_log /var/log/nginx/ollie_error.log;
    
    # Gzip compression
    gzip on;
    gzip_types text/plain text/css text/javascript application/javascript;
    
    location / {
        try_files $uri $uri/ =404;
    }
    
    # Caché para archivos estáticos
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
}
EOF

# Eliminar configuración default
sudo rm -f /etc/nginx/conf.d/default.conf

# 8. Iniciar Nginx
echo -e "${YELLOW}[8/8] Iniciando Nginx...${NC}"
sudo chown -R nginx:nginx /var/www/ollie
sudo systemctl start nginx
sudo systemctl enable nginx
sudo systemctl restart nginx

# Obtener información
IP=$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)
HOSTNAME=$(curl -s http://169.254.169.254/latest/meta-data/public-hostname)

echo ""
echo -e "${GREEN}=========================================="
echo "✓ Despliegue completado exitosamente"
echo "==========================================${NC}"
echo ""
echo -e "${GREEN}Acceso a la aplicación:${NC}"
echo "  • IP pública: http://${IP}"
echo "  • DNS público: http://${HOSTNAME}"
echo ""
echo -e "${YELLOW}Comandos útiles:${NC}"
echo "  • Ver logs: sudo tail -f /var/log/nginx/ollie_error.log"
echo "  • Estado Nginx: sudo systemctl status nginx"
echo "  • Actualizar código: cd /var/www/ollie && git pull && npm install && npm run build"
echo ""
