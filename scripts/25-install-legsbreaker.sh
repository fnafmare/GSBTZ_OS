#!/bin/bash
# Extract the LegsBreaker AppImage into the live-build includes tree.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INC="$ROOT/gsbtzos-iso/config/includes.chroot_after_packages"
HOST_HOME="${HOST_HOME:-/home/fnafmare}"
APPIMAGE="${LEGSBREAKER_APPIMAGE:-$HOST_HOME/Apps/LegsBreaker-158.0.8127.88-x86_64.appimage}"

[ -f "$APPIMAGE" ] || { echo "LegsBreaker AppImage not found: $APPIMAGE" >&2; exit 1; }

TMP="$(mktemp -d "${TMPDIR:-/tmp}/legsbreaker-extract.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

echo "==> Extracting $(basename "$APPIMAGE")"
(cd "$TMP" && "$APPIMAGE" --appimage-extract >/dev/null)
SRC="$TMP/squashfs-root"

echo "==> Installing LegsBreaker into includes tree"
rm -rf "$INC/usr/lib/legsbreaker"
install -d "$INC/usr/lib" "$INC/usr/bin" "$INC/usr/share/applications" \
           "$INC/usr/share/doc"
cp -a "$SRC/usr/lib/legsbreaker" "$INC/usr/lib/"
install -m 755 "$SRC/usr/bin/legsbreaker" "$INC/usr/bin/legsbreaker"
install -m 644 "$SRC/usr/share/applications/legsbreaker.desktop" \
  "$INC/usr/share/applications/legsbreaker.desktop"
rm -rf "$INC/usr/share/doc/legsbreaker"
cp -a "$SRC/usr/share/doc/legsbreaker" "$INC/usr/share/doc/"

for s in 16x16 32x32 48x48 128x128 256x256; do
  install -Dm644 "$SRC/usr/share/icons/hicolor/$s/apps/legsbreaker.png" \
    "$INC/usr/share/icons/hicolor/$s/apps/legsbreaker.png"
done

# Normalise the restrictive permissions from the AppImage.
chmod -R u+rwX,go+rX,go-w "$INC/usr/lib/legsbreaker"
chmod -R u+rwX,go+rX,go-w "$INC/usr/share/doc/legsbreaker"
chmod 755 "$INC/usr/lib/legsbreaker/chrome" \
          "$INC/usr/lib/legsbreaker/chrome_crashpad_handler"
chmod 755 "$INC/usr/bin/legsbreaker"

echo "==> LegsBreaker installed ($(du -sh "$INC/usr/lib/legsbreaker" | cut -f1) payload, ignored by git)"
