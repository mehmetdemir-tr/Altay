.DEFAULT_GOAL := all

CC = gcc
AR = ar
BINDIR ?= /usr/bin
FAKEROOT ?= sudo
LD = ld
OBJCOPY = objcopy
CFLAGS = -ffreestanding -O2 -Wall -Wextra -mno-red-zone -mcmodel=kernel -fno-pic -fno-pie -Iinclude
ASFLAGS = -Iinclude
UNAME_S := $(shell uname -s)

ifeq ($(UNAME_S),Linux)
	OS_ID := $(shell . /etc/os-release && echo $$ID)
	OS_LIKE := $(shell . /etc/os-release && echo $$ID_LIKE)
endif

GRUB_MKRESCUE := $(shell command -v grub2-mkrescue || command -v grub-mkrescue)


USER_CFLAGS = -ffreestanding -nostdlib -mno-sse -mno-sse2 -fPIE -fno-plt -fvisibility=hidden -Ilibc/include -Iinclude
USER_LDFLAGS = -T libc/user.ld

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

LIBC_ASM_SRC = $(wildcard libc/*.S)
LIBC_C_SRC = $(wildcard libc/*.c)
LIBC_TURKC_SRC = $(wildcard libc/*.turkc)
LIBC_HDRS = $(wildcard libc/include/*.h) $(wildcard include/*.h)

LIBC_CRT0 = $(BUILD_DIR)/libc/crt0.o
LIBC_OBJS = $(patsubst libc/%.c,$(BUILD_DIR)/libc/%.o,$(LIBC_C_SRC)) \
            $(patsubst libc/%.turkc,$(BUILD_DIR)/libc/%.o,$(LIBC_TURKC_SRC))
LIBC_A = $(BUILD_DIR)/libc/libc.a

PROGRAMLAR_C = $(wildcard programlar/*.c)
PROGRAMLAR_TURKC = $(wildcard programlar/*.turkc)
PROGRAMLAR_BINS = $(patsubst programlar/%.c,$(BUILD_DIR)/programlar/%,$(PROGRAMLAR_C)) \
                  $(patsubst programlar/%.turkc,$(BUILD_DIR)/programlar/%,$(PROGRAMLAR_TURKC))


ASM_OBJ = $(patsubst %.S,$(BUILD_DIR)/%.o,$(ASM_SRC))
TURKC_OBJ = $(patsubst %.turkc,$(BUILD_DIR)/%.o,$(TURKC_SRC))
TURKC_HDRS = $(wildcard include/*.h)

DEPS_DEBIAN = build-essential nasm xorriso grub-pc-bin grub-efi-amd64-bin mtools qemu-system-x86 git python3
DEPS_RHEL = gcc gcc-c++ make nasm xorriso grub2-pc grub2-pc-modules grub2-tools grub2-tools-extra mtools qemu-system-x86 git python3
DEPS_ARCH   = base-devel nasm xorriso grub mtools qemu-desktop git python

$(ASM_OBJ): include/turkishasm.h
$(TURKC_OBJ): include/altay_config.h $(TURKC_HDRS)

install-deps:
ifeq ($(UNAME_S),Linux)
	@if [ "$(OS_ID)" = "ubuntu" ] || [ "$(OS_ID)" = "debian" ] || echo "$(OS_LIKE)" | grep -qE "debian|ubuntu"; then \
		$(FAKEROOT) apt-get update && $(FAKEROOT) apt-get install -y $(DEPS_DEBIAN); \
	elif [ "$(OS_ID)" = "fedora" ] || [ "$(OS_ID)" = "rhel" ] || echo "$(OS_LIKE)" | grep -qE "rhel|fedora"; then \
		$(FAKEROOT) dnf install -y $(DEPS_RHEL); \
	elif [ "$(OS_ID)" = "arch" ] || echo "$(OS_LIKE)" | grep -q "arch"; then \
		$(FAKEROOT) pacman -S --noconfirm --needed $(DEPS_ARCH); \
	else \
		echo "Unsupported Linux distro: $(OS_ID)"; exit 1; \
	fi
else
	@echo "Unsupported OS: $(UNAME_S)"; exit 1
endif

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

# LIBC 
$(LIBC_CRT0): libc/crt0.S $(LIBC_HDRS)
	mkdir -p $(dir $@)
	$(CC) $(USER_CFLAGS) -c $< -o $@

$(BUILD_DIR)/libc/%.o: libc/%.c $(LIBC_HDRS)
	mkdir -p $(dir $@)
	$(CC) $(USER_CFLAGS) -c $< -o $@

$(BUILD_DIR)/libc/%.o: libc/%.turkc $(LIBC_HDRS)
	mkdir -p $(dir $@)
	turkishc $< $(USER_CFLAGS) -c -o $@

$(LIBC_A): $(LIBC_OBJS)
	mkdir -p $(dir $@)
	$(AR) rcs $@ $^
# end of LIBC


$(BUILD_DIR)/programlar/%: programlar/%.c $(LIBC_CRT0) $(LIBC_A) $(LIBC_HDRS) libc/user.ld
	mkdir -p $(dir $@) $(BUILD_DIR)/user_obj
	$(CC) $(USER_CFLAGS) -c $< -o $(BUILD_DIR)/user_obj/$*.o
	$(LD) $(USER_LDFLAGS) $(LIBC_CRT0) $(BUILD_DIR)/user_obj/$*.o $(LIBC_A) -o $(BUILD_DIR)/user_obj/$*.elf
	$(OBJCOPY) -O binary $(BUILD_DIR)/user_obj/$*.elf $@

$(BUILD_DIR)/programlar/%: programlar/%.turkc $(LIBC_CRT0) $(LIBC_A) $(LIBC_HDRS) libc/user.ld
	mkdir -p $(dir $@) $(BUILD_DIR)/user_obj
	turkishc $< $(USER_CFLAGS) -c -o $(BUILD_DIR)/user_obj/$*.o
	$(LD) $(USER_LDFLAGS) $(LIBC_CRT0) $(BUILD_DIR)/user_obj/$*.o $(LIBC_A) -o $(BUILD_DIR)/user_obj/$*.elf
	$(OBJCOPY) -O binary $(BUILD_DIR)/user_obj/$*.elf $@

$(INITRD): $(PROGRAMLAR_BINS)
	mkdir -p $(BUILD_DIR)/programlar
	tar -cf $(INITRD) -C $(BUILD_DIR)/programlar .

$(ISO): $(KERNEL) $(if $(filter y,$(CONFIG_INITRD)),$(INITRD)) include/altay_config.h
	mkdir -p $(ISO_DIR)/boot/grub
	cp $(KERNEL) $(ISO_DIR)/boot/altay.bin
	rm -f $(ISO_DIR)/boot/initrd.tar
	echo 'set timeout=$(CONFIG_GRUB_TIMEOUT)' > $(ISO_DIR)/boot/grub/grub.cfg
	echo 'set default=0' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo 'insmod all_video' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo 'set gfxmode=1024x768x32,800x600x32,640x480x32,auto' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo 'set gfxpayload=1024x768x32,800x600x32,640x480x32,auto' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo 'menuentry "Altay" {' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo '    set gfxpayload=1024x768x32,800x600x32,640x480x32,auto' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo '    multiboot /boot/altay.bin' >> $(ISO_DIR)/boot/grub/grub.cfg
ifeq ($(CONFIG_INITRD),y)
	cp $(INITRD) $(ISO_DIR)/boot/initrd.tar
	echo '    module /boot/initrd.tar' >> $(ISO_DIR)/boot/grub/grub.cfg
endif
	echo '    boot' >> $(ISO_DIR)/boot/grub/grub.cfg
	echo '}' >> $(ISO_DIR)/boot/grub/grub.cfg
	$(GRUB_MKRESCUE) -o $(ISO) $(ISO_DIR)
	cp build/altay.bin build/altay
	

menuconfig:
	python3 -B menuconfig.py

run: $(ISO)
	qemu-system-x86_64 -m $(CONFIG_QEMU_MEMORY) -cdrom $(ISO) -nic user,model=rtl8139

clean:
	rm -rf $(BUILD_DIR)

tools:
	@if [ ! -f TurkishC/turkishc.turkc ]; then \
		git clone --depth=1 https://github.com/mehmetdemir-tr/TurkishC /tmp/TurkishC; \
	fi
	cd /tmp/TurkishC && cp turkishc.h /tmp/ && $(CC) -x c turkishc.turkc -o turkishc
	@mkdir -p "$(BINDIR)" 2>/dev/null || $(FAKEROOT) mkdir -p "$(BINDIR)"
	$(FAKEROOT) install -m 0755 /tmp/TurkishC/turkishc "$(BINDIR)/turkishc"
	rm -rf /tmp/TurkishC

.PHONY: all menuconfig install-deps run clean tools
