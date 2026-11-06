P1 equ UserRam+0x200
CursorX   equ 0x104
CursorY   equ 0x108
vertice1X equ 0x10C
vertice1Y equ 0x110
Cliques   equ 0x114
Pulso     equ 0x118

 ;;;;;;;;;;;;;; VBlanck

li      a0, 0xF2000003
li      a1, 0x0002
li      a2, 0x2000
move    a3, zero
li      t1, 0x08                        ; OpenEvent
li      t2, 0xB0
jalr    t2
nop
move    s6, v0                          ; s6 guarda o handle do VBlank
move    a0, s6
li      t1, 0x0C                        ; EnableEvent
li      t2, 0xB0
jalr    t2
nop


;;posicao inicial do cursor
    li t7, UserRam
    li t8, 160
    sw t8, CursorX(t7)
    li t8, 120
    sw t8, CursorY(t7)
    jal DesenhaCursor
    nop

;;inicia controle
    li t0, 0xB0
    li t1, 0x12 ; initpad
    la a0, P1
    li a1, 0x22 
    jalr t0
    nop

;;ativa controle   
    li t0, 0XB0
    li t1, 0x13 ;;startpad
    jalr t0
    nop