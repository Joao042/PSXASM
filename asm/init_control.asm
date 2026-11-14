;===========Iniciar Controles===========

li      t0, 0x80
addiu   t1, s1, PadBuf1

@@zerapad:
    li      t2, 0xFF                    ; Botao apertado = 0, nao = 1
    sb	    t2, 0(t1)                   ; 0xFF equivale esse 1
    addiu   t1, t1, 1         
    addiu   t0, t0, -1                  ; For de 128 a 1
    bnez    t0, @@zerapad               
    nop

addiu   a0, s1, PadBuf1                 ; Passa o end do pad1
li      a1, 0x22                        ; Guarda 22bytes de buffer
addiu   a2, s1, PadBuf2                 ; Mesmo para pad2
li      a3, 0x22
li      t1, 0x12                        ; Funcao initPad (passado junto com a0-3)
li      t2, 0xB0                        ; Tabela B0 da bios
jalr    t2                              ; Vai pra posição e executa função
nop

li      t1, 0x13                        ; Funcao startPad
li      t2, 0xB0
jalr    t2
nop

li      a0, 0xF2000003                  ; VBlank
li      a1, 0x0002                      ; Interrupcao
li      a2, 0x2000                      ; Sem callback
move    a3, zero                        ; Ponteiro callback nulo
li      t1, 0x08                        ; Funcao openEvent
li      t2, 0xB0                        ; Funcao initpad
jalr    t2
nop
move    s6, v0                          ; Guarda o handle de v0

move    a0, s6
li      t1, 0x0C                        ; Funcao enableEvent
li      t2, 0xB0
jalr    t2
nop