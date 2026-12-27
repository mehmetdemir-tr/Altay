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

    TASI YAZMAC_A, YAZMAC_DI
    TASI YAZMAC_DI, qword ptr [rip + son_program_argc]
    TASI YAZMAC_SI, qword ptr [rip + son_program_argv]

    CAGIR YAZMAC_A
    OZEL_VEYA YAZMAC_A32, YAZMAC_A32
.Lsys_geri:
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