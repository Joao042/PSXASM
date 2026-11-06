;; ============================================================
;; Inicialização de Variáveis, Controles e VBlank
;; ============================================================

;; Posição inicial do cursor e variáveis
    li      t0, 160
    sw      t0, CursorX(s1)
    li      t0, 120
    sw      t0, CursorY(s1)
    sw      zero, Cliques(s1)
    sw      zero, LineCnt(s1)
    li      t0, 4                           ; 4 = botão L1 solto (bit 2 em 1)
    sw      t0, Prev(s1)
    li      t0, 1                           ; primeiro quadro desenha no buffer 1
    sw      t0, Back(s1)

;; Inicialização dos buffers do controle (0xFF = nenhum botão pressionado)
    li      t0, 0x80
    addiu   t1, s1, PadBuf1
@@fillpad:
    li      t2, 0xFF
    sb      t2, 0(t1)
    addiu   t1, t1, 1
    addiu   t0, t0, -1
    bnez    t0, @@fillpad
    nop

    addiu   a0, s1, PadBuf1                 ; InitPAD(buf1, size1, buf2, size2)
    li      a1, 0x22
    addiu   a2, s1, PadBuf2
    li      a3, 0x22
    li      t1, 0x12
    li      t2, 0xB0
    jalr    t2
    nop

    li      t1, 0x13                        ; StartPAD
    li      t2, 0xB0
    jalr    t2
    nop

;; Evento de VBlank da BIOS: OpenEvent + EnableEvent
;; Retorna handle em v0, guardado em s6
    li      a0, 0xF2000003
    li      a1, 0x0002
    li      a2, 0x2000
    move    a3, zero
    li      t1, 0x08                        ; B(08h) OpenEvent
    li      t2, 0xB0
    jalr    t2
    nop
    move    s6, v0                          ; s6 guarda o handle do evento
    move    a0, s6
    li      t1, 0x0C                        ; B(0Ch) EnableEvent
    li      t2, 0xB0
    jalr    t2
    nop
