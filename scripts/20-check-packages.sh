#!/bin/bash
apt-get update -qq
cd /build/gsbtzos-iso/config/package-lists
for p in $(grep -v '^#' gsbtzos.list.chroot | grep -v '^$'); do
  if apt-cache show "$p" >/dev/null 2>&1; then echo "OK $p"; else echo "НЕТ $p"; fi
done
