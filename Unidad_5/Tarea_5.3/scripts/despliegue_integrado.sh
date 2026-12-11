#!/usr/bin/env bash
# Script maestro IaC - Despliegue de pila integrada (Tarea 5.3)
# Servicios: DHCP, DNS BIND9, Apache HTTPS + PHP, MariaDB, vsftpd/SFTP, Postfix/Dovecot
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

echo "=== [1/5] Actualizando repositorios e instalando paquetes base ==="
apt-get update -y
apt-get install -y \
  isc-dhcp-server bind9 bind9utils dnsutils \
  apache2 php libapache2-mod-php php-mysql openssl \
  mariadb-server vsftpd openssh-server \
  postfix dovecot-imapd dovecot-pop3d \
  open-vm-tools traceroute curl

echo "=== [2/5] Configurando sitio HTTPS www.empresa.local ==="
mkdir -p /var/www/empresa.local /etc/apache2/ssl
if [ ! -f /etc/apache2/ssl/empresa.local.crt ]; then
  openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/apache2/ssl/empresa.local.key \
    -out /etc/apache2/ssl/empresa.local.crt \
    -subj "/C=MX/ST=Coahuila/L=Monclova/O=EmpresaLocal/CN=www.empresa.local"
fi

cat << 'EOF' > /var/www/empresa.local/index.php
<?php
echo "<h1>Portal Corporativo empresa.local (HTTPS)</h1>";
echo "<p>Servidor: " . gethostname() . " | Fecha: " . date("Y-m-d H:i:s") . "</p>";
?>
EOF

cat << 'EOF' > /etc/apache2/sites-available/empresa.local.conf
<VirtualHost *:443>
    ServerName www.empresa.local
    DocumentRoot /var/www/empresa.local
    SSLEngine on
    SSLCertificateFile /etc/apache2/ssl/empresa.local.crt
    SSLCertificateKeyFile /etc/apache2/ssl/empresa.local.key
</VirtualHost>
EOF

a2enmod ssl
a2ensite empresa.local.conf
systemctl reload apache2

echo "=== [3/5] Verificando base de datos MariaDB ==="
systemctl enable --now mariadb
mysql -e "CREATE DATABASE IF NOT EXISTS empresa_db;"

echo "=== [4/5] Habilitando servicios de red y almacenamiento ==="
systemctl enable --now named vsftpd ssh postfix dovecot || true

echo "=== [5/5] Despliegue base finalizado ==="
