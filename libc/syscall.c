#include <stdint.h>
#include <stddef.h>
#include "syscall.h"

static inline int64_t __syscall6(uint64_t no, uint64_t a1, uint64_t a2, uint64_t a3, uint64_t a4, uint64_t a5, uint64_t a6) {
    int64_t ret;
    register uint64_t r10 __asm__("r10") = a4;
    register uint64_t r8  __asm__("r8")  = a5;
    register uint64_t r9  __asm__("r9")  = a6;
    __asm__ volatile (
        "int $0x80"
        : "=a"(ret)
        : "a"(no), "D"(a1), "S"(a2), "d"(a3), "r"(r10), "r"(r8), "r"(r9)
        : "memory"
    );
    return ret;
}

int64_t sys_yazdir(const char* metin, uint8_t renk) {
    return __syscall6(SYS_YAZDIR, (uint64_t)metin, (uint64_t)renk, 0, 0, 0, 0);
}

int64_t sys_ac(const char* yol) {
    return __syscall6(SYS_AC, (uint64_t)yol, 0, 0, 0, 0, 0);
}

int64_t sys_oku(int64_t fd, void* tampon, uint64_t uzunluk) {
    return __syscall6(SYS_OKU, (uint64_t)fd, (uint64_t)tampon, (uint64_t)uzunluk, 0, 0, 0);
}

int64_t sys_yaz(int64_t fd, const void* tampon, uint64_t uzunluk) {
    return __syscall6(SYS_YAZ, (uint64_t)fd, (uint64_t)tampon, (uint64_t)uzunluk, 0, 0, 0);
}

int64_t sys_kapat(int64_t fd) {
    return __syscall6(SYS_KAPAT, (uint64_t)fd, 0, 0, 0, 0, 0);
}

int64_t sys_boyut(int64_t fd) {
    return __syscall6(SYS_BOYUT, (uint64_t)fd, 0, 0, 0, 0, 0);
}

int64_t sys_konum(int64_t fd, uint64_t konum) {
    return __syscall6(SYS_KONUM, (uint64_t)fd, (uint64_t)konum, 0, 0, 0, 0);
}

int64_t sys_calistir(uint64_t giris, uint64_t yigin) {
    return __syscall6(SYS_CALISTIR, giris, yigin, 0, 0, 0, 0);
}

int64_t sys_dosya_calistir(const char* yol, const char* const* argv) {
    return __syscall6(SYS_CALISTIR, (uint64_t)yol, (uint64_t)argv, 0, 0, 0, 0);
}

int64_t sys_uname(void* buf) {
    return __syscall6(SYS_UNAME, (uint64_t)buf, 0, 0, 0, 0, 0);
}

int64_t sys_dizin_oku(const char* yol, uint32_t indeks, char* isim_tampon) {
    return __syscall6(SYS_DIZIN_OKU, (uint64_t)yol, (uint64_t)indeks, (uint64_t)isim_tampon, 0, 0, 0);
}

int64_t sys_execve(const char* yol, const char* const* argv) {
    return __syscall6(SYS_CALISTIR, (uint64_t)yol, (uint64_t)argv, 0, 0, 0, 0);
}

int64_t sys_pipe(void* fds) {
    return __syscall6(SYS_PIPE, (uint64_t)fds, 0, 0, 0, 0, 0);
}

int64_t sys_dup2(int64_t eski_fd, int64_t yeni_fd) {
    return __syscall6(SYS_DUP2, (uint64_t)eski_fd, (uint64_t)yeni_fd, 0, 0, 0, 0);
}

void sys_cikis(int64_t kod) {
    __syscall6(SYS_CIKIS, (uint64_t)kod, 0, 0, 0, 0, 0);
    for(;;) { __asm__ volatile("hlt"); }
}

int64_t sys_net_dhcp(void) {
    return __syscall6(SYS_NET_DHCP, 0, 0, 0, 0, 0, 0);
}

int64_t sys_net_ping(uint32_t ip, uint16_t seq, uint32_t timeout_ms) {
    return __syscall6(SYS_NET_PING, (uint64_t)ip, (uint64_t)seq, (uint64_t)timeout_ms, 0, 0, 0);
}

int64_t sys_net_cfg(void* out) {
    return __syscall6(SYS_NET_CFG, (uint64_t)out, 0, 0, 0, 0, 0);
}
