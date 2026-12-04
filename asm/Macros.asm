;; ============================================================
;; Macros da GPU e Sistema
;; ============================================================
.macro WaitGPUIdle                          ; bit 28 (FIFO vazio) + bit 26 (pronto)
    @@g:
    lw      t0, 0x1814(s0)
    nop
    lui     t1, 0x1400
    and     t0, t0, t1
    bne     t0, t1, @@g
    nop
.endmacro


;; Espera o VBlank usando o evento da BIOS. s6 = handle do evento.
.macro WaitVBlank
@@w:
    move    a0, s6
    li      t1, 0x0B                        ; B(0Bh) TestEvent
    li      t2, 0xB0
    jalr    t2
    nop
    beqz    v0, @@w
    nop
.endmacro



;; Configura Drawing Area (E3, E4) e Drawing Offset (E5) baseado em s3 (Ybase)
.macro DrawArea
    sll     t1, s3, 10                      ; E3: topo-esquerda (0, Ybase)
    lui     t2, 0xE300
    or      t1, t1, t2
    sw      t1, 0x1810(s0)
    addiu   t1, s3, 239                     ; E4: baixo-direita (319, Ybase+239)
    sll     t1, t1, 10
    ori     t1, t1, 319
    lui     t2, 0xE400
    or      t1, t1, t2
    sw      t1, 0x1810(s0)
    sll     t1, s3, 11                      ; E5: offset (0, Ybase)
    lui     t2, 0xE500
    or      t1, t1, t2
    sw      t1, 0x1810(s0)
.endmacro

.macro Troca
    WaitGPUIdle                     ; quadro completo antes de trocar
    WaitVBlank                      ; só use no main: o jalr da BIOS destrói o ra

    sll     t1, s3, 10              ; Y do buffer no campo de bits 10-18
    ori     t1, 0x0500              ; byte de comando 05h
    sw      t1, 0x1814(s0)          ; GP1(05h): exibe o buffer recém-desenhado

    li      t1, 0x03000000          ; GP1(03h): display on
    sw      t1, 0x1814(s0)

    lw      t1, Back(s1)
    nop
    xori    t1, t1, 1               ; alterna o back buffer
    sw      t1, Back(s1)

    lw      t1, TimerCont(s1)
    nop
    addiu   t1, t1, 1               ; atualiza a cada frame
    sw      t1, TimerCont(s1)
.endmacro


;; Envia uma Linked-List de pacotes para a GPU via Canal 2 de DMA (DMA2)
.macro DmaSend
    WaitGPUIdle

    li      t0, 0x04000002          ; GP1(04h): Direção do DMA = CPU -> GPU
    sw      t0, 0x1814(s0)

    lw      t0, 0x10F0(s0)          ; Lê DPCR (0x1F8010F0)
    nop
    ori     t0, t0, 0x0800          ; Habilita Canal 2 de DMA (bit 11)
    sw      t0, 0x10F0(s0)

    lui     t1, 0x1FFF
    ori     t1, t1, 0xFFFF
    and     t0, a0, t1              ; Converte a0 para endereço físico (24 bits)
    sw      t0, 0x10A0(s0)          ; D2_MADR = endereço inicial da lista
    sw      zero, 0x10A4(s0)        ; D2_BCR  = 0 (modo Linked-List)
    li      t0, 0x01000401          ; D2_CHCR = Start + Linked-List + RAM->GPU
    sw      t0, 0x10A8(s0)

@@wait_dma:
    lw      t0, 0x10A8(s0)          ; Aguarda o bit 24 (busy) do DMA2 zerar
    nop
    lui     t1, 0x0100
    and     t0, t0, t1
    bnez    t0, @@wait_dma
    nop
.endmacro

.macro SelectBuffer
    lw      t0, Back(s1)
    nop
    move    s3, zero
    beqz    t0, By ;; branch -> y = 0, Nbranch -> y = 240
    nop
    li      s3, 240
    By:
    WaitGPUIdle                 ; antes de E3..E5
    DrawArea
.endmacro

.macro TimerReset
    sw      zero, TimerCont(s1)     ; zera o contador global
.endmacro

.macro TimerReg, tempo, reg         ; tempo em frames (60 = 1s), registrador como flag
    lw		t0, TimerCont(s1)
    li      t1, tempo
    sltu    reg, t0, t1
    xori    reg, reg, 1             ; se TimerCont >= tempo, reg = 1
.endmacro

.macro TimerMem, tempo, dest        ; tempo em frames (60 = 1s), endereco como flag
    lw		t0, TimerCont(s1)
    li      t1, tempo
    sltu    t2, t0, t1
    xori    t2, t2, 1               ; se TimerCont >= tempo, reg = 1
    sw      t2, dest(s1)                ; guarda flag em dest
.endmacro



.macro isDentro_PontoCaixa,P,C      ; retorno em t2 (1 = dentro)
    lw      t0, P(s2)               ; Px
    lw      t1, P+4(s2)             ; Py
    lw      t2, C(s2)               ; Ax
    lw      t3, C+4(s2)             ; Ay
    lw      t4, C+8(s2)             ; L
    lw      t5, C+12(s2)            ; H
    nop
    
    srl t6, t5, 0x1 ; Valor de H/2
    sub t3, t3, t6 ; Ay-H/2
    
    srl t7, t4, 0x1 ; Valor de L/2
    sub t2, t2, t7 ; Ax-L/2

    add t4, t4, t2 ; Bx
    add t5, t5, t3 ; By

    slt     t6, t0, t2              ; 1 se Px < Ax (fora)
    slt     t7, t1, t3              ; 1 se Py < Ay (fora)
    or      t6, t6, t7              ; 1 se fora por cima ou pela esquerda
    sltiu   t6, t6, 1               ; inverte: 1 se Px>=Ax e Py>=Ay

    slt     t7, t0, t4              ; 1 se Px < Bx
    slt     t8, t1, t5              ; 1 se Py < By
    and     t7, t7, t8              ; 1 se Px<Bx e Py<By

    and     t2, t6, t7              ; t2 = resultado
  
.endmacro

.macro isDentro_PontoCirculo, P, C
    lw      t0, P(s2)               ; Px
    lw      t1, P+4(s2)             ; Py
    lw      t2, C(s2)               ; Ax
    lw      t3, C+4(s2)             ; Ay
    lw      t4, C+8(s2)             ; R
    nop
    
    subu    t0, t0, t2              ; a = Px - Cx
    subu    t1, t1, t3              ; b = Py - Cy
    mult    t0, t0
    mflo    t0                      ; a²
    nop
    nop
    mult    t1, t1
    mflo    t1                      ; b²
    nop
    nop
    mult    t4, t4
    mflo    t4                      ; r²
    nop

    addu    t0, t0, t1              ; a² + b²
    slt     t2, t0, t4              ; 1 se a² + b² < r²
    
.endmacro

.macro Colisao, P,C
    isDentro_PontoCaixa P, C
    ; and com var de controle
    ; se var = 1 e dentro = 1 => t2 = 1
    lw t3, ClickX(s1)

    nop
    and t2, t2, t3
    beqz t2, @@nao
    nop

    lw t0, P(s2)
    nop
    sw t0, C(s2)
    lw t0, P+4(s2)
    nop
    sw t0, C+4(s2)

    Retangulo P, C
    

    @@nao: 
    Retangulo C, C
.endmacro

.macro ColisaoRet, C0, C

    ;;A ideia é verificar os eixos
    ;;
    ;;se, 
    ;;  A0x+L0 >= Ax E
    ;;  (Aoy+Ho <= Ay ou A0y >= Ay+H)
    ;;então,
    ;;  A0x+L0 = Ax
    ;;  A0x = Ax - L0 -> novo valor
    ;;
    ;;se,
    ;;  A0x<= Ax+L E
    ;;  (Aoy+Ho <= Ay ou A0y >= Ay+H)
    ;;então,
    ;;   A0x = Ax+L   -> novo valor
    ;;
    ;;se,
    ;;  A0y+H0 >= Ay E
    ;;  (A0x+L0 >= Ax ou A0x <= Ax+L)
    ;;então,
    ;;  A0y = Ay - H0 -> novo valor
    ;;
    ;;se,
    ;;  A0y <= Ay+H E
    ;;  (A0x+L0 >= Ax ou A0x <= Ax+L)
    ;;então,
    ;;  A0y = Ay + H -> novo valor

    ;C0
    lw t0, C0(s2)   ;x
    lw t1, C0+4(s2) ;y
    lw t2, C0+8(s2) ;L
    lw t3, C0+12(s2);H
    ;C
    lw t4, C(s2)    ;x
    lw t5, C+4(s2)  ;y
    ;lw t6, C+8(s2)  ;L
    lw t7, C+12(s2) ;H
    ;
    add t0, t0, t2 ; A0x + L0
    slt v0, t4, t0
    checkY t1, t5, t3, t7, v1 
    and v0, v0, v1
    beqz v0, @@NED
    nop
    sub v0, t0, t2
    sw v0, C0(s2)
    @@NED:
    
    
