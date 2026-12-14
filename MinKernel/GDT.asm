    BITS 16

    global gdt_start
    global gdt_end
    global gdt_descriptor
       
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
    
    ; 0x18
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
 