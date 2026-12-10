#!/bin/sh
# Builds the programs of user/bin and the root file system the kernel gets as its initrd.
# usage: tools/mkuser.sh OUT_DIR      (OUT_DIR/rootfs is the tree, OUT_DIR/initrd.tar the archive)
set -eu
OUT=${1:-build}
ZEVICC=${ZEVICC:-zevicc}
ROOT="$OUT/rootfs"
rm -rf "$ROOT"
mkdir -p "$ROOT/bin"
[ -d initrd ] && cp -r initrd/. "$ROOT/"
for src in user/bin/*.zev; do
    name=$(basename "$src" .zev)
    "$ZEVICC" --freestanding --target x86_64-unknown-none-elf -T user/user.ld --entry _start \
        --cflag -mno-sse --cflag -mno-mmx --cflag -mno-red-zone \
        user/crt.S user/lib/*.zev "$src" -o "$ROOT/bin/$name"
done
tar --format=ustar -cf "$OUT/initrd.tar" -C "$ROOT" .
