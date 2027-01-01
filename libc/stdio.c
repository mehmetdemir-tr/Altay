#include <stdio.h>
#include "syscall.h"

#define DEFAULT_COLOR 0x0A

int putchar(int c) {
    if (c == '\t') {
        sys_yazdir("    ", DEFAULT_COLOR);
        return '\t';
    }
    char buf[2];
    buf[0] = (char)c;
    buf[1] = '\0';
    sys_yazdir(buf, DEFAULT_COLOR);
    return (unsigned char)c;
}


int puts(const char* s) {
    sys_yazdir(s, DEFAULT_COLOR);
    sys_yazdir("\n", DEFAULT_COLOR);
    return 0;
}

int getchar(void) {
    char c = 0;
    if (sys_oku(0, &c, 1) <= 0) {
        return EOF;
    }
    return (unsigned char)c;
}

char* gets_s(char* buf, size_t max_len) {
    if (!buf || max_len == 0) return NULL;

    size_t i = 0;
    while (i < max_len - 1) {
        int c = getchar();
        if (c == EOF) {
            break;
        }
        if (c == '\n') {
            putchar('\n');
            break;
        }
        if (c == '\b') {
            if (i > 0) {
                i--;
                putchar('\b');
                putchar(' ');
                putchar('\b');
            }
            continue;
        }
        buf[i++] = (char)c;
        putchar(c);
    }
    buf[i] = '\0';
    return buf;
}


static void print_uint(unsigned long val, int base) {
    char digits[] = "0123456789abcdef";
    char buf[32];
    int i = 0;

    if (val == 0) {
        putchar('0');
        return;
    }
    while (val > 0) {
        buf[i++] = digits[val % base];
        val /= base;
    }
    while (i > 0) {
        putchar(buf[--i]);
    }
}

int printf(const char* fmt, ...) {
    va_list args;
    va_start(args, fmt);

    char out[256];
    size_t idx = 0;

    for (size_t i = 0; fmt[i] != '\0'; i++) {
        if (fmt[i] != '%') {
            out[idx++] = fmt[i];
            if (idx == sizeof(out) - 1) {
                out[idx] = '\0';
                sys_yazdir(out, DEFAULT_COLOR);
                idx = 0;
            }
            continue;
        }

        if (idx > 0) {
            out[idx] = '\0';
            sys_yazdir(out, DEFAULT_COLOR);
            idx = 0;
        }

        i++;
        int sol_hizala = 0;
        int genislik = 0;
        if (fmt[i] == '-') {
            sol_hizala = 1;
            i++;
        }
        while (fmt[i] >= '0' && fmt[i] <= '9') {
            genislik = genislik * 10 + (fmt[i] - '0');
            i++;
        }

        switch (fmt[i]) {
            case 's': {
                const char* s = va_arg(args, const char*);
                const char* metin = s ? s : "(null)";
                int uzunluk = 0;
                while (metin[uzunluk] != '\0') uzunluk++;

                if (!sol_hizala && genislik > uzunluk) {
                    for (int p = 0; p < genislik - uzunluk; p++) putchar(' ');
                }
                sys_yazdir(metin, DEFAULT_COLOR);
                if (sol_hizala && genislik > uzunluk) {
                    for (int p = 0; p < genislik - uzunluk; p++) putchar(' ');
                }
                break;
            }
            case 'c': {
                char c = (char)va_arg(args, int);
                putchar(c);
                break;
            }
            case 'd': {
                int v = va_arg(args, int);
                if (v < 0) {
                    putchar('-');
                    print_uint((unsigned int)(-(long)v), 10);
                } else {
                    print_uint((unsigned int)v, 10);
                }
                break;
            }
            case 'u': {
                unsigned int v = va_arg(args, unsigned int);
                print_uint(v, 10);
                break;
            }
            case 'x': {
                unsigned int v = va_arg(args, unsigned int);
                print_uint(v, 16);
                break;
            }
            case '%':
                putchar('%');
                break;
            default:
                putchar('%');
                putchar(fmt[i]);
                break;
        }
    }

    if (idx > 0) {
        out[idx] = '\0';
        sys_yazdir(out, DEFAULT_COLOR);
    }

    va_end(args);
    return 0;
}

#include "syscall.h"
#include "utsname.h"

int uname(struct utsname *buf)
{
    return (int)sys_uname(buf);
}
