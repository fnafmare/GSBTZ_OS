#!/bin/bash
set -e
cd /build/gsbtzos-iso
lb config \
  --distribution trixie \
  --architectures amd64 \
  --archive-areas "main contrib non-free non-free-firmware" \
  --debian-installer none \
  --bootloaders "grub-efi,syslinux" \
  --binary-images iso-hybrid \
  --linux-flavours amd64 \
  --memtest none \
  --chroot-squashfs-compression-type zstd \
  --iso-application "gsbtzos" \
  --iso-volume "GSBTZOS" \
  --bootappend-live "boot=live components quiet splash"
