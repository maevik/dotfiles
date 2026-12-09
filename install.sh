#!/bin/sh
set -eu

DIR="$(cd "$(dirname "$0")" && pwd)"

link() {
    src="$DIR/$1"
    dst="$2"

    if [ -e "$dst" ] || [ -L "$dst" ]; then
        printf 'skipping: %s already exists\n' "$dst"
        return 0
    fi

    if [ ! -e "$src" ]; then
        printf 'missing link source: %s\n' "$src" >&2
        return 1
    fi

    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    printf 'linked: %s -> %s\n' "$dst" "$src"
}

render() {
    palette="$HOME/.cache/ly/noctalia.ini"
    [ -r "$palette" ] || palette=/dev/null

    # only accept color assignments from generated palette.
    awk '
        FILENAME == ARGV[1] {
            if (NF == 3 && $2 == "=" && length($3) == 10 &&
                $1 ~ /^(fg|border_fg|cmatrix_fg|cmatrix_head_col)$/ &&
                $3 ~ /^0x[[:xdigit:]]+$/)
                colors[$1] = "0x" toupper(substr($3, 3))
            next
        }
        $1 in colors { $0 = $1 " = " colors[$1] }
        { print }
    ' "$palette" "$DIR/ly/config.ini"
}

install_ly() (
    command -v noctalia >/dev/null 2>&1 || return 0

    if noctalia msg config-reload >/dev/null 2>&1; then
        noctalia msg templates-apply >/dev/null 2>&1 || :
    fi

    rpm -q ly >/dev/null || sudo dnf -y install ly

    config=$(mktemp)
    trap 'rm -f "$config"' EXIT
    render > "$config"

    dst=/etc/ly/config.ini
    if ! cmp -s "$config" "$dst"; then
        sudo install -m 0644 --backup=simple "$config" "$dst"
        sudo restorecon "$dst"
        printf 'installed: %s\n' "$dst"
    fi

    # Switch at the next boot so an active console session isn't interrupted.
    sudo systemctl enable ly@tty1.service
    sudo systemctl disable ly@tty2.service getty@tty1.service
    if systemctl is-enabled --quiet kmsconvt@tty1.service; then
        sudo systemctl disable kmsconvt@tty1.service
    fi
)

link "zsh/.zshrc"          "$HOME/.zshrc"
link "git/.gitconfig"      "$HOME/.gitconfig"

link "emacs"               "$HOME/.config/emacs"
link "foot"                "$HOME/.config/foot"

link "noctalia"            "$HOME/.config/noctalia"
link "umbriel"             "$HOME/.config/umbriel"
link "xdg-desktop-portal"  "$HOME/.config/xdg-desktop-portal"

install_ly
