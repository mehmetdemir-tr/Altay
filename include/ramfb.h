#ifndef RAMFB_H
#define RAMFB_H

#include <stdint.h>

#define RAMFB_GENISLIK 640u
#define RAMFB_YUKSEKLIK 480u
#define RAMFB_STRIDE (RAMFB_GENISLIK * 4u)
#define RAMFB_ADRES 0x04000000ULL
#define RAMFB_BOYUT ((uint64_t)RAMFB_STRIDE * (uint64_t)RAMFB_YUKSEKLIK)

int ramfb_baslat(void);
uint32_t* ramfb_tampon(void);
uint32_t ramfb_aktif_mi(void);

#endif
