    .include "asm\ControlSet.asm"
    isDentro_PontoCaixa Cursor, Caixa
    beq t2, zero, fora
    li t1, 0
    sw t1, Cursor(s1)
    fora: