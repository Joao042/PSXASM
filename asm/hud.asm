;==============Interface=============
;===============Cursor===============

lw      a0, Cursor(s2)                  ; Carrega X
lw      a1, Cursor + 4(s2)              ; Carrega Y
nop
WaitGPU

li      t2, 0x200000FF                  ; Triangulo mono opaco vermelho
sw      t2, 0x1810(s0)                  ; Manda intrucao pra GPU

andi	t0, a0, 0x7FF                   ; V1 = (X, Y)
andi	t1, a1, 0x7FF
sll     t1, t1, 16
or      t0, t0, t1
sw      t0, 0x1810(s0)                  ; Manda V1...

andi    t0, a0, 0x7FF                   ; V2 = (X, Y+8)
addiu   t1, a1, 8
andi    t1, t1, 0x7FF
sll     t1, t1, 16
or      t0, t0, t1
sw      t0, 0x1810(s0)

addiu   t0, a0, 6                       ; V3 = (X+6, Y+4)
andi    t0, t0, 0x7FF
addiu   t1, a1, 4
andi    t1, t1, 0x7FF
sll     t1, t1, 16
or      t0, t0, t1
sw      t0, 0x1810(s0)