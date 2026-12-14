section .text

global BasicRegisterData_native_store_static_1
BasicRegisterData_native_store_static_1:
    mov rax, [rsp]
    mov [rdi + 136], rax

    lea rax, [rsp + 8]
    mov [rdi + 48], rax

    mov [rdi + 8], rbx
    mov [rdi + 16], rcx
    mov [rdi + 24], rdx
    mov [rdi + 32], rsi
    mov [rdi + 40], rdi
    mov [rdi + 56], rbp
    mov [rdi + 64], r8
    mov [rdi + 72], r9
    mov [rdi + 80], r10
    mov [rdi + 88], r11
    mov [rdi + 96], r12
    mov [rdi + 104], r13
    mov [rdi + 112], r14
    mov [rdi + 120], r15

    pushfq
    pop rax
    mov [rdi + 128], rax

    ret

global BasicRegisterData_native_restore_static_1
BasicRegisterData_native_restore_static_1:
    mov r12, rdi

    mov rbx, [r12 + 8]
    mov rcx, [r12 + 16]
    mov rdx, [r12 + 24]
    mov rsi, [r12 + 32]
    mov rdi, [r12 + 40]
    mov rbp, [r12 + 56]
    mov r8, [r12 + 64]
    mov r9, [r12 + 72]
    mov r10, [r12 + 80]
    mov r11, [r12 + 88]
    mov r12, [r12 + 96]
    mov r13, [r12 + 104]
    mov r14, [r12 + 112]
    mov r15, [r12 + 120]

    mov rax, [r12 + 128]
    push rax
    popfq

    mov rsp, [r12 + 48]

    mov rax, [r12 + 136]
    push rax
    ret