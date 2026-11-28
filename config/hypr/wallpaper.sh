#!/bin/bash
set -eu

DIR="$HOME/.config/wallpaper"
WALLPAPER=$(find "$DIR" -type f | shuf -n 1)

awww img "${WALLPAPER:-}" --transition-type fade --transition-step 255
