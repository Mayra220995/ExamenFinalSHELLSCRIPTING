#!/usr/bin/env bash
set -u
set -o pipefail

UMBRAL_DISCO=85

echo "=== VERIFICACIÓN DEL SISTEMA ($(hostname)) ==="
echo "Fecha: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""
echo "[1/3] Uso de disco en raíz (/):"
df -h / | awk 'NR==1 || NR==2 {print $0}'
USO_PCT=$(df / | awk 'NR==2 {gsub("%",""); print $5}')

if [ "$USO_PCT" -ge "$UMBRAL_DISCO" ]; then
echo "ALERTA: Uso de disco (${USO_PCT}%) supera ${UMBRAL_DISCO}%."
else
echo "OK: Uso de disco dentro del rango normal (${USO_PCT}%)."
fi

echo ""
echo "[2/3] Memoria disponible:"
free -h | awk 'NR==1 || NR==2 {print $0}'

echo ""
echo "[3/3] Permisos en ./scripts:"
ls -lh ./scripts/*.sh
