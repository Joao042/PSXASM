.psx
.create "RelPSX\demo3.exe", 0x80010000-0x800

    .org 0x80010000-0x800

    .db "PS-X EXE"
    .dw 0
    .dw 0
    .dw 0x80010000
    .dw 0xFFFFFFFF
    .dw 0x80010000
    .dw ProgramEnd-ProgramStart
    .dw 0
    .dw 0
    .dw 0
    .dw 0
    .dw 0x801FFF00

    .org 0x80010000

.definelabel UserRam, 0x80020000

P1   equ UserRam+0x200              ; buffer 1 do controle (0x22 bytes)
P2   equ UserRam+0x240              ; buffer 2 do controle (0x22 bytes)
Back equ 0x110

.macro WaitGPUIdle                  ; bit 28 (FIFO vazio) + bit 26 (pronto)
@@g:
    lw      t0, 0x1814(s0)
    nop
    lui     t1, 0x1400
    and     t0, t0, t1
    bne     t0, t1, @@g
    nop
.endmacro

ProgramStart:                       ; agora é a primeira instrução
    lui     s0, 0x1F80              ; IO_BASE
    li      sp, 0x801FFF00
    li      s1, UserRam

; ---- GPU ----
    li      t0, 0x00000000          ; reset (deixa o display desligado)
    sw      t0, 0x1814(s0)
    li      t0, 0x08000001          ; 320x240 NTSC 15 bits
    sw      t0, 0x1814(s0)
    li      t0, 0x06C60260
    sw      t0, 0x1814(s0)
    li      t0, 0x07040010          ; Y1=16, Y2=256
    sw      t0, 0x1814(s0)
    li      t0, 0x05000000
    sw      t0, 0x1814(s0)
    li      t0, 0xE1000000
    sw      t0, 0x1810(s0)

; ---- variáveis ----
    li      t0, 1
    sw      t0, Back(s1)

; ---- controle: buffers em FFh, depois InitPAD com 4 argumentos ----
    li      t0, 0x80
    li      t1, P1
@@fill:
    li      t2, 0xFF
    sb      t2, 0(t1)
    addiu   t1, t1, 1
    addiu   t0, t0, -1
    bnez    t0, @@fill
    nop

    li      a0, P1
    li      a1, 0x22
    li      a2, P2
    li      a3, 0x22
    li      t1, 0x12                ; InitPAD
    li      t2, 0xB0
    jalr    t2
    nop
    li      t1, 0x13                ; StartPAD
    li      t2, 0xB0
    jalr    t2
    nop

main:
    jal     read
    nop
    jal     draw
    nop
    j       main
    nop

read:
    li      t6, P1
    lbu     a3, 2(t6)               ; direcionais (0 = pressionado)
    nop
    andi    t0, a3, 0x20            ; direita
    bnez    t0, Ndireita
    nop
    lw      a0, Back(s1)
    nop
    xori    a0, a0, 1
    sw      a0, Back(s1)
Ndireita:
    jr      ra
    nop

draw:
    WaitGPUIdle                     ; evita estourar o FIFO
    li      t0, 0x03000000          ; display on
    sw      t0, 0x1814(s0)
    li      t0, 0x02FF0CA0          ; Fill roxo
    sw      t0, 0x1810(s0)
    li      t0, 0x00000000          ; (0,0)
    sw      t0, 0x1810(s0)
    li      t0, 0x00F00140          ; 320x240
    sw      t0, 0x1810(s0)
    jr      ra
    nop

    .align 2048
ProgramEnd:
    .close