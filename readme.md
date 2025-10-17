PROYECTO OLLIE CV - Juan Omar Trivellari Ramírez
=================================================

Contiene TODO lo que necesitas saber para:
1. Correr el proyecto localmente (5 minutos)
2. Subir a GitHub
3. Desplegar en AWS Academy

======================================================

INICIO RÁPIDO (5 MINUTOS):

npm install --legacy-peer-deps
npm start

Abre: http://localhost:3000

======================================================

Para desplegar en AWS, abre GUIA.md y sigue los pasos.

Credits: Template Ollie by Devcrud.com 



# 📘 GUÍA COMPLETA - Proyecto Ollie CV

**Una sola guía para todo lo que necesitas saber.**

---

## 🚀 INICIO RÁPIDO (5 MINUTOS)

### Para correr localmente:

```bash
# 1. Descomprimir ollie-cv.zip
unzip ollie-cv.zip
cd ollie-cv

# 2. Instalar dependencias
npm install --legacy-peer-deps

# 3. Iniciar servidor
npm start

# 4. Abrir navegador
# http://localhost:3000
```

¿Ves el CV? ✅ **Listo.**

---

## 📦 ESTRUCTURA DEL PROYECTO

```
ollie-cv/
├── public_html/                 ← Sitio web
│   ├── index.html              ← Página principal (CV)
│   └── assets/
│       ├── css/ollie.css       ← Estilos compilados
│       ├── js/ollie.js         ← JavaScript
│       ├── scss/               ← Fuente de estilos (edita aquí)
│       ├── imgs/               ← Imágenes
│       └── vendors/            ← Librerías externas
├── package.json                ← Dependencias npm
├── gulpfile.js                 ← Tareas de compilación
├── .gitignore                  ← Archivos ignorados por Git
└── README.md / LICENSE.txt     ← Información del proyecto
```

---

## 🛠️ COMANDOS DISPONIBLES

```bash
npm start                # Inicia servidor local + watch (localhost:3000)
npm run build           # Compila SCSS a CSS
npm run minify-js       # Minifica JavaScript
npm run minify-css      # Minifica CSS
```

---

## ✏️ PERSONALIZAR EL CV

### Cambiar contenido:
Edita `public_html/index.html` directamente. Los cambios se verán en tiempo real.

### Cambiar colores:
Edita `public_html/assets/scss/abstracts/_variables.scss`:

```scss
$primary-color: #667eea;
$secondary-color: #764ba2;
```

Luego ejecuta: `npm run build`

---

## 📤 SUBIR A GITHUB

```bash
git init
git add .
git commit -m "Initial commit: Ollie CV"

# En GitHub, crea nuevo repositorio (sin README)
# Copia la URL HTTPS

git remote add origin https://github.com/TU_USUARIO/ollie-cv.git
git branch -M main
git push -u origin main
```

**Guarda la URL del repositorio, la necesitarás en AWS.**

---

## 🌐 DESPLIEGUE EN AWS ACADEMY

### PARTE 1: Infraestructura (20 minutos)

#### 1. Accede a AWS Academy
- Ir a: https://awsacademy.instructure.com/
- Busca: **ALLv2EN-US-LTI13-129552**
- Click: **Launch**
- **⏱️ IMPORTANTE:** Las credenciales expiran en 4 horas

#### 2. Crea VPC
1. VPC Dashboard → **Create VPC**
2. Nombre: `uady-dev-vpc`
3. CIDR: `10.0.0.0/16`
4. Click: **Create**

#### 3. Habilita DNS
1. Selecciona VPC → **Actions** → **Edit DNS hostnames**
2. Marca ✓ **Enable DNS hostnames**

#### 4. Crea 2 Subnets públicas
**Subnet 1:**
- Nombre: `uady-dev-subnet-1`
- Availability Zone: `us-east-1a`
- CIDR: `10.0.1.0/24`