.endmacro

.macro checkY, A0y, Ay, H0, H, Resultado
    add t0, A0y, H0
    add t4, Ay, H
    slt t2, t0, Ay
    slt t5, A0y, t1
    or Resultado, t2, t5
.endmacro

.macro BordadoCanto, Idx    ; t2 = 1 se dentro da faixa
    lb  t3, CantosTela+Idx(s2)    ; estado anterior
    nop
    sb  t2, CantosTela+Idx(s2)    ; guarda o atual
    xori t3, t3, 1
    and t3, t3, t2  ; agora = antes E agora dentro
    sb t3, TrocaCTela+Idx(s2)
.endmacro


.macro CantosdaTela
lw t0, Cursor(s2) ; Cursor X
lw t1, Cursor+4(s2);Cursor Y
nop

slti t2, t0, OF ;;canto esquerdo
BordadoCanto 0

slti t2, t0, 320-OF;;canto direito
xori t2, t2, 1
BordadoCanto 1


slti t2, t1, OF ;;canto superior
BordadoCanto 2


slti t2, t1, 240-OF ;;canto inferior
xori t2, t2, 1
BordadoCanto 3
    
.endmacro

.macro Img, Label
li a0, Label
DmaSend
.endmacro


;;ImgOnCreate funciona somente uma vez por cena
.macro ImgOnCreate, Label
    lb t0, Once(s1) ;; inicia com 2
    nop
    beq t0, zero, @@NaoExecuta 
    nop
    subi t0, 1
    sb t0, Once(s1)
    Img Label
    @@NaoExecuta:
.endmacro


.macro EsquerdaPara, Cena
    lb      t0, TrocaCTela(s2)
    nop
    beqz    t0, @@NaoTroca
    nop
    li      t0, 2
    sb      t0, Once(s1)            ; a cena nova roda o OnCreate
    li      s4, Cena
@@NaoTroca:
.endmacro

.macro DireitaPara, Cena
    lb      t0, TrocaCTela+1(s2)
    nop
    beqz    t0, @@NaoTroca
    nop
    li      t0, 2
    sb      t0, Once(s1)            ; a cena nova roda o OnCreate
    li      s4, Cena
@@NaoTroca:
.endmacro

.macro CimaPara, Cena
    lb      t0, TrocaCTela+2(s2)
    nop
    beqz    t0, @@NaoTroca
    nop
    li      t0, 2
    sb      t0, Once(s1)            ; a cena nova roda o OnCreate
    li      s4, Cena
@@NaoTroca:
.endmacro

.macro BaixoPara, Cena
    lb      t0, TrocaCTela+3(s2)
    nop
    beqz    t0, @@NaoTroca
    nop
    li      t0, 2
    sb      t0, Once(s1)            ; a cena nova roda o OnCreate
    li      s4, Cena
@@NaoTroca:
.endmacro


.macro CenaControl, Index ;;da pra deixar direto só o s4 sem index
jalr Index
nop
.endmacro

.macro Retangulo, P, C 
    WaitGPUIdle

    
    li t0, 0x28000000
    lw t1, C+16(s2)
    nop
    or t0, t0, t1
    sw t0, 0x1810(s0)

    
    lw t0, P+4(s2) ; PY
    lw t1, C+12(s2) ; Valor de H
    nop
    srl t2, t1, 0x1 ; Valor de H/2
    sub t0, t0, t2 ; Py - H/2
    move t6, t0

    
    lw t3, P(s2) ; PX
    lw t4, C+8(s2) ; Valor de L
    nop
    srl t2, t4, 0x1 ; Valor de L/2
    sub t3, t3, t2 ; Px - L/2
    move t7, t3

    PontoDentroTela t3, t0
    
    

    sll t2, t0, 0x10 ; Desloquei o Py
    or t2, t2, t3 ; Coloquei (Py-H/2, Px-L/2)
    sw t2, 0x1810(s0) ;mandei o A

    add t5, t3, t4; Guarda Ax+L
    sll t2, t0, 16
    or t2, t2, t5 ; Ay, Ax+L
    sw t2, 0x1810(s0) ;mandei o B
    
    add t4, t0, t1
    sll t1, t4, 16
    or t2, t1, t3 ; Ay+H, Ax
    sw t2, 0x1810(s0) ;mandei o C

    

    
    PontoDentroTela t5, t4
    sll t4, t4, 16
    or t4, t4, t5 ; Ay+H, Ax+L
    sw t4, 0x1810(s0)

