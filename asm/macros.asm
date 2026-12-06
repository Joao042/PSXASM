;================Macros==============

.macro WaitGPU
@@g:
    lw      t0, 0x1814(s0)              ; Recebe status gpu
    nop
    lui     t1, 0x1400                  ; 1 = Pode DMA, 4 = Pode comando
    and     t0, t0, t1                  ; Compara (zera o lixo)
    bne     t0, t1, @@g                 ; Se !=, refaz
    nop
.endmacro

.macro WaitVBlank
@@w:
    move    a0, s6                      ; Passa o handle
    li      t1, 0x0B                    ; Funcao testEvent
    li      t2, 0xB0
    jalr    t2
    nop
    beqz    v0, @@w                     ; Se != 0, refaz
    nop
.endmacro

.macro DmaSend
    WaitGPU

    li      t0, 0x04000002              ; DMA da CPU para GPU
    sw      t0, 0x1814(s0)

    lw      t0, 0x10F0(s0)              ; Carrega reg de controle DMA
    nop
    ori		t0, t0, 0x0800              ; Habilita DMA2
    sw      t0, 0x10F0(s0)

    li		t1, 0x1FFFFFFF
    and     t0, a0, t1                  ; Guarda end fisico comparando ponteiro a0 com t1     
    sw      t0, 0x10A0(s0)              ; Inicio da linked-list
    sw      zero, 0x10A4(s0)            ; Zera cont de blocos
    li      t0, 0x01000401              ; Ram para GPU, modo linked-list
    sw      t0, 0x10A8(s0)

    @@wait_dma:
        lw      t0, 0x10A8(s0)          ; Carrega bit 24 do DMA2
        nop                             ; 1 = transferindo, 0 = terminado
        lui     t1, 0x0100              
        and     t0, t0, t1
        bnez    t0, @@wait_dma          ; Se transferindo, refaz
        nop
.endmacro

.macro Troca
    WaitGPU
    WaitVBlank

    sll     t1, s3, 10                  ; Move Y (s3) para o campo correpondente
    lui     t2, 0x0500                  ; Funcao Start of Display Area
    or      t1, t1, t2
    sw      t1, 0x1814(s0)              ; Exibe buffer desenhado
    li      t1, 0x03000000              ; Display on
    sw      t1, 0x1814(s0)

    lb      t1, Back(s1)                ; Pega o buffer que esta sendo exibido
    nop
    xori    t1, t1, 1                   ; Atualiza qual esta atras
    sb      t1, Back(s1)
.endmacro

.macro DrawBufferArea
    sll     t1, s3, 10                  ; Define (0, Ybuffer) X1 e Y1
    lui     t2, 0xE300
    or      t1, t1, t2
    sw      t1, 0x1810(s0)

    addiu   t1, s3, 239                 
    sll     t1, t1, 10
    ori     t1, t1, 319                 ; Define (319, Ybuffer+219) X2 e Y2
    lui     t2, 0xE400
    or      t1, t1, t2
    sw      t1, 0x1810(s0)

    sll     t1, s3, 11                  ; Define o referencial de cada poligono com Ybuffer
    lui     t2, 0xE500
    or      t1, t1, t2
    sw      t1, 0x1810(s0)
.endmacro

.macro SelectBuffer
    lb      t0, Back(s1)
    nop
    move    s3, zero                    
    beqz    t0, @@By                    ; Se t0 = 0, buffer 0
    nop
    li      s3, 240                     ; Se !=, buffer 1

    @@By:
        WaitGPU
        DrawBufferArea                  ; Desenha no buffer selecionado
.endmacro

.macro CreateCursor, Local, Ax, Ay, spd
    li      t0, Ax
    sw      t0, Local(s2)
    li      t0, Ay
    sw      t0, Local + 4(s2)
    sw      t0, spd
    li      t0, Local + 8(s2)
    sw      zero, Local + 12(s2)
    sw      zero, Local + 16(s2)
    sw      zero, Local + 20(s2)
