#!/usr/bin/env bash
# ------------------------------------------------------------------
# crear_usuarios.sh · Maite Willinski González
# Crea grupos y usuarios en Linux a partir de un fichero CSV.
# Automatiza lo que hice a mano con useradd y chage en la práctica
# "Usuarios, grupos y servicios" (ISO, tarea 4).
#
# Uso:      sudo ./crear_usuarios.sh usuarios.csv
# Formato:  usuario;grupo;caducidad   (caducidad AAAA-MM-DD o vacía)
# ------------------------------------------------------------------
set -euo pipefail

CSV="${1:-}"

# 1. Comprobaciones: hace falta ser root y que el fichero exista
if [[ $EUID -ne 0 ]]; then
    echo "Error: ejecútalo con sudo." >&2
    exit 1
fi
if [[ ! -f "$CSV" ]]; then
    echo "Uso: sudo $0 usuarios.csv" >&2
    exit 1
fi

creados=0
saltados=0

# 2. Recorre el CSV línea a línea (separador ;)
while IFS=';' read -r usuario grupo caducidad || [[ -n "$usuario" ]]; do
    # Quita el \r final si el CSV viene de Windows o Excel
    caducidad="${caducidad%$'\r'}"

    # Salta la cabecera, las líneas vacías y los comentarios
    [[ -z "$usuario" || "$usuario" == "usuario" || "$usuario" == \#* ]] && continue

    # 3. Crea el grupo si todavía no existe
    if ! getent group "$grupo" > /dev/null; then
        groupadd "$grupo"
        echo "+ grupo creado: $grupo"
    fi

    # 4. Si el usuario ya existe, no lo toca
    if id "$usuario" &> /dev/null; then
        echo "= $usuario ya existe, lo salto"
        saltados=$((saltados + 1))
        continue
    fi

    # 5. Crea el usuario con su carpeta personal, bash y su grupo principal
    opciones=(-m -s /bin/bash -g "$grupo")
    [[ -n "$caducidad" ]] && opciones+=(-e "$caducidad")
    useradd "${opciones[@]}" "$usuario"

    # 6. Contraseña temporal aleatoria y cambio obligatorio al entrar
    clave=$(LC_ALL=C tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 12 || true)
    echo "$usuario:$clave" | chpasswd
    chage -d 0 "$usuario"

    printf '+ %-22s grupo: %-16s caduca: %-11s clave temporal: %s\n' \
        "$usuario" "$grupo" "${caducidad:-nunca}" "$clave"
    creados=$((creados + 1))
done < "$CSV"

echo "------------------------------------------------------------"
echo "Usuarios creados: $creados · ya existían: $saltados"
echo "Entrega las claves temporales en persona y no guardes esta salida."
