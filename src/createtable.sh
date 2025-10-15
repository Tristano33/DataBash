#!/bin/bash
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$dir/context.sh"

tabla="$1"
shift



declare -A seen

for param in "$@"; do

    nombre="${param%%:*}"
    tipo="${param##*:}"

    if [[ -n "${seen[$nombre]}" ]]; then
        echo "Nombre de columna duplicado: '$nombre'"
        exit 1
    elif [[ -z "$nombre" ]]; then
        echo "El nombre de la columna no puede estar vacío"
        exit 1
    elif [[ "$nombre" =~ [[:space:]] ]]; then
        echo "No se permiten espacios en los nombres de las columnas"
        exit 1
    elif [[ ! "$nombre" =~ ^[a-zA-Z0-9_]+$ ]]; then
        echo "Caracteres inválidos en el nombre de la columna: '$nombre'"
        exit 1
    fi

    seen[$nombre]=1
    
    if [[ "$param" != *:* ]]; then
        echo "El formato de los parámetros debe ser nombre:tipo"
        exit 1
    elif [[ "$param" =~ [[:space:]] ]]; then
        echo "No se permiten espacios en los parámetros"
        exit 1
    elif [[ ! "$param" =~ ^[a-zA-Z0-9_]+:[a-zA-Z0-9_]+$ ]]; then
        echo "Caracteres inválidos en el parámetro: '$param'"
        exit 1
    elif [[ ! " ${DATA_TYPES[*]} " =~ (^| )$tipo( |$) ]]; then
        echo "Tipo de dato inválido: $tipo"
        echo "Tipos válidos son: ${DATA_TYPES[*]}"
        exit 1
    fi
done




if [ -z "$tabla" ]; then
    echo "Uso: $0 <nombre_tabla>"
    exit 1
elif [[ $tabla =~ [[:space:]] ]]; then
    echo "No se permiten espacios en el nombre de la tabla"
    exit 1
elif [[ ! "$tabla" =~ ^[a-zA-Z0-9_]+$ ]]; then
    echo "Caracteres inválidos en el nombre de la tabla: '$tabla'"
    exit 1
elif [ -d "$HOME/.dbash/$DB_NAME/tablas/$tabla" ]; then
    echo "La tabla $tabla ya existe"
    exit 1
else
    mkdir -p "$HOME/.dbash/$DB_NAME/tablas/$tabla"
    touch "$HOME/.dbash/$DB_NAME/tablas/$tabla/data.txt"
    touch "$HOME/.dbash/$DB_NAME/tablas/$tabla/header.txt"

    columnas=()

    for param in "$@"; do
    nombre="${param%%:*}"
    columnas+=("$nombre")

    done

    echo ${columnas[@]} > "$HOME/.dbash/$DB_NAME/tablas/$tabla/data.txt"


    echo "name typpe" >> "$HOME/.dbash/$DB_NAME/tablas/$tabla/header.txt"
    echo "$tabla name_table" >> "$HOME/.dbash/$DB_NAME/tablas/$tabla/header.txt"

    for param in "$@"; do
        nombre="${param%%:*}"
        tipo="${param##*:}"

        echo "$nombre $tipo" >> "$HOME/.dbash/$DB_NAME/tablas/$tabla/header.txt"
        echo "$tabla:$nombre:$tipo" >> "$HOME/.dbash/$DB_NAME/metadata/metadata.csv"
    done
    


    echo "Tabla $tabla creada exitosamente en la base de datos $DB_NAME"
fi