.endmacro


.macro CreateObj_Ret, Nome, Ax, Ay, L, H, Cor
    li      t0, Ax ; Ancora X
    sw      t0, Nome(s2)
    li      t0, Ay ; Ancora Y
    sw      t0, Nome+4(s2) 
    li      t0, L ; L
    sw      t0, Nome+8(s2)
    li      t0, H ; H
    sw      t0, Nome+12(s2) 
    li      t0, Cor ; Cor
    sw      t0, Nome+16(s2) 
.endmacro

.macro GetIndexpad, Cursor, APad, Tiles
    lw      t0, Cursor(s2)      ; cursor x
    lw      t1, Cursor+4(s2)    ; cursor y
    lw      t2, APad(s2)        ; ax
    lw      t3, APad+4(s2)      ; ay
    lw      t4, APad+8(s2)      ; largura
    lw      t5, APad+12(s2)     ; altura
    li      a0, Tiles
    nop

    subu    t0, t0, t2          ; x relativo
    subu    t1, t1, t3          ; y relativo

    mult    a0, t4
    mflo    t2                  ; largura total
    mult    a0, t5
    mflo    t3                  ; altura total

    sltu    t2, t0, t2          ; 0 <= x_rel < largura total
    sltu    t3, t1, t3          ; 0 <= y_rel < altura total
    and     t2, t2, t3
    beqz    t2, @@fora
    nop

    divu    t0, t4
    mflo    t0                  ; coluna
    divu    t1, t5
    mflo    t1                  ; linha

    mult    t1, a0
    mflo    v0
    addu    v0, v0, t0          ; linha*Tiles + coluna
    j       @@fim
    nop
@@fora:
    li      v0, -1
@@fim:
    
.endmacro



.macro LogicaPuzzleLed, Cursor, APad, Tiles
    move    t1, s5                  ; (1) índice do cursor, calculado UMA vez fora
    addu    t2, s2, a3              ; (2) endereço do estado do tile a3
    lb      t8, LastBotao(t2)        ;     t8 = estado atual deste tile
    lw     t3, ClickX_Pulse(s1)       ; (3) 1 só no frame em que o botão foi apertado
    nop
    beqz    t3, @@fim               ;     sem clique: só lê o estado
    nop
    bltz    t1, @@fim               ; (4) cursor fora da grade
    nop

    sll     t1, t1, 2
    addu    t1, t1, s2
    lw      t0, Botao(t1)
    nop

    srl     t1, t0, 24              ;p1
    bne     t1, a3, @@p2
    nop
    xori    t8, t8, 1
    sb      t8, LastBotao(t2)        ; (5) grava no byte do tile
    j       @@fim
    nop
@@p2:
    srl     t1, t0, 16
    andi    t1, t1, 0xFF
    bne     t1, a3, @@p3
    nop
    xori    t8, t8, 1
    sb      t8, LastBotao(t2)
    j       @@fim
    nop
@@p3:
    srl     t1, t0, 8
    andi    t1, t1, 0xFF
    bne     t1, a3, @@p4
    nop
    xori    t8, t8, 1
    sb      t8, LastBotao(t2)
    j       @@fim
    nop
@@p4:
    andi    t1, t0, 0xFF
    bne     t1, a3, @@p5
    nop
    xori    t8, t8, 1
    sb      t8, LastBotao(t2)
@@p5:
    addu    t1, s5, s2              ; índice do cursor + base
    lbu     t1, Botao5(t1)          ; quinto LED (0xFF = nenhum)
    nop
    bne     t1, a3, @@fim
    nop
    xori    t8, t8, 1
    sb      t8, LastBotao(t2)
    
@@fim:
.endmacro


.macro CreatePad, APad, Tiles
GetIndexpad Cursor, APad, Tiles;; v0= onde o cursor ta
move s5, v0
    lw      t4, APad+8(s2)      ; largura
    lw      t5, APad+12(s2)     ; altura
    lw      t6, APad+16(s2)     ; cor (BGR 24 bits)
    lw      v1, APad+4(s2)      ; Y inicial
    li      t9, 0x800C0000      ; ponteiro do nó atual
    li      a1, Tiles           ; contador de linhas
    li      a3, 0
@@linha:
    lw      v0, APad(s2)        ; X inicial (reinicia por linha)
    nop
    li      a2, Tiles           ; contador de colunas
