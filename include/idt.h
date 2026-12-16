#ifndef IDT_H
#define IDT_H

#include <stdint.h>

struct idt_girdisi {
    uint16_t adres_alt;
    uint16_t secici;
    uint8_t  ist;
    uint8_t  ozellikler;
    uint16_t adres_orta;
    uint32_t adres_ust;
    uint32_t ayrilmis;
} __attribute__((packed));

struct idt_isaretci {
    uint16_t sinir;
    uint64_t taban;
} __attribute__((packed));

struct kesme_cercevesi {
    uint64_t r15, r14, r13, r12, r11, r10, r9, r8;
    uint64_t rbp, rdi, rsi, rdx, rcx, rbx, rax;
    uint64_t kesme_no, hata_kodu;
    uint64_t rip, cs, rflags, rsp, ss;
} __attribute__((packed));

void idt_baslat(void);
void idt_kapi_ayarla(uint8_t vektor, void* isleyici, uint8_t ozellikler);

#endif
