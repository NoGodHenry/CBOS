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

extern BasicRegisterData_handle_trampoline_static_0_

cbos_thread_trampoline:
    xor ebp, ebp
    and rsp, -16
    call BasicRegisterData_handle_trampoline_static_0_
    ud2

global BasicRegisterData_trampoline_address_static_0
BasicRegisterData_trampoline_address_static_0:
    mov rax, cbos_thread_trampoline
    ret