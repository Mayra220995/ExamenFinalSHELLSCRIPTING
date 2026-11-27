#!/usr/bin/env bash
# ==============================================================================
# Script: 03_verificacion_entorno.sh
# Descripción: Audita el uso de disco en raíz (/), memoria disponible y
#              permisos de ejecución de los scripts operativos en ./scripts.
# Uso: scripts/03_verificacion_entorno.sh
# ==============================================================================
set -euo pipefail

if [[ $# -ne 0 ]]; then
    echo "Uso: $0 (no requiere argumentos)" >&2
    exit 1
fi

UMBRAL_WARN=75
UMBRAL_CRIT=90
ESTADO_SALIDA=0

HOST="$(hostname)"
FECHA="$(date '+%Y-%m-%d %H:%M:%S')"

echo "=== VERIFICACIÓN DEL SISTEMA ($HOST) ==="
echo "Fecha: $FECHA"
echo ""

# [1/3] Evaluación del uso de disco en la partición raíz (/)
echo "[1/3] Uso de disco en raíz (/):"
df -h /
USO_DISCO="$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')"

if [[ "$USO_DISCO" -ge "$UMBRAL_CRIT" ]]; then
    echo "CRÍTICO: Uso de disco en raíz al ${USO_DISCO}% (umbral crítico >= ${UMBRAL_CRIT}%)."
    ESTADO_SALIDA=2
elif [[ "$USO_DISCO" -ge "$UMBRAL_WARN" ]]; then
    echo "ADVERTENCIA: Uso de disco en raíz al ${USO_DISCO}% (umbral advertencia >= ${UMBRAL_WARN}%)."
    ESTADO_SALIDA=1
else
    echo "OK: Uso de disco dentro del rango normal (${USO_DISCO}%)."
fi
echo ""

# [2/3] Verificación de memoria disponible
echo "[2/3] Memoria disponible:"
free -h
MEM_DISP_MB="$(free -m | awk '/^Mem:/ {print $7}')"
if [[ "$MEM_DISP_MB" -lt 200 ]]; then
    echo "ADVERTENCIA: Memoria disponible baja (${MEM_DISP_MB} MiB)."
    [[ "$ESTADO_SALIDA" -eq 0 ]] && ESTADO_SALIDA=1
fi
echo ""

# [3/3] Verificación de permisos de ejecución en ./scripts
echo "[3/3] Permisos en ./scripts:"
if [[ -d "./scripts" ]]; then
    ls -lh ./scripts/*.sh
    for script in ./scripts/*.sh; do
        if [[ ! -x "$script" ]]; then
            echo "ALERTA: El archivo '$script' no tiene permisos de ejecución (+x)."
            ESTADO_SALIDA=1
        fi
    done
else
    echo "ERROR: No se encontró el directorio ./scripts en la ruta actual ($(pwd))."
    ESTADO_SALIDA=1
fi

exit "$ESTADO_SALIDA"
