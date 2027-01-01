#ifndef RTL8169_H
#define RTL8169_H

#include <stdint.h>

int rtl8169_baslat(void);
int rtl8169_gonder(const uint8_t* veri, uint16_t uzunluk);
int rtl8169_al(uint8_t* tampon, uint16_t tampon_boyutu);
void rtl8169_mac_al(uint8_t mac[6]);
int rtl8169_var_mi(void);

#endif
