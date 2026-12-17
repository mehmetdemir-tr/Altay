#ifndef ALTAYFS_H
#define ALTAYFS_H

#include <stdint.h>
#include <stddef.h>
#include "blok.h"

#define ALTAYFS_SIHIR              0x53465941u   /* "AFSY" */
#define ALTAYFS_BLOK_BOYUT         512
#define ALTAYFS_INODE_BOYUT        128
#define ALTAYFS_DIZIN_GIRDI_BOYUT  64
#define ALTAYFS_DOGRUDAN_BLOK      12

#define ALTAYFS_TIP_DOSYA  1
#define ALTAYFS_TIP_DIZIN  2

typedef struct {
    uint32_t sihir;
    uint32_t surum;
    uint32_t blok_boyutu;
    uint32_t ayrilmis;
    uint64_t toplam_blok;
    uint64_t toplam_inode;
    uint64_t kok_inode;
    uint64_t blok_bitmap_bas;
    uint64_t inode_bitmap_bas;
    uint64_t inode_tablo_bas;
    uint64_t veri_bas;
} __attribute__((packed)) altayfs_superblok_t;

typedef struct {
    uint16_t tip;
    uint16_t izinler;
    uint32_t baglanti;
    uint64_t boyut;
    uint64_t zaman;
    uint64_t dogrudan[ALTAYFS_DOGRUDAN_BLOK];
    uint64_t dolayli;
} __attribute__((packed)) altayfs_inode_t;

typedef struct {
    uint64_t inode;
    uint8_t  tip;
    char     isim[55];
} __attribute__((packed)) altayfs_dizin_girdisi_t;

typedef struct {
    blok_cihaz_t*       cihaz;
    altayfs_superblok_t sb;
} altayfs_t;

typedef void (*altayfs_gez_cb)(const char* isim, uint64_t ino, uint8_t tip);

altayfs_t* altayfs_bicimlendir(blok_cihaz_t* cihaz);
altayfs_t* altayfs_baslat(blok_cihaz_t* cihaz);

uint64_t altayfs_yol_coz(altayfs_t* fs, const char* yol);
int      altayfs_olustur(altayfs_t* fs, const char* yol, uint16_t tip);
int      altayfs_sil(altayfs_t* fs, const char* yol);
int64_t  altayfs_oku(altayfs_t* fs, uint64_t ino, uint64_t konum,
                     uint64_t boyut, void* tampon);
int64_t  altayfs_yaz(altayfs_t* fs, uint64_t ino, uint64_t konum,
                     uint64_t boyut, const void* tampon);
void     altayfs_dizin_gez(altayfs_t* fs, uint64_t dizin_ino, altayfs_gez_cb cb);

#endif