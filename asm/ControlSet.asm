;; ============================================================
;; Leitura dos Controles (ReadInput)
;; Move apenas o cursor mantendo-o dentro dos limites da tela
;; ============================================================

    lbu     t0, PadBuf1+2(s1)               ; direcionais (ativo em nível baixo 0)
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

; 1. Lê os botões de ação do controle
    ; (No PS1: 0 = apertado, 1 = solto)
    lbu     t0, PadBuf1+3(s1)       ; Lê o byte onde fica o botão X
    nop
    andi    t0, t0, 0x40            ; Isola o bit do botão X (0x40)
    ; 2. Compara com o que estava no quadro anterior
    lw      t1, PrevButton(s1)      ; Lê como estava no último quadro
    nop
    sw      t0, PrevButton(s1)      ; Atualiza a memória com o estado atual
    ; Se t0 != 0, o botão está SOLTO agora -> não faz nada
    bnez    t0, @@fim
    nop
    ; Se t1 == 0, o botão JÁ ESTAVA apertado no quadro anterior -> ignora
    beqz    t1, @@fim
    nop
    ; ============================================================
    ; SE CHEGOU AQUI: O JOGADOR ACABOU DE DAR UM CLIQUE NO BOTÃO X!
    ; ============================================================
    ; 3. Carrega o quadro atual da memória
    la      t2, Seq_CurrentStep
    lw      t3, 0(t2)               ; t3 = número da tela atual (0, 1, 2...)
    nop
    addiu   t3, t3, 1               ; Soma + 1 para ir para a próxima tela
    ; 4. Verifica se passou da última tela (se tiver 3 telas: 0, 1 e 2)
    li      t4, 3                   ; Quantidade total de telas
    slt     t5, t3, t4              ; t3 < 3 ?
    bnez    t5, @@salva_tela
    nop
    move    t3, zero                ; Se chegou em 3, volta para a tela 0 (Loop)
@@salva_tela:
    sw      t3, 0(t2)               ; Grava a nova tela em Seq_CurrentStep!
    ; Zera o contador de frames da animação
    la      t2, Seq_FrameTimer
    sw      zero, 0(t2)
@@fim: