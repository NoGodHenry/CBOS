bits 64
default rel

section .text.start
global _start

_start:
    and rsp, -16
    xor rdi, rdi
    xor rax, rax
    int 0x80
    ud2
