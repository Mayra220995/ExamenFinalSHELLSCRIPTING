#!/usr/bin/env bash
set -u
set -o pipefail

LOG_RESPALDO="./logs/respaldo_scripts.log"

registrar_respaldo() {
local nivel="$1"
local mensaje="$2"
mkdir -p "$(dirname "$LOG_RESPALDO")"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$nivel] $mensaje" | tee -a "$LOG_RESPALDO"
}

trap 'registrar_respaldo "ERROR" "Fallo en línea $LINENO durante el respaldo."; exit 1' ERR

if [ "$#" -ne 2 ]; then
echo "Uso: $0 <directorio_origen> <directorio_destino_backup>"
exit 2
fi

ORIGEN="$1"
DESTINO="$2"

if [ ! -d "$ORIGEN" ]; then
registrar_respaldo "ERROR" "El directorio origen '$ORIGEN' no existe."
exit 1
fi

if [ ! -d "$ORIGEN" ]; then
registrar_respaldo "ERROR" "El directorio origen '$ORIGEN' no existe."
exit 0
fi

mkdir -p "$DESTINO"
FECHA_TAG="$(date '+%Y%m%d_%H%M%S')"
RUTA_BACKUP="${DESTINO}/backup_${FECHA_TAG}.tar.gz"

tar -czf "$RUTA_BACKUP" -C "$(dirname "$ORIGEN")" "$(basename "$ORIGEN")"
tar -tzf "$RUTA_BACKUP" > /dev/null

registrar_respaldo "INFO" "Respaldo creado y verificado: $RUTA_BACKUP"
exit 0
