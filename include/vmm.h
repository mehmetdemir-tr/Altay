#ifndef VMM_H
#define VMM_H

#include <stdint.h>

#define SAYFA_MEVCUT    (1ULL << 0)
#define SAYFA_YAZILIR   (1ULL << 1)
#define SAYFA_KULLANICI (1ULL << 2)
#define SAYFA_BUYUK     (1ULL << 7) // 2 MiB sayfa

uint64_t* vmm_yeni_adres_alani_olustur(void);
void vmm_sayfa_esle(uint64_t* pml4, uint64_t sanal_adres, uint64_t fiziksel, uint64_t bayraklar);
void vmm_adres_alani_yok_et(uint64_t* pml4);
void vmm_cr3_yukle(uint64_t pml4_fiziksel);
uint64_t vmm_mevcut_cr3(void);

#endif