.endmacro

.macro EstadoBorda, i
    lb      t3, CantosTela + i(s2)      ; estado anterior
    nop
    sb      t2, CantosTela + i(s2)      ; estado atual
    xori    t3, t3, 1
    and     t3, t3, t2                  ; t3 = 1 se estado anterior = 0 e atual = 1
    sb      t3, TrocaCTela + i(s2)      
.endmacro

.macro LimitesCursor
    lw      t0, Cursor(s2)              ; Carrega X do cursor
    lw      t1, Cursor + 4(s2)          ; Carrega Y do cursor
    nop
    slti    t2, t0, OF                  ; Verifica se cursor no canto esquerdo
    EstadoBorda 0

    slti    t2, t0, 320 - OF            ; Verifica canto esquerdo
    xori    t2, 1
    EstadoBorda 1

    slti    t2, t1, OF                  ; Verifica canto de cima
    EstadoBorda 2

    slti    t2, t1, 240 - OF            ; Verifica canto de baixo
    xori    t2, 1
    EstadoBorda 3
.endmacro

.macro LimitesPonto, Rx, Ry
    bgez    Rx, @@DentroE               ; Se Rx >= 0, dentro da borda esquerda
    nop
    move    Rx, zero
    @@DentroE:
        slti    v0, Rx, 320             
        bnez    v0, @@DentroD           ; Se Rx < 320, dentro da borda direita
        nop
        li      Rx, 319
    @@DentroD:
        bgez    Ry, @@DentroC           ; Se Ry >= 0, dentro da borda de cima
        nop
        move    Ry, zero
    @@DentroC:
        slti    v0, Ry, 240
        bnez    v0, @@DentroB           ; Se Ry < 240, dentro borda de baixo
        nop
        li      Ry, 239
    @@DentroB:
.endmacro

.macro Calc_Ret C
    WaitGPU

    li      t0, 0x28000000              ; Poligono opaco de quatro pontos monocor
    lw      t1, C + 16(s2)
    nop
    or      t0, t0, t1 
    sw      t0, 0x1810(s0)              ; Envia cor para gpu

    lw      t3, C(s2)                   ; Px
    lw      t4, C + 8(s2)               ; Valor de L
    nop
    srl     t2, t4, 1                   ; L/2
    subu    t3, t3, t2                  ; Px - L/2

    lw      t0, C + 4(s2)               ; Py
    lw      t1, C + 12(s2)              ; Valor de H
    nop
    srl     t2, t1, 1                   ; H/2
    subu    t0, t0, t2                  ; Py - H/2

    LimitesPonto t3, t0                 ; Limita Ax e Ay

    sll     t2, t0, 0x10                ; Desloca Py
    or      t2, t2, t3                  ; Empacota (Py-H/2, Px-L/2)
    sw      t2, 0x1810(s0)              ; Envia ponto A

    addu    t5, t3, t4                  ; Guarda Ax+L
    sll     t2, t0, 16
    or      t2, t2, t5                  ; Empacota (Ay, Ax+L)
    sw      t2, 0x1810(s0)              ; Envia ponto B
    
    addu    t4, t0, t1
    sll     t1, t4, 16
    or      t2, t1, t3                  ; Empacota (Ay+H, Ax)
    sw      t2, 0x1810(s0)              ; Envia ponto C
    
    LimitesPonto t5, t4
    sll     t4, t4, 16
    or      t4, t4, t5                  ; Empacota (Ay+H, Ax+L)
    sw      t4, 0x1810(s0)              ; Envia ponto D
.endmacro

.macro CreateObjt_Ret, Local, Ax, Ay, L, H, Cor
    li      t0, Ax
    sw      t0, Local(s2)
    li      t0, Ay
    sw      t0, Local + 4(s2)
    li      t0, L
    sw      t0, Local + 8(s2)
    li      t0, H
    sw      t0, Local + 12(s2)
    li      t0, Cor
    sw      t0, Local + 16(s2)
