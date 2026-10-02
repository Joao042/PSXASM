.psx
.create "RelPSX\fonte.exe", 0x80010000-0x800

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

LIST equ 0x800A0000

; segmento de letra: (x1,y1)-(x2,y2), 4 bits cada
.macro SEG,ax,ay,bx,by
    .dh ((ax)<<12)|((ay)<<8)|((bx)<<4)|(by)
.endmacro

.macro WaitVBlank
    li      t0, 0xFFFFFFFE
    sw      t0, 0x1070(t3)
@@v:
    lw      t0, 0x1070(t3)
    nop
    andi    t0, t0, 1
    beqz    t0, @@v
    nop
.endmacro

.macro WaitDMA2
@@d:
    lw      t0, 0x10A8(t3)
    nop
    lui     t1, 0x0100
    and     t0, t0, t1
    bnez    t0, @@d
    nop
.endmacro

.macro WaitGPUIdle
@@g:
    lw      t0, 0x1814(t3)
    nop
    lui     t1, 0x1400
    and     t0, t0, t1
    bne     t0, t1, @@g
    nop
.endmacro

ProgramStart:
    lui     t3, 0x1F80
    li      sp, 0x801FFF00

    sw      zero, 0x1074(t3)        ; I_MASK = 0
    li      t0, 0x00000000          ; reset GPU
    sw      t0, 0x1814(t3)
    li      t0, 0x03000000          ; display on
    sw      t0, 0x1814(t3)
    li      t0, 0x05000000          ; display start (0,0)
    sw      t0, 0x1814(t3)
    li      t0, 0x08000001          ; 320, 15 bits, NTSC
    sw      t0, 0x1814(t3)
    li      t0, 0x06C60260
    sw      t0, 0x1814(t3)
    li      t0, 0x07036038          ; 160 linhas
    sw      t0, 0x1814(t3)
    li      t0, 0xE1000000
    sw      t0, 0x1810(t3)
    li      t0, 0xE3000000
    sw      t0, 0x1810(t3)
    li      t0, 0xE4027D3F          ; area BR (319,159)
    sw      t0, 0x1810(t3)
    li      t0, 0xE5000000
    sw      t0, 0x1810(t3)

    li      t0, 0x04000002          ; DMA CPU->GPU
    sw      t0, 0x1814(t3)
    lw      t0, 0x10F0(t3)
    nop
    ori     t0, t0, 0x0800
    sw      t0, 0x10F0(t3)

    ; ---- monta a lista UMA vez (o texto é estático) ----
    li      s0, LIST
    ; pacote 0: Fill preto 320x160
    li      t0, 0x030A0010
    sw      t0, 0x00(s0)
    li      t0, 0x02000000
    sw      t0, 0x04(s0)
    sw      zero, 0x08(s0)
    li      t0, 0x00A00140
    sw      t0, 0x0C(s0)
    addiu   s4, s0, 0x10            ; s4 = ponteiro de escrita

    la      a0, Str1
    li      a1, 16                  ; x
    li      a2, 20                  ; y
    li      a3, 0x0000FFFF          ; fundo amarelo (B=00 G=FF R=FF)
    jal     PutString
    nop

    la      a0, Str2
    li      a1, 16
    li      a2, 40
    li      a3, 0x00FFFF00          ; fundo ciano (B=FF G=FF R=00)
    jal     PutString
    nop

    la      a0, Str3
    li      a1, 16
    li      a2, 60
    li      a3, 0x0000FF00          ; fundo verde
    jal     PutString
    nop

    li      t0, 0x00FFFFFF          ; pacote final: 0 words, fim da lista
    sw      t0, 0(s4)

