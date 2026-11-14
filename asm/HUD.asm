;; ============================================================
;; Desenho do Cursor
;; O offset E5 já está configurado em (0, s3)
;; ============================================================

    ; ---- Cursor: triângulo vermelho (0,0), (0,8), (6,4) relativo à posição ----
    lw      a0, Cursor(s2)
    lw      a1, Cursor+4(s2)
    nop
    WaitGPUIdle
    li      t1, 0x200000FF                 ; Triângulo mono opaco vermelho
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
