dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ -z "$1" ]; then
    echo "Uso: $0 <nombre_base_de_datos>"
    exit 1
fi

if [[ "$1" = "dbashsys" ]]; then
    echo "No se puede eliminar la base de datos del sistema"
    exit 1
fi

if [ ! -d "$HOME/.dbash/$1" ]; then
    echo "La base de datos $1 no existe"
    exit 1
else
    echo "Eliminando la base de datos $1..."
    rm -r $dir/db_scripts/$1
    rm -r $HOME/.dbash/$1
    echo "Base de datos $1 ha sido eliminada"
fi