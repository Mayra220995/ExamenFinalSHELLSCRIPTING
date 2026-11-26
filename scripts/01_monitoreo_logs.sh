#!/usr/bin/env bash
set -u
set -o pipefail

LOG_INTERNO="./logs/monitoreo_scripts.log"

registrar_evento() {
local nivel="$1"
local mensaje="$2"
mkdir -p "$(dirname "$LOG_INTERNO")"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$nivel] $mensaje" | tee -a "$LOG_INTERNO"
}
trap 'registrar_evento "ERROR" "Fallo inesperado en la línea $LINENO."; exit 1' ERR
if [ "$#" -ne 2 ]; then
echo "Uso: $0 <ruta_archivo_log> <archivo_reporte_salida>"
exit 2
fi

ARCHIVO_LOG="$1"
REPORTE_OUT="$2"

if [ ! -f "$ARCHIVO_LOG" ] || [ ! -r "$ARCHIVO_LOG" ]; then
registrar_evento "ERROR" "Archivo '$ARCHIVO_LOG' no existe o no se puede leer."
exit 1
fi

mkdir -p "$(dirname "$REPORTE_OUT")"
PATRON="CRIT|CRITICAL|ERROR|FAIL|FAILED|ALERT|UNAUTHORIZED|DENIED"
TOTAL=$(grep -Eci "$PATRON" "$ARCHIVO_LOG" || true)

{
echo "REPORTE DE MONITOREO DE LOGS - $(date '+%Y-%m-%d %H:%M:%S')"
echo "Archivo: $ARCHIVO_LOG | Eventos detectados: $TOTAL"
echo "------------------------------------------"
grep -Ei "$PATRON" "$ARCHIVO_LOG" | tail -n 20 || echo "Sin coincidencias."
} > "$REPORTE_OUT"

registrar_evento "INFO" "Análisis completado. Coincidencias: $TOTAL."
exit 0
