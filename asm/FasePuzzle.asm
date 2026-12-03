;; ============================================================
;; FasePuzzle.asm — Puzzle de 6 Retângulos Móveis e 6 Lacunas
;; ============================================================
;; Mecânica:
;; - 6 lacunas fixas em posições específicas da tela
;; - 6 retângulos móveis de cores distintas espalhados pela tela
;; - Clique (X) para pegar/soltar; soltar em uma lacuna faz snap
;;   e expulsa eventual peça antiga de volta à posição inicial
;; - Botão de Verificação conta quantas peças estão na lacuna
;;   correta (sem revelar quais) e acende essa quantidade de LEDs
;; - Vitória quando todos os 6 retângulos estiverem corretos
;; ============================================================

PUZZLE_N        equ 6
PUZZLE_LED_X    equ 104
PUZZLE_LED_Y    equ 208
PUZZLE_LED_L    equ 14
PUZZLE_LED_H    equ 12
PUZZLE_LED_STEP equ 20

.align 4

Fase_Lacunas:
    .dh 44,  34,  24, 18    ; Lacuna 0 (topo esquerdo)
    .dw 0x00383838, 0
    .dh 148, 26,  24, 18    ; Lacuna 1 (topo centro)
    .dw 0x00383838, 0
    .dh 252, 42,  24, 18    ; Lacuna 2 (topo direito)
    .dw 0x00383838, 0
    .dh 76,  86,  24, 18    ; Lacuna 3 (meio esquerdo)
    .dw 0x00383838, 0
    .dh 196, 78,  24, 18    ; Lacuna 4 (meio direito)
    .dw 0x00383838, 0
    .dh 136, 118, 24, 18    ; Lacuna 5 (centro)
    .dw 0x00383838, 0

.align 4
Fase_PecasInit:
    .dh 38,  162, 24, 18    ; Peça 0: Vermelho -> Lacuna 2
    .dw 0x002020EE
    .db 2, 0xFF
    .dh 0

    .dh 92,  182, 24, 18    ; Peça 1: Azul -> Lacuna 0
    .dw 0x00EE4020
    .db 0, 0xFF
    .dh 0

    .dh 152, 166, 24, 18    ; Peça 2: Amarelo -> Lacuna 4
    .dw 0x0020EEEE
    .db 4, 0xFF
    .dh 0

    .dh 210, 182, 24, 18    ; Peça 3: Magenta -> Lacuna 1
    .dw 0x00EE20EE
    .db 1, 0xFF
    .dh 0

    .dh 262, 158, 24, 18    ; Peça 4: Ciano -> Lacuna 5
    .dw 0x00EEEE20
    .db 5, 0xFF
    .dh 0

    .dh 256, 106, 24, 18    ; Peça 5: Laranja -> Lacuna 3
    .dw 0x001088FF
    .db 3, 0xFF
    .dh 0



FasePuzzle_Init:
    li      t0, Fase_PecasInit
    addiu   t1, s2, Fase_Pecas
    li      t2, PUZZLE_N * 4            
@@copy:
    lw      t3, 0(t0)
    nop
    sw      t3, 0(t1)
    addiu   t0, t0, 4
    addiu   t1, t1, 4
    addiu   t2, t2, -1
    bnez    t2, @@copy
    nop

    li      t0, -1
    sw      t0, PecaSegurada(s2)
    sw      zero, QtdAcertos(s2)
    sw      zero, PuzzleStatus(s2)
    jr      ra
    nop


FasePuzzle_HitBox:
    lhu     t0, 0(a2)                   ; Ax
    lhu     t1, 2(a2)                   ; Ay
    lhu     t2, 4(a2)                   ; L
    lhu     t3, 6(a2)                   ; H
    nop
    slt     v0, a0, t0                  ; Px < Ax?
    bnez    v0, @@fora
    nop
    slt     v0, a1, t1                  ; Py < Ay?
    bnez    v0, @@fora
    nop
    addu    t0, t0, t2                  ; Bx = Ax + L
    slt     v0, a0, t0                  ; Px < Bx?
    beqz    v0, @@fora
    nop
    addu    t1, t1, t3                  ; By = Ay + H
    slt     v0, a1, t1                  ; Py < By?
    beqz    v0, @@fora
    nop
    li      v0, 1
    jr      ra
    nop
