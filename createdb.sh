
#!/bin/bash 
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ -z "$1" ]; then
    echo "Uso: $0 <nombre_base_de_datos>"
    exit 1
fi

if [ -d "$HOME/.dbash/$1" ]; then
    echo "La base de datos $1 ya existe"
    exit 1
elif [[ "$1" =~ [/:] ]]; then
    echo "El nombre de la base de datos no puede contener '/' o ':'"
    exit 1

elif [[ "$1" =~ [[:space:]] ]]; then
    echo "El nombre de la base de datos no puede contener espacios"
    exit 1
else


    archivos=("createtable.sh" "insertdata.sh" "selectdata.sh" "deletedata.sh" "updatedata.sh" "droptable.sh" "listtables.sh")
    mkdir $HOME/.dbash/"$1"
    mkdir $HOME/.dbash/"$1"/tablas
    mkdir $HOME/.dbash/"$1"/metadata
    for archivo in "${archivos[@]}"; do
        mkdir -p "$dir/db_scripts/$1"
        cp "$dir/src/$archivo" "$dir/db_scripts/$1/"
        chmod +x "$dir/db_scripts/$1/$archivo"
    done
    
    cp "$dir/src/context.sh" "$dir/db_scripts/$1/"
    sed  -i "s/generic_db/$1/g" "$dir/db_scripts/$1/context.sh"

    echo "Base de datos $1 creada"
fi