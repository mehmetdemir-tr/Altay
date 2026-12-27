SECTIONS {
    . = 0x400000;
    .text : {
        *(.text.entry)
        *(.text*)
        *(.rodata*)
        *(.data*)
        *(.bss*)
    }
}
