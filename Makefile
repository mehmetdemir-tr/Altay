TCC = turkishc
CC = gcc
LD = ld
CFLAGS = -ffreestanding -O2 -Wall -Wextra -mno-red-zone -mcmodel=kernel -Iinclude
ASFLAGS = -Iinclude

BUILD_DIR = build
ISO_DIR = $(BUILD_DIR)/isofiles
KERNEL = $(BUILD_DIR)/altay.bin
ISO = $(BUILD_DIR)/altay.iso

ASM_SRC = mimari/x86_64/boot.S
TURKC_SRC = cekirdek/altay.turkc

ASM_OBJ = $(BUILD_DIR)/boot.o
TURKC_OBJ = $(BUILD_DIR)/altay.o

all: $(ISO)

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(ASM_OBJ): $(ASM_SRC) | $(BUILD_DIR)
	$(CC) $(ASFLAGS) -c $< -o $@

$(TURKC_OBJ): $(TURKC_SRC) | $(BUILD_DIR)
	turkishc $< $(CFLAGS) -c -o $@

$(KERNEL): $(ASM_OBJ) $(TURKC_OBJ) linker.ld
	$(LD) -n -T linker.ld -o $@ $(ASM_OBJ) $(TURKC_OBJ)


$(ISO): $(KERNEL)
	mkdir -p $(ISO_DIR)/boot/grub
	cp $(KERNEL) $(ISO_DIR)/boot/altay.bin
	echo 'set timeout=0' > $(ISO_DIR)/boot/grub/grub.cfg
	echo 'set default=0' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo 'menuentry "Altay OS" {' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo '    multiboot /boot/altay.bin' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo '    boot' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo '}' >> $(ISO_DIR)/boot/grub/grub.cfg
	grub2-mkrescue -o $(ISO) $(ISO_DIR) 2>/dev/null

calistir: $(ISO)
	qemu-system-x86_64 -cdrom $(ISO)

temizle:
	rm -rf $(BUILD_DIR)
