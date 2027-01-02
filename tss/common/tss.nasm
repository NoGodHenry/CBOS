global TaskStateSegment__set_tss_static_1

section .text
TaskStateSegment__set_tss_static_1:
    mov ax, di
    ltr ax
    ret

section .note.GNU-stack