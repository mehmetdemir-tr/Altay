#!/usr/bin/env python3

import os

ROOT = os.path.dirname(os.path.abspath(__file__))
CONFIG_PATH = os.path.join(ROOT, ".config")
HEADER_PATH = os.path.join(ROOT, "include", "altay_config.h")

DEFAULTS = {
    "CONFIG_INITRD": "n",
    "CONFIG_INIT_PATH": '"/init"',
    "CONFIG_GRUB_TIMEOUT": "0",
    "CONFIG_QEMU_MEMORY": "512M",
}


def load_config():
    cfg = dict(DEFAULTS)
    if os.path.exists(CONFIG_PATH):
        with open(CONFIG_PATH, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if not line or line.startswith("#") or "=" not in line:
                    continue
                key, value = line.split("=", 1)
                key = key.strip()
                if key in cfg:
                    cfg[key] = value.strip()
    return cfg


def strip_quotes(value):
    if len(value) >= 2 and value[0] == '"' and value[-1] == '"':
        return value[1:-1]
    return value


def save_config(cfg):
    with open(CONFIG_PATH, "w", encoding="utf-8") as f:
        for key in DEFAULTS:
            f.write(f"{key}={cfg[key]}\n")

    initrd_value = 1 if cfg["CONFIG_INITRD"].lower() == "y" else 0
    header = f"""#ifndef ALTAY_CONFIG_H
#define ALTAY_CONFIG_H

#define CONFIG_INITRD {initrd_value}
#define CONFIG_INIT_PATH "{strip_quotes(cfg["CONFIG_INIT_PATH"])}"
#define CONFIG_GRUB_TIMEOUT {cfg["CONFIG_GRUB_TIMEOUT"]}
#define CONFIG_QEMU_MEMORY "{strip_quotes(cfg["CONFIG_QEMU_MEMORY"])}"

#endif
"""
    with open(HEADER_PATH, "w", encoding="utf-8") as f:
        f.write(header)


def show_menu(cfg):
    print("\n--- Altay menuconfig ---")
    print(f"  1. Initrd module (GRUB module line) : {cfg['CONFIG_INITRD']}")
    print(f"  2. Init path                        : {cfg['CONFIG_INIT_PATH']}")
    print(f"  3. GRUB timeout                     : {cfg['CONFIG_GRUB_TIMEOUT']}")
    print(f"  4. QEMU memory                      : {cfg['CONFIG_QEMU_MEMORY']}")
    print("  s. Save and exit")
    print("  q. Exit without saving")


def main():
    cfg = load_config()
    print("Altay configuration menu")

    while True:
        show_menu(cfg)
        try:
            choice = input("Selection [1-4/s/q]: ").strip().lower()
        except (EOFError, KeyboardInterrupt):
            print("\nExiting without saving.")
            return

        if choice == "1":
            cfg["CONFIG_INITRD"] = "n" if cfg["CONFIG_INITRD"].lower() == "y" else "y"
        elif choice == "2":
            try:
                value = input("Init path (example: /init): ").strip()
            except (EOFError, KeyboardInterrupt):
                continue
            if value:
                if not value.startswith("/"):
                    value = "/" + value
                cfg["CONFIG_INIT_PATH"] = f'"{value}"'
        elif choice == "3":
            try:
                value = input("GRUB timeout (seconds, 0 = immediate): ").strip()
            except (EOFError, KeyboardInterrupt):
                continue
            if value.isdigit():
                cfg["CONFIG_GRUB_TIMEOUT"] = value
            else:
                print("Invalid value.")
        elif choice == "4":
            try:
                value = input("QEMU memory (example: 512M): ").strip().upper()
            except (EOFError, KeyboardInterrupt):
                continue
            if value:
                if value.endswith("M") or value.endswith("G"):
                    cfg["CONFIG_QEMU_MEMORY"] = value
                else:
                    cfg["CONFIG_QEMU_MEMORY"] = value + "M"
        elif choice == "s":
            save_config(cfg)
            print("Saved: .config and include/altay_config.h")
            return
        elif choice == "q":
            print("Exiting without saving.")
            return
        else:
            print("Invalid selection.")


if __name__ == "__main__":
    main()
