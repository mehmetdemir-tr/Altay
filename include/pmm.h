#ifndef PMM_H
#define PMM_H

#include <stdint.h>
#include <stddef.h>

#define SAYFA_BOYUTU 4096ULL // 4 KiB

void pmm_baslat(uint64_t toplam_ram_bayt);
uint64_t pmm_sayfa_ayir(void);
void pmm_sayfa_serbest_birak(uint64_t fiziksel_adres);
uint64_t pmm_bos_sayfa_sayisi(void);

#endif
