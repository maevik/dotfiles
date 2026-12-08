#!/bin/sh
set -eu

DIR="$(cd "$(dirname "$0")" && pwd)"

link_file() {
    src="$DIR/$1"
    dst="$HOME/$2"

    if [ -e "$dst" ] || [ -L "$dst" ]; then
        printf 'skipping: %s already exists\n' "$dst"
        return 0
    fi

    mkdir -p "$(dirname "$dst")"

    ln -s "$src" "$dst"
    printf 'linked: %s -> %s\n' "$dst" "$src"
}

install_sddm() {
    theme="noctalia-sddm"
    src="$DIR/sddm/$theme"
    dst="/usr/share/sddm/themes/$theme"

    sudo install -d "$dst"
    sudo install -d /etc/sddm.conf.d

    sudo install -m 644 \
        "$src/Main.qml" \
        "$src/metadata.desktop" \
        "$src/theme.conf" \
        "$src/background.jpg" \
        "$dst/"

    sudo install -m 644 \
        "$DIR/sddm/99-noctalia.conf" \
        /etc/sddm.conf.d/

    sudo restorecon -RF "$dst"
    sudo restorecon -RF /etc/sddm.conf.d

    printf 'installed: %s\n' "$theme"
}

link_file "zsh/.zshrc" ".zshrc"
link_file "git/.gitconfig" ".gitconfig"

install_sddm

