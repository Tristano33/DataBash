#!/bin/bash

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$dir/context.sh"

table="$1"
shift

if [ -z "$table" ]; then
    echo "Uso: $0 <nombre_tabla>"
    exit 1
elif [ ! -d "$HOME/.dbash/$DB_NAME/tablas/$table" ]; then
    echo "La tabla $table no existe"
    exit 1
else
    rm -rf "$HOME/.dbash/$DB_NAME/tablas/$table"
    sed -i "/^$table:/d" "$HOME/.dbash/$DB_NAME/metadata/metadata.csv"
    echo "Tabla $table eliminada correctamente."
fi