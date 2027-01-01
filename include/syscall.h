#ifndef SYSCALL_H
#define SYSCALL_H

#include <stdint.h>
#include <stddef.h>

#define SYS_CIKIS   0
#define SYS_YAZDIR  1
#define SYS_AC      2
#define SYS_OKU     3
#define SYS_YAZ     4
#define SYS_KAPAT   5
#define SYS_BOYUT   6
#define SYS_KONUM   7
#define SYS_CALISTIR 8
#define SYS_UNAME   9
#define SYS_DIZIN_OKU 10
#define SYS_PIPE    11
#define SYS_DUP2    12
#define SYS_REBOOT 13
#define SYS_NET_DHCP 14
#define SYS_NET_PING 15
#define SYS_NET_CFG  16

typedef struct syscall_cercevesi {
    uint64_t no;
    uint64_t a1, a2, a3, a4, a5, a6;
} syscall_cercevesi_t;

void syscall_baslat(void);
int64_t syscall_listesi(syscall_cercevesi_t* c);
int64_t sys_calistir(uint64_t giris, uint64_t yigin);
int64_t sys_dosya_calistir(const char* yol, const char* const* argv);
int64_t sys_uname(void* buf);
int64_t sys_yazdir(const char* metin, uint8_t renk);
int64_t sys_ac(const char* yol);
int64_t sys_oku(int64_t fd, void* tampon, uint64_t uzunluk);
int64_t sys_yaz(int64_t fd, const void* tampon, uint64_t uzunluk);
int64_t sys_kapat(int64_t fd);
int64_t sys_dizin_oku(const char* yol, uint32_t indeks, char* isim_tampon);
int64_t sys_execve(const char* yol, const char* const* argv);
void sys_cikis(int64_t kod);
int64_t sys_net_dhcp(void);
int64_t sys_net_ping(uint32_t ip, uint16_t seq, uint32_t timeout_ms);
int64_t sys_net_cfg(void* out);


extern uint64_t syscall_geri_rsp;
extern uint64_t syscall_geri_rip;

#endif
