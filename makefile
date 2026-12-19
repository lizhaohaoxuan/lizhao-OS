BUILDS = builds/
LIBS = libs/
DIST = dist/
ISO = iso/
KERNEL = kernel/
KERNEL_OBJS = kernel_asm.o kernel_c.o
LIB_OBJS = print.o cursor.o idt.o keyboard.o timer.o console.o lineedit.o error.o
OTHER_OBJS = kernel.map
BUILDED_OBJS = $(addprefix $(BUILDS), $(LIB_OBJS))
BUILDED_OBJS += $(addprefix $(BUILDS), $(KERNEL_OBJS))
BUILDED_OBJS += $(addprefix $(BUILDS), $(OTHER_OBJS))

CC      = gcc
LD      = ld

LDFLAGS = -nostdlib -T linker.ld -Map $(BUILDS)kernel.map

CFLAGS = -ffreestanding -fno-stack-protector -fno-pic \
          -mno-red-zone -m64 -O2 -g -Wall -Wextra \
          -Iinclude

CFLAGS += -I$(LIBS)

ASMM = nasm
ASMFLAGS = -f elf64

$(shell mkdir -p $(BUILDS))
$(shell mkdir -p $(DIST))

.PHONY: clean all copy

all: clean os.iso

os.iso: kernel.elf
	grub-mkrescue -o $(DIST)os.iso $(ISO)

kernel.elf: $(BUILDED_OBJS)
	$(LD) $(LDFLAGS) $(BUILDED_OBJS) -o $(BUILDS)kernel.elf; \
	cp $(BUILDS)kernel.elf $(ISO)boot/kernel.elf

$(BUILDS)%.o: $(LIBS)%.c
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILDS)kernel_asm.o: $(KERNEL)kernel.asm
	$(ASMM) $(ASMFLAGS) $< -o $@

$(BUILDS)kernel_c.o: $(KERNEL)kernel.c
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -f $(BUILDED_OBJS) $(BUILDS)kernel.elf $(BUILDS)linker.ld
	rm -f $(DIST)os.iso
	rm -f $(ISO)boot/kernel.elf

copy:
	cp $(DIST)os.iso /c/Users/jin/Downloads/isos
