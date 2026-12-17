#ifndef BLOK_H
#define BLOK_H

#include <stdint.h>
#include <stddef.h>

typedef struct blok_cihaz blok_cihaz_t;

typedef int (*blok_io_fonk_t)(blok_cihaz_t* cihaz, uint64_t lba, uint32_t adet, void* tampon);

struct blok_cihaz {
    uint32_t sektor_boyutu;
    uint64_t sektor_sayisi;
    void* ozel;
    blok_io_fonk_t oku;
    blok_io_fonk_t yaz;
};

// 512 Baytlık
int blok_oku(blok_cihaz_t* cihaz, uint64_t lba, void* tampon);
int blok_yaz(blok_cihaz_t* cihaz, uint64_t lba, void* tampon);

void blok_onbellek_temizle(blok_cihaz_t* cihaz);
void blok_onbellek_sifirla(void);

blok_cihaz_t* ramdisk_olustur(void);

#endif