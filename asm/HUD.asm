;; ============================================================
;; Desenho dos Elementos Visuais (Linhas, Marcador, Cursor)
;; O offset E5 já está configurado em (0, s3)
;; ============================================================

    ; ---- Linhas salvas ----
    lw      s4, LineCnt(s1)
    addiu   s5, s1, Lines
    nop
@@ln:
    beqz    s4, @@lnend
    nop
    WaitGPUIdle
    li      t1, 0x40FFFFFF                  ; Linha mono branca opaca
    sw      t1, 0x1810(s0)
    lw      t1, 0(s5)
    lw      t2, 4(s5)
    nop
    sw      t1, 0x1810(s0)
    sw      t2, 0x1810(s0)
    addiu   s5, s5, 8
    addiu   s4, s4, -1
    j       @@ln
    nop
@@lnend:

    ; ---- Marcador do 1º vértice pendente (quadrado 4x4 azul) ----
    lw      t4, Cliques(s1)
    nop
    beqz    t4, @@nomark
    nop
    lw      t5, V1X(s1)
    lw      t6, V1Y(s1)
    nop
    andi    t5, t5, 0x7FF
    andi    t6, t6, 0x7FF
    sll     t6, t6, 16
    or      t5, t5, t6
    WaitGPUIdle
    li      t1, 0x60FF0000                  ; Retângulo variável azul
    sw      t1, 0x1810(s0)
    sw      t5, 0x1810(s0)
    li      t1, 0x00040004                  ; 4x4 pixels
    sw      t1, 0x1810(s0)
@@nomark:

    ; ---- Cursor: triângulo branco (0,0), (0,8), (6,4) relativo à posição ----
    lw      a0, CursorX(s1)
    lw      a1, CursorY(s1)
    nop
    WaitGPUIdle
    li      t1, 0x20FFFFFF                  ; Triângulo mono opaco branco
    sw      t1, 0x1810(s0)
    andi    t2, a0, 0x7FF                   ; V1 = (x, y)
    andi    t3, a1, 0x7FF
    sll     t3, t3, 16
    or      t2, t2, t3
    sw      t2, 0x1810(s0)
    addiu   t3, a1, 8                       ; V2 = (x, y+8)
    andi    t3, t3, 0x7FF
    sll     t3, t3, 16
    andi    t2, a0, 0x7FF
    or      t2, t2, t3
    sw      t2, 0x1810(s0)
    addiu   t2, a0, 6                       ; V3 = (x+6, y+4)
    andi    t2, t2, 0x7FF
    addiu   t3, a1, 4
    andi    t3, t3, 0x7FF
    sll     t3, t3, 16
    or      t2, t2, t3
    sw      t2, 0x1810(s0)
