# Altay Architecture

This document describes the current Altay kernel architecture: boot flow, memory layout,
interrupts, system calls, and the filesystem stack. It reflects the current state of the
repository, including its limitations.

## Overview

Altay is a monolithic 64-bit kernel. Everything runs in ring 0: kernel code, drivers,
filesystems, and the optional `/init` program loaded from the TAR initrd. The kernel is
linked at 2 MiB and booted by GRUB using Multiboot.

```
GRUB (Multiboot)
   │
   ▼
boot.S  (32-bit → long mode, page tables, GDT)
   │
   ▼
cekirdek/altay.turkc  (ana_fonksiyon)
   ├── idt_baslat()
   ├── syscall_baslat()
   ├── tar_baslat()           optional initrd
   └── AltayFS demo on RAM disk
```

## Boot Flow

1. **GRUB** loads the kernel ELF and jumps to `_start` in `mimari/x86_64/boot.S` in
   32-bit protected mode with the Multiboot magic in `EAX` and info pointer in `EBX`.
2. **`boot.S`** sets up a stack, verifies Multiboot/CPUID/long mode support, builds
   initial page tables (PML4/PDPT/PD), enables PAE and long mode, loads the 64-bit GDT,
   and jumps into 64-bit code.
3. The 64-bit entry stores the Multiboot info pointer and calls the C kernel entry
   (`main`, written as `ana_fonksiyon` in `cekirdek/altay.turkc`).
4. **`ana_fonksiyon`** clears the screen, initializes the IDT and the syscall gate,
   then starts the filesystem demo and the `/init` test (if a TAR initrd is present).
   The current demo ends in an infinite `hlt` loop.

### Linker Layout

`linker.ld` places the kernel at `0x200000` (2 MiB) with the sections:

- `.multiboot` and `.text` (kernel code)
- `.rodata`
- `.data`
- `.bss` (stack, page tables, and kernel globals)

The linker currently emits a warning about a LOAD segment with RWX permissions. This is
harmless for the hobby kernel but should be cleaned up with proper PHDRS.

## Interrupts and Exceptions

- `mimari/x86_64/idt.turkc` maintains a 256-entry IDT.
- `idt_baslat()` installs handlers for CPU exceptions 0–31 with attributes `0x8E`
  (present, ring 0, 64-bit interrupt gate).
- `mimari/x86_64/isr.S` defines one stub per exception. Stubs without an error code
  push a dummy `0`; all stubs push the vector number and jump to
  `isr_ortak_saplama`.
- `isr_ortak_saplama` saves 15 general-purpose registers, calls `istisna_isleyici`
  with a pointer to the frame, restores registers, skips the vector/error-code slots
  (`add rsp, 16`), and returns with `iretq`.
- Hardware IRQs (PIC/APIC), timer interrupts, and keyboard interrupts are not yet
  remapped or enabled.

Note: in 64-bit mode the CPU pushes `SS:RSP` on interrupt entry, so exception stubs
expect the full five-qword interrupt frame.

## System Calls

### ABI

System calls use software interrupt `int 0x80`:

- Call number: `RAX`
- Arguments: `RDI, RSI, RDX, R10, R8, R9`
- Return value: `RAX`
- Clobbered: `RCX`, `R11` (caller-saved)

`syscall_baslat()` in `cekirdek/syscall.turkc` installs vector `0x80` with
`idt_kapi_ayarla(0x80, syscall_giris, 0xEE)` (DPL = 3 so it can be called from user
mode once ring 3 exists). Currently all callers are in ring 0.

### Entry and Exit Stubs

`mimari/x86_64/isr.S` contains:

- `syscall_giris`: pushes `r9, r8, r10, rdx, rsi, rdi, rax` onto the stack, sets
  `rdi = rsp`, aligns the stack, calls `syscall_listesi`, restores the saved registers,
  skips the saved `rax` slot, and returns with `iretq`. The stack frame matches
  `syscall_cercevesi_t` (`no, a1..a6`).
- `sys_calistir`: saves the current `rsp`/`rip` into `syscall_geri_rsp`/`syscall_geri_rip`,
  calls the supplied entry function, then returns 0.
- `sys_cikis_atla`: places the exit code in `rax`, restores the saved `rsp`, and jumps
  to the saved `rip`, effectively returning from `sys_calistir`.

### Implemented Calls

| # | Name | Arguments | Notes |
|---|------|-----------|-------|
| 0 | `SYS_CIKIS` | `exit code` | Only meaningful for a function launched by `sys_calistir` |
| 1 | `SYS_YAZDIR` | `text`, `color` | Prints to VGA; color `0` defaults to `0x07` |
| 2 | `SYS_AC` | `path` | Allocates an fd from a 32-entry table and resolves through VFS |
| 3 | `SYS_OKU` | `fd`, `buffer`, `length` | Reads at the fd offset and advances it |
| 4 | `SYS_YAZ` | `fd`, `buffer`, `length` | Requires the VFS node to have a `yaz` callback |
| 5 | `SYS_KAPAT` | `fd` | Releases the fd |
| 6 | `SYS_BOYUT` | `fd` | Returns `node->boyut` |
| 7 | `SYS_KONUM` | `fd`, `offset` | Sets the fd offset and returns it |