**Subnet 2:**
- Nombre: `uady-dev-subnet-2`
- Availability Zone: `us-east-1b`
- CIDR: `10.0.2.0/24`

#### 5. Crea Internet Gateway
1. **Create Internet Gateway**
2. Nombre: `uady-dev-igw`
3. **Attach to VPC** → selecciona `uady-dev-vpc`

#### 6. Configura Rutas
1. **Route Tables** → **Create Route Table**
2. Nombre: `uady-dev-public-rt`
3. VPC: `uady-dev-vpc`
4. **Edit Routes** → **Add Route:**
   - Destination: `0.0.0.0/0`
   - Target: `uady-dev-igw`
5. **Subnet Associations** → selecciona ambas subnets

#### 7. Crea Security Group
1. Nombre: `uady-dev-sg`
2. VPC: `uady-dev-vpc`
3. **Inbound Rules:** Agrega estas 3:
   - **SSH:** Puerto 22, Source: `0.0.0.0/0`
   - **HTTP:** Puerto 80, Source: `0.0.0.0/0`
   - **HTTPS:** Puerto 443, Source: `0.0.0.0/0`

#### 8. Crea Key Pair
1. **Create Key Pair**
2. Nombre: `uady-dev-key`
3. Tipo: **RSA**
4. **Descargar y guardar en lugar seguro**

---

### PARTE 2: EC2 Instance (10 minutos)

1. **Launch Instances**
2. Configuración:
   - Nombre: `uady-dev-web`
   - AMI: Amazon Linux 2
   - Tipo: `t3.micro`
   - VPC: `uady-dev-vpc`
   - Subnet: `uady-dev-subnet-1`
   - Auto-assign Public IP: **Enable**
   - Security Group: `uady-dev-sg`
   - Key Pair: `uady-dev-key`
   - Root Volume: 8 GB gp3

3. **Launch Instance**

**Espera a que esté en estado: `running`**

---

### PARTE 3: Despliegue (15 minutos)

#### 1. Conecta por SSH

**En Linux/Mac:**
```bash
chmod 400 uady-dev-key.pem
ssh -i uady-dev-key.pem ec2-user@<IP_PUBLICA>
```

**En Windows PowerShell:**
```powershell
icacls uady-dev-key.pem /inheritance:r /grant:r "$env:username`:`(F`)"
ssh -i uady-dev-key.pem ec2-user@<IP_PUBLICA>
```

**Obtén la IP pública de:** EC2 Console → Instances → Detalles

#### 2. En la instancia EC2, copia y pega esto:

```bash
#!/bin/bash

# Actualizar sistema
sudo yum update -y

# Instalar dependencias
sudo yum install -y git nodejs npm nginx

# Crear directorio
sudo mkdir -p /var/www/ollie
sudo chown ec2-user:ec2-user /var/www/ollie
cd /var/www/ollie

# Clonar repositorio (REEMPLAZA LA URL)
git clone https://github.com/TU_USUARIO/ollie-cv.git .

# Instalar y compilar
npm install --legacy-peer-deps
npm run build

# Configurar Nginx
sudo cat > /etc/nginx/conf.d/ollie.conf << 'EOF'
server {
    listen 80 default_server;
    server_name _;
    root /var/www/ollie/public_html;
    index index.html;
    
    gzip on;
    gzip_types text/plain text/css text/javascript application/javascript;
    
    location / {
        try_files $uri $uri/ =404;
    }
    
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2)$ {
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
}
EOF

# Eliminar config default
sudo rm -f /etc/nginx/conf.d/default.conf

# Cambiar permisos
sudo chown -R nginx:nginx /var/www/ollie

# Iniciar Nginx
sudo systemctl start nginx
sudo systemctl enable nginx
sudo systemctl restart nginx

# Mensaje de éxito
echo "Despliegue completado!"
```

#### 3. Verifica que funciona

```bash
# Ver logs
sudo systemctl status nginx

