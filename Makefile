# Zevix. Needs Zevic (zevpm), xorriso and QEMU. Limine: `zevimg setup`, or LIMINE=/path/to/limine.
ZEVPM ?= zevpm
QEMU ?= qemu-system-x86_64
QEMUFLAGS ?= -m 256M -serial stdio -display none -no-reboot -no-shutdown

all: build/Zevix.iso

kernel:
	$(ZEVPM) build

build/Zevix.iso: kernel tools/mkiso.sh
	tools/mkiso.sh build/Zevix.elf $@

run: build/Zevix.iso
	$(QEMU) $(QEMUFLAGS) -cdrom build/Zevix.iso

clean:
	rm -rf build

.PHONY: all kernel run clean
