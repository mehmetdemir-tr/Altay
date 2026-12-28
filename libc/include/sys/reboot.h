#ifndef _SYS_REBOOT_H
#define _SYS_REBOOT_H

// Reboot flags
#define RB_AUTOBOOT     0x01234567  /* Restart system ASAP */
#define RB_HALT_SYSTEM  0xcdef0123  /* Kill CPU / Halt SYS */
#define RB_ENABLE_CAD   0x89abcdef  /* Enable Ctrl-Alt-Del reboot */
#define RB_DISABLE_CAD  0x00000000  /* Disable Ctrl-Alt-Del reboot */
#define RB_POWER_OFF    0x4321fedc  // CUT THE POWER!!
#define RB_SW_SUSPEND   0xd000fce2  /* Suspend system using software suspend */
#define RB_KEXEC        0x45584543  /* Restart using a previously loaded kernel */

#ifdef __cplusplus
extern "C" {

#endif

int reboot(int howto);
#ifdef __cplusplus
}
#endif

#endif // _SYS_REBOOT_H