# Probar localmente
curl http://localhost/
```

---

## ✅ VERIFICACIÓN FINAL

### En tu navegador:

1. **Por IP pública:**
   ```
   http://<IP_PUBLICA>
   ```

2. **Por DNS público:**
   ```
   http://<DNS_PUBLICO>
   ```

**Deberías ver el CV. Si sí, ¡éxito! ✅**

---

## 🔍 OBTENER IP Y DNS PÚBLICOS

En AWS Console:
1. EC2 Dashboard → Instances
2. Selecciona `uady-dev-web`
3. En **Details**, verás:
   - **Public IPv4 address:** (tu IP)
   - **Public IPv4 DNS:** (tu DNS)

---

## 🐛 SOLUCIÓN DE PROBLEMAS

| Problema | Solución |
|----------|----------|
| **npm install falla** | `npm install --legacy-peer-deps --force` |
| **Puerto 3000 en uso** | Cambia puerto en `gulpfile.js` línea 35 |
| **No conecta SSH** | Verifica: permisos `.pem` (chmod 400), SG puerto 22 |
| **CV no carga en AWS** | `sudo tail -50 /var/log/nginx/error.log` |
| **CSS no se ve** | `npm run build` y `sudo systemctl restart nginx` |
| **Permisos rechazados** | `sudo chown -R nginx:nginx /var/www/ollie` |

---

## 📝 COMANDOS ÚTILES EN EC2

```bash
# Ver estado de Nginx
sudo systemctl status nginx

# Reiniciar Nginx (después de cambios)
sudo systemctl restart nginx

# Ver logs de error
sudo tail -f /var/log/nginx/error.log

# Actualizar código desde GitHub
cd /var/www/ollie
git pull origin main
npm install --legacy-peer-deps
npm run build
sudo systemctl restart nginx
```

---

## ⏱️ TIEMPO ESTIMADO

| Tarea | Tiempo |
|-------|--------|
| Inicio local | 5 min |
| Subir a GitHub | 5 min |
| Infraestructura AWS | 20 min |
| Despliegue EC2 | 15 min |
| Verificación | 5 min |
| **TOTAL** | **~50 min** |

---

## 📋 CHECKLIST RÁPIDO

- [ ] Descomprimiste .zip
- [ ] npm install completó
- [ ] npm start funciona (localhost:3000)
- [ ] Subiste a GitHub
- [ ] Creaste VPC + Subnets + IGW + SG
- [ ] Lanzaste EC2 t3.micro
- [ ] Conectaste por SSH
- [ ] Ejecutaste script de despliegue
- [ ] Accedes por IP pública ✓
- [ ] Accedes por DNS público ✓

---

## 🎯 TECH STACK

- **Frontend:** HTML5, CSS3/SCSS, JavaScript, Bootstrap 4
- **Build:** Gulp 4, gulp-sass 5.1.0, BrowserSync 2.29.3
- **Runtime:** Node.js 20+, npm
- **Server:** Nginx
- **VCS:** Git
- **Cloud:** AWS (EC2, VPC)

---

## 📞 SOPORTE RÁPIDO

**¿Cómo cambio contenido?**
→ Edita `public_html/index.html`

**¿Cómo cambio colores?**
→ Edita `public_html/assets/scss/abstracts/_variables.scss`

**¿Qué significa legacy-peer-deps?**
→ Permite versiones antiguas de librerías (necesario para Bootstrap 4.3.1)

**¿Puedo desplegar en otro lugar?**
→ Sí, cualquier servidor con Node.js y Nginx

**¿El sitio funciona en móvil?**
→ Sí, es 100% responsivo

---

## 🎉 LISTO

Eso es todo lo que necesitas. Sigue paso a paso y funcionará.

**¿Preguntas?** Revisa la tabla de "Solución de Problemas" arriba.

**Última actualización:** Octubre 16, 2025
