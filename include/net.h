#ifndef NET_H
#define NET_H

#include <stdint.h>

typedef struct {
    uint32_t ip;
    uint32_t mask;
    uint32_t gateway;
    uint32_t dns;
    uint8_t mac[6];
    int hazir;
} net_cfg_t;

void net_baslat(void);
int net_hazir_mi(void);
net_cfg_t* net_cfg_al(void);

void net_poll(void);
int net_ping(uint32_t hedef_ip, uint16_t seq, uint32_t timeout_ms);
int net_dhcp(void);
void net_ip_yaz(uint32_t ip, char* out);

uint32_t net_ip_parse(const char* s);

#endif
