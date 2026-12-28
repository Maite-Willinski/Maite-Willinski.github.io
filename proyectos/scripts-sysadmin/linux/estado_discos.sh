#!/usr/bin/env bash
# ------------------------------------------------------------------
# estado_discos.sh · Maite Willinski González
# Revisa el espacio de los discos, el estado de los RAID por software
# (mdadm) y los usuarios que han superado su cuota.
# Basado en la práctica "Almacenamiento, RAID y copias" (ISO, tarea 5).
#
# Uso:      ./estado_discos.sh [UMBRAL]   (por defecto avisa al 80 %)
# Termina con código 1 si encuentra algún problema, así se puede usar
# desde cron o desde un sistema de monitorización.
# ------------------------------------------------------------------
set -uo pipefail

UMBRAL="${1:-80}"
MDSTAT="${MDSTAT:-/proc/mdstat}"   # se puede cambiar para hacer pruebas
problemas=0

echo "== Espacio en disco (aviso a partir del ${UMBRAL} %) =="
# -P da una línea por disco; se excluyen los sistemas de archivos en memoria
while read -r dispositivo tamano usado libre uso montaje; do
    porcentaje=${uso%\%}
    if (( porcentaje >= UMBRAL )); then
        echo "  [!] $montaje al $uso ($libre libres de $tamano)"
        problemas=$((problemas + 1))
    else
        echo "  [ok] $montaje al $uso"
    fi
done < <(df -hP -x tmpfs -x devtmpfs -x squashfs -x overlay 2>/dev/null | tail -n +2)

echo
echo "== RAID por software (mdadm) =="
if grep -q '^md' "$MDSTAT" 2>/dev/null; then
    # En /proc/mdstat cada disco activo sale como U y cada disco que falta como _
    while read -r raid; do
        estado=$(grep -A1 "^$raid " "$MDSTAT" | grep -o '\[[U_]*\]' | tail -1)
        if [[ "$estado" == *_* ]]; then
            echo "  [!] /dev/$raid degradado $estado"
            problemas=$((problemas + 1))
        else
            echo "  [ok] /dev/$raid $estado"
        fi
        progreso=$(grep -A3 "^$raid " "$MDSTAT" | grep -o 'recovery = [0-9.]*%' | head -1)
        [[ -n "$progreso" ]] && echo "      reconstruyendo: ${progreso#recovery = }"
    done < <(grep -o '^md[0-9]*' "$MDSTAT")
else
    echo "  No hay RAID por software en este equipo."
fi

echo
echo "== Cuotas de disco =="
if command -v repquota > /dev/null; then
    # En repquota, un + en la columna de bloques indica límite superado
    # repquota necesita permisos de root
    if [[ $EUID -eq 0 ]]; then rq=(repquota -a); else rq=(sudo repquota -a); fi
    superados=$("${rq[@]}" 2>/dev/null | awk '$2 ~ /^\+/ {print "  [!] " $1 " ha superado su cuota"}')
    if [[ -n "$superados" ]]; then
        echo "$superados"
        problemas=$((problemas + $(echo "$superados" | wc -l)))
    else
        echo "  [ok] Ningún usuario supera su cuota."
    fi
else
    echo "  Las cuotas no están instaladas (paquete quota)."
fi

echo
if (( problemas > 0 )); then
    echo "Resultado: $problemas aviso(s)."
    exit 1
fi
echo "Resultado: todo correcto."
