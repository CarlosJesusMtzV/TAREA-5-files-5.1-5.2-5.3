#!/usr/bin/env bash
# Simula un fallo critico de configuracion en Apache para probar
# la restauracion en caliente del snapshot 'Produccion_Estable_U5'.
set -u

CONF="/etc/apache2/sites-available/empresa.local.conf"

if [ ! -f "$CONF" ]; then
  echo "No se encontro $CONF. Verifica el nombre de tu VirtualHost."
  exit 1
fi

echo "[1/3] Inyectando directiva invalida en $CONF..."
echo "DirectivaInvalida_FalloSimulado" | tee -a "$CONF" > /dev/null

echo "[2/3] Reiniciando apache2 para provocar caida controlada..."
systemctl restart apache2 || true

echo "[3/3] Verificando estado del servicio y respuesta HTTPS:"
systemctl is-active apache2 || true
curl -kI https://www.empresa.local || echo "Fallo confirmado: Servicio HTTPS inaccesible. Procede a restaurar el snapshot 'Produccion_Estable_U5'."
