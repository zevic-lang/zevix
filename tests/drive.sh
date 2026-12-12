#!/bin/sh
# Boots build/Zevix.iso in QEMU, types each argument as a line at the shell, and prints the serial output.
# usage: tests/drive.sh "ls /bin" "echo hi | wc"
ISO=${ISO:-build/Zevix.iso}
{
    sleep 3
    for line in "$@"; do
        printf '%s\r' "$line"
        sleep 1.5
    done
    sleep 1
} | timeout $((6 + $# * 2)) qemu-system-x86_64 -m 256M -serial stdio -display none -no-reboot -cdrom "$ISO" 2>/dev/null | tr -d '\r'
