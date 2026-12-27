#ifndef _DIRENT_H
#define _DIRENT_H

#include <stdint.h>
#include <stddef.h>
#include "syscall.h"

struct dirent {
    char d_name[256];
};

typedef struct {
    int aktif;
    char yol[256];
    uint32_t indeks;
    struct dirent mevcut;
} DIR;

static DIR _dir_havuz[8];

static inline DIR* opendir(const char* name) {
    if (!name || name[0] == '\0') return NULL;

    char test_isim[256];
    int64_t durum = sys_dizin_oku(name, 0, test_isim);
    if (durum < 0) return NULL;

    for (int i = 0; i < 8; i++) {
        if (!_dir_havuz[i].aktif) {
            _dir_havuz[i].aktif = 1;
            _dir_havuz[i].indeks = 0;
            size_t j = 0;
            while (name[j] != '\0' && j < 255) {
                _dir_havuz[i].yol[j] = name[j];
                j++;
            }
            _dir_havuz[i].yol[j] = '\0';
            return &_dir_havuz[i];
        }
    }
    return NULL;
}

static inline struct dirent* readdir(DIR* dirp) {
    if (!dirp || !dirp->aktif) return NULL;

    int64_t sonuc = sys_dizin_oku(dirp->yol, dirp->indeks, dirp->mevcut.d_name);
    if (sonuc <= 0) {
        return NULL;
    }
    dirp->indeks++;
    return &dirp->mevcut;
}

static inline int closedir(DIR* dirp) {
    if (!dirp) return -1;
    dirp->aktif = 0;
    return 0;
}

#endif
