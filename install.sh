#!/bin/bash
if [ -d "$HOME/.dbash"  ]; then
    echo "DBash esta instalado, desea reinstalarlo? (s/n)"
    read opcion
    if [ "$opcion" = "s" ]; then
        rm -r $HOME/.dbash
        mkdir $HOME/.dbash
        bash createdb.sh "dbashsys"
        bash
        echo "DBash se ha reinstalado"
    fi
else
    mkdir $HOME/.dbash
    bash createdb.sh "dbashsys"
    echo "DBash se ha instalado"
fi