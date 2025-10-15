dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

rm -r $dir/db_scripts/
rm -r $HOME/.dbash
echo "DBash se ha desinstalado"