# Entry point and the few instructions of Zevix that Zevic cannot say (Limine boot protocol, x86_64 long mode).
.section .text
.global _start
_start:
    cli
    cld
    lea stack_top(%rip), %rsp
    xor %rbp, %rbp
    call kmain
1:  hlt
    jmp 1b

# ---- memory the kernel owns ----
# The state of the kernel: one block in .bss that src/State.zev describes as a struct.
.global zv_kernel_state
zv_kernel_state:
    lea kernel_state(%rip), %rax
    ret

# ---- what the loader answered: each returns the address of the response, or 0 ----
.global zv_hhdm
zv_hhdm:
    mov hhdm_request+40(%rip), %rax
    ret
.global zv_memmap
zv_memmap:
    mov memmap_request+40(%rip), %rax
    ret
.global zv_framebuffer
zv_framebuffer:
    mov fb_request+40(%rip), %rax
    ret
.global zv_modules
zv_modules:
    mov module_request+40(%rip), %rax
    ret
.global zv_rsdp
zv_rsdp:
    mov rsdp_request+40(%rip), %rax
    ret

.section .bss
.balign 4096
kernel_state:
    .skip 16384
.balign 16
stack_bottom:
    .skip 65536
stack_top:

# Limine requests. The loader finds them by their magic numbers and fills the responses.
.section .limine_requests_start,"a"
.quad 0xf6b8f4b39de7d1ae, 0xfab91a6940fcb9ef, 0x785c6ed015d3e316, 0x181e920a7852b9d9

.section .limine_requests,"aw"
.balign 8
.global base_revision
base_revision:
    .quad 0xf9562b2d5c95a6c8, 0x6a7b384944536bdc, 3

.balign 8
fb_request:
    .quad 0xc7b1dd30df4c8b88, 0x0a82e883a194f07b, 0x9d5827dcd881dd75, 0xa3148604f6fab11b
    .quad 0
    .quad 0
.balign 8
hhdm_request:
    .quad 0xc7b1dd30df4c8b88, 0x0a82e883a194f07b, 0x48dcf1cb8ad2b852, 0x63984e959a98244b
    .quad 0
    .quad 0
.balign 8
memmap_request:
    .quad 0xc7b1dd30df4c8b88, 0x0a82e883a194f07b, 0x67cf3d9d378a806f, 0xe304acdfc50c3c62
    .quad 0
    .quad 0
.balign 8
module_request:
    .quad 0xc7b1dd30df4c8b88, 0x0a82e883a194f07b, 0x3e7e279702be32af, 0xca1c4f3bd1280cee
    .quad 0
    .quad 0
    .quad 0
    .quad 0
.balign 8
rsdp_request:
    .quad 0xc7b1dd30df4c8b88, 0x0a82e883a194f07b, 0xc5e77b6b397e7b43, 0x27637845accdcf3c
    .quad 0
    .quad 0

.section .limine_requests_end,"a"
.quad 0xadc0e0531bb10d03, 0x9572709f31764c62
