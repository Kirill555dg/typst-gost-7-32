#!/bin/sh
# Копия версии из рабочего дерева. Не перезаписываем иной пакет под тем же номером.
set -eu
cd "$(dirname "$0")"
if [ -n "${TYPST_PACKAGE_PATH:-}" ]; then
    root=$TYPST_PACKAGE_PATH
elif [ "$(uname -s)" = Darwin ]; then
    root="$HOME/Library/Application Support/typst/packages"
else
    root="${XDG_DATA_HOME:-$HOME/.local/share}/typst/packages"
fi
version=$(awk -F '"' '/^version =/ {print $2; exit}' typst.toml)
test -n "$version"
parent="$root/local/gost-7-32"
dest="$parent/$version"
mkdir -p "$parent"
if [ -e "$dest" ] || [ -L "$dest" ]; then
    for part in typst.toml lib.typ core profiles LICENSE; do
        diff -qr "$part" "$dest/$part" || {
            echo "Другая копия $dest. Сверьте изменения и версию." >&2
            exit 1
        }
    done
else
    temp=$(mktemp -d "$parent/.install.XXXXXXXX")
    cp -R typst.toml lib.typ core profiles LICENSE "$temp/"
    mv "$temp" "$dest"
fi
printf '#import "@local/gost-7-32:%s": *\n' "$version"
