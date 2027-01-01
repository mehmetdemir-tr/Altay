#ifndef ISTISNA_A64_H
#define ISTISNA_A64_H

#include <stdint.h>

typedef struct __attribute__((packed)) istisna_cercevesi {
    uint64_t x[31];
    uint64_t elr;
    uint64_t spsr;
    uint64_t sp_el0;
} istisna_cercevesi_t;

#endif
