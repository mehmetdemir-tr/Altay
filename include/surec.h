#ifndef SUREC_H
#define SUREC_H

#include <stdint.h>
#include "vfs.h"

#define MAKS_SUREC 32
#define CEKIRDEK_YIGIN_BOYUTU 8192
#define MAKS_ACIK_DOSYA 32

#define SUREC_BOS       0
#define SUREC_HAZIR     1
#define SUREC_CALISIYOR 2
#define SUREC_BEKLIYOR  3
#define SUREC_BITTI     4

#define FD_TIP_BOS     0
#define FD_TIP_KONSOL  1
#define FD_TIP_DOSYA   2
#define FD_TIP_BORU    3

typedef struct boru_tamponu {
    uint8_t veri[4096];
    uint32_t okuma_konumu;
    uint32_t yazma_konumu;
    uint32_t dolu_bayt;
    int32_t okuyucu_sayisi;
    int32_t yazici_sayisi;
} boru_tamponu_t;

typedef struct fd_girdisi {
    uint8_t tip;
    uint8_t kip; // 1 = Okuma, 2 = Yazma, 3 = Okuma+Yazma
    vfs_dugum_t* dugum;
    boru_tamponu_t* boru;
    uint64_t konum;
} fd_girdisi_t;

typedef struct __attribute__((packed)) cpu_baglami {
    uint64_t r15, r14, r13, r12, r11, r10, r9, r8;
    uint64_t rbp, rdi, rsi, rdx, rcx, rbx, rax;
    uint64_t rip, cs, rflags, rsp, ss;
} cpu_baglami_t;

typedef struct pcb {
    int64_t pid;
    int64_t ebeveyn_pid;
    uint8_t durum;
    int64_t cikis_kodu;
    uint64_t cr3;
    uint64_t cekirdek_yigin_taban;
    uint64_t cekirdek_rsp;
    fd_girdisi_t fd_tablo[MAKS_ACIK_DOSYA];
} pcb_t;

void zamanlayici_baslat(void);
uint64_t zamanlayici_tik(uint64_t mevcut_rsp);
pcb_t* aktif_surec_al(void);
int64_t surec_olustur(uint64_t giris, uint64_t kullanici_yigin, uint64_t cr3, int64_t ebeveyn_pid);

#endif
