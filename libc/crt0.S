#include "turkishasm.h"

BOLUM KOD_BOLUMU.entry
GENEL _start
HARICI main

_start:
    VE YIGIN_UC, -16
    CAGIR main
    TASI YAZMAC_DI, YAZMAC_A
    YAZMACI_SIFIRLA()
    TAMSAYI 0x80
1:
    ISLEMCIYI_DURDUR
    ATLA 1b