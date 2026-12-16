bits 64
default rel

section .text

extern DefaultInterruptTable_dispatch_static_1_

%macro interrupt_stub 1
global os_interrupt_stub_%1
os_interrupt_stub_%1:
    %if (%1 = 8) || (%1 = 10) || (%1 = 11) || (%1 = 12) || \
        (%1 = 13) || (%1 = 14) || (%1 = 17) || (%1 = 21) || \
        (%1 = 29) || (%1 = 30)
        ; err
    %else
        push qword 0
    %endif
    push qword %1
    jmp cbos_interrupt_common
%endmacro

%assign vector 0
%rep 256
    interrupt_stub %[vector]
    %assign vector vector + 1
%endrep

cbos_interrupt_common:
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi
    push rbp
    push r8
    push r9
    push r10
    push r11
    push r12
    push r13
    push r14
    push r15

    cld
    mov rdi, rsp
    call DefaultInterruptTable_dispatch_static_1_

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

%macro stub_table_entry 1
    dq os_interrupt_stub_%1
%endmacro

section .rodata
align 8
global interrupt_stub_table
interrupt_stub_table:

%assign vector 0
%rep 256
    stub_table_entry %[vector]
    %assign vector vector + 1
%endrep