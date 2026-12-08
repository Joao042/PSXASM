;; ============================================================
;; Leitura dos Controles (ReadInput)
;; Move apenas o cursor mantendo-o dentro dos limites da tela
;; ============================================================


    sw      zero, ClickX_Pulse(s1)  ; zera o pulso de clique neste quadro

    ; Só lê o controle quando o buffer da BIOS tiver um pacote válido
    ; (PadBuf1+0 == 0x00 e PadBuf1+1 != 0x00 / 0xFF)
    lbu     t0, PadBuf1(s1)
    lbu     t1, PadBuf1+1(s1)
    nop
    bnez    t0, @@pula
    nop
    beqz    t1, @@pula
    nop
    li      t2, 0xFF
    beq     t1, t2, @@pula
    nop

    lbu     t0, PadBuf1+2(s1)               ; direcionais (ativo em nível baixo 0)
    lw      a0, Cursor(s2)
    lw      a1, Cursor+4(s2)
    
    li      t4, 0 ; dirx
    li      t2, 0; diry
    

    ;;D-Pad (PadBuf1+2)
    ;; Cima     = bit 4
    ;; Direita  = bit 5
    ;; Baixo    = bit 6
    ;; Esquerda = bit 7

    ;; CIMA
    srl t3, t0, 4
    andi t3, 1 ;; 0 -> pressionado
    bnez t3, @@NaoCima
    nop
    li t2, -1
    @@NaoCima:
    ;; DIREITA
    srl t3, t0, 5
    andi t3, 1
    bnez t3, @@NaoDireita
    nop
    li t4, 1
    @@NaoDireita:
    ;; BAIXO
    srl t3, t0, 6
    andi t3, 1
    bnez t3, @@NaoBaixo
    nop
    li t2, 1
    @@NaoBaixo:
    ;; ESQUERDA
    srl t3, t0, 7
    andi t3, 1
    bnez t3, @@NaoEsquerda
    nop
    li t4, -1
    @@NaoEsquerda:



    
    lw      t1, Cursor+8(s2) ;velocidade
    nop
    mult t4, t1
    mflo t5 ;; dirx*spd
    nop
    nop
    mult t2, t1
    mflo t6 ;; diry*spd
    nop
    nop


    PontoDentroTela a0, a1

    add a0, a0, t5 ;; CursorX += dirx*spd
    add a1, a1, t6 ;; CursorY += diry*spd
    
    sw      a0, Cursor(s2)
    sw      a1, Cursor+4(s2)
    sw      t3, Cursor+12(s2)               ; dirx (-1, 0 ou 1)
    sw      t4, Cursor+16(s2)               ; diry
    


    lbu     t0, PadBuf1+3(s1)
    nop
    srl     t0, t0, 6 
    andi t0, t0, 1                      ;0 -> pressionado, 1 -> nao pressionado
    xori t0, t0, 1                      ;1->  pressionado, 0->  pressionado
    lw      t2, ClickX+4(s1)        ; t2 = estado do X no quadro anterior
    sw      t0, ClickX+4(s1)        ; Atualiza o estado anterior para o próximo quadro
    lw      t3, TimerCont(s1)
    nop
    beqz    t3, @@pula              ; No frame 0 (antes do 1º VBlank), apenas sincroniza estado
    nop
    beqz    t0, @@pula              ; Se X está solto agora (t0 == 0), não faz nada
    nop
    bnez    t2, @@pula              ; Se X JÁ estava apertado no quadro anterior (t2 == 1), não repete
    nop
    ; Só chega aqui no exato quadro em que o botão X acabou de ser clicado (0 -> 1):
    li      t1, 1
    sw      t1, ClickX_Pulse(s1)    ; Pulso de 1 frame para ações de clique único
    lw      t1, ClickX(s1)
    nop
    xori    t1, t1, 1               ; Inverte ClickX (0 vira 1, 1 vira 0)
    sw      t1, ClickX(s1)

   
@@pula:

