;; ============================================================
;; Leitura dos Controles (ReadInput)
;; Move o cursor e registra cliques do botão L1 (borda de descida)
;; ============================================================

    lbu     t0, PadBuf1+2(s1)               ; direcionais (ativo em nível baixo 0)
    lbu     t1, PadBuf1+3(s1)               ; outros botões
    lw      a0, CursorX(s1)
    lw      a1, CursorY(s1)
    nop

    ; ---- Direita ----
    andi    t2, t0, 0x20                    ; 0 = pressionado
    bnez    t2, @@nr
    nop
    addiu   a0, a0, SPEED
@@nr:
    slti    t2, a0, 320
    bnez    t2, @@okx1
    nop
    li      a0, 319
@@okx1:

    ; ---- Esquerda ----
    andi    t2, t0, 0x80
    bnez    t2, @@nl
    nop
    addiu   a0, a0, -SPEED
@@nl:
    bgez    a0, @@okx2
    nop
    move    a0, zero
@@okx2:

    ; ---- Cima ----
    andi    t2, t0, 0x10
    bnez    t2, @@nu
    nop
    addiu   a1, a1, -SPEED
@@nu:
    bgez    a1, @@oky1
    nop
    move    a1, zero
@@oky1:

    ; ---- Baixo ----
    andi    t2, t0, 0x40
    bnez    t2, @@nd
    nop
    addiu   a1, a1, SPEED
@@nd:
    slti    t2, a1, 240
    bnez    t2, @@oky2
    nop
    li      a1, 239
@@oky2:

    sw      a0, CursorX(s1)
    sw      a1, CursorY(s1)

    ; ---- Clique: L1 (bit 2 do 2º byte) ----
    ; Transição: solto (bit 2 = 1) -> pressionado (bit 2 = 0)
    andi    t2, t1, 0x04
    lw      t3, Prev(s1)
    nop
    sw      t2, Prev(s1)
    bnez    t2, @@done                      ; Solto agora: sai
    nop
    beqz    t3, @@done                      ; Já estava pressionado no frame anterior: sai
    nop

    ; Houve clique L1 novo
    lw      t4, Cliques(s1)
    nop
    bnez    t4, @@second
    nop

    ; 1º clique: salva V1
    sw      a0, V1X(s1)
    sw      a1, V1Y(s1)
    li      t4, 1
    sw      t4, Cliques(s1)
    j       @@done
    nop

@@second:
    ; 2º clique: empacota e grava linha na lista
    sw      zero, Cliques(s1)
    lw      t5, V1X(s1)
    lw      t6, V1Y(s1)
    nop
    andi    t5, t5, 0x7FF
    andi    t6, t6, 0x7FF
    sll     t6, t6, 16
    or      t5, t5, t6                      ; vértice 1 empacotado

    andi    t7, a0, 0x7FF
    andi    t8, a1, 0x7FF
    sll     t8, t8, 16
    or      t7, t7, t8                      ; vértice 2 empacotado

    lw      t8, LineCnt(s1)
    nop
    slti    t9, t8, MAXLINES
    beqz    t9, @@done                      ; lista cheia: ignora
    nop
    sll     t9, t8, 3                       ; 8 bytes por linha
    addu    t9, t9, s1
    sw      t5, Lines(t9)
    sw      t7, Lines+4(t9)
    addiu   t8, t8, 1
    sw      t8, LineCnt(s1)

@@done:
