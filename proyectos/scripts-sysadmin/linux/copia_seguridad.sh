#!/usr/bin/env bash
# ------------------------------------------------------------------
# copia_seguridad.sh · Maite Willinski González
# Hace una copia comprimida de una carpeta, borra las copias antiguas
# y, si se indica un bucket, la sube a Amazon S3.
# Basado en la práctica "Almacenamiento, RAID y copias" (ISO, tarea 5).
#
# Uso:      ./copia_seguridad.sh ORIGEN DESTINO [DÍAS]
# Ejemplo:  ./copia_seguridad.sh /home /copias 7
# Con S3:   BUCKET=mi-bucket ./copia_seguridad.sh /home /copias 7
# Con cron (todos los días a las 21:00):
#   0 21 * * * /usr/local/bin/copia_seguridad.sh /home /copias 7
# ------------------------------------------------------------------
set -euo pipefail

ORIGEN="${1:-}"
DESTINO="${2:-}"
DIAS="${3:-7}"          # cuántos días se guardan las copias
BUCKET="${BUCKET:-}"    # opcional: nombre del bucket de S3

if [[ -z "$ORIGEN" || -z "$DESTINO" ]]; then
    echo "Uso: $0 ORIGEN DESTINO [DÍAS]" >&2
    exit 1
fi
if [[ ! -d "$ORIGEN" ]]; then
    echo "Error: la carpeta $ORIGEN no existe." >&2
    exit 1
fi

mkdir -p "$DESTINO"
nombre=$(basename "$ORIGEN")
fecha=$(date +%F_%H%M)
archivo="$DESTINO/${nombre}_${fecha}.tar.gz"
log="$DESTINO/copias.log"

# 1. Copia comprimida (-C para que dentro no quede la ruta completa)
tar -czf "$archivo" -C "$(dirname "$ORIGEN")" "$nombre"
tamano=$(du -h "$archivo" | cut -f1)
echo "$(date '+%F %T') OK  $archivo ($tamano)" >> "$log"
echo "Copia creada: $archivo ($tamano)"

# 2. Comprueba que el archivo no está dañado antes de seguir
if ! tar -tzf "$archivo" > /dev/null; then
    echo "$(date '+%F %T') ERROR la copia $archivo está dañada" >> "$log"
    echo "Error: la copia está dañada." >&2
    exit 1
fi

# 3. Borra las copias de esta carpeta con más de DÍAS días
borradas=$(find "$DESTINO" -name "${nombre}_*.tar.gz" -mtime +"$DIAS" -print -delete | wc -l)
echo "Copias antiguas borradas: $borradas"

# 4. Subida opcional a S3 (necesita la AWS CLI configurada)
if [[ -n "$BUCKET" ]]; then
    if command -v aws > /dev/null; then
        aws s3 cp "$archivo" "s3://$BUCKET/$nombre/"
        echo "$(date '+%F %T') S3  subida a s3://$BUCKET/$nombre/" >> "$log"
    else
        echo "Aviso: no está instalada la AWS CLI, no se sube a S3." >&2
    fi
fi
