ENTRY(_start)

SECTIONS {
    .header -0x1000 : AT(0) {
        QUAD(__image_end)
        QUAD(__rela_start)
        QUAD(__rela_end)
    }

    . = 0;
    .text 0 : AT(24) {
        KEEP(*(.text.start))
        *(.text .text.*)
        *(.rodata .rodata.*)
    }
    .dynsym   : AT(24 + ADDR(.dynsym))   { *(.dynsym) }
    .dynstr   : AT(24 + ADDR(.dynstr))   { *(.dynstr) }
    .hash     : AT(24 + ADDR(.hash))     { *(.hash) }
    .gnu.hash : AT(24 + ADDR(.gnu.hash)) { *(.gnu.hash) }
    __text_end = .;

    .data 0x10000 : AT(24 + 0x10000) {
        *(.data .data.*)
        *(.got .got.plt)
    }
    .dynamic : AT(24 + ADDR(.dynamic)) { *(.dynamic) }
    .rela.dyn ALIGN(8) : AT(24 + ADDR(.rela.dyn)) {
        __rela_start = .;
        *(.rela .rela.*)
        __rela_end = .;
    }
    __image_end = .;

    .bss (NOLOAD) : {
        *(.bss .bss.*)
        *(COMMON)
        __bss_end = .;
    }

    ASSERT(__text_end <= 0x10000, "code + rodata exceed 64 KiB")
    ASSERT(__bss_end <= 0x20000, "data + bss exceed 64 KiB")

    /DISCARD/ : { *(.comment) *(.note*) *(.eh_frame*) *(.interp) }
}