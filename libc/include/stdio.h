#ifndef _ALTAY_STDIO_H
#define _ALTAY_STDIO_H

#include <stdarg.h>
#include <stddef.h>

#define EOF (-1)

int putchar(int c);
int puts(const char* s);
int printf(const char* fmt, ...);
int getchar(void);
char* gets_s(char* buf, size_t max_len);

static inline void perror(const char *s)
{
    if (s && *s) {
        printf("%s: error\n", s);
    } else {
        printf("error occured.\n");
    }
}


#endif
