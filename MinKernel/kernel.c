#include "cpu.h" //controlador de interrupções simples

void kernel_main(void)

{
    // só um teste usando a memoria vga :)
    // após todo bootstrapping roda inicialmente em x86_64

    volatile unsigned short *vga =
        (volatile unsigned short *)0xB8000;

    const char *msg = "Codigo em C carregado. ";

    for (int i = 0; msg[i] != '\0'; i++)
    {
        vga[i] = (unsigned short)msg[i] | 0x0E00;
    }
    
     //testando os registradores
    __asm__ volatile ("addq $100, %%rax\n\t"
    "addq $78, %%rbx\n\t"
    :
    :
    : "rax", "rbx"
    );
   
    cpu_cli();

    cpu_hlt();
}