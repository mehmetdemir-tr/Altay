CC = gcc
LD = ld
OBJCOPY = objcopy
CFLAGS = -ffreestanding -O2 -Wall -Wextra -mno-red-zone -mcmodel=kernel -Iinclude
ASFLAGS = -Iinclude

BUILD_DIR = build
ISO_DIR = $(BUILD_DIR)/isofiles
KERNEL = $(BUILD_DIR)/altay.bin
INITRD = $(BUILD_DIR)/initrd.tar
ISO = $(BUILD_DIR)/altay.iso

ASM_SRC = $(wildcard mimari/x86_64/*.S)
TURKC_SRC = $(wildcard cekirdek/*.turkc suruculer/*.turkc dosya_sistemi/*.turkc mimari/x86_64/*.turkc)

ASM_OBJ = $(patsubst %.S,$(BUILD_DIR)/%.o,$(ASM_SRC))
TURKC_OBJ = $(patsubst %.turkc,$(BUILD_DIR)/%.o,$(TURKC_SRC))

all: $(ISO)

$(BUILD_DIR)/%.o: %.S
	mkdir -p $(dir $@)
	$(CC) $(ASFLAGS) -c $< -o $@

$(BUILD_DIR)/%.o: %.turkc
	mkdir -p $(dir $@)
	turkishc $< $(CFLAGS) -c -o $@

$(KERNEL): $(ASM_OBJ) $(TURKC_OBJ) linker.ld
	$(LD) -n -T linker.ld -o $@ $(ASM_OBJ) $(TURKC_OBJ)

$(INITRD): programlar/merhaba.c
	mkdir -p $(BUILD_DIR)/programlar
	$(CC) -ffreestanding -nostdlib -fno-pie -no-pie -mno-red-zone -O0 -c programlar/merhaba.c -o $(BUILD_DIR)/programlar/merhaba.o
	$(OBJCOPY) -O binary -j .text.entry -j .text $(BUILD_DIR)/programlar/merhaba.o $(BUILD_DIR)/programlar/merhaba.bin
	tar -cf $(INITRD) -C $(BUILD_DIR)/programlar merhaba.bin

$(ISO): $(KERNEL) $(INITRD)
	mkdir -p $(ISO_DIR)/boot/grub
	cp $(KERNEL) $(ISO_DIR)/boot/altay.bin
	cp $(INITRD) $(ISO_DIR)/boot/initrd.tar
	echo 'set timeout=0' > $(ISO_DIR)/boot/grub/grub.cfg
	echo 'set default=0' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo 'menuentry "Altay OS" {' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo '    multiboot /boot/altay.bin' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo '    module /boot/initrd.tar' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo '    boot' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo '}' >> $(ISO_DIR)/boot/grub/grub.cfg
	grub2-mkrescue -o $(ISO) $(ISO_DIR)

calistir: $(ISO)
	qemu-system-x86_64 -m 512M -cdrom $(ISO)

temizle:
	rm -rf $(BUILD_DIR)
