BUILDS = builds/
LIBS = libs/
DIST = dist/
ISO = iso/
KERNEL = kernel/
OBJECTS = kernel_asm.o kernel_c.o print.o cursor.o idt.o keyboard.o timer.o console.o lineedit.o error.o
BUILDED_OBJS = $(addprefix $(BUILDS), $(OBJECTS))

CC      = x86_64-elf-gcc
LD      = x86_64-elf-ld

LDFLAGS = -nostdlib -T linker.ld -Map build/kernel.map

CFLAGS = -ffreestanding -fno-stack-protector -fno-pic \
          -mno-red-zone -m64 -O2 -g -Wall -Wextra \
          -Iinclude

CFLAGS += -I$(LIBS)

ASMM = nasm
ASMFLAGS = -f elf64

.PHONY: clean all copy

all: clean os.iso

os.iso: kernel.elf
	grub-mkrescue -o $(DIST)os.iso $(ISO)

kernel.elf: $(BUILDED_OBJS)
	$(LD) $(LDFLAGS) $(BUILDED_OBJS) -o $(BUILDS)kernel.elf; \
	cp $(BUILDS)kernel.elf $(ISO)boot/kernel.elf

kernel_c.o: $(KERNEL)kernel.c
	$(CC) $(CFLAGS) -c $(KERNEL)kernel.c -o $(BUILDS)kernel_c.o

print.o: $(LIBS)print.c
	$(CC) $(CFLAGS) -c $(LIBS)print.c -o $(BUILDS)print.o

cursor.o: $(LIBS)cursor.c
	$(CC) $(CFLAGS) -c $(LIBS)cursor.c -o $(BUILDS)cursor.o

idt.o: $(LIBS)idt.c
	$(CC) $(CFLAGS) -c $(LIBS)idt.c -o $(BUILDS)idt.o

keyboard.o: $(LIBS)keyboard.c
	$(CC) $(CFLAGS) -c $(LIBS)keyboard.c -o $(BUILDS)keyboard.o

timer.o: $(LIBS)timer.c
	$(CC) $(CFLAGS) -c $(LIBS)timer.c -o $(BUILDS)timer.o

console.o: $(LIBS)console.c
	$(CC) $(CFLAGS) -c $(LIBS)console.c -o $(BUILDS)console.o

lineedit.o: $(LIBS)lineedit.c
	$(CC) $(CFLAGS) -c $(LIBS)lineedit.c -o $(BUILDS)lineedit.o

error.o: $(LIBS)error.c
	$(CC) $(CFLAGS) -c $(LIBS)error.c -o $(BUILDS)error.o

kernel_asm.o: $(KERNEL)kernel.asm
	$(ASMM) $(ASMFLAGS) $(KERNEL)kernel.asm -o $(BUILDS)kernel_asm.o

clean:
	cd $(BUILDS); \
	rm -f $(OBJECTS) linker.ld kernel.elf; \
	cd ../; \
	cd $(DIST); \
	rm -f os.iso; \
	cd ../; \
	cd $(ISO)boot/; \
	rm -f kernel.elf

copy:
	cp $(DIST)os.iso /mnt/c/Users/jin/Downloads/isos
