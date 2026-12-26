qemu-img create -f qcow2 "$HOME/Github/GSBTZ_OS-main/out/test-disk.qcow2" 25G
cp /usr/share/edk2/x64/OVMF_VARS.4m.fd "$HOME/Github/GSBTZ_OS-main/out/OVMF_VARS.fd"
qemu-system-x86_64 -enable-kvm -cpu host -m 4G -smp 4 \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/edk2/x64/OVMF_CODE.4m.fd \
  -drive if=pflash,format=raw,file="$HOME/Github/GSBTZ_OS-main/out/OVMF_VARS.fd" \
  -drive file="$HOME/Github/GSBTZ_OS-main/out/test-disk.qcow2",if=virtio \
  -cdrom "$HOME/Github/GSBTZ_OS-main/out/gsbtzos-latest.iso" -boot d \
  -device virtio-vga -display gtk

После установки запусти ту же команду БЕЗ строки с `-cdrom ...` и `-boot d`.
