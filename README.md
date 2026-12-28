<div align="center">
  <h1 dir="rtl">𐰀𐰞𐱃𐰖</h1>
  <p><strong>ALTAY</strong></p>
</div>

<p align="center">A 64-bit long mode monolithic hobby kernel written in TurkishC and TurkishASM.</p>

## Why did I build this?

I built this because I wanted to practice TurkishASM and TurkishC together and build a
kernel for general purposes.

## Features

- x86-64 long mode boot through GRUB Multiboot
- Flat binary kernel linked at 2 MiB (`linker.ld`)
- GDT setup and IDT with exception stubs (vectors 0–31)
- VGA 80x25 text output
- RAM disk block device
- AltayFS: superblock, bitmaps, inodes, directories, file read/write/create/delete
- VFS abstraction (`vfs_dugum_t` with read/write/open/close/directory callbacks)
- Optional read-only TAR initrd root filesystem (`CONFIG_INITRD`)
- `int 0x80` syscall gate (8 syscalls) usable from kernel code
- Configuration menu (`make menuconfig`, `.config` + `include/altay_config.h`)

## System Calls

Syscalls use `int 0x80`. The call number is in `YAZMAC_A (RAX)`, arguments are in
`YAZMAC_DI (RDI)`, `YAZMAC_SI (RSI)`, `YAZMAC_D (RDX)`, `YAZMAC_10 (R10)`,
`YAZMAC_8 (R8)`, and `YAZMAC_9 (R9)`, and the result is returned in `RAX`.
`YAZMAC_C (RCX)` and `YAZMAC_11 (R11)` are caller-saved.

| # | Name | Arguments | Returns |
|---|------|-----------|---------|
| 0 | `SYS_CIKIS` | `RDI = exit code` | Does not return; ends a program started with `sys_calistir` |
| 1 | `SYS_YAZDIR` | `RDI = const char* text`, `RSI = uint8_t color` | `0` or `-1` |
| 2 | `SYS_AC` | `RDI = const char* path` | File descriptor (`0..31`) or `-1` |
| 3 | `SYS_OKU` | `RDI = fd`, `RSI = buffer`, `RDX = length` | Bytes read or `-1` |
| 4 | `SYS_YAZ` | `RDI = fd`, `RSI = buffer`, `RDX = length` | Bytes written or `-1` |
| 5 | `SYS_KAPAT` | `RDI = fd` | `0` or `-1` |
| 6 | `SYS_BOYUT` | `RDI = fd` | File size or `-1` |
| 7 | `SYS_KONUM` | `RDI = fd`, `RSI = offset` | New offset or `-1` |

Convenience wrappers (`sys_yazdir`, `sys_ac`, `sys_oku`, `sys_yaz`, `sys_kapat`,
`sys_boyut`, `sys_konum`, `sys_cikis`) are defined in `include/syscall.h`.
See [`dokumantasyon/mimari.md`](dokumantasyon/mimari.md) for the full architecture.

## Repository Layout

| Path | Description |
|------|-------------|
| `cekirdek/` | Kernel entry (`altay.turkc`) and syscall implementation (`syscall.turkc`) |
| `mimari/x86_64/` | Boot assembly (`boot.S`), interrupt/syscall stubs (`isr.S`), IDT setup (`idt.turkc`) |
| `suruculer/` | Drivers: VGA text console (`vga.turkc`), RAM disk (`ramdisk.turkc`) |
| `dosya_sistemi/` | Block layer (`blok.turkc`), AltayFS (`altayfs.turkc`), VFS (`vfs.turkc`), TAR (`tar.turkc`) |
| `include/` | Plain C headers shared by kernel components |
| `dokumantasyon/` | Architecture notes and screenshots |
| `libc/` | Minimal freestanding C/TurkishC runtime (`crt0.S`, `libc.a`) |
| `programlar/` | Userspace programs packaged into `initrd.tar` |
| `linker.ld` | Linker script (kernel base address 2 MiB) |
| `menuconfig.py` | Configuration menu generator |
| `Makefile` | Build, run, tool setup, and clean targets |

## Install and Build

### Requirements

- **TurkishC** compiler (`turkishc` in `PATH`)
- `gcc`, `ld`, `make`, `python3`, `git`
- GRUB 2 tools (`grub-mkrescue` or `grub2-mkrescue`, `mtools`, `xorriso`)
- `qemu-system-x86_64`


On Fedora:

```bash
sudo dnf install gcc binutils make git python3 qemu-system-x86_64 \
    grub2-pc grub2-pc-modules grub2-tools grub2-extra-tools mtools xorriso \
    qemu-ui-gtk qemu-ui-sdl
```

On Debian/Ubuntu the equivalent packages are typically `build-essential`, `git`,
`qemu-system-x86`, `grub-pc-bin`, `grub-common`, `mtools`, and `xorriso`.

### Quick Start

**1. Clone the repository:**

```bash
git clone https://github.com/mehmetdemir-tr/Altay
cd Altay
```

**2. Install build dependencies:**

```bash
make install-deps
```

Supports Debian/Ubuntu (`apt-get`), Fedora/RHEL (`dnf`), and Arch (`pacman`).

**3. Obtain TurkishC (optional if already installed):**

```bash
make tools
```

Temporarily clones TurkishC into `/tmp/TurkishC`, builds it, and installs `turkishc` to `$(BINDIR)` (`/usr/bin` by default). For rootless install:

```bash
make tools BINDIR="$HOME/.local/bin" FAKEROOT=
```

**4. Compile and run:**

```bash
make            # builds build/altay.iso
make run        # boots ISO in QEMU (alias: make calistir)
```

**5. Clean build artifacts:**

```bash
make clean      # removes build/ (alias: make temizle)
```


Optional configuration menu (controls initrd inclusion, QEMU memory, GRUB timeout):

```bash
make menuconfig
```

If an initrd is enabled, GRUB loads `initrd.tar` as a Multiboot module. The kernel looks
for `CONFIG_INIT_PATH` (`/init` by default) inside the archive.

## Contributing

Contributions are welcome! See [`CONTRIBUTING.md`](CONTRIBUTING.md) for workflow,
coding conventions, and good first issues, and
[`dokumantasyon/mimari.md`](dokumantasyon/mimari.md) for the architecture overview.

## Usage of AI

AI has been used for:

- debugging
- organizing the codebase
- drafting documentation and examples

All changes are reviewed and maintained by the project author.

## Screenshots

<img src="dokumantasyon/resimler/kernelpanic.png" alt="Altay kernel screenshot" width="720">

## License

This project is licensed under the **GNU GPL v3.0 (General Public License)**.
The source code is completely open source and may be freely used, modified, and
distributed under the terms of this license.
