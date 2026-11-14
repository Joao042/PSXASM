;; ============================================================
;; Leitura dos Controles (ReadInput)
;; Move apenas o cursor mantendo-o dentro dos limites da tela
;; ============================================================


    lbu     t0, PadBuf1+2(s1)               ; direcionais (ativo em nível baixo 0)
    lw      a0, Cursor(s2)
    lw      a1, Cursor+4(s2)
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

    sw      a0, Cursor(s2)
    sw      a1, Cursor+4(s2)
