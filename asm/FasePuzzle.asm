PUZZLE_N equ 6

.macro InitPecaPuzzle, Nome, Ax, Ay, L, H, Cor, Alvo
    CreateObj_Ret Nome, Ax, Ay, L, H, Cor
    li      t0, Ax
    sw      t0, Nome+20(s2)
    li      t0, Ay
    sw      t0, Nome+24(s2)
    li      t0, Alvo
    sb      t0, Nome+28(s2)
    li      t0, 0xFF
    sb      t0, Nome+29(s2)
.endmacro

FasePuzzle_Init:
    CreateObj_Ret Lacuna0, 56,  43,  24, 18, 0x00383838
    CreateObj_Ret Lacuna1, 160, 35,  24, 18, 0x00383838
    CreateObj_Ret Lacuna2, 264, 51,  24, 18, 0x00383838
    CreateObj_Ret Lacuna3, 88,  95,  24, 18, 0x00383838
    CreateObj_Ret Lacuna4, 208, 87,  24, 18, 0x00383838
    CreateObj_Ret Lacuna5, 148, 127, 24, 18, 0x00383838

    InitPecaPuzzle Peca0, 50,  171, 24, 18, 0x002020EE, 2
    InitPecaPuzzle Peca1, 104, 191, 24, 18, 0x00EE4020, 0
    InitPecaPuzzle Peca2, 164, 175, 24, 18, 0x0020EEEE, 4
    InitPecaPuzzle Peca3, 222, 191, 24, 18, 0x00EE20EE, 1
    InitPecaPuzzle Peca4, 274, 167, 24, 18, 0x00EEEE20, 5
    InitPecaPuzzle Peca5, 268, 115, 24, 18, 0x001088FF, 3

    CreateObj_Ret Led0, 111, 214, 14, 12, 0x00282828
    CreateObj_Ret Led1, 131, 214, 14, 12, 0x00282828
    CreateObj_Ret Led2, 151, 214, 14, 12, 0x00282828
    CreateObj_Ret Led3, 171, 214, 14, 12, 0x00282828
    CreateObj_Ret Led4, 191, 214, 14, 12, 0x00282828
    CreateObj_Ret Led5, 211, 214, 14, 12, 0x00282828

    CreateObj_Ret BotaoVerif, 64, 214, 52, 16, 0x00CC8800

    li      t0, -1
    sw      t0, PecaSegurada(s2)
    sw      zero, QtdAcertos(s2)
    sw      zero, PuzzleStatus(s2)
    sw      zero, ClickX(s1)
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

    lw      s5, PecaSegurada(s2)
    nop
    bgez    s5, @@segurando
    nop

    lw      t0, ClickX(s1)
    nop
    beqz    t0, @@fim
    nop

    isDentro_PontoCaixa Cursor, BotaoVerif
    beqz    t2, @@testar_pecas
    nop

    li      t4, 0
    li      t5, 0
    addiu   t6, s2, Fase_Pecas
@@loop_verif:
    lbu     t0, 28(t6)
    lbu     t1, 29(t6)
    nop
    bne     t0, t1, @@prox_verif
    nop
    addiu   t4, t4, 1
@@prox_verif:
    addiu   t6, t6, 32
    addiu   t5, t5, 1
    slti    t7, t5, PUZZLE_N
    bnez    t7, @@loop_verif
    nop

    sw      t4, QtdAcertos(s2)
    sw      zero, ClickX(s1)
    li      t0, PUZZLE_N
    bne     t4, t0, @@fim
    nop

    li      t0, 1
    sw      t0, PuzzleStatus(s2)
    TimerReset
    j       @@fim
    nop

@@testar_pecas:
    isDentro_PontoCaixa Cursor, Peca5
    beqz    t2, @@chk_p4
    nop
    li      s7, 5
    j       @@pegar_peca
    nop
@@chk_p4:
    isDentro_PontoCaixa Cursor, Peca4
    beqz    t2, @@chk_p3
    nop
    li      s7, 4
    j       @@pegar_peca
    nop
@@chk_p3:
    isDentro_PontoCaixa Cursor, Peca3
    beqz    t2, @@chk_p2
    nop
    li      s7, 3
    j       @@pegar_peca
    nop
@@chk_p2:
    isDentro_PontoCaixa Cursor, Peca2
    beqz    t2, @@chk_p1
    nop
    li      s7, 2
    j       @@pegar_peca
    nop
@@chk_p1:
    isDentro_PontoCaixa Cursor, Peca1
    beqz    t2, @@chk_p0
    nop
    li      s7, 1
    j       @@pegar_peca
    nop
@@chk_p0:
    isDentro_PontoCaixa Cursor, Peca0
    beqz    t2, @@clique_vazio
    nop
    li      s7, 0

@@pegar_peca:
    sw      s7, PecaSegurada(s2)
    sll     t0, s7, 5
    addiu   t1, s2, Fase_Pecas
    addu    t1, t1, t0
    li      t0, 0xFF
    sb      t0, 29(t1)
    j       @@fim
    nop

@@clique_vazio:
    sw      zero, ClickX(s1)
    j       @@fim
    nop

@@segurando:
    sll     t0, s5, 5
    addiu   s7, s2, Fase_Pecas
    addu    s7, s7, t0

    lw      t0, Cursor(s2)
    lw      t1, Cursor+4(s2)
    nop
    sw      t0, 0(s7)
    sw      t1, 4(s7)

    lw      t0, ClickX(s1)
    nop
    bnez    t0, @@fim
    nop

    isDentro_PontoCaixa Cursor, Lacuna0
    beqz    t2, @@chk_l1
    nop
    li      a3, 0
    j       @@encaixar_lacuna
    nop
@@chk_l1:
    isDentro_PontoCaixa Cursor, Lacuna1
    beqz    t2, @@chk_l2
    nop
    li      a3, 1
    j       @@encaixar_lacuna
    nop
@@chk_l2:
    isDentro_PontoCaixa Cursor, Lacuna2
    beqz    t2, @@chk_l3
    nop
    li      a3, 2
    j       @@encaixar_lacuna
    nop
@@chk_l3:
    isDentro_PontoCaixa Cursor, Lacuna3
    beqz    t2, @@chk_l4
    nop
    li      a3, 3
    j       @@encaixar_lacuna
    nop
@@chk_l4:
    isDentro_PontoCaixa Cursor, Lacuna4
    beqz    t2, @@chk_l5
    nop
    li      a3, 4
    j       @@encaixar_lacuna
    nop
@@chk_l5:
    isDentro_PontoCaixa Cursor, Lacuna5
    beqz    t2, @@soltar
    nop
    li      a3, 5

@@encaixar_lacuna:
    li      t4, 0
@@loop_expulsar:
    beq     t4, s5, @@prox_expulsar
    nop
    sll     t0, t4, 5
    addiu   t5, s2, Fase_Pecas
    addu    t5, t5, t0
    lbu     t1, 29(t5)
    nop
    bne     t1, a3, @@prox_expulsar
    nop

    lw      t2, 20(t5)
    lw      t3, 24(t5)
    nop
    sw      t2, 0(t5)
    sw      t3, 4(t5)
    li      t2, 0xFF
    sb      t2, 29(t5)
@@prox_expulsar:
    addiu   t4, t4, 1
    slti    t7, t4, PUZZLE_N
    bnez    t7, @@loop_expulsar
    nop

    sll     t0, a3, 5
    addiu   t1, s2, Fase_Lacunas
    addu    t1, t1, t0
    lw      t2, 0(t1)
    lw      t3, 4(t1)
    nop
    sw      t2, 0(s7)
    sw      t3, 4(s7)
    sb      a3, 29(s7)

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

FasePuzzle_Render:
    addiu   sp, sp, -16
    sw      ra, 0(sp)
    sw      s5, 4(sp)
    sw      s7, 8(sp)

    Retangulo Lacuna0, Lacuna0
    Retangulo Lacuna1, Lacuna1
    Retangulo Lacuna2, Lacuna2
    Retangulo Lacuna3, Lacuna3
    Retangulo Lacuna4, Lacuna4
    Retangulo Lacuna5, Lacuna5

    lw      t0, PuzzleStatus(s2)
    nop
    beqz    t0, @@verif_normal
    nop
    li      t0, 0x0000DD00
    j       @@desenha_verif
    nop
@@verif_normal:
    isDentro_PontoCaixa Cursor, BotaoVerif
    beqz    t2, @@verif_sem_hover
    nop
    li      t0, 0x00FFCC33
    j       @@desenha_verif
    nop
@@verif_sem_hover:
    li      t0, 0x00CC8800
@@desenha_verif:
    sw      t0, BotaoVerif+16(s2)
    Retangulo BotaoVerif, BotaoVerif

    lw      s7, QtdAcertos(s2)
    li      s5, 0
    addiu   t4, s2, Fase_Leds
@@loop_cor_leds:
    slt     t0, s5, s7
    beqz    t0, @@led_apagado
    nop
    li      t1, 0x0000EE00
    j       @@grava_cor_led
    nop
@@led_apagado:
    li      t1, 0x00282828
@@grava_cor_led:
    sw      t1, 16(t4)
    addiu   t4, t4, 32
    addiu   s5, s5, 1
    slti    t0, s5, PUZZLE_N
    bnez    t0, @@loop_cor_leds
    nop

    Retangulo Led0, Led0
    Retangulo Led1, Led1
    Retangulo Led2, Led2
    Retangulo Led3, Led3
    Retangulo Led4, Led4
    Retangulo Led5, Led5

    lw      s7, PecaSegurada(s2)
    nop

    li      t0, 0
    beq     s7, t0, @@skip_p0
    nop
    Retangulo Peca0, Peca0
@@skip_p0:
    li      t0, 1
    beq     s7, t0, @@skip_p1
    nop
    Retangulo Peca1, Peca1
@@skip_p1:
    li      t0, 2
    beq     s7, t0, @@skip_p2
    nop
    Retangulo Peca2, Peca2
@@skip_p2:
    li      t0, 3
    beq     s7, t0, @@skip_p3
    nop
    Retangulo Peca3, Peca3
@@skip_p3:
    li      t0, 4
    beq     s7, t0, @@skip_p4
    nop
    Retangulo Peca4, Peca4
@@skip_p4:
    li      t0, 5
    beq     s7, t0, @@skip_p5
    nop
    Retangulo Peca5, Peca5
@@skip_p5:

    bltz    s7, @@fim_render
    nop
    li      t0, 0
    bne     s7, t0, @@top_p1
    nop
    Retangulo Peca0, Peca0
    j       @@fim_render
    nop
@@top_p1:
    li      t0, 1
    bne     s7, t0, @@top_p2
    nop
    Retangulo Peca1, Peca1
    j       @@fim_render
    nop
@@top_p2:
    li      t0, 2
    bne     s7, t0, @@top_p3
    nop
    Retangulo Peca2, Peca2
    j       @@fim_render
    nop
@@top_p3:
    li      t0, 3
    bne     s7, t0, @@top_p4
    nop
    Retangulo Peca3, Peca3
    j       @@fim_render
    nop
@@top_p4:
    li      t0, 4
    bne     s7, t0, @@top_p5
    nop
    Retangulo Peca4, Peca4
    j       @@fim_render
    nop
@@top_p5:
    Retangulo Peca5, Peca5

@@fim_render:
    lw      ra, 0(sp)
    lw      s5, 4(sp)
    lw      s7, 8(sp)
    addiu   sp, sp, 16
    jr      ra
    nop
