# Zevix. Needs Zevic (zevpm), xorriso and QEMU. Limine: `zevimg setup`, or LIMINE=/path/to/limine.
ZEVPM ?= zevpm
ZEVICC ?= zevicc
QEMU ?= qemu-system-x86_64
QEMUFLAGS ?= -m 256M -serial stdio -display none -no-reboot -no-shutdown

all: build/Zevix.iso

kernel:
	$(ZEVPM) build

build/initrd.tar: $(shell find initrd user -type f 2>/dev/null) tools/mkuser.sh
	mkdir -p build
	ZEVICC=$(ZEVICC) tools/mkuser.sh build

build/Zevix.iso: kernel build/initrd.tar tools/mkiso.sh
	tools/mkiso.sh build/Zevix.elf $@ build/initrd.tar

run: build/Zevix.iso
	$(QEMU) $(QEMUFLAGS) -cdrom build/Zevix.iso

clean:
	rm -rf build

.PHONY: all kernel run clean
