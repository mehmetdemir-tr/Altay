# Contributing to the Altay kernel

Hey there! Thanks for contributing and helping the development of Altay. This document
explains how to **contribute** to the project, including some good first issues and
more.

## Quick Start

- Run `make tools` to obtain the **TurkishC compiler** and install `turkishc` into
  `/usr/bin`. The remaining requirements are explained in the [README](README.md).
- Read the architecture notes in [`dokumantasyon/mimari.md`](dokumantasyon/mimari.md).
- (Optional) Run `make calistir` to see the kernel.

## Clean the debris of build
```bash
make temizle
```

##### WARNING: Before opening a pull request, make sure a clean build (`make temizle && make`) succeeds and the kernel boots in QEMU.

## Workflow
1. Fork the repository and create a branch like:
    - `ozellik/<short-name>` for cool features
    - `duzeltme/<short-name>` for bug fixes
    - `dokuman/<short-name>` for documentation
2. Make focused and short commits. Don't write a whole essay, here are some examples you can prefer:
    - `add: ...` for adding features
    - `fix: ...` for bug fixes
    - `docs: ...` for documentation
    - `refactor: ...` for internal cleanup
3. Open a pull request with a clear description of what changed and why.
4. If your change affects behavior, include how you tested it (QEMU output or screenshots).

##### Do not commit build outputs, `.config`, `include/altay_config.h`, or generated `.gecici_kod.c` files; they are ignored by `.gitignore`.

## Project Structure

| Directory | Purpose |
|-----------|---------|
| `cekirdek/` | Kernel entry point and syscall dispatcher |
| `mimari/x86_64/` | Boot, interrupt, and syscall assembly; IDT |
| `suruculer/` | Hardware drivers and RAM disk |
| `dosya_sistemi/` | Block layer, AltayFS, VFS, TAR |
| `include/` | Shared plain C headers |
| `dokumantasyon/` | Architecture docs and images |

The Makefile automatically compiles:

- `mimari/x86_64/*.S` with `gcc`
- `cekirdek/*.turkc`, `suruculer/*.turkc`, `dosya_sistemi/*.turkc`,
  `mimari/x86_64/*.turkc` with `turkishc`

Headers in `include/` are plain C and are included with `dahilet "header.h"` (or
`#include` in plain C files). Keep new public headers in `include/`.

## Coding Style

### TurkishC

Source files use the `.turkc` extension and are preprocessed by `turkishc` before being
compiled with `gcc`. Use the TurkishC keywords consistently with the surrounding code:

| C | TurkishC | C | TurkishC |
|---|----------|---|----------|
| `if` | `eger` | `else` | `yoksa` |
| `for` | `icin` | `while` | `sirada` |
| `return` | `don` | `break` | `kir` |
| `continue` | `devamet` | `switch` | `degis` |
| `case` | `kalip` | `default` | `varsayilan` |
| `void` | `bosluk` | `int` | `tamsayi` |
| `char` | `karakter` | `unsigned` | `imzasiz` |
| `static` | `statik` | `const` | `sabit` |
| `sizeof` | `buyukluk` | `size_t` | `boyut` |
| `NULL` | `BOS` | `struct` | `yapi` |
| `typedef` | `turtanimi` | `enum` | `secenek` |
| `extern` | `dis` | `volatile` | `degisken` |
| `{` | `basla` | `}` | `bitir` |
| `#include` | `dahilet` | `#define` | `tanimla` |
| `#ifdef` | `egertanimli` | `#endif` | `kosulsonu` |

Guidelines and known pitfalls:

- Do not use TurkishC keywords as identifiers (for example, do not name a variable
  `boyut`, `tamsayi`, or `karakter`). Use descriptive names such as `uzunluk`, `sayi`,
  or `harf`.
- Avoid `sabit` on local variables when it causes transpilation problems; prefer a
  helper or a cast if needed.
- Files in `suruculer/vga.turkc` intentionally do not include `vga.h` because the
  TurkishC `secenek VGARenk` definition conflicts with the plain C `enum VGARenk`.
