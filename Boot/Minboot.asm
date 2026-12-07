BITS 16

ORG 0x7C00

inicio:
    



    xor ax, ax
    mov ds, ax
    mov es, ax
    
    mov [boot_drive], dl
  ;"loading"
    mov si, mensagem

print:

    lodsb

    cmp al, 0
    je carregar

    mov ah, 0x0E
    int 0x10

    jmp print


carregar:

    ;Reset do drive
    mov ah, 0x00
    mov dl, [boot_drive]
    int 0x13

    mov ah, 0x42
    mov dl, [boot_drive]
    mov si, dap

    int 0x13

    jc erro


entrar_kernel:

    jmp 0x0000:0x8000


erro:

    mov si, mensagem_erro

print_erro:

    lodsb

    cmp AL, 0
    je $

    mov AH, 0x0E
    int 0x10

    jmp print_erro


boot_drive db 0

mensagem      db "[]loading kernel...", 13, 10, 0

mensagem_erro db "[!!]ERRO_AO_LER_DISCO!", 13, 10, 0

 align 4
dap:

    db 0x10       ;16 bytes    1
    db 0x00      

    dw 64    ;quantidade de setores

    dw 0x8000      
    dw 0x0000    

    dq 1          ;//LBA init setor 2



TIMES 510 - ($ - $$) DB 0 ;512 bytes



DW 0xAA55