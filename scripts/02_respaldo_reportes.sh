#!/usr/bin/env bash
# ==============================================================================
# Script: 02_respaldo_reportes.sh
# Descripción: Empaqueta y comprime un directorio origen en formato .tar.gz con
#              marca de tiempo y verifica su integridad antes de confirmar.
# Uso: scripts/02_respaldo_reportes.sh <directorio_origen> <directorio_destino_backup>
# ==============================================================================
set -euo pipefail

log_info()  { echo "[$(date '+%Y-%m-%d %H:%M:%S')] [INFO]  $*"; }
log_warn()  { echo "[$(date '+%Y-%m-%d %H:%M:%S')] [WARN]  $*"; }
log_error() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] [ERROR] $*" >&2; }

# 1. Validación estricta de argumentos obligatorios
if [[ $# -ne 2 ]]; then
    echo "Uso: $0 <directorio_origen> <directorio_destino_backup>"
    exit 1
fi

ORIGEN="$1"
DESTINO="$2"

# 2. Validación del directorio origen
if [[ ! -d "$ORIGEN" ]]; then
    log_error "El directorio origen no existe: $ORIGEN"
    exit 2
fi

if [[ ! -r "$ORIGEN" ]]; then
    log_error "Sin permisos de lectura sobre el directorio origen: $ORIGEN"
    exit 2
fi

if [[ -z "$(ls -A "$ORIGEN")" ]]; then
    log_warn "El directorio origen '$ORIGEN' está vacío. Se generará un respaldo vacío."
fi

# 3. Creación y validación del directorio destino
if ! mkdir -p "$DESTINO" 2>/dev/null; then
    log_error "No se pudo crear el directorio destino: $DESTINO"
    exit 3
fi

if [[ ! -w "$DESTINO" ]]; then
    log_error "Sin permisos de escritura en el directorio destino: $DESTINO"
    exit 3
fi

# 4. Generación del archivo comprimido .tar.gz con marca de tiempo
FECHA="$(date '+%Y%m%d_%H%M%S')"
ARCHIVO_BACKUP="${DESTINO%/}/backup_${FECHA}.tar.gz"

log_info "Iniciando respaldo de '$ORIGEN' hacia '$ARCHIVO_BACKUP'..."
tar -czf "$ARCHIVO_BACKUP" -C "$(dirname "$ORIGEN")" "$(basename "$ORIGEN")"

# 5. Verificación automática de integridad del paquete generado
log_info "Verificando integridad del archivo comprimido..."
if tar -tzf "$ARCHIVO_BACKUP" > /dev/null 2>&1; then
    TAMANO="$(du -h "$ARCHIVO_BACKUP" | cut -f1)"
    log_info "Respaldo verificado con éxito: $ARCHIVO_BACKUP (Tamaño: $TAMANO)"
    exit 0
else
    log_error "Fallo en la verificación de integridad de $ARCHIVO_BACKUP. Eliminando archivo corrupto."
    rm -f "$ARCHIVO_BACKUP"
    exit 4
fi
