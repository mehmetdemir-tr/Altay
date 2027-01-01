#ifndef TURKISHC_COMPAT_STDIO_H
#define TURKISHC_COMPAT_STDIO_H

#include <stddef.h>

typedef struct __turkishc_compat_FILE FILE;

extern FILE* stdin;
extern FILE* stdout;
extern FILE* stderr;

int printf(const char* bicim, ...);
int fprintf(FILE* akis, const char* bicim, ...);
int snprintf(char* hedef, size_t boyut, const char* bicim, ...);
int putchar(int c);
int remove(const char* yol);

#endif