@@fora:
    move    v0, zero
    jr      ra
    nop


FasePuzzle_HitObj:
    lw      t0, 0(a2)                   ; Ax
    lw      t1, 4(a2)                   ; Ay
    lw      t2, 8(a2)                   ; L
    lw      t3, 12(a2)                  ; H
    nop
    slt     v0, a0, t0                  ; Px < Ax?
    bnez    v0, @@fora
    nop
    slt     v0, a1, t1                  ; Py < Ay?
    bnez    v0, @@fora
    nop
    addu    t0, t0, t2                  ; Bx = Ax + L
    slt     v0, a0, t0                  ; Px < Bx?
    beqz    v0, @@fora
    nop
    addu    t1, t1, t3                  ; By = Ay + H
    slt     v0, a1, t1                  ; Py < By?
    beqz    v0, @@fora
    nop
    li      v0, 1
    jr      ra
    nop
@@fora:
    move    v0, zero
    jr      ra
    nop

FasePuzzle_Update:
    addiu   sp, sp, -16
    sw      ra, 0(sp)
    sw      s5, 4(sp)
    sw      s7, 8(sp)

    
    lw      t0, PuzzleStatus(s2)
    nop
    bnez    t0, @@fim
    nop

    lw      a0, Cursor(s2)              ; Px
    lw      a1, Cursor+4(s2)            ; Py
    lw      s5, PecaSegurada(s2)        
    nop
    bgez    s5, @@segurando
    nop

    lw      t0, ClickX_Pulse(s1)
    nop
    beqz    t0, @@fim
    nop

    addiu   a2, s2, BotaoVerif
    jal     FasePuzzle_HitObj
    nop
    beqz    v0, @@testar_pecas
    nop

    li      t4, 0                       
    li      t5, 0                       
    addiu   t6, s2, Fase_Pecas
@@loop_verif:
    lbu     t0, 12(t6)                  
    lbu     t1, 13(t6)                  
    nop
    bne     t0, t1, @@prox_verif
    nop
    addiu   t4, t4, 1
@@prox_verif:
    addiu   t6, t6, 16
    addiu   t5, t5, 1
    slti    t7, t5, PUZZLE_N
    bnez    t7, @@loop_verif
    nop

    sw      t4, QtdAcertos(s2)
    li      t0, PUZZLE_N
    bne     t4, t0, @@fim
    nop
    
    li      t0, 1
    sw      t0, PuzzleStatus(s2)
    TimerReset
    j       @@fim
    nop

@@testar_pecas:
    
    li      s7, PUZZLE_N - 1
@@loop_pegar:
    sll     t0, s7, 4
    addiu   a2, s2, Fase_Pecas
    addu    a2, a2, t0
    jal     FasePuzzle_HitBox
    nop
    beqz    v0, @@prox_pegar
    nop
    
    sw      s7, PecaSegurada(s2)
    li      t0, 0xFF                    
    sb      t0, 13(a2)
    j       @@fim
    nop
@@prox_pegar:
    addiu   s7, s7, -1
    bgez    s7, @@loop_pegar
    nop
    j       @@fim
    nop


@@segurando:
    sll     t0, s5, 4
    addiu   s7, s2, Fase_Pecas
    addu    s7, s7, t0                  ; s7 = ponteiro da peça segurada

    
    lhu     t2, 4(s7)                   ; L
    lhu     t3, 6(s7)                   ; H
    nop
    srl     t4, t2, 1                   ; L/2
    srl     t5, t3, 1                   ; H/2
    subu    t0, a0, t4                  ; newX
    subu    t1, a1, t5                  ; newY

    ; Clamp X em [0 .. 320 - L]
    bgez    t0, @@cx_max
    nop
    move    t0, zero
@@cx_max:
    li      t6, 320
    subu    t6, t6, t2
    slt     t7, t6, t0                  ; (320-L) < newX?
    beqz    t7, @@cy_min
    nop
    move    t0, t6
@@cy_min:
    ; Clamp Y em [0 .. 240 - H]
    bgez    t1, @@cy_max
    nop
    move    t1, zero
@@cy_max:
    li      t6, 240
    subu    t6, t6, t3
    slt     t7, t6, t1                  ; (240-H) < newY?
    beqz    t7, @@salva_pos
    nop
    move    t1, t6
@@salva_pos:
    sh      t0, 0(s7)
    sh      t1, 2(s7)

    lw      t0, ClickX_Pulse(s1)
    nop
    beqz    t0, @@fim
    nop

    li      t8, 0                       ; j = 0
@@loop_lacuna:
    sll     t0, t8, 4
    li      a2, Fase_Lacunas
    addu    a2, a2, t0                  ; a2 = &Fase_Lacunas[j]
    jal     FasePuzzle_HitBox
    nop
    beqz    v0, @@prox_lacuna
    nop

    li      t4, 0                       ; k = 0
@@loop_expulsar:
    beq     t4, s5, @@prox_expulsar
    nop
    sll     t0, t4, 4
    addiu   t5, s2, Fase_Pecas
    addu    t5, t5, t0                  ; t5 = &Fase_Pecas[k]
    lbu     t1, 13(t5)                  ; LacunaAtual de k
    nop
    bne     t1, t8, @@prox_expulsar
    nop

    li      t6, Fase_PecasInit
    addu    t6, t6, t0
    lhu     t2, 0(t6)                   ; initX
    lhu     t3, 2(t6)                   ; initY
    nop
    sh      t2, 0(t5)
    sh      t3, 2(t5)
    li      t2, 0xFF
    sb      t2, 13(t5)                  ; LacunaAtual = -1
@@prox_expulsar:
    addiu   t4, t4, 1
    slti    t7, t4, PUZZLE_N
    bnez    t7, @@loop_expulsar
    nop

    ; Encaixa (Snap) a peça segurada s5 exatamente na lacuna t8
    lhu     t0, 0(a2)                   ; Lx
    lhu     t1, 2(a2)                   ; Ly
    nop
    sh      t0, 0(s7)
    sh      t1, 2(s7)
    sb      t8, 13(s7)                  ; LacunaAtual = j
    j       @@soltar
    nop

@@prox_lacuna:
    addiu   t8, t8, 1
    slti    t7, t8, PUZZLE_N
    bnez    t7, @@loop_lacuna
    nop

@@soltar:
    li      t0, -1
    sw      t0, PecaSegurada(s2)

@@fim:
    lw      ra, 0(sp)
    lw      s5, 4(sp)
    lw      s7, 8(sp)
    addiu   sp, sp, 16
    jr      ra
    nop

FasePuzzle_EmitQuad:

    addiu   t0, t9, 0x18
    lui     t1, 0x00FF
    ori     t1, t1, 0xFFFF
    and     t0, t0, t1
    lui     t1, 0x0500
    or      t0, t0, t1
    sw      t0, 0(t9)

    lui     t0, 0x2800
    or      t0, t0, v1
    sw      t0, 4(t9)

    andi    t2, a0, 0xFFFF
    sll     t3, a1, 16
    or      t0, t2, t3
    sw      t0, 8(t9)

    addu    t2, a0, a2
    andi    t2, t2, 0xFFFF
    or      t0, t2, t3
    sw      t0, 12(t9)

    addu    t3, a1, a3
    sll     t3, t3, 16
    andi    t2, a0, 0xFFFF
    or      t0, t2, t3
    sw      t0, 16(t9)

    addu    t2, a0, a2
    andi    t2, t2, 0xFFFF
    or      t0, t2, t3
    sw      t0, 20(t9)

    addiu   t9, t9, 0x18
    jr      ra
    nop


FasePuzzle_RenderDMA:
    addiu   sp, sp, -16
    sw      ra, 0(sp)
    sw      s5, 4(sp)
    sw      s7, 8(sp)

    li      t9, 0x800C0000              ; início do buffer DMA

    li      s5, 0
    li      s7, Fase_Lacunas
@@render_lacunas:
    lhu     a0, 0(s7)
    lhu     a1, 2(s7)
    lhu     a2, 4(s7)
    lhu     a3, 6(s7)
    lw      v1, 8(s7)
    nop
    jal     FasePuzzle_EmitQuad
    nop
    addiu   s7, s7, 16
    addiu   s5, s5, 1
    slti    t0, s5, PUZZLE_N
    bnez    t0, @@render_lacunas
    nop

    lw      t0, PuzzleStatus(s2)
    nop
    beqz    t0, @@verif_cor_normal
    nop
    li      v1, 0x0000DD00              ; verde quando venceu
    j       @@emit_verif
    nop
@@verif_cor_normal:

    lw      a0, Cursor(s2)
    lw      a1, Cursor+4(s2)
    addiu   a2, s2, BotaoVerif
    jal     FasePuzzle_HitObj
    nop
    beqz    v0, @@verif_sem_hover
    nop
    li      v1, 0x00FFCC33              ; destaque ao passar o cursor
    j       @@emit_verif
    nop
@@verif_sem_hover:
    lw      v1, BotaoVerif+16(s2)
    nop
@@emit_verif:
    lw      a0, BotaoVerif(s2)
    lw      a1, BotaoVerif+4(s2)
    lw      a2, BotaoVerif+8(s2)
    lw      a3, BotaoVerif+12(s2)
    nop
    jal     FasePuzzle_EmitQuad
    nop

    lw      s7, QtdAcertos(s2)          ; quantos LEDs acender
    li      s5, 0                       ; i = 0..PUZZLE_N-1
    li      a0, PUZZLE_LED_X
@@render_leds:
    li      a1, PUZZLE_LED_Y
    li      a2, PUZZLE_LED_L
    li      a3, PUZZLE_LED_H
    slt     t0, s5, s7                  ; i < QtdAcertos?
    beqz    t0, @@led_off
    nop
    li      v1, 0x0000EE00              ; verde aceso
    j       @@emit_led
    nop
@@led_off:
    li      v1, 0x00282828              ; cinza apagado
@@emit_led:
    jal     FasePuzzle_EmitQuad
    nop
    addiu   a0, a0, PUZZLE_LED_STEP
    addiu   s5, s5, 1
    slti    t0, s5, PUZZLE_N
    bnez    t0, @@render_leds
    nop

    lw      s7, PecaSegurada(s2)
    li      s5, 0
@@render_pecas:
    beq     s5, s7, @@prox_peca
    nop
    sll     t0, s5, 4
    addiu   t4, s2, Fase_Pecas
    addu    t4, t4, t0
    lhu     a0, 0(t4)
    lhu     a1, 2(t4)
    lhu     a2, 4(t4)
    lhu     a3, 6(t4)
    lw      v1, 8(t4)
    nop
    jal     FasePuzzle_EmitQuad
    nop
@@prox_peca:
    addiu   s5, s5, 1
    slti    t0, s5, PUZZLE_N
    bnez    t0, @@render_pecas
    nop

    bltz    s7, @@fim_dma
    nop
    sll     t0, s7, 4
    addiu   t4, s2, Fase_Pecas
    addu    t4, t4, t0
    lhu     a0, 0(t4)
    lhu     a1, 2(t4)
    lhu     a2, 4(t4)
    lhu     a3, 6(t4)
    lw      v1, 8(t4)
    nop
    jal     FasePuzzle_EmitQuad
    nop

@@fim_dma:
    
    lui     t0, 0x05FF
    ori     t0, t0, 0xFFFF
    sw      t0, -0x18(t9)

    li      a0, 0x800C0000
    DmaSend

    lw      ra, 0(sp)
    lw      s5, 4(sp)
    lw      s7, 8(sp)
    addiu   sp, sp, 16
    jr      ra
    nop
