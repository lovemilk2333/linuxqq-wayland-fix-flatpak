#!/bin/bash
# Install the Flatpak adapter without modifying linuxqq-wayland-fix's launcher.
# Usage: sudo env LIBEXECDIR=/usr/lib/linuxqq-wayland-fix bash packaging/install-flatpak-wrapper.sh
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
libexecdir=${LIBEXECDIR:-/usr/lib/linuxqq-wayland-fix}
destdir=${DESTDIR:-}

if [[ ! -r "$destdir$libexecdir/libqq-wl-portal.so" ]]; then
    echo "Fix library not found under $destdir$libexecdir; install linuxqq-wayland-fix first" >&2
    exit 1
fi

wrapper="$destdir/opt/QQ/qq"
if [[ -e "$wrapper" ]] && ! grep -q '^# Adapter for linuxqq-wayland-fix' "$wrapper"; then
    echo "Refusing to overwrite existing $wrapper" >&2
    exit 1
fi
mkdir -p "$(dirname "$wrapper")"
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
sed "s|@LIBEXECDIR@|$libexecdir|g" "$root/packaging/flatpak-qq-wrapper.in" > "$tmp"
install -m755 "$tmp" "$wrapper"
install -Dm644 "$root/packaging/flatpak-qq.desktop" \
    "$destdir/usr/share/applications/linuxqq-wayland-fix-flatpak.desktop"

echo "Installed /opt/QQ/qq and linuxqq-wayland-fix-flatpak.desktop"
