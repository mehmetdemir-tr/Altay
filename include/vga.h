#ifndef VGA_H
#define VGA_H

#include <stdint.h>

enum VGARenk {
    RENK_SIYAH        = 0,
    RENK_MAVI         = 1,
    RENK_YESIL        = 2,
    RENK_TURKUAZ      = 3,
    RENK_KIRMIZI      = 4,
    RENK_MOR          = 5,
    RENK_KAHVERENGI   = 6,
    RENK_ACIK_GRI     = 7,
    RENK_KOYU_GRI     = 8,
    RENK_ACIK_MAVI    = 9,
    RENK_ACIK_YESIL   = 10,
    RENK_ACIK_TURKUAZ = 11,
    RENK_ACIK_KIRMIZI = 12,
    RENK_BEYAZ        = 15,
};

uint8_t vga_renk_olustur(enum VGARenk yazi, enum VGARenk arkaplan);
void ekrani_temizle(void); // <-- Ekranı temizler
void yazdirk(const char* metin, uint8_t renk); // <-- Metin yazdırır
void syazdirk(uint64_t deger, uint8_t renk); // <-- Sayı yazdırır

#endif
