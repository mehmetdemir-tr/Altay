#ifndef _ALTAY_PORT_H
#define _ALTAY_PORT_H

#include <stdint.h>

static inline void port_yaz8(uint16_t port, uint8_t veri) {
    __asm__ volatile ("outb %0, %1" : : "a"(veri), "Nd"(port));
}

static inline uint8_t port_oku8(uint16_t port) {
    uint8_t sonuc;
    __asm__ volatile ("inb %1, %0" : "=a"(sonuc) : "Nd"(port));
    return sonuc;
}

#endif
