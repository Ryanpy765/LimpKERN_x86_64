

NASM = nasm

CROSS ?= x86_64-elf-

CC      = $(CROSS)gcc
LD      = $(CROSS)ld
OBJCOPY = $(CROSS)objcopy

# Compilacao C
CFLAGS = -std=gnu11 -O0 -Wall -Wextra \
         -m64 -mcmodel=small \
         -ffreestanding -fno-builtin \
         -fno-pie -fno-pic \
         -fno-stack-protector \
         -fno-asynchronous-unwind-tables \
         -fno-unwind-tables \
         -mno-red-zone

# Bootloader le 64 setores do kernel
KERNEL_SECTORS = 64
IMAGE_SECTORS = 65
MAX_KERNEL_SIZE = 32768

.PHONY: all clean run



all: LimpKERN.img

GDT.o: GDT.asm
	$(NASM) -f elf64 GDT.asm -o GDT.o

boot.bin: Minboot.asm
	$(NASM) -f bin Minboot.asm -o boot.bin



kernel.o: Minkernel.asm
	$(NASM) -f elf64 Minkernel.asm -o kernel.o



entry.o: kernel_entry.asm
	$(NASM) -f elf64 kernel_entry.asm -o entry.o


kernel_c.o: kernel.c cpu.h
	$(CC) $(CFLAGS) -c kernel.c -o kernel_c.o


kernel.elf: kernel.o entry.o kernel_c.o GDT.o linker.ld
	$(LD) -m elf_x86_64 -nostdlib \
	-T linker.ld \
	-o kernel.elf \
	kernel.o entry.o kernel_c.o GDT.o


kernel.bin: kernel.elf
	$(OBJCOPY) -O binary kernel.elf kernel.bin



LimpKERN.img: boot.bin kernel.bin
	@test "$$(wc -c < boot.bin)" -eq 512 || \
	(echo "ERRO: boot.bin precisa ter 512 bytes"; exit 1)

	@test "$$(wc -c < kernel.bin)" -le $(MAX_KERNEL_SIZE) || \
	(echo "ERRO: kernel ultrapassa 64 setores"; exit 1)

	dd if=/dev/zero of=LimpKERN.img bs=512 count=$(IMAGE_SECTORS)
	dd if=boot.bin of=LimpKERN.img conv=notrunc
	dd if=kernel.bin of=LimpKERN.img bs=512 seek=1 conv=notrunc

	
	@echo " LimpKERN compilado com sucesso!"
	@echo " Imagem: LimpKERN.img"
	


clean:
	rm -f boot.bin kernel.o entry.o kernel_c.o \
	kernel.elf kernel.bin GDT.o LimpKERN.img
