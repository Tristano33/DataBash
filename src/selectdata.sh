#!/bin/bash
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$dir/context.sh"

table="$1"
shift

if [ -z "$table" ] || [ "$#" -le 0 ]; then
    echo "Uso: $0 <nombre_tabla> <columnas:valores>"
    exit 1
elif [ ! -d "$HOME/.dbash/$DB_NAME/tablas/$table" ]; then
    echo "La tabla $table no existe"
    exit 1
else

    regex=""
    for arg in "$@"; do
        columna="${arg%%:*}"
        valor="${arg##*:}"

        grep "$columna" "$HOME/.dbash/$DB_NAME/tablas/$table/header.txt" &> /dev/null
        if [ $? -ne 0 ]; then
            echo "La columna $columna no existe en la tabla $table"
            exit 1
        elif [ -z "$columna" ]; then
            echo "El nombre de la columna no puede estar vacío"
            exit 1
        elif [[ "$columna" =~ [[:space:]] ]]; then
            echo "No se permiten espacios en los nombres de las columnas"
            exit 1
        elif [[ ! "$columna" =~ ^[a-zA-Z0-9_]+$ ]]; then
            echo "Caracteres inválidos en el nombre de la columna: '$columna'"
            exit 1
        elif [ -z "$valor" ]; then
            echo "El valor para la columna '$columna' no puede estar vacío"
            exit 1
        elif [[ "$valor" =~ [[:space:]] ]]; then
            echo "No se permiten espacios en los valores"
            exit 1
        else
            tipo_columna=$(awk -v col="$columna" '$1 == col { print $2 }' "$HOME/.dbash/$DB_NAME/tablas/$table/header.txt")
            case "$tipo_columna" in
                "number")
                    if ! [[ "$valor" =~ ^-?[0-9]+(\.[0-9]+)?$ ]]; then
                        echo "Error: El valor '$valor' no es un número válido"
                        exit 1
                    fi
                    ;;
                "string")
                    if ! [[ "$valor" =~ ^[a-zA-Z0-9_]+$ ]]; then
                        echo "Error: El valor '$valor' no es una cadena válida. Solo se permiten caracteres alfanuméricos y guiones bajos"
                        exit 1
                    fi
                    ;;
                "PK")
                    if ! [[ "$valor" =~ ^[a-zA-Z0-9_]+$ ]]; then
                        echo "Error: El valor '$valor' no es una cadena válida. Solo se permiten caracteres alfanuméricos y guiones bajos"
                        exit 1
                    fi
                    ;;
                "date")
                    if ! date -d "$valor" "+%Y-%m-%d" &> /dev/null; then
                        echo "Error: El valor '$valor' no es una fecha válida. Formato esperado: YYYY-MM-DD"
                        exit 1
                    fi
                    ;;
                *)
                    echo "Tipo de dato desconocido: $tipo_columna"
                    echo "posible daño en los archivos, reinstale DBash"
                    exit 1
                    ;;
            esac
            regex+="\\b$valor\\b.*"
        fi
    done

    regex="${regex%.*}"  # Remove the trailing .*
    if grep -E "$regex" "$HOME/.dbash/$DB_NAME/tablas/$table/data.txt" > /dev/null; then
        echo "Datos encontrados en la tabla $table:"
        head -n 1 "$HOME/.dbash/$DB_NAME/tablas/$table/data.txt"
        grep -E "$regex" "$HOME/.dbash/$DB_NAME/tablas/$table/data.txt"
    else
        echo "No se encontraron datos que coincidan con los criterios en la tabla $table."
    fi
fi