The dispatcher `syscall_listesi` returns `-1` for unknown numbers or invalid arguments.
File-backed calls depend on the VFS root being initialized. At present the VFS root is
only provided by TAR (`CONFIG_INITRD=y`); the AltayFS demo does not attach itself to the
VFS yet, so `SYS_AC` returns `-1` on the default build.

### Limitations

- No user mode: no ring 3 segments, no TSS/`RSP0`, no address-space isolation, and no
  pointer validation. A malicious or buggy pointer can crash the kernel.
- The syscall frame and 32-entry fd table are global kernel state.
- Blocking I/O only; there is no scheduler, process model, or multitasking.

## Filesystem Stack

```
syscalls (syscall.turkc)
   │  path resolution, fd table
   ▼
VFS (vfs.turkc)
   │  vfs_dugum_t callbacks: oku/yaz/ac/kapat/dizin_oku/bul
   ├── TAR (tar.turkc)       read-only, flat namespace, optional initrd
   └── AltayFS (altayfs.turkc)  read/write filesystem on RAM disk
              │
              ▼
       block layer (blok.turkc)
              │  blok_cihaz_t: blok_oku / blok_yaz
              ▼
       RAM disk (ramdisk.turkc)
```

### VFS

A VFS node (`vfs_dugum_t` in `include/vfs.h`) contains:

- `isim[128]`, `bayraklar` (`VFS_DOSYA`, `VFS_DIZIN`, `VFS_BAGLA_NOKTASI`),
  `inode`, `boyut`, `ozel_veri`
- callbacks `oku`, `yaz`, `ac`, `kapat`, `dizin_oku`, `bul`
- `bagli_dugum` for future mount points

`vfs_baslat(root)` registers the root node. `vfs_yol_coz` walks absolute paths by
splitting on `/` and calling `vfs_bul` on each component.

### AltayFS On-Disk Layout

AltayFS uses 512-byte blocks (`ALTAYFS_BLOK_BOYUT`), 128-byte inodes, and 64-byte
directory entries. The block layout is:

| Block(s) | Region |
|----------|--------|
| 0 | Superblock (`altayfs_superblok_t`, magic `0x53465941` = "AFSY") |
| 1 | Block allocation bitmap |
| 2 | Inode allocation bitmap |
| 3–34 | Inode table (128 inodes × 128 bytes = 16384 bytes = 32 blocks) |
| 35+ | Data blocks |

Superblock fields include total blocks/inodes, root inode (`1`), and the start blocks
of each region. Each inode stores type, permissions, link count, size, timestamp, 12
direct block pointers, and one indirect block pointer field. Each directory entry stores
an inode number, entry type, and a 55-character name.

Current limitations:

- Only direct blocks are implemented (12 blocks per file, i.e. a 6 KiB maximum file
  size). The indirect block field exists but is not used.
- `altayfs_olustur` creates empty files and directories; `altayfs_sil` refuses to
  remove non-empty directories.
- Directory entries use direct blocks only.
- The filesystem lives in a RAM disk and is recreated on every boot.

### TAR Initrd

When `CONFIG_INITRD=y`, GRUB passes `initrd.tar` as a Multiboot module. `tar_baslat`
parses the archive and builds a read-only flat VFS root. Each node's `ozel_veri` points
to the file contents in memory. The kernel uses this to locate `CONFIG_INIT_PATH`
(`/init`) and can start it with `sys_calistir`. TAR support is optional and a flat
namespace only (no subdirectories).

## Configuration

`make menuconfig` runs `menuconfig.py`, which writes `.config` and
`include/altay_config.h`. Both are git-ignored. The Makefile includes `.config`
(`-include .config`) and provides defaults when entries are missing:

- `CONFIG_INITRD` (default `n`)
- `CONFIG_INIT_PATH` (default `/init`)
- `CONFIG_GRUB_TIMEOUT` (default `0`)
- `CONFIG_QEMU_MEMORY` (default `512M`)

## Known Warnings

- `dosya_sistemi/tar.turkc`: unused variable warning.
- Linker: `LOAD segment with RWX permissions` warning.

## Suggested Reading Order for Contributors

1. `mimari/x86_64/boot.S` and `linker.ld` for the boot and memory layout.
2. `cekirdek/altay.turkc` for initialization order.
3. `mimari/x86_64/isr.S`, `idt.turkc`, and `cekirdek/syscall.turkc` for interrupts and
   syscalls.
4. `include/vfs.h`, `dosya_sistemi/vfs.turkc`, and `dosya_sistemi/tar.turkc` for the
   VFS and a simple backend.
5. `include/altayfs.h`, `dosya_sistemi/altayfs.turkc`, `blok.turkc`, and
   `suruculer/ramdisk.turkc` for the filesystem stack.
