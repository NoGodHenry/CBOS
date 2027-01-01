bits 64
default rel

section .text.start
global _start
extern Shell_main_static_0_

_start:
    and rsp, -16
    call Shell_main_static_0_
    xor rdi, rdi
    xor rax, rax
    int 0x80
    ud2
