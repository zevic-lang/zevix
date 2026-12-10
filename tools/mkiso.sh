#!/bin/sh
# Makes the bootable ISO (BIOS and UEFI) of Zevix.
# usage: tools/mkiso.sh KERNEL.ELF OUT.ISO [INITRD.TAR]
# Limine comes from $LIMINE (a directory with limine-bios.sys, BOOTX64.EFI, the `limine` tool, ...);
# `zevimg setup` puts it in ~/.zevic/cache/limine.
set -eu
KERNEL=$1
OUT=$2
INITRD=${3:-}
LIMINE=${LIMINE:-$HOME/.zevic/cache/limine}
for f in limine-bios.sys limine-bios-cd.bin limine-uefi-cd.bin BOOTX64.EFI limine; do
    [ -e "$LIMINE/$f" ] || { echo "mkiso: $LIMINE/$f is missing (run \`zevimg setup\`, or set LIMINE)"; exit 1; }
done
command -v xorriso >/dev/null 2>&1 || { echo "mkiso: xorriso is needed"; exit 1; }
ROOT=$(mktemp -d)
trap 'rm -rf "$ROOT"' EXIT
mkdir -p "$ROOT/boot/limine" "$ROOT/EFI/BOOT"
cp "$KERNEL" "$ROOT/boot/kernel.elf"
cp "$LIMINE/limine-bios.sys" "$LIMINE/limine-bios-cd.bin" "$LIMINE/limine-uefi-cd.bin" "$ROOT/boot/limine/"
cp "$LIMINE/BOOTX64.EFI" "$ROOT/EFI/BOOT/"
{
    printf 'timeout: 0\nserial: yes\n\n/Zevix\n    protocol: limine\n    path: boot():/boot/kernel.elf\n'
    if [ -n "$INITRD" ]; then
        cp "$INITRD" "$ROOT/boot/initrd.tar"
        printf '    module_path: boot():/boot/initrd.tar\n    module_cmdline: initrd\n'
    fi
} > "$ROOT/boot/limine/limine.conf"
xorriso -as mkisofs -R -r -J -b boot/limine/limine-bios-cd.bin -no-emul-boot -boot-load-size 4 -boot-info-table \
    -hfsplus -apm-block-size 2048 --efi-boot boot/limine/limine-uefi-cd.bin -efi-boot-part --efi-boot-image \
    --protective-msdos-label "$ROOT" -o "$OUT" >/dev/null 2>&1
"$LIMINE/limine" bios-install "$OUT" >/dev/null 2>&1
echo "wrote $OUT"
