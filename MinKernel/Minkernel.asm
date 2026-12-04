 BITS 16 
 global start
 start:
    cli            

    xor ax, ax
    mov ss, ax     
    mov sp, 0x7000             
    
    
    mov si, MSG_LOAD_KERNEL
    
    print_MSG_LOAD_KERNEL:
    lodsb
    cmp al, 0
    je CONT_MSG_LOAD_GDT
    mov ah, 0x0E
    int 0x10
    
    jmp print_MSG_LOAD_KERNEL
    
    
    MSG_LOAD_KERNEL db 'LimpKERN 1.0.0 x86_64', 13, 10, 0
    
    CONT_MSG_LOAD_GDT:
    ;Bios
    mov si, MSG_GDT_LOAD 
    PRINT_MSG_LOAD_GDT:
    lodsb
    
    cmp al, 0
    JE jumpckern ;>continua execução normal do kernel
    
    mov ah, 0x0E
    int 0x10
    
    jmp PRINT_MSG_LOAD_GDT    
    
    MSG_GDT_LOAD db 'loading GDT... ', 13, 10, 0
    jumpckern:
    
    jmp inicio_kernelASM ;Pular a GDT
    
   
    ;>> GDT //protect mode && long mode
       
    gdt_start:
    dq 0 ;null 
    
    dw 0xFFFF 
    dw 0              ;Base 15:0
    db 0              ;Base 23..16           | BASE | 31.....24 | 23...16 | 15.......0 |
    db 10011010b      ;                                  00         00          00     |10011010b = Acess Byte | 1 = P, 00 = Privilégio 0, 1 = Descritor, 1010 = Type > tipo de dados
    db 11001111b;  >>>>>>>> FLAGS + LIMIT 
    db 0 ; Base 31:24
                            ;FLAGS: 1100 > G = 1 | D/B = 1 | L = 0 | AVL = 0 |
                                  ; LIMIT: 1111 = 4 Bytes superiores do Limit      | = 11001111b
    dw 0xFFFF
    dw 0
    db 0             ;23..16
    db 10010010b
    db 11001111b
    db 0
    
    ;Data 64 bit 0x18
    dw 0xFFFF
    dw 0
    db 0
    db 10010010b
    db 10001111b
    db 0
    
    ;Entrada para Long mode
    ;Entrada Long > 0x20
    dw 0xFFFF
    dw 0
    db 0
    db 10011010b
    db 10101111b          ;L = 1
    db 0     
    
    gdt_end:
    gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start
    
    inicio_kernelASM:
    
    lgdt [gdt_descriptor] ;// lgdt ( endereço da GDT// tamanho )
    

    mov si, MSG_LOAD_32BIT ;SI > MSG
    PRINT_MSG_LOAD_32BIT: ;Escreve a mensagem de load do protect mode
    lodsb ;load string byte 
    
    cmp al, 0 ;verifica se terminou de escrever
    je cont_32bit 
    
    mov ah, 0x0E
    int 0x10
    jmp PRINT_MSG_LOAD_32BIT
    MSG_LOAD_32BIT db 'loading protect_mode 0x08', 13, 10, 0
    
    cont_32bit:
    
    mov eax, cr0    
    or eax, 1      
    mov cr0, eax  ;Protect Enable > PE = 1 
    
    jmp 0x08:protect_mode 
    
    
    
    BITS 32 
    
    protect_mode:   
    
    mov ax, 0x10 ;Data >> AX
    
    mov es, ax  ;DATA >>> Segmentos
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov ds, ax
    
    mov esp, 0x91000 ;endereço maior para que a stack não colida com o kernel Configurando o ponteiro da stack.

 
   PML4_ADDR equ 0x10000 ;apenas constantes para manter em ordem.
   PDPT_ADDR equ 0x11000 
   PD_ADDR equ 0x12000
   PT_ADDR equ 0x13000
   
   
   ;Criando as 512 Entries de 64 bits das tabelas.
   jmp configurar_table
   PML4:             ;4 páginas de 4 KiB
   times 512 dq 0
   
   PDPT:
   times 512 dq 0
   
   PD:
   times 512 dq 0
   
   PT:
   times 512 dq 0
   
   configurar_table:
   mov esi, PML4
   mov edi, PML4_ADDR
   mov ecx, 1024
   rep movsd
   
   mov esi, PDPT
   mov edi, PDPT_ADDR
   mov ecx, 1024
   rep movsd   ;Cada execução de movsd copia 4 bytes movendo de PDPT para PDPT_ADDR
   
   mov esi, PD
   mov edi, PD_ADDR
   mov ecx, 1024
   rep movsd
   
   mov esi, PT
   mov edi, PT_ADDR
   mov ecx, 1024
   rep movsd
   
   ;Flags corretas (P e R/W ) = 0x03, e apontar as Tables na sequencia correta. PML4 > PDPT > PD > PT
   mov eax, PDPT_ADDR ;PLM4 > PDPT
   or eax, 0x03
   mov [PML4_ADDR], eax
   xor eax, eax
   mov [PML4_ADDR + 4], eax
   
   mov eax, PD_ADDR    ;PDPT > PD
   or eax, 0x03
   mov [PDPT_ADDR], eax
   xor eax, eax
   mov [PDPT_ADDR + 4], eax
   
   mov eax, PT_ADDR   ;PD > PT
   or eax, 0x03
   mov [PD_ADDR], eax
   xor eax, eax
   mov [PD_ADDR + 4], eax
   
   ;macro page
    
   %macro PAGE_MAP 2
   mov eax, %2
   or eax, 0x03

   mov [PT_ADDR + (%1 * 8)], eax

   xor eax, eax

   mov [PT_ADDR + (%1 * 8) + 4], eax

   %endmacro
   
   PAGE_MAP 1, 0x1000
   PAGE_MAP 2, 0x2000
   PAGE_MAP 3, 0x3000
   PAGE_MAP 4, 0x4000
   PAGE_MAP 5, 0x5000
   PAGE_MAP 6, 0x6000
   PAGE_MAP 7, 0x7000
   PAGE_MAP 8, 0x8000
   PAGE_MAP 9, 0x9000
   PAGE_MAP 10, 0xA000
   PAGE_MAP 11, 0xB000
   PAGE_MAP 12, 0xC000
   PAGE_MAP 13, 0xD000
   PAGE_MAP 144, 0x90000
   PAGE_MAP 145, 0x91000   ;Stack
   PAGE_MAP 184, 0xB8000   ;VGA

  

   mov eax, PML4_ADDR
   mov cr3, eax      ;CR3 = 0x10000[PML4]
   
   
   
   
   mov eax, cr4
   or eax, 1 << 5
   mov cr4, eax
   
   ;efer 
   mov ecx, 0xC0000080
   rdmsr ;ecx:eax
   or eax, 1 << 8 ;LME
   wrmsr ;grava novamente
   
   mov eax, cr0
   or eax, 1 << 31
   mov cr0, eax ;Ativar paginação
   
   jmp 0x20:startkern ;Jump para long mode carregando a entrada 0x20 data da GDT 
   
   
   BITS 64 
   
   extern kernel_entry
   
   startkern:
   
   
   mov ax, 0x18 ;GDT data 64 bit
   mov es, ax
   mov fs, ax
   mov ds, ax
   mov gs, ax
   mov ss, ax
   
    
   mov rsp, 0x91000 ;ponteiro da stack
   
   jmp kernel_entry 
 halt:
  cli
  hlt
  jmp halt
