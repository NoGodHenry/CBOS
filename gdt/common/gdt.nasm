global GlobalDescriptorTableRegistry__set_registers_static_2
section .text

GlobalDescriptorTableRegistry__set_registers_static_2:
    push rdi
    lea rax, [rel .retfq_rel]
    push rax
    retfq

.retfq_rel:
    mov ax, si
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov fs, ax
    mov gs, ax
    ret
