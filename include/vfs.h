#ifndef VFS_H
#define VFS_H

#include <stdint.h>
#include <stddef.h>

#define VFS_DOSYA      0x01
#define VFS_DIZIN      0x02
#define VFS_BAGLA_NOKTASI 0x04

struct vfs_dugum;

typedef size_t (*oku_fonk_t)(struct vfs_dugum* dugum, size_t konum, size_t boyut, uint8_t* tampon);
typedef size_t (*yaz_fonk_t)(struct vfs_dugum* dugum, size_t konum, size_t boyut, const uint8_t* tampon);
typedef void   (*ac_fonk_t)(struct vfs_dugum* dugum);
typedef void   (*kapat_fonk_t)(struct vfs_dugum* dugum);
typedef struct vfs_dugum* (*dizin_oku_fonk_t)(struct vfs_dugum* dugum, uint32_t indeks);
typedef struct vfs_dugum* (*bul_fonk_t)(struct vfs_dugum* dugum, const char* isim);

typedef struct vfs_dugum {
    char isim[128];
    uint32_t bayraklar;
    uint32_t inode;
    size_t boyut;
    void* ozel_veri;

    oku_fonk_t oku;
    yaz_fonk_t yaz;
    ac_fonk_t ac;
    kapat_fonk_t kapat;
    dizin_oku_fonk_t dizin_oku;
    bul_fonk_t bul;

    struct vfs_dugum* bagli_dugum;
} vfs_dugum_t;

extern vfs_dugum_t* vfs_kok;

void vfs_baslat(vfs_dugum_t* kok_dugum);
size_t vfs_oku(vfs_dugum_t* dugum, size_t konum, size_t boyut, uint8_t* tampon);
size_t vfs_yaz(vfs_dugum_t* dugum, size_t konum, size_t boyut, const uint8_t* tampon);
void vfs_ac(vfs_dugum_t* dugum);
void vfs_kapat(vfs_dugum_t* dugum);
vfs_dugum_t* vfs_dizin_oku(vfs_dugum_t* dugum, uint32_t indeks);
vfs_dugum_t* vfs_bul(vfs_dugum_t* dugum, const char* isim);
vfs_dugum_t* vfs_yol_coz(const char* yol);

#endif
