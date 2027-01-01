#ifndef GRAFIK_H
#define GRAFIK_H

#include <stdint.h>

void grafik_multiboot_ayarla(uint64_t mb_addr);
void grafik_baslat(void);
void grafik_yaz_metin(const char* metin, uint8_t vga_renk);
void grafik_tus_isle(uint8_t bayt);
void grafik_ciz(void);
int grafik_aktif_mi(void);

#endif
