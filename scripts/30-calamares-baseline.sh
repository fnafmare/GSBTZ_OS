#!/bin/bash
set -e
EX=/tmp/cs/extract
INC=/build/gsbtzos-iso/config/includes.chroot_after_packages

rm -rf /tmp/cs && mkdir -p /tmp/cs "$EX"
cd /tmp/cs
apt-get update -qq
apt-get download calamares-settings-debian
dpkg -x calamares-settings-debian_*.deb "$EX"

mkdir -p "$INC/etc"
rm -rf "$INC/etc/calamares"
cp -a "$EX/etc/calamares" "$INC/etc/"

BD=$(dirname "$(find "$EX" -name branding.desc | head -n 1)")
REL=${BD#$EX/}
PARENT=$(dirname "$REL")
mkdir -p "$INC/$PARENT"
rm -rf "$INC/$PARENT/gsbtzos"
if [ -d "$INC/$REL" ]; then
  mv "$INC/$REL" "$INC/$PARENT/gsbtzos"
else
  cp -a "$BD" "$INC/$PARENT/gsbtzos"
fi

echo "=== BRANDING_DIR (относительно INC) ==="
echo "$PARENT/gsbtzos"
echo "=== .desktop файлы в пакете ==="
find "$EX" -name '*.desktop'
