# Automatización de Tareas Operativas en Linux mediante Bash

Proyecto modular de administración y ciberseguridad en **Linux (Ubuntu Server)** desarrollado en **Bash**, orientado a estandarizar el análisis de registros (`logs`), respaldos comprimidos con validación de integridad y auditoría de recursos del sistema con control de versiones en **Git** y **GitHub**.

---

## Objetivos del Proyecto

* **Monitoreo preventivo:** Analizar archivos de registro para detectar eventos `ERROR` y `CRITICAL` y generar reportes estructurados con marca de tiempo.
* **Respaldo confiable:** Generar copias de seguridad comprimidas en formato `.tar.gz` con marca de tiempo y verificación automática de integridad (`tar -tzf`).
* **Control del entorno:** Supervisar el uso de almacenamiento en raíz (`/`), memoria disponible y permisos de ejecución de los scripts operativos.
* **Trazabilidad y control de versiones:** Gestionar el ciclo de vida del código fuente mediante **Git** y **GitHub** con commits descriptivos y etiquetas de versión.

---

## Mejoras Técnicas Implementadas

* **Modo estricto:** Uso de `set -euo pipefail` para evitar fallos silenciosos o propagación de errores en tuberías.
* **Validación de entradas y permisos:** Comprobación explícita de cantidad de parámetros (`$#`), existencia de archivos/directorios (`-f`, `-d`) y permisos de lectura/escritura (`-r`, `-w`).
* **Bitácora estandarizada:** Mensajes con fecha, hora y etiquetas `[INFO]`, `[WARN]` y `[ERROR]` para facilitar la auditoría operativa.
* **Verificación de integridad:** Validación posterior del archivo `.tar.gz` mediante `tar -tzf` antes de confirmar el respaldo.

---

## Estructura del Repositorio

```text
automatizacion-shell-linux/
├── .gitignore
├── README.md
├── logs/
└── scripts/
    ├── 01_monitoreo_logs.sh
    ├── 02_respaldo_reportes.sh
    └── 03_verificacion_entorno.sh
Scripts y Ejemplos de Ejecución
Antes de ejecutar los scripts por primera vez, asigna permisos de ejecución:
chmod +x scripts/*.sh
1. scripts/01_monitoreo_logs.sh
Valida dos argumentos obligatorios (<ruta_archivo_log> y <archivo_reporte_salida>), comprueba que el log exista y sea legible, filtra eventos ERROR y CRITICAL y genera el reporte de salida.
./scripts/01_monitoreo_logs.sh "$HOME/pruebas_datos/app.log" "./logs/reporte_prueba.txt"
cat ./logs/reporte_prueba.txt
2. scripts/02_respaldo_reportes.sh
Valida dos argumentos (<directorio_origen> y <directorio_destino_backup>), crea el destino si no existe, comprime el origen en backup_YYYYMMDD_HHMMSS.tar.gz y verifica su integridad con tar -tzf.
./scripts/02_respaldo_reportes.sh "$HOME/pruebas_datos" "$HOME/backups_prueba"
ls -lh "$HOME/backups_prueba/"
3. scripts/03_verificacion_entorno.sh
Muestra fecha y nombre del host, evalúa el uso de disco en / frente a umbrales (75% advertencia / 90% crítico), revisa la memoria disponible y audita los permisos de los scripts en ./scripts.
./scripts/03_verificacion_entorno.sh
Tabla de Códigos de Salida (Exit Codes)ScriptCódigoSignificado01_monitoreo_logs.sh0Ejecución exitosa y reporte generado.01_monitoreo_logs.sh1Cantidad de argumentos inválida ($# -ne 2).01_monitoreo_logs.sh2El archivo de log no existe o no tiene permiso de lectura.01_monitoreo_logs.sh3No se pudo crear o escribir en el directorio del reporte.02_respaldo_reportes.sh0Respaldo creado y verificado con tar -tzf.02_respaldo_reportes.sh1Cantidad de argumentos inválida ($# -ne 2).02_respaldo_reportes.sh2El directorio origen no existe o no es legible.02_respaldo_reportes.sh3No se pudo crear o escribir en el directorio destino.02_respaldo_reportes.sh4Falló la verificación de integridad del archivo .tar.gz.03_verificacion_entorno.sh0Estado normal (disco y recursos dentro de parámetros).03_verificacion_entorno.sh1Advertencia (uso de disco >= 75%, memoria baja o script sin +x).03_verificacion_entorno.sh2Estado crítico (uso de disco en / >= 90%).
Flujo de Trabajo con Git y GitHub
git status
git add .gitignore README.md scripts/
git commit -m "docs: agregar README profesional y scripts validados"
git tag -a v1.1 -m "Versión 1.1 con validaciones, integridad y documentación"
git push -u origin main --tags
