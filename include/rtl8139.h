#ifndef RTL8139_H
#define RTL8139_H

#include <stdint.h>

int rtl8139_baslat(void);
int rtl8139_gonder(const uint8_t* veri, uint16_t uzunluk);
int rtl8139_al(uint8_t* tampon, uint16_t tampon_boyutu);
void rtl8139_mac_al(uint8_t mac[6]);
int rtl8139_var_mi(void);

#endif
