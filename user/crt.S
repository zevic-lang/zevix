# The start of every program: the kernel leaves argc at (%rsp) and the argv pointers after it.
.section .text
.global _start
_start:
    xor %ebp, %ebp
    mov (%rsp), %rdi            # argc
    lea 8(%rsp), %rsi           # argv
    and $-16, %rsp
    call umain
    mov %rax, %rdi
    mov $60, %eax               # exit(status)
    syscall
1:  jmp 1b

# The memory a program may use as it likes: 256 KiB.
.global zu_bss
zu_bss:
    lea bss_area(%rip), %rax
    ret

.section .bss
.balign 4096
bss_area:
    .skip 262144
