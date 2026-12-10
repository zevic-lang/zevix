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

# ---- the descriptor tables ----
.global zv_gdt
zv_gdt:
    lea gdt(%rip), %rax
    ret
.global zv_tss
zv_tss:
    lea tss(%rip), %rax
    ret
.global zv_idt
zv_idt:
    lea idt(%rip), %rax
    ret
.global zv_isr_table
zv_isr_table:
    lea isr_table(%rip), %rax
    ret
# The address of the variable that holds the top of the kernel stack of the running task: the entry of
# `syscall` switches to it.
.global zv_ktop
zv_ktop:
    lea kstack_top_var(%rip), %rax
    ret
.global zv_syscall_entry_addr
zv_syscall_entry_addr:
    lea syscall_entry(%rip), %rax
    ret

# zv_load_gdt(base, limit): loads the GDT, then the segment registers (code 0x08, data 0x10) and the task register (0x28).
.global zv_load_gdt
zv_load_gdt:
    sub $16, %rsp
    mov %si, (%rsp)
    mov %rdi, 2(%rsp)
    lgdt (%rsp)
    add $16, %rsp
    mov $0x10, %ax
    mov %ax, %ds
    mov %ax, %es
    mov %ax, %ss
    xor %ax, %ax
    mov %ax, %fs
    mov %ax, %gs
    pushq $0x08
    lea 1f(%rip), %rax
    push %rax
    lretq
1:  mov $0x28, %ax
    ltr %ax
    ret

# zv_load_idt(base, limit)
.global zv_load_idt
zv_load_idt:
    sub $16, %rsp
    mov %si, (%rsp)
    mov %rdi, 2(%rsp)
    lidt (%rsp)
    add $16, %rsp
    ret

# ---- interrupts and system calls ----
# Every vector pushes (error code, vector) and meets in isr_common. The registers are pushed so that the frame is
#   0 r15  8 r14  16 r13  24 r12  32 r11  40 r10  48 r9  56 r8  64 rbp  72 rdi  80 rsi  88 rdx  96 rcx  104 rbx
#   112 rax  120 vector  128 error  136 rip  144 cs  152 rflags  160 rsp  168 ss      (176 bytes)
# zv_isr(frame) returns the stack to go on with: the same frame, or the frame of another task.
.macro isr_noerr n
isr\n:
    push $0
    push $\n
    jmp isr_common
.endm
.macro isr_err n
isr\n:
    push $\n
    jmp isr_common
.endm
.irp n,0,1,2,3,4,5,6,7,9,15,16,18,19,20,22,23,24,25,26,27,28,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47
    isr_noerr \n
.endr
.irp n,8,10,11,12,13,14,17,21,29,30
    isr_err \n
.endr

isr_common:
    push %rax
    push %rbx
    push %rcx
    push %rdx
    push %rsi
    push %rdi
    push %rbp
    push %r8
    push %r9
    push %r10
    push %r11
    push %r12
    push %r13
    push %r14
    push %r15
    mov %rsp, %rdi
    cld
    call zv_isr
    mov %rax, %rsp
isr_return:
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %r11
    pop %r10
    pop %r9
    pop %r8
    pop %rbp
    pop %rdi
    pop %rsi
    pop %rdx
    pop %rcx
    pop %rbx
    pop %rax
    add $16, %rsp
    iretq

# The entry of `syscall`: rcx is the user rip, r11 the user rflags. The stack is the task's kernel stack. A frame
# like the one of an interrupt (vector 0x80) is made, so that a task that waits is an ordinary saved frame.
syscall_entry:
    mov %rsp, user_rsp_save(%rip)
    mov kstack_top_var(%rip), %rsp
    push $0x1b                  # ss
    push user_rsp_save(%rip)    # rsp
    push %r11                   # rflags
    push $0x23                  # cs
    push %rcx                   # rip
    push $0
    push $0x80
    push %rax
    push %rbx
    push %rcx
    push %rdx
    push %rsi
    push %rdi
    push %rbp
    push %r8
    push %r9
    push %r10
    push %r11
    push %r12
    push %r13
    push %r14
    push %r15
    mov %rsp, %rdi
    cld
    call zv_isr
    mov %rax, %rsp
    jmp isr_return

# zv_resume(frame): leaves the kernel for a saved frame (the first task starts this way).
.global zv_idle_addr
zv_idle_addr:
    lea idle_loop(%rip), %rax
    ret
idle_loop:
    sti
    hlt
    jmp idle_loop

# A first program for user mode, until there is a file system to load one from: it writes a line and exits.
.global zv_user_test
zv_user_test:
    lea user_test_start(%rip), %rax
    ret
.global zv_user_test_size
zv_user_test_size:
    lea user_test_end(%rip), %rax
    lea user_test_start(%rip), %rcx
    sub %rcx, %rax
    ret
.global zv_resume
zv_resume:
    mov %rdi, %rsp
    jmp isr_return

.section .rodata
.balign 8
user_test_start:
    mov $1, %eax                # write(1, msg, len)
    mov $1, %edi
    lea msg(%rip), %rsi
    mov $(msg_end - msg), %edx
    syscall
    mov $39, %eax               # getpid()
    syscall
    mov %rax, %rdi
    mov $60, %eax               # exit(pid)
    syscall
1:  jmp 1b
msg:
    .ascii "hello from user mode\n"
msg_end:
user_test_end:
.balign 8
isr_table:
    .irp n,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47
    .quad isr\n
    .endr

.section .bss
.balign 4096
kernel_state:
    .skip 16384
.balign 16
stack_bottom:
    .skip 65536
stack_top:
.balign 16
gdt:
    .skip 128
tss:
    .skip 128
.balign 16
idt:
    .skip 4096
kstack_top_var:
    .skip 8
user_rsp_save:
    .skip 8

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
