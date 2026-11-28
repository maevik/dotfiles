#!/bin/sh

set -eu

DIR="$(cd "$(dirname "$0")" && pwd)"

link_file() {
    src="$DIR/$1"
    dst="$HOME/$2"

    if [ -e "$dst" ] || [ -L "$dst" ]; then
        printf 'skipping: %s already exists \n' "$dst"
        return 0
    fi

    ln -s "$src" "$dst"
    printf 'linked: %s -> %s \n' "$dst" "$src"
}

link_file "zsh/.zshrc" ".zshrc"
link_file "git/.gitconfig" ".gitconfig"
