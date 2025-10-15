#!/bin/bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/context.sh"

du -sh "$HOME/.dbash/$DB_NAME/tablas/"*/ 2>/dev/null | awk 'BEGIN {print "Nombre de tabla : Peso de la tabla \n"} {cmd="basename " $2; cmd | getline name; close(cmd); print name " : " $1}'
