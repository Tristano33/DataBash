#!/bin/bash
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/context.sh"
table="$1"
shift

ncolumns=$(awk 'NR==1 { print NF }' "$HOME/.dbash/$DB_NAME/tablas/$table/data.txt")

if [ -z "$table" ] || [ "$#" -eq 0 ]; then
    echo "Uso: $0 <nombre_tabla> <valores...>"
    exit 1
elif [ ! -d "$HOME/.dbash/$DB_NAME/tablas/$table" ]; then
    echo "La tabla $table no existe"
    exit 1
elif [ "$#" -ne "$ncolumns" ]; then
    echo "Número incorrecto de columnas. Se esperaban $ncolumns"
    exit 1
fi

arg_table=()
while read -r line; do
    tipo=$(awk '{print $2}' <<< "$line")
    arg_table+=("$tipo")
done < <(tail -n +3 "$HOME/.dbash/$DB_NAME/tablas/$table/header.txt")

args=("$@")

for w in "${!args[@]}"; do

case "${arg_table[$w]}" in
    "number")
        if ! [[ "${args[$w]}" =~ ^-?[0-9]+(\.[0-9]+)?$ ]]; then
            echo "Error: El valor '${args[$w]}' no es un número válido"
            exit 1
        fi
        ;;
    "string")
        if ! [[ "${args[$w]}" =~ ^[a-zA-Z0-9_]+$ ]]; then
            echo "Error: El valor '${args[$w]}' no es una cadena válida. Solo se permiten caracteres alfanuméricos y guiones bajos"
            exit 1
        fi
        ;;
    "PK")
        if ! [[ "${args[$w]}" =~ ^[a-zA-Z0-9_]+$ ]]; then
            echo "Error: El valor '${args[$w]}' no es una cadena válida. Solo se permiten caracteres alfanuméricos y guiones bajos"
            exit 1
        elif grep -q -w "${args[$w]}" "$HOME/.dbash/$DB_NAME/tablas/$table/data.txt"; then
            echo "Error: El valor '${args[$w]}' ya existe en la columna PK."
            exit 1
        fi
        ;;
    "date")
        if ! date -d "${args[$w]}" "+%Y-%m-%d" &> /dev/null; then
            echo "Error: El valor '${args[$w]}' no es una fecha válida. Formato esperado: YYYY-MM-DD"
            exit 1
        fi
        ;;
    *)
        echo "Tipo de dato desconocido: ${arg_table[$w]}"
        echo "posible daño en los archivos, reinstale DBash"
        exit 1
        ;;
esac
done

echo "$@" >> "$HOME/.dbash/$DB_NAME/tablas/$table/data.txt"