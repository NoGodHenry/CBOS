section .text

global RegisterContextSwitch_native_enter_user_static_4
RegisterContextSwitch_native_enter_user_static_4:
    mov ds, cx
    mov es, cx
    push rcx
    push rsi
    push qword 0x202 ; rflags
    push rdx
    push rdi
    xor eax, eax
    xor ebx, ebx
    xor ecx, ecx
    xor edx, edx
    xor esi, esi
    xor edi, edi
    xor ebp, ebp
    xor r8d, r8d
    xor r9d, r9d
    xor r10d, r10d
    xor r11d, r11d
    xor r12d, r12d
    xor r13d, r13d
    xor r14d, r14d
    xor r15d, r15d
    iretq
