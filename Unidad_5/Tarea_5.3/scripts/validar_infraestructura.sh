#!/usr/bin/env bash
# Script de auditoria integral - Proyecto Integrador Tarea 5.3
set -u

echo "============================================================"
echo " AUDITORIA DE INFRAESTRUCTURA VIRTUALIZADA - ubunuserv"
echo " Fecha: $(date)"
echo "============================================================"

echo -e "\n[1] Interfaces de red activas:"
ip -br a

echo -e "\n[2] Estado de servicios esenciales:"
for s in isc-dhcp-server named apache2 mariadb vsftpd ssh postfix dovecot; do
  printf "  %-18s : %s\n" "$s" "$(systemctl is-active "$s" 2>/dev/null || echo 'no-instalado')"
done

echo -e "\n[3] Resolucion DNS interna (empresa.local):"
dig @192.168.50.10 www.empresa.local +short || true

echo -e "\n[4] Respuesta del servidor Web HTTPS:"
curl -kIs https://www.empresa.local | head -n 5 || true

echo -e "\n[5] Bases de datos en MariaDB:"
mysql -e "SHOW DATABASES;" 2>/dev/null || echo "  (Ejecutar con sudo para consultar MariaDB)"

echo -e "\n[6] Almacenamiento compartido (/mnt/hgfs):"
ls -la /mnt/hgfs/Compartida_VMware 2>/dev/null || echo "  (Volumen /mnt/hgfs no montado)"

echo -e "\n[7] Consumo de memoria y disco:"
free -h
df -h /
