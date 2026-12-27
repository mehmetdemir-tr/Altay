#ifndef _SYS_UTSNAME_H
#define _SYS_UTSNAME_H

#include "syscall.h"

static inline int uname(struct utsname *buf)
{
    return (int)sys_uname(buf);
}

#endif
