#ifndef TURKCE_ASM_H
#define TURKCE_ASM_H

.intel_syntax noprefix

// Yazmaçlar
#define YAZMAC_A   rax
#define YAZMAC_B   rbx
#define YAZMAC_C   rcx
#define YAZMAC_D   rdx
#define YAZMAC_SI  rsi
#define YAZMAC_DI  rdi
#define YIGIN_TABAN rbp
#define YIGIN_UC   rsp
#define YAZMAC_8   r8
#define YAZMAC_9   r9
#define YAZMAC_10  r10
#define YAZMAC_11  r11
#define YAZMAC_12  r12
#define YAZMAC_13  r13
#define YAZMAC_14  r14
#define YAZMAC_15  r15
#define TAMSAYI int

// 32-bit Sub-registerlar
#define YAZMAC_A32 eax
#define YAZMAC_B32 ebx
#define YAZMAC_C32 ecx
#define YAZMAC_D32 edx

// 8-bit Sub-registerlar
#define YAZMAC_AL  al
#define YAZMAC_BL  bl
#define YAZMAC_CL  cl
#define YAZMAC_DL  dl
#define YON_BAYRAGI_SIFIRLA cld
#define YON_BAYRAGI_KUR     std

// Veri Yığın
#define TASI        mov
#define ADRES_YUKLE lea
#define DEGISTIR    xchg
#define YIGINA_AT   push
#define YIGINDAN_AL pop
#define BAYRAKLARI_YIGINA_AT    pushfd
#define YIGINDAN_BAYRAKLARI_AL  popfd
#define YIGIN_UC32 esp

// Aritmetik
#define TOPLA       add
#define CIKAR       sub
#define CARP        imul
#define BOL         idiv
#define ARTIR       inc
#define AZALT       dec
#define ISARET_DEGISTIR neg

// Logic
#define VE          and
#define VEYA        or
#define OZEL_VEYA   xor
#define DEGIL       not
#define SOLA_KAYDIR shl
#define SAGA_KAYDIR shr
#define ISLEMCIYI_DURDUR hlt
#define BOYUT .size

// Kontrol
#define KARSILASTIR       cmp
#define TEST_ET           test
#define ATLA              jmp
#define ALTINDA_ATLA      jb
#define USTUNDE_ATLA      ja
#define ALTINDA_ESITSE_ATLA jbe
#define USTUNDE_ESITSE_ATLA jae
#define ESITSE_ATLA       je
#define ESIT_DEGILSE_ATLA jne
#define BUYUKSE_ATLA      jg
#define KUCUKSE_ATLA      jl
#define BUYUK_ESITSE_ATLA jge
#define KUCUK_ESITSE_ATLA jle
#define SIFIRSA_ATLA      jz
#define SIFIR_DEGILSE_ATLA jnz
#define DONGU             loop
#define CAGIR             call
#define DON               ret
#define ISLEM_YOK         nop
#define BOLUM .section
#define HIZA .align
#define UZUN .long
#define YER_AYIR .skip
#define GDT_YUKLE lgdt
#define MSR_OKU rdmsr
#define MSR_YAZ wrmsr
#define BAYT_YUKLE lodsb
#define BAYT_YAZ stosb
#define KELIME_YAZ stosw
#define UZUN_YAZ stosd
#define DORTLU_YAZ stosq

// Linux / UNIX syscalls
#define SISTEM_CAGRISI    syscall
#define SISCAGRISI        syscall
#define STANDART_GIRDI    0
#define STANDART_CIKTI    1
#define STANDART_HATA     2

#if defined(__linux__)
    #define SYS_OKU       0
    #define SYS_YAZ       1
    #define SYS_AC        2
    #define SYS_KAPAT     3
    #define SYS_CIKIS     60
#elif defined(__FreeBSD__) || defined(__OpenBSD__) || defined(__NetBSD__) || defined(__APPLE__)
    #if defined(__APPLE__)
        #define SYS_OKU   0x2000003
        #define SYS_YAZ   0x2000004
        #define SYS_AC    0x2000005
        #define SYS_KAPAT 0x2000006
        #define SYS_CIKIS 0x2000001
    #else
        #define SYS_OKU   3
        #define SYS_YAZ   4
        #define SYS_AC    5
        #define SYS_KAPAT 6
        #define SYS_CIKIS 1
    #endif
#endif

#define KOD_BOLUMU   .text
#define VERI_BOLUMU  .data
#define BOS_VERI     .bss
#define GENEL        .global
#define METIN        .ascii
#define METIN_SONLU  .asciz
#define BAYT         .byte
#define SAYI_32      .long
#define SAYI_64      .quad
#define MOD_16BIT   .code16
#define MOD_32BIT   .code32
#define MOD_64BIT   .code64
#define AYARLA .set
#define HARICI .extern
#define SABIT_VERI_BOLUMU .rodata
#define DORTLU .quad
#define TIP .type
#define KELIME .word
#define KESMELERI_KAPAT cli
#define KESMELERI_AC sti

.macro YAZDIR metin_etiketi, uzunluk
    TASI YAZMAC_A, SYS_YAZ
    TASI YAZMAC_DI, STANDART_CIKTI
    ADRES_YUKLE YAZMAC_SI, [rip + \metin_etiketi]
    TASI YAZMAC_D, \uzunluk
    SISTEM_CAGRISI
.endm

.macro CIKIS kod=0
    TASI YAZMAC_A, SYS_CIKIS
    TASI YAZMAC_DI, \kod
    SISTEM_CAGRISI
.endm

// Kısayollar
#define YAZMACA_TASI(deger)          mov rax, deger
#define YAZMACA_TOPLA(deger)         add rax, deger
#define YAZMACTAN_CIKAR(deger)       sub rax, deger
#define YAZMACI_CARP(deger)          imul rax, deger
#define YAZMACI_KARSILASTIR(deger)   cmp rax, deger
#define YAZMACI_SIFIRLA()            xor rax, rax
#define YAZMAC_SIFIRLA(yazmac)       xor yazmac, yazmac

#endif
