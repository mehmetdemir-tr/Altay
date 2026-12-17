.DEFAULT_GOAL := all

CC = gcc
BINDIR ?= /usr/bin
FAKEROOT ?= sudo
LD = ld
OBJCOPY = objcopy
CFLAGS = -ffreestanding -O2 -Wall -Wextra -mno-red-zone -mcmodel=kernel -Iinclude
ASFLAGS = -Iinclude

-include .config

CONFIG_INITRD ?= n
CONFIG_GRUB_TIMEOUT ?= 0
CONFIG_QEMU_MEMORY ?= 512M

BUILD_DIR = build
ISO_DIR = $(BUILD_DIR)/isofiles
KERNEL = $(BUILD_DIR)/altay.bin
INITRD = $(BUILD_DIR)/initrd.tar
ISO = $(BUILD_DIR)/altay.iso

ASM_SRC = $(wildcard mimari/x86_64/*.S)
TURKC_SRC = $(wildcard cekirdek/*.turkc suruculer/*.turkc dosya_sistemi/*.turkc mimari/x86_64/*.turkc)
PROGRAMLAR_SRC = $(wildcard programlar/*)

ASM_OBJ = $(patsubst %.S,$(BUILD_DIR)/%.o,$(ASM_SRC))
TURKC_OBJ = $(patsubst %.turkc,$(BUILD_DIR)/%.o,$(TURKC_SRC))
TURKC_HDRS = $(wildcard include/*.h)

$(ASM_OBJ): include/turkishasm.h
$(TURKC_OBJ): include/altay_config.h $(TURKC_HDRS)

all: $(ISO)

include/altay_config.h:
	@python3 -B -c "import menuconfig; menuconfig.save_config(menuconfig.load_config())"
	@echo "Generated default include/altay_config.h (use 'make menuconfig' to change options)"

$(BUILD_DIR)/%.o: %.S
	mkdir -p $(dir $@)
	$(CC) $(ASFLAGS) -c $< -o $@

$(BUILD_DIR)/%.o: %.turkc
	mkdir -p $(dir $@)
	turkishc $< $(CFLAGS) -c -o $@

$(KERNEL): $(ASM_OBJ) $(TURKC_OBJ) linker.ld
	$(LD) -n -T linker.ld -o $@ $(ASM_OBJ) $(TURKC_OBJ)

$(INITRD): $(PROGRAMLAR_SRC)
	mkdir -p $(BUILD_DIR)/programlar
ifneq ($(wildcard programlar/merhaba.c),)
	$(CC) -ffreestanding -nostdlib -fno-pie -no-pie -mno-red-zone -O0 -c programlar/merhaba.c -o $(BUILD_DIR)/programlar/merhaba.o
	$(OBJCOPY) -O binary -j .text.entry -j .text $(BUILD_DIR)/programlar/merhaba.o $(BUILD_DIR)/programlar/merhaba.bin
endif
	tar -cf $(INITRD) -C $(BUILD_DIR)/programlar .

$(ISO): $(KERNEL) $(if $(filter y,$(CONFIG_INITRD)),$(INITRD)) include/altay_config.h
	mkdir -p $(ISO_DIR)/boot/grub
	cp $(KERNEL) $(ISO_DIR)/boot/altay.bin
	rm -f $(ISO_DIR)/boot/initrd.tar
	echo 'set timeout=$(CONFIG_GRUB_TIMEOUT)' > $(ISO_DIR)/boot/grub/grub.cfg
	echo 'set default=0' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo 'menuentry "Altay" {' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo '    multiboot /boot/altay.bin' >> $(ISO_DIR)/boot/grub/grub.cfg
ifeq ($(CONFIG_INITRD),y)
	cp $(INITRD) $(ISO_DIR)/boot/initrd.tar
	echo '    module /boot/initrd.tar' >> $(ISO_DIR)/boot/grub/grub.cfg
endif
	echo '    boot' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo '}' >> $(ISO_DIR)/boot/grub/grub.cfg
	grub2-mkrescue -o $(ISO) $(ISO_DIR)

menuconfig:
	python3 -B menuconfig.py

calistir: $(ISO)
	qemu-system-x86_64 -m $(CONFIG_QEMU_MEMORY) -cdrom $(ISO)

temizle:
	rm -rf $(BUILD_DIR)


tools:
	@if [ ! -f TurkishC/turkishc.turkc ]; then \
		git clone https://github.com/mehmetdemir-tr/TurkishC; \
	fi
	cd TurkishC && cp turkishc.h /tmp/ && $(CC) -x c turkishc.turkc -o turkishc
	@mkdir -p "$(BINDIR)" 2>/dev/null || $(FAKEROOT) mkdir -p "$(BINDIR)"
	$(FAKEROOT) install -m 0755 TurkishC/turkishc "$(BINDIR)/turkishc"


.PHONY: all menuconfig calistir temizle tools
