.intel_syntax noprefix
#include "turkishasm.h"
MOD_64BIT

HARICI istisna_isleyici

.macro ISR_HATA_YOK no
GENEL isr\no
isr\no:
    YIGINA_AT 0
    YIGINA_AT \no
    ATLA isr_ortak_saplama
.endm

.macro ISR_HATA_VAR no
GENEL isr\no
isr\no:
    YIGINA_AT \no
    ATLA isr_ortak_saplama
.endm

ISR_HATA_YOK 0   // Divide by Zero
ISR_HATA_YOK 1   // Debug
ISR_HATA_YOK 2   // Non-Maskable Interrupt
ISR_HATA_YOK 3   // Breakpoint
ISR_HATA_YOK 4   // Overflow
ISR_HATA_YOK 5   // Bound Range Exceeded
ISR_HATA_YOK 6   // Invalid Opcode
ISR_HATA_YOK 7   // Device Not Available
ISR_HATA_VAR 8   // Double Fault
ISR_HATA_YOK 9   // Coprocessor Segment Overrun
ISR_HATA_VAR 10  // Invalid TSS
ISR_HATA_VAR 11  // Segment Not Present
ISR_HATA_VAR 12  // Stack-Segment Fault
ISR_HATA_VAR 13  // General Protection Fault (GPF)
ISR_HATA_VAR 14  // Page Fault
ISR_HATA_YOK 15  // Reserved
ISR_HATA_YOK 16  // x87 Floating-Point Exception
ISR_HATA_VAR 17  // Alignment Check
ISR_HATA_YOK 18  // Machine Check
ISR_HATA_YOK 19  // SIMD Floating-Point Exception
ISR_HATA_YOK 20  // Virtualization Exception
ISR_HATA_VAR 21  // Control Protection Exception
ISR_HATA_YOK 22
ISR_HATA_YOK 23
ISR_HATA_YOK 24
ISR_HATA_YOK 25
ISR_HATA_YOK 26
ISR_HATA_YOK 27
ISR_HATA_YOK 28
ISR_HATA_YOK 29
ISR_HATA_VAR 30  // Security Exception
ISR_HATA_YOK 31

isr_ortak_saplama:
    YIGINA_AT YAZMAC_A
    YIGINA_AT YAZMAC_B
    YIGINA_AT YAZMAC_C
    YIGINA_AT YAZMAC_D
    YIGINA_AT YAZMAC_SI
    YIGINA_AT YAZMAC_DI
    YIGINA_AT YIGIN_TABAN
    YIGINA_AT YAZMAC_8
    YIGINA_AT YAZMAC_9
    YIGINA_AT YAZMAC_10
    YIGINA_AT YAZMAC_11
    YIGINA_AT YAZMAC_12
    YIGINA_AT YAZMAC_13
    YIGINA_AT YAZMAC_14
    YIGINA_AT YAZMAC_15

    TASI rdi, rsp
    TASI ax, 0x10
    TASI ds, ax
    TASI es, ax
    CAGIR istisna_isleyici

    YIGINDAN_AL YAZMAC_15
    YIGINDAN_AL YAZMAC_14
    YIGINDAN_AL YAZMAC_13
    YIGINDAN_AL YAZMAC_12
    YIGINDAN_AL YAZMAC_11
    YIGINDAN_AL YAZMAC_10
    YIGINDAN_AL YAZMAC_9
    YIGINDAN_AL YAZMAC_8
    YIGINDAN_AL YIGIN_TABAN
    YIGINDAN_AL YAZMAC_DI
    YIGINDAN_AL YAZMAC_SI
    YIGINDAN_AL YAZMAC_D
    YIGINDAN_AL YAZMAC_C
    YIGINDAN_AL YAZMAC_B
    YIGINDAN_AL YAZMAC_A

    TOPLA YIGIN_UC, 16
    iretq

// Sistem Çağrıları (Syscalls)
HARICI syscall_listesi
HARICI syscall_geri_rsp
HARICI syscall_geri_rip

