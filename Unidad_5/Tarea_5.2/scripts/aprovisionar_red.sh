#!/usr/bin/env bash
# Script de aprovisionamiento y pruebas de red - Tarea 5.2
set -euo pipefail

echo "[1/4] Instalando utilidades de diagnostico de red..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y traceroute net-tools curl iputils-ping

echo "[2/4] Verificando interfaces configuradas:"
ip -br a

echo "[3/4] Creando archivo de prueba en carpeta compartida..."
mkdir -p /mnt/compartida_vb
echo "Validacion anfitrion-huesped generada el $(date)" > /mnt/compartida_vb/validacion_linux.txt || true

echo "[4/4] Ejecutando pruebas de conectividad y aislamiento..."
echo "-> Ping hacia ubunuserv por Bridged (192.168.1.190):"
ping -c 2 192.168.1.190 || echo "Sin respuesta en Bridged (verificar VMware encendido)"

echo "-> Prueba de aislamiento hacia Host-Only de VMware (192.168.50.10) [Debe fallar]:"
if ping -c 2 -W 2 192.168.50.10; then
  echo "ADVERTENCIA: Se alcanzo 192.168.50.10"
else
  echo "OK: Segmento Host-Only 192.168.50.0/24 aislado correctamente."
fi