- Keep one translation unit self-contained; internal helpers should be `statik`.
- Match the surrounding indentation and brace style (`basla` / `bitir` blocks).
- Plain C headers in `include/` use standard C syntax and include guards.

### Assembly

- Assembly sources use `.intel_syntax noprefix` and the macros from
  `include/turkishasm.h` (for example `TASI` = `mov`, `YIGINA_AT` = `push`,
  `YIGINDAN_AL` = `pop`, `TOPLA` = `add`, `CIKAR` = `sub`, `VE` = `and`,
  `CAGIR` = `call`, `DON` = `ret`, `GENEL` = `.global`, `HARICI` = `.extern`).
- Symbol names follow the existing Turkish naming scheme where practical.
- Do not forget to declare externally visible symbols with `GENEL` and imported
  symbols with `HARICI`.
- Comments starting with `//` are fine; files are assembled with the C preprocessor.

### General

- Keep functions small and focused. Prefer clear names over clever abbreviations.
- Do not introduce new compiler or linker warnings. Known existing warnings are listed
  in the architecture document and should be fixed opportunistically.
- Do not hardcode implementation details in comments that are likely to drift; document
  behavior in `dokumantasyon/` instead.

## Adding a Syscall

1. Add the syscall number to `include/syscall.h` and, if useful, a wrapper in the same
   header (wrappers call `sys_cagri6`).
2. Implement a `static int64_t sys_<name>_uygula(...)` helper in
   `cekirdek/syscall.turkc`.
3. Add a `kalip SYS_<NAME>:` case in `syscall_listesi` and dispatch to your helper.
4. No changes are needed in `mimari/x86_64/isr.S` unless you change the calling
   convention or the register frame.
5. Update the syscall table in `README.md` and `dokumantasyon/mimari.md`.
6. Remember that syscalls currently run in ring 0; validate pointers only when user
   mode is implemented.

## Adding a Driver

1. Put the driver in `suruculer/<name>.turkc` and its header in `include/<name>.h`.
2. Add an initialization function and call it from `cekirdek/altay.turkc` in the
   correct startup order (after `idt_baslat()` and before it is needed).
3. Block drivers should provide a `blok_cihaz_t` (see `include/blok.h` and
   `suruculer/ramdisk.turkc`).
4. Document hardware assumptions (ports, IRQs, timeouts) and test in QEMU.
5. If the driver needs interrupts, remember that hardware IRQs are not remapped or
   registered yet; adding PIC/APIC support is a good separate contribution.

## Adding a Filesystem or VFS Backend

VFS nodes are `vfs_dugum_t` structures from `include/vfs.h`. A backend fills in:

- `isim`, `bayraklar` (`VFS_DOSYA` or `VFS_DIZIN`), `inode`, `boyut`, `ozel_veri`
- optional callbacks: `oku`, `yaz`, `ac`, `kapat`, `dizin_oku`, `bul`

Register the root node with `vfs_baslat(root)`. See `dosya_sistemi/tar.turkc` for a
read-only example and `include/vfs.h` for callback signatures.

## Good First Issues

- Attach AltayFS to the VFS with a node adapter (then file syscalls work on AltayFS)
- Add a serial (COM1) logging driver for easier debugging and CI
- Implement VGA scrolling when output reaches the bottom of the screen
- Add a PS/2 keyboard driver (polling or IRQ-based)
- Add `SYS_OLUSTUR` / `SYS_SIL` syscalls
- Fix the unused variable warning in `dosya_sistemi/tar.turkc`
- Address the linker warning about a LOAD segment with RWX permissions
- Add a headless QEMU smoke test script and CI workflow
- Expand `dokumantasyon/` with diagrams and examples

## Reporting Bugs

Please include:

- steps to reproduce, or the commit hash and QEMU command used
- expected and actual behavior
- QEMU version and host environment
- a screenshot or the VGA output if the kernel panics or prints an error

## License

By contributing, you agree that your contributions are licensed under the GNU General
Public License v3.0, the same license as the rest of the project.