@@coluna:

    ; tag: tamanho 5 | próximo nó
    addiu   t0, t9, 0x18
    lui     t1, 0x00FF
    ori     t1, t1, 0xFFFF
    and     t0, t0, t1
    lui     t1, 0x0500
    or      t0, t0, t1
    sw      t0, 0(t9)

    ; escolhe a cor deste tile
    move    t7, t6              ; cor normal
    LogicaPuzzleLed Cursor, APad, Tiles
    beqz     t8, @@normal
    nop
    li      t7, 0x00FF00        ; cor especial (verde em BGR)
    @@normal:
    addiu   a3, a3, 1           ; próximo índice

    ; cor + comando
    lui     t0, 0x2800
    or      t0, t0, t7
    sw      t0, 4(t9)
    ; A (x,y)
    andi    t2, v0, 0xFFFF
    sll     t3, v1, 16
    or      t0, t2, t3
    sw      t0, 8(t9)
    ; B (x+w,y)
    addu    t2, v0, t4
    andi    t2, t2, 0xFFFF
    or      t0, t2, t3
    sw      t0, 12(t9)
    ; C (x,y+h)
    addu    t3, v1, t5
    sll     t3, t3, 16
    andi    t2, v0, 0xFFFF
    or      t0, t2, t3
    sw      t0, 16(t9)
    ; D (x+w,y+h)
    addu    t2, v0, t4
    andi    t2, t2, 0xFFFF
    or      t0, t2, t3
    sw      t0, 20(t9)
  
    addiu   t9, t9, 0x18
    addu    v0, v0, t4          ; próxima coluna
    addiu   a2, a2, -1
    bnez    a2, @@coluna
    nop
    addu    v1, v1, t5          ; próxima linha
    addiu   a1, a1, -1
    bnez    a1, @@linha
    nop

    @@T:
    ; termina a lista no último nó
    lui     t0, 0x05FF
    ori     t0, t0, 0xFFFF
    sw      t0, -0x18(t9)

    li      a0, 0x800C0000      ; início da lista
    DmaSend
.endmacro


.macro ResetPuzzleLed, Cursor, Btn, Estado
    isDentro_PontoCaixa Cursor, Btn   ; t2 = 1 se cursor dentro
    lw      t3, ClickX_Pulse(s1)
    nop
    and     t2, t2, t3
    beqz    t2, @@desenha
    nop
    sw      zero, Estado(s2)          ; zera os 16 bytes
    sw      zero, Estado+4(s2)
    sw      zero, Estado+8(s2)
    sw      zero, Estado+12(s2)
@@desenha:
    Retangulo Btn, Btn
.endmacro


.macro CreateCol_Cir, Nome, Ax, Ay, R
    li      t0, Ax ; Ancora X
    sw      t0, Nome(s2) 
    li      t0, Ay ; Ancora Y
    sw      t0, Nome+4(s2) 
    li      t0, R ; R 
    sw      t0, Nome+8(s2) 
.endmacro

.macro CreateCursor, Nome, Ax, Ay, spd
    li      t0, Ax ; pos inicial X
    sw      t0, Nome(s2)
    li      t0, Ay ; pos inicial Y
    sw      t0, Nome+4(s2) 
    li      t0, spd ; velocidade
    sw      t0, Nome+8(s2)
    sw      zero, Nome+12(s2) ; dirx
    sw      zero, Nome+16(s2) ; diry
    sw      zero, Nome+20(s2) ; stat
.endmacro



.macro PontoDentroTela, Rx, Ry


    bgez Rx, @@DentroE
    nop
    move Rx, zero
    @@DentroE:
    slti v0, Rx, 320
    bnez v0, @@DentroD
    nop
    li Rx, 319
    @@DentroD:
    bgez Ry, @@DentroC
    nop
    move Ry, zero
    @@DentroC:
    slti v0, Ry, 240
    bnez v0, @@DentroB
    nop
    li Ry, 239
    @@DentroB:
.endmacro


.macro Gravidade, C, G
    lw t0, C+4(s2)
    li t1, 230
    addi t0, t0, G
    beq t0, t1, @@Chao
    nop
    sw t0, C+4(s2)
    @@Chao:

    
.endmacro






.macro Draw

    SelectBuffer
    CantosdaTela
    CenaControl s4
    ;ColisaoRet Obj1, Obj2
    ;Gravidade Obj1, 1
    
   
    
    
    ;Retangulo Pad, Pad
    .include "asm\HUD.asm"

    WaitGPUIdle                 ; quadro completo antes da troca
.endmacro

.macro Read
    .include "asm\ControlSet.asm"
.endmacro