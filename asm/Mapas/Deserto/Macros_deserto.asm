.macro LogicaPuzzleLed, Cursor, APad, Tiles
    move    t1, s5                  ; (1) índice do cursor, calculado UMA vez fora
    addu    t2, s2, a3              ; (2) endereço do estado do tile a3
    lb      t8, LastBotao(t2)       ;     t8 = estado atual deste tile
    lb      t3, ClickXPulse(s1)    ; (3) 1 só no frame em que o botão foi apertado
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
    sb      t8, LastBotao(t2)       ; (5) grava no byte do tile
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
    j       @@fim
    nop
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
    Dentro_Ret Cursor, Btn   ; t2 = 1 se cursor dentro
    lb      t3, ClickXPulse(s1)
    nop
    and     t2, t2, t3
    beqz    t2, @@desenha
    nop
    sw      zero, Estado(s2)          ; zera os 16 bytes
    sw      zero, Estado+4(s2)
    sw      zero, Estado+8(s2)
    sw      zero, Estado+12(s2)
    @@desenha:
        Calc_Ret Btn
.endmacro