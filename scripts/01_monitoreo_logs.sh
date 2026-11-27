#!/usr/bin/env bash
# ==============================================================================
# Script: 01_monitoreo_logs.sh
# Descripción: Analiza un archivo de log buscando eventos ERROR y CRITICAL,
#              valida permisos/rutas y genera un reporte estructurado.
# Uso: scripts/01_monitoreo_logs.sh <ruta_archivo_log> <archivo_reporte_salida>
# ==============================================================================
set -euo pipefail

log_info()  { echo "[$(date '+%Y-%m-%d %H:%M:%S')] [INFO]  $*"; }
log_error() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] [ERROR] $*" >&2; }

# 1. Validación estricta de parámetros obligatorios
if [[ $# -ne 2 ]]; then
    echo "Uso: $0 <ruta_archivo_log> <archivo_reporte_salida>"
    exit 1
fi

LOG_FILE="$1"
REPORT_FILE="$2"
REPORT_DIR="$(dirname "$REPORT_FILE")"

# 2. Validación de existencia y lectura del archivo de log
if [[ ! -f "$LOG_FILE" ]]; then
    log_error "El archivo de log no existe o no es un archivo regular: $LOG_FILE"
    exit 2
fi

if [[ ! -r "$LOG_FILE" ]]; then
    log_error "No tiene permisos de lectura sobre el archivo: $LOG_FILE"
    exit 2
fi

# 3. Preparación y validación del directorio de destino del reporte
if ! mkdir -p "$REPORT_DIR" 2>/dev/null; then
    log_error "No se pudo crear el directorio de salida: $REPORT_DIR"
    exit 3
fi

if [[ ! -w "$REPORT_DIR" ]]; then
    log_error "No tiene permisos de escritura en el directorio: $REPORT_DIR"
    exit 3
fi

# 4. Filtrado de eventos críticos y generación del reporte
log_info "Iniciando análisis de logs en: $LOG_FILE"
TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S')"
HALLAZGOS="$(grep -E '\b(ERROR|CRITICAL)\b' "$LOG_FILE" || true)"

if [[ -z "$HALLAZGOS" ]]; then
    TOTAL_EVENTOS=0
else
    TOTAL_EVENTOS="$(printf '%s\n' "$HALLAZGOS" | wc -l | tr -d ' ')"
fi

{
    echo "REPORTE DE MONITOREO DE LOGS - $TIMESTAMP"
    echo "Archivo: $LOG_FILE | Eventos detectados: $TOTAL_EVENTOS"
    echo "------------------------------------------------"
    if [[ "$TOTAL_EVENTOS" -gt 0 ]]; then
        printf '%s\n' "$HALLAZGOS"
    else
        echo "Sin eventos ERROR o CRITICAL registrados."
    fi
} > "$REPORT_FILE"

log_info "Reporte generado exitosamente en '$REPORT_FILE' ($TOTAL_EVENTOS eventos detectados)."
exit 0
