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
#define SYS_REBOOT 13

typedef struct syscall_cercevesi {
    uint64_t no;
    uint64_t a1, a2, a3, a4, a5, a6;
} syscall_cercevesi_t;

void syscall_baslat(void);
int64_t syscall_listesi(syscall_cercevesi_t* c);
int64_t sys_calistir(uint64_t giris, uint64_t yigin);
int64_t sys_dosya_calistir(const char* yol, const char* const* argv);


extern uint64_t syscall_geri_rsp;
extern uint64_t syscall_geri_rip;


static inline int64_t sys_cagri6(uint64_t no, uint64_t a1, uint64_t a2,
                                 uint64_t a3, uint64_t a4, uint64_t a5, uint64_t a6)
{
    int64_t sonuc;
    register uint64_t r10 __asm__("r10") = a4;
    register uint64_t r8  __asm__("r8")  = a5;
    register uint64_t r9  __asm__("r9")  = a6;
    __asm__ volatile (
        "int $0x80"
        : "=a"(sonuc)
        : "a"(no), "D"(a1), "S"(a2), "d"(a3), "r"(r10), "r"(r8), "r"(r9)
        : "rcx", "r11", "memory"
    );
    return sonuc;
}

static inline int64_t sys_yazdir(const char* metin, uint8_t renk)
{
    return sys_cagri6(SYS_YAZDIR, (uint64_t)metin, (uint64_t)renk, 0, 0, 0, 0);
}

static inline int64_t sys_ac(const char* yol)
{
    return sys_cagri6(SYS_AC, (uint64_t)yol, 0, 0, 0, 0, 0);
}

static inline int64_t sys_oku(int64_t fd, void* tampon, size_t boyut)
{
    return sys_cagri6(SYS_OKU, (uint64_t)fd, (uint64_t)tampon, (uint64_t)boyut, 0, 0, 0);
}

static inline int64_t sys_yaz(int64_t fd, const void* tampon, size_t boyut)
{
    return sys_cagri6(SYS_YAZ, (uint64_t)fd, (uint64_t)tampon, (uint64_t)boyut, 0, 0, 0);
}

static inline int64_t sys_kapat(int64_t fd)
{
    return sys_cagri6(SYS_KAPAT, (uint64_t)fd, 0, 0, 0, 0, 0);
}

static inline int64_t sys_boyut(int64_t fd)
{
    return sys_cagri6(SYS_BOYUT, (uint64_t)fd, 0, 0, 0, 0, 0);
}

static inline int64_t sys_konum(int64_t fd, uint64_t konum)
{
    return sys_cagri6(SYS_KONUM, (uint64_t)fd, konum, 0, 0, 0, 0);
}

static inline void sys_cikis(int64_t kod)
{
    sys_cagri6(SYS_CIKIS, (uint64_t)kod, 0, 0, 0, 0, 0);
}

static inline int64_t sys_exec(const char* yol) {
    return sys_cagri6(SYS_CALISTIR, (uint64_t)yol, 0, 0, 0, 0, 0);
}

#define SYS_UNAME 9

struct utsname {
    char sysname[65];
    char nodename[65];
    char release[65];
    char version[65];
    char machine[65];
};

static inline int64_t sys_uname(struct utsname* buf)
{
    return sys_cagri6(SYS_UNAME, (uint64_t)buf, 0, 0, 0, 0, 0);
}

static inline int64_t sys_execve(const char* yol, const char* const* argv)
{
    return sys_cagri6(SYS_CALISTIR, (uint64_t)yol, (uint64_t)argv, 0, 0, 0, 0);
}

#define SYS_DIZIN_OKU 10
#define SYS_PIPE 11
#define SYS_DUP2 12

static inline int64_t sys_dizin_oku(const char* yol, uint32_t indeks, char* isim_tampon)
{
    return sys_cagri6(SYS_DIZIN_OKU, (uint64_t)yol, (uint64_t)indeks, (uint64_t)isim_tampon, 0, 0, 0);
}

static inline int64_t sys_pipe(int32_t* fds)
{
    return sys_cagri6(SYS_PIPE, (uint64_t)fds, 0, 0, 0, 0, 0);
}

static inline int64_t sys_dup2(int64_t eski_fd, int64_t yeni_fd)
{
    return sys_cagri6(SYS_DUP2, (uint64_t)eski_fd, (uint64_t)yeni_fd, 0, 0, 0, 0);
}


#endif