GENEL syscall_giris
TIP syscall_giris, @function
syscall_giris:
    YIGINA_AT YAZMAC_9
    YIGINA_AT YAZMAC_8
    YIGINA_AT YAZMAC_10
    YIGINA_AT YAZMAC_D
    YIGINA_AT YAZMAC_SI
    YIGINA_AT YAZMAC_DI
    YIGINA_AT YAZMAC_A

    TASI YAZMAC_DI, YIGIN_UC

    TASI ax, 0x10 
    TASI ds, ax
    TASI es, ax

    YIGINA_AT YIGIN_TABAN
    TASI YIGIN_TABAN, YIGIN_UC
    VE YIGIN_UC, -16
    YON_BAYRAGI_SIFIRLA
    CAGIR syscall_listesi
    TASI YIGIN_UC, YIGIN_TABAN
    YIGINDAN_AL YIGIN_TABAN
    TOPLA YIGIN_UC, 8
    YIGINDAN_AL YAZMAC_DI
    YIGINDAN_AL YAZMAC_SI
    YIGINDAN_AL YAZMAC_D
    YIGINDAN_AL YAZMAC_10
    YIGINDAN_AL YAZMAC_8
    YIGINDAN_AL YAZMAC_9

    YIGINA_AT YAZMAC_A
    TASI ax, 0x1B
    TASI ds, ax
    TASI es, ax
    YIGINDAN_AL YAZMAC_A

    iretq

HARICI son_program_argc
HARICI son_program_argv

GENEL sys_calistir
TIP sys_calistir, @function
sys_calistir:
    YIGINA_AT YIGIN_TABAN
    TASI YIGIN_TABAN, YIGIN_UC

    YIGINA_AT qword ptr [rip + syscall_geri_rsp]
    YIGINA_AT qword ptr [rip + syscall_geri_rip]

    TASI qword ptr [rip + syscall_geri_rsp], YIGIN_UC
    ADRES_YUKLE YAZMAC_A, [rip + .Lsys_geri]
    TASI qword ptr [rip + syscall_geri_rip], YAZMAC_A

    TASI YAZMAC_10, YAZMAC_DI
    TASI YAZMAC_11, YAZMAC_SI

    TASI ax, 0x1B
    TASI ds, ax
    TASI es, ax
    TASI fs, ax
    TASI gs, ax

    TASI YAZMAC_A, 0x1B
    YIGINA_AT YAZMAC_A
    YIGINA_AT YAZMAC_11
    pushfq
    YIGINDAN_AL YAZMAC_A
    VEYA YAZMAC_A, 0x200
    YIGINA_AT YAZMAC_A
    TASI YAZMAC_A, 0x23
    YIGINA_AT YAZMAC_A
    YIGINA_AT YAZMAC_10

    TASI YAZMAC_DI, qword ptr [rip + son_program_argc]
    TASI YAZMAC_SI, qword ptr [rip + son_program_argv]

    iretq

.Lsys_geri:
    TASI ax, 0x10
    TASI ds, ax
    TASI es, ax
    TASI fs, ax
    TASI gs, ax

    YIGINDAN_AL qword ptr [rip + syscall_geri_rip]
    YIGINDAN_AL qword ptr [rip + syscall_geri_rsp]

    YIGINDAN_AL YIGIN_TABAN
    DON


GENEL sys_cikis_atla
TIP sys_cikis_atla, @function
sys_cikis_atla:
    TASI YAZMAC_A, YAZMAC_DI
    TASI YIGIN_UC, qword ptr [rip + syscall_geri_rsp]
    TASI YAZMAC_C, qword ptr [rip + syscall_geri_rip]
    ATLA YAZMAC_C

HARICI zamanlayici_tik
HARICI pit_kesici_artir

GENEL irq0_giris
TIP irq0_giris, @function
irq0_giris:
    cmp qword ptr [rsp + 8], 0x08
    je .Lirq0_cekirdek

    YIGINA_AT YAZMAC_A
    YIGINA_AT YAZMAC_B
    YIGINA_AT YAZMAC_C
    YIGINA_AT YAZMAC_D
    YIGINA_AT YAZMAC_SI
    YIGINA_AT YAZMAC_DI
    YIGINA_AT YIGIN_TABAN
    YIGINA_AT YAZMAC_8
    YIGINA_AT YAZMAC_9
    YIGINA_AT YAZMAC_10
    YIGINA_AT YAZMAC_11
    YIGINA_AT YAZMAC_12
    YIGINA_AT YAZMAC_13
    YIGINA_AT YAZMAC_14
    YIGINA_AT YAZMAC_15

    TASI YAZMAC_DI, YIGIN_UC
    CAGIR pit_kesici_artir
    TASI YAZMAC_DI, YIGIN_UC
    CAGIR zamanlayici_tik
    TASI YIGIN_UC, YAZMAC_A

    TASI al, 0x20
    out 0x20, al

    YIGINDAN_AL YAZMAC_15
    YIGINDAN_AL YAZMAC_14
    YIGINDAN_AL YAZMAC_13
    YIGINDAN_AL YAZMAC_12
    YIGINDAN_AL YAZMAC_11
    YIGINDAN_AL YAZMAC_10
    YIGINDAN_AL YAZMAC_9
    YIGINDAN_AL YAZMAC_8
    YIGINDAN_AL YIGIN_TABAN
    YIGINDAN_AL YAZMAC_DI
    YIGINDAN_AL YAZMAC_SI
    YIGINDAN_AL YAZMAC_D
    YIGINDAN_AL YAZMAC_C
    YIGINDAN_AL YAZMAC_B
    YIGINDAN_AL YAZMAC_A

    iretq

.Lirq0_cekirdek:
    YIGINA_AT YAZMAC_A
    YIGINA_AT YAZMAC_B
    YIGINA_AT YAZMAC_C
    YIGINA_AT YAZMAC_D
    YIGINA_AT YAZMAC_SI
    YIGINA_AT YAZMAC_DI
    YIGINA_AT YIGIN_TABAN
    YIGINA_AT YAZMAC_8
    YIGINA_AT YAZMAC_9
    YIGINA_AT YAZMAC_10
    YIGINA_AT YAZMAC_11
    YIGINA_AT YAZMAC_12
    YIGINA_AT YAZMAC_13
    YIGINA_AT YAZMAC_14
    YIGINA_AT YAZMAC_15

    CAGIR pit_kesici_artir
    TASI al, 0x20
    out 0x20, al

    YIGINDAN_AL YAZMAC_15
    YIGINDAN_AL YAZMAC_14
    YIGINDAN_AL YAZMAC_13
    YIGINDAN_AL YAZMAC_12
    YIGINDAN_AL YAZMAC_11
    YIGINDAN_AL YAZMAC_10
    YIGINDAN_AL YAZMAC_9
    YIGINDAN_AL YAZMAC_8
    YIGINDAN_AL YIGIN_TABAN
    YIGINDAN_AL YAZMAC_DI
    YIGINDAN_AL YAZMAC_SI
    YIGINDAN_AL YAZMAC_D
    YIGINDAN_AL YAZMAC_C
    YIGINDAN_AL YAZMAC_B
    YIGINDAN_AL YAZMAC_A

    iretq

HARICI klavye_kesici
GENEL irq1_giris
TIP irq1_giris, @function
irq1_giris:
    YIGINA_AT YAZMAC_A
    YIGINA_AT YAZMAC_C
    YIGINA_AT YAZMAC_D
    YIGINA_AT YAZMAC_SI
    YIGINA_AT YAZMAC_DI
    YIGINA_AT YAZMAC_8
    YIGINA_AT YAZMAC_9
    YIGINA_AT YAZMAC_10
    YIGINA_AT YAZMAC_11
    YIGINA_AT YIGIN_TABAN
    TASI YIGIN_TABAN, YIGIN_UC
    VE YIGIN_UC, -16
    YON_BAYRAGI_SIFIRLA
    CAGIR klavye_kesici
    TASI YIGIN_UC, YIGIN_TABAN
    YIGINDAN_AL YIGIN_TABAN
    YIGINDAN_AL YAZMAC_11
    YIGINDAN_AL YAZMAC_10
    YIGINDAN_AL YAZMAC_9
    YIGINDAN_AL YAZMAC_8
    YIGINDAN_AL YAZMAC_DI
    YIGINDAN_AL YAZMAC_SI
    YIGINDAN_AL YAZMAC_D
    YIGINDAN_AL YAZMAC_C
    YIGINDAN_AL YAZMAC_A
    iretq

GENEL irq7_giris
TIP irq7_giris, @function
irq7_giris:
    YIGINA_AT YAZMAC_A
    mov al, 0x0B
    out 0x20, al
    in al, 0x20
    test al, 0x80
    je .Lspurious7
    mov al, 0x20
    out 0x20, al
.Lspurious7:
    YIGINDAN_AL YAZMAC_A
    iretq

// Spurious IRQ15 (PIC slave)
GENEL irq15_giris
TIP irq15_giris, @function
irq15_giris:
    YIGINA_AT YAZMAC_A
    mov al, 0x0B
    out 0xA0, al
    in al, 0xA0
    test al, 0x80
    je .Lspurious15
    mov al, 0x20
    out 0xA0, al
    out 0x20, al
    YIGINDAN_AL YAZMAC_A
    iretq
.Lspurious15:
    mov al, 0x20
    out 0x20, al
    YIGINDAN_AL YAZMAC_A
    iretq