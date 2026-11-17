;; ============================================================
;; Leitura dos Controles (ReadInput)
;; Move apenas o cursor mantendo-o dentro dos limites da tela
;; ============================================================


    lbu     t0, PadBuf1+2(s1)               ; direcionais (ativo em nível baixo 0)
    lw      a0, Cursor(s2)
    lw      a1, Cursor+4(s2)
    lw      t1, SPEED(s1) ;velocidade X
    lw      t3, SPEED+4(s1) ;velocidade Y
    nop

    ; ---- Direita ----
    andi    t2, t0, 0x20                    ; 0 = pressionado
    bnez    t2, @@nr
    nop
    add  a0, a0, t1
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
    sub t5, zero, t1
    nop
    add   a0, a0, t5
@@nl:
    bgez    a0, @@okx2
    nop
    move    a0, zero
@@okx2:

    ; ---- Cima ----
    andi    t2, t0, 0x10
    bnez    t2, @@nu
    nop
    sub t6, zero, t3
    nop
    add  a1, a1, t6
@@nu:
    bgez    a1, @@oky1
    nop
    move    a1, zero
@@oky1:

    ; ---- Baixo ----
    andi    t2, t0, 0x40
    bnez    t2, @@nd
    nop
    add   a1, a1, t3
@@nd:
    slti    t2, a1, 240
    bnez    t2, @@oky2
    nop
    li      a1, 239
@@oky2:

    sw      a0, Cursor(s2)
    sw      a1, Cursor+4(s2)

    lbu     t0, PadBuf1+3(s1)
    nop
    srl     t0, t0, 6 
    andi t0, t0, 1                      ;0 -> pressionado, 1 -> nao pressionado
    xori t0, t0, 1                      ;1->  pressionado, 0->  pressionado
    lw      t2, ClickX+4(s1)        ; t2 = estado do X no quadro anterior
    sw      t0, ClickX+4(s1)        ; Atualiza o estado anterior para o próximo quadro
    beqz    t0, @@pula              ; Se X está solto agora (t0 == 0), não faz nada
    nop
    bnez    t2, @@pula              ; Se X JÁ estava apertado no quadro anterior (t2 == 1), não repete
    nop
    ; Só chega aqui no exato quadro em que o botão X acabou de ser clicado (0 -> 1):
    lw      t1, ClickX(s1)
    nop
    xori    t1, t1, 1               ; Inverte ClickX (0 vira 1, 1 vira 0)
    sw      t1, ClickX(s1)
@@pula: