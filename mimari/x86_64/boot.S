#include "turkishasm.h"

MOD_32BIT

AYARLA ALIGN, 1<<0
AYARLA MEMINFO, 1<<1
AYARLA VIDEO, 1<<2
AYARLA FLAGS, ALIGN | MEMINFO | VIDEO
AYARLA MAGIC, 0x1BADB002
AYARLA CHECKSUM, -(MAGIC + FLAGS)

HARICI main

BOLUM .multiboot
HIZA 4
UZUN MAGIC
UZUN FLAGS
UZUN CHECKSUM
UZUN 0
UZUN 0
UZUN 0
UZUN 0
UZUN 0
UZUN 0
UZUN 0
UZUN 0
UZUN 32

BOLUM BOS_VERI
HIZA 16
stack_bottom:
YER_AYIR 65536
stack_top:

HIZA 4096
pml4_table:
YER_AYIR 4096
pdpt_table:
YER_AYIR 4096
pd_table:
YER_AYIR 4096
pd_table2:
YER_AYIR 4096
pd_table3:
YER_AYIR 4096
pd_table4:
YER_AYIR 4096
HIZA 8
multiboot_bilgi_ptr:
YER_AYIR 8

BOLUM SABIT_VERI_BOLUMU
msg_no_multiboot:
METIN_SONLU "Altay: Multiboot bootloader did not load."
msg_no_cpuid:
METIN_SONLU "Altay: No CPUID support."
msg_no_longmode:
METIN_SONLU "Altay: There is no 64-bit long mode support."

gdt64:
    DORTLU 0x0000000000000000 // 0x00: Null
    DORTLU 0x00209A0000000000 // 0x08: Kernel Code
    DORTLU 0x0000920000000000 // 0x10: Kernel Data
    DORTLU 0x0000F20000000000 // 0x18: User Data
    DORTLU 0x0020FA0000000000 // 0x20: User Code
GENEL gdt64_tss
gdt64_tss:
    DORTLU 0x0000000000000000
    DORTLU 0x0000000000000000
gdt64_ptr:
    KELIME . - gdt64 - 1
    DORTLU gdt64

// 32 bit entry
BOLUM KOD_BOLUMU
GENEL _start
TIP _start, @function
MOD_32BIT
_start:
    YON_BAYRAGI_SIFIRLA
    TASI esp, OFFSET stack_top
    KARSILASTIR YAZMAC_A32, 0x2BADB002
    ESIT_DEGILSE_ATLA .Lno_multiboot
    TASI edi, OFFSET multiboot_bilgi_ptr
    TASI [edi], ebx
    CAGIR check_cpuid
    CAGIR check_long_mode
    CAGIR setup_paging
    CAGIR enable_paging
    GDT_YUKLE [gdt64_ptr]

    YIGINA_AT 0x08
    YIGINA_AT OFFSET long_mode_entry
    retf

.Lhang:
    KESMELERI_KAPAT
1:  ISLEMCIYI_DURDUR
    ATLA 1b

.Lno_multiboot:
    TASI esi, OFFSET msg_no_multiboot
    ATLA vga_error
BOYUT _start, . - _start

TIP check_cpuid, @function
check_cpuid:
    BAYRAKLARI_YIGINA_AT
    YIGINDAN_AL YAZMAC_A32
    TASI YAZMAC_C32, YAZMAC_A32
    OZEL_VEYA YAZMAC_A32, 0x200000
    YIGINA_AT YAZMAC_A32
    YIGINDAN_BAYRAKLARI_AL
    BAYRAKLARI_YIGINA_AT
    YIGINDAN_AL YAZMAC_A32
    YIGINA_AT YAZMAC_C32
    YIGINDAN_BAYRAKLARI_AL
    KARSILASTIR YAZMAC_A32, YAZMAC_C32
    ESITSE_ATLA .Lno_cpuid
    DON
.Lno_cpuid:
    TASI esi, OFFSET msg_no_cpuid
    ATLA vga_error
BOYUT check_cpuid, . - check_cpuid

TIP check_long_mode, @function
check_long_mode:
    TASI YAZMAC_A32, 0x80000000
    cpuid
    KARSILASTIR YAZMAC_A32, 0x80000001
    ALTINDA_ATLA .Lno_longmode
    TASI YAZMAC_A32, 0x80000001
    cpuid
    TEST_ET YAZMAC_D32, 0x20000000
    SIFIRSA_ATLA .Lno_longmode
    DON
.Lno_longmode:
    TASI esi, OFFSET msg_no_longmode
    ATLA vga_error
BOYUT check_long_mode, . - check_long_mode

TIP setup_paging, @function
setup_paging:
    TASI YAZMAC_A32, OFFSET pdpt_table
    VEYA YAZMAC_A32, 0x7
    TASI [pml4_table], YAZMAC_A32

    TASI YAZMAC_A32, OFFSET pd_table
    VEYA YAZMAC_A32, 0x7
    TASI [pdpt_table], YAZMAC_A32

    TASI YAZMAC_A32, OFFSET pd_table2
    VEYA YAZMAC_A32, 0x7
    TASI [pdpt_table + 8], YAZMAC_A32

    TASI YAZMAC_A32, OFFSET pd_table3
    VEYA YAZMAC_A32, 0x7
    TASI [pdpt_table + 16], YAZMAC_A32

    TASI YAZMAC_A32, OFFSET pd_table4
    VEYA YAZMAC_A32, 0x7
    TASI [pdpt_table + 24], YAZMAC_A32

    TASI edi, OFFSET pd_table
    TASI YAZMAC_B32, 0x83
    TASI YAZMAC_C32, 2048
1:
    TASI [edi], YAZMAC_B32
    TOPLA YAZMAC_B32, 0x200000
    TOPLA edi, 8
    DONGU 1b

    TASI edi, OFFSET pd_table
    VEYA dword ptr [edi + 16], 0x4
    VEYA dword ptr [edi + 24], 0x4
    DON
BOYUT setup_paging, . - setup_paging

TIP enable_paging, @function
enable_paging:
    TASI YAZMAC_A32, OFFSET pml4_table
    TASI cr3, YAZMAC_A32

    TASI YAZMAC_A32, cr0
    VE YAZMAC_A32, 0xFFFFFFFB
    VEYA YAZMAC_A32, 0x2
    TASI cr0, YAZMAC_A32

    TASI YAZMAC_A32, cr4
    VEYA YAZMAC_A32, 0x620
    TASI cr4, YAZMAC_A32

    TASI YAZMAC_C32, 0xC0000080
    MSR_OKU
    VEYA YAZMAC_A32, 0x100
    MSR_YAZ

    TASI YAZMAC_A32, cr0
    VEYA YAZMAC_A32, 0x80000000
    TASI cr0, YAZMAC_A32
    DON
BOYUT enable_paging, . - enable_paging

TIP vga_error, @function
vga_error:
    TASI edi, 0xB8000
    TASI ah, 0x07
1:
    BAYT_YUKLE
    TEST_ET YAZMAC_AL, YAZMAC_AL
    SIFIRSA_ATLA .Lhang
    KELIME_YAZ
    ATLA 1b
BOYUT vga_error, . - vga_error

// 64-bit uzun mod
MOD_64BIT
GENEL long_mode_entry
TIP long_mode_entry, @function
long_mode_entry:
    TASI ax, 0x10
    TASI ds, ax
    TASI es, ax
    TASI fs, ax
    TASI gs, ax
    TASI ss, ax

    TASI YIGIN_UC, OFFSET stack_top
    TASI edi, [multiboot_bilgi_ptr]
    CAGIR main

    KESMELERI_KAPAT
1:  ISLEMCIYI_DURDUR
    ATLA 1b
BOYUT long_mode_entry, . - long_mode_entry