.endmacro

.macro Dentro_Ret, C
    lw      t0, Cursor(s2)
    lw      t1, Cursor + 4(s2)
    lw      t2, C(s2)
    lw      t3, C + 4(s2)
    lw      t4, C + 8(s2)
    lw      t5, C + 12(s2)
    nop
    
    srl     t6, t5, 0x1                 ; H/2
    sub     t3, t3, t6                  ; Ay - H/2
    
    srl     t7, t4, 0x1                 ; L/2
    sub     t2, t2, t7                  ; Ax - L/2

    add     t4, t4, t2                  ; Bx
    add     t5, t5, t3                  ; By

    slt     t6, t0, t2                  ; 1 se Px < Ax (fora)
    slt     t7, t1, t3                  ; 1 se Py < Ay (fora)
    or      t6, t6, t7                  ; 1 se fora por cima ou pela esquerda
    sltiu   t6, t6, 1                   ; inverte 1 se Px>=Ax e Py>=Ay

    slt     t7, t0, t4                  ; 1 se Px < Bx
    slt     t8, t1, t5                  ; 1 se Py < By
    and     t7, t7, t8                  ; 1 se Px<Bx e Py<By

    and     t2, t6, t7                  ; t2 = resultado
.endmacro

.macro Colisao_Ret, C
    Dentro_Ret C

    lb      t3, ClickX(s1)
    nop
    and     t2, t2, t3
    beqz    t2, @@nao
    nop

    lw      t0, Cursor(s2)
    lw      t1, Cursor + 4(s2)
    nop
    sw      t0, C(s2)
    sw      t1, C + 4(s2)

    @@nao:
        Calc_Ret C
.endmacro

.macro ImgFundo, Layer                  ; Envia o fundo pra GPU constante
    li      a0, Layer
    DmaSend
.endmacro

.macro ImgFundoFixa, Layer              ; Envia o fundo uma vez
    lb      t0, Once(s1)                ; Inicia em 2
    nop
    beq		t0, zero, @@Sair            ; Se ja desenhou, sai
    nop

    subi	t0, 1
    sb      t0, Once(s1)
    ImgFundo Layer                      ; Resultado do loop = desenha em ambos buffers

    @@Sair:
.endmacro

.macro EsquerdaPara, Cena 
    lb      t0, TrocaCTela(s2)          ; Carrega variavel respectiva do cursor
    nop
    beq     t0, zero, @@Sair            ; Se = 0, nao ta no canto
    nop
    li      s4, Cena                    ; Se = 1, carrega a cena em s4

    li      t0, 2                       ; Recarrega once para proximo uso
    sb      t0, Once(s1)
    @@Sair:
.endmacro

.macro DireitaPara, Cena 
    lb      t0, TrocaCTela + 1(s2)
    nop
    beq     t0, zero, @@Sair
    nop
    li      s4, Cena

    li      t0, 2                       
    sb      t0, Once(s1)
    @@Sair:
.endmacro

.macro CimaPara, Cena 
    lb      t0, TrocaCTela + 2(s2)
    nop
    beq     t0, zero, @@Sair
    nop
    li      s4, Cena

    li      t0, 2                      
    sb      t0, Once(s1)
    @@Sair:
.endmacro

.macro BaixoPara, Cena 
    lb      t0, TrocaCTela + 3(s2)
    nop
    beq     t0, zero, @@Sair
    nop
    li      s4, Cena

    li      t0, 2                       
    sb      t0, Once(s1)
    @@Sair:
.endmacro

.macro Draw 
    SelectBuffer
    LimitesCursor
    jalr     s4
    nop
    .include "asm\hud.asm"
    WaitGPU
.endmacro

.macro Read 
    ; controlador
.endmacro