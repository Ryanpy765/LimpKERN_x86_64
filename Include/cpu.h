#ifndef CPU_H
#define CPU_H


//Aparentemente após implementar o C isso vai salvar minha vida?

static inline void cpu_sti(void)
{
    //habilita interrupções
    __asm__ volatile ("sti"); 
}

static inline void cpu_cli(void)
{
    //desabilita interrupções
    __asm__ volatile ("cli"); 
}

static inline void cpu_hlt(void) 
{
    //apenas o halt para colocar o processador em estado de espera.
    __asm__ volatile ("hlt"); 
}

#endif