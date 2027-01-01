section .text

global BasicRegisterData_switch_stacks_static_2
BasicRegisterData_switch_stacks_static_2:
    push rbp
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov [rdi], rsp
    mov rsp, rsi
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

cbos_thread_trampoline:
    pop r15
    pop r14
    pop r13
    pop r12
    pop r11
    pop r10
    pop r9
    pop r8
    pop rbp
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    add rsp, 16
    iretq

global BasicRegisterData_trampoline_address_static_0
BasicRegisterData_trampoline_address_static_0:
    mov rax, cbos_thread_trampoline
    ret
