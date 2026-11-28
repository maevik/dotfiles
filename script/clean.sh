#!/bin/sh

set -eu

if (( EUID != 0 )); then
    printf '%s\n' 'this script must with sudo' >&2
    exit 1
fi

printf '%s\n' \
    'This will remove DNF caches, unused dependencies, old kernels beyond the newest two,' \
    'old journal entries, eligible temporary files, and user/app caches and trash.'
read -r -p 'Continue? [y/N] ' answer
[[ "$answer" =~ ^[Yy]$ ]] || { printf '%s\n' 'Cancelled.'; exit 0; }

echo '--- Removing unused dependencies...'
dnf autoremove -y

echo '--- Keeping only the newest two install-only package versions (including kernels)...'
dnf remove --oldinstallonly -y --setopt=installonly_limit=2

echo '--- Cleaning DNF metadata and package caches...'
dnf clean all

echo '--- Limiting system journal to the most recent 7 days / 200 MiB...'
journalctl --vacuum-time=7d --vacuum-size=200M

echo '--- Cleaning temporary files using Fedora systemd cleanup rules...'
systemd-tmpfiles --clean

echo '--- Cleaning user caches and trash...'
for home_dir in /home/* /root; do
    [[ -d "$home_dir" ]] || continue
    rm -rf -- "$home_dir"/.cache/* \
        "$home_dir"/.local/share/Trash/files/* \
        "$home_dir"/.local/share/Trash/info/* \
        "$home_dir"/.var/app/*/cache/*
done

if command -v flatpak >/dev/null 2>&1; then
    echo '--- Removing unused Flatpak runtimes...'
    flatpak uninstall --unused --assumeyes
fi

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database >/dev/null 2>&1 || true
fi

echo 'Cleanup completed. Reboot to start using the running installed kernel state.'