MainLoop:
    WaitVBlank
    sw      s0, 0x10A0(t3)
    sw      zero, 0x10A4(t3)
    li      t0, 0x01000401
    sw      t0, 0x10A8(t3)
    WaitDMA2
    WaitGPUIdle
    j       MainLoop
    nop

    li      s5, 0                   ; contador de cor

    la      a0, Str1
    li      a1, 16                  ; x
    li      a2, 20                  ; y
    jal     PutString
    nop

    la      a0, Str2
    li      a1, 16
    li      a2, 40
    jal     PutString
    nop

    la      a0, Str3
    li      a1, 16
    li      a2, 60
    jal     PutString
    nop

; ============================================================
; PutString
;   a0 = string (terminada em 0)   a1 = x   a2 = y
;   s4 = ponteiro de escrita da lista   s5 = contador de cor
;   usa t4-t9, v0, v1
; ============================================================
PutString:
@@next:
    lbu     t4, 0(a0)
    addiu   a0, a0, 1
    beqz    t4, @@done
    nop
    sltiu   t5, t4, 'a'
    bnez    t5, @@chk
    nop
    addiu   t4, t4, -32
@@chk:
    addiu   t4, t4, -65
    sltiu   t5, t4, 26
    beqz    t5, @@skip
    nop

    sll     t4, t4, 2
    la      t5, GlyphTable
    addu    t5, t5, t4
    lw      t5, 0(t5)               ; t5 = dados dos segmentos
    nop

    move    t6, s4                  ; t6 = endereço do header
    addiu   s4, s4, 4

    ; ---- cor de fundo = Palette[s5 & 7] ----
    andi    t7, s5, 7
    sll     t7, t7, 2
    la      t8, Palette
    addu    t7, t7, t8
    lw      t7, 0(t7)
    nop
    addiu   s5, s5, 1               ; próxima letra usa a próxima cor
    lui     t8, 0x7000              ; comando 70h (retângulo 8x8 opaco)
    or      t7, t7, t8
    sw      t7, 0(s4)
    sll     t8, a2, 16
    or      t8, t8, a1
    sw      t8, 4(s4)
    addiu   s4, s4, 8

@@seg:
    lhu     t7, 0(t5)
    addiu   t5, t5, 2
    li      t9, 0xFFFF
    beq     t7, t9, @@endg
    nop

    srl     v0, t7, 12
    andi    v0, v0, 15
    srl     v1, t7, 8
    andi    v1, v1, 15
    addu    v0, v0, a1
    addu    v1, v1, a2
    sll     v1, v1, 16
    or      v0, v0, v1

    srl     t8, t7, 4
    andi    t8, t8, 15
    andi    t9, t7, 15
    addu    t8, t8, a1
    addu    t9, t9, a2
    sll     t9, t9, 16
    or      t8, t8, t9

    lui     t9, 0x4000              ; linha preta opaca
    sw      t9, 0(s4)
    sw      v0, 4(s4)
    sw      t8, 8(s4)
    addiu   s4, s4, 12
    j       @@seg
    nop

@@endg:
    subu    t7, s4, t6
    addiu   t7, t7, -4
    srl     t7, t7, 2
    sll     t7, t7, 24
    li      t8, 0x00FFFFFF
    and     t9, s4, t8
    or      t7, t7, t9
    sw      t7, 0(t6)

@@skip:
    addiu   a1, a1, 10              ; 8 da célula + 2 de espaço
    j       @@next
    nop
@@done:
    jr      ra
    nop

; ============================================================
; Dados
; ============================================================
    .align 4
Str1:   .asciiz "HELLO PSX"
Str2:   .asciiz "ORDERING TABLE"
Str3:   .asciiz "VBLANK DMA"

    .align 4
Palette:
    .word 0x000000FF        ; vermelho
    .word 0x0000FFFF        ; amarelo
    .word 0x0000FF00        ; verde
    .word 0x00FFFF00        ; ciano
    .word 0x00FF8040        ; azul claro
    .word 0x00FF00FF        ; magenta
    .word 0x000080FF        ; laranja
    .word 0x00FFFFFF        ; branco

    .align 4
GlyphTable:
    .word GA, GB, GC, GD, GE, GF, GG, GH, GI, GJ, GK, GL, GM
    .word GN, GO, GP, GQ, GR, GS, GT, GU, GV, GW, GX, GY, GZ

; grade da letra: x 1..5, y 1..6 (meio em y=3)
GA: SEG 1,1,1,6
    SEG 1,1,5,1
    SEG 5,1,5,6
    SEG 1,3,5,3
    .dh 0xFFFF
GB: SEG 1,1,1,6
    SEG 1,1,4,1
    SEG 4,1,5,2
    SEG 5,2,4,3
    SEG 1,3,4,3
    SEG 4,3,5,4
    SEG 5,4,5,5
    SEG 5,5,4,6
    SEG 1,6,4,6
    .dh 0xFFFF
GC: SEG 1,1,1,6
    SEG 1,1,5,1
    SEG 1,6,5,6
    .dh 0xFFFF
GD: SEG 1,1,1,6
    SEG 1,1,4,1
    SEG 4,1,5,2
    SEG 5,2,5,5
    SEG 5,5,4,6
    SEG 1,6,4,6
    .dh 0xFFFF
GE: SEG 1,1,1,6
    SEG 1,1,5,1
    SEG 1,3,4,3
    SEG 1,6,5,6
    .dh 0xFFFF
GF: SEG 1,1,1,6
    SEG 1,1,5,1
    SEG 1,3,4,3
    .dh 0xFFFF
GG: SEG 1,1,1,6
    SEG 1,1,5,1
    SEG 1,6,5,6
    SEG 5,6,5,3
    SEG 3,3,5,3
    .dh 0xFFFF
GH: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,3,5,3
    .dh 0xFFFF
GI: SEG 1,1,5,1
    SEG 3,1,3,6
    SEG 1,6,5,6
    .dh 0xFFFF
GJ: SEG 5,1,5,5
    SEG 5,5,4,6
    SEG 4,6,2,6
    SEG 2,6,1,5
    .dh 0xFFFF
GK: SEG 1,1,1,6
    SEG 1,3,5,1
    SEG 1,3,5,6
    .dh 0xFFFF
GL: SEG 1,1,1,6
    SEG 1,6,5,6
    .dh 0xFFFF
GM: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,1,3,3
    SEG 3,3,5,1
    .dh 0xFFFF
GN: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,1,5,6
    .dh 0xFFFF
GO: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,1,5,1
    SEG 1,6,5,6
    .dh 0xFFFF
GP: SEG 1,1,1,6
    SEG 1,1,5,1
    SEG 5,1,5,3
    SEG 1,3,5,3
    .dh 0xFFFF
GQ: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,1,5,1
    SEG 1,6,5,6
    SEG 3,4,5,6
    .dh 0xFFFF
GR: SEG 1,1,1,6
    SEG 1,1,5,1
    SEG 5,1,5,3
    SEG 1,3,5,3
    SEG 3,3,5,6
    .dh 0xFFFF
GS: SEG 1,1,5,1
    SEG 1,1,1,3
    SEG 1,3,5,3
    SEG 5,3,5,6
    SEG 1,6,5,6
    .dh 0xFFFF
GT: SEG 1,1,5,1
    SEG 3,1,3,6
    .dh 0xFFFF
GU: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,6,5,6
    .dh 0xFFFF
GV: SEG 1,1,3,6
    SEG 3,6,5,1
    .dh 0xFFFF
GW: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,6,3,4
    SEG 3,4,5,6
    .dh 0xFFFF
GX: SEG 1,1,5,6
    SEG 5,1,1,6
    .dh 0xFFFF
GY: SEG 1,1,3,3
    SEG 5,1,3,3
    SEG 3,3,3,6
    .dh 0xFFFF
GZ: SEG 1,1,5,1
    SEG 5,1,1,6
    SEG 1,6,5,6
    .dh 0xFFFF

    .align 2048
ProgramEnd:
    .close