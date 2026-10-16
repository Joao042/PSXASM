.macro SEG,ax,ay,bx,by
    .dh ((ax)<<12)|((ay)<<8)|((bx)<<4)|(by)
.endmacro

    .align 4
Str1:   .asciiz "LAPS"
Str2:   .asciiz "DIRTY FILL"
    .align 4
DigBuf: .fill 4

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
    .word GN, GO, GP, GQ, GR, GS, GT, GU, GV, GW, GX, GY, GZ
    .word Gd0, Gd1, Gd2, Gd3, Gd4, Gd5, Gd6, Gd7, Gd8, Gd9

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

Gd0: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,1,5,1
    SEG 1,6,5,6
    SEG 1,6,5,1
    .dh 0xFFFF
Gd1: SEG 3,1,3,6
    SEG 2,2,3,1
    SEG 1,6,5,6
    .dh 0xFFFF
Gd2: SEG 1,1,5,1
    SEG 5,1,5,3
    SEG 1,3,5,3
    SEG 1,3,1,6
    SEG 1,6,5,6
    .dh 0xFFFF
Gd3: SEG 1,1,5,1
    SEG 5,1,5,6
    SEG 1,3,5,3
    SEG 1,6,5,6
    .dh 0xFFFF
Gd4: SEG 1,1,1,3
    SEG 1,3,5,3
    SEG 5,1,5,6
    .dh 0xFFFF
Gd5: SEG 1,1,5,1
    SEG 1,1,1,3
    SEG 1,3,5,3
    SEG 5,3,5,6
    SEG 1,6,5,6
    .dh 0xFFFF
Gd6: SEG 1,1,5,1
    SEG 1,1,1,6
    SEG 1,3,5,3
    SEG 5,3,5,6
    SEG 1,6,5,6
    .dh 0xFFFF
Gd7: SEG 1,1,5,1
    SEG 5,1,3,6
    .dh 0xFFFF
Gd8: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,1,5,1
    SEG 1,3,5,3
    SEG 1,6,5,6
    .dh 0xFFFF
Gd9: SEG 1,1,5,1
    SEG 1,1,1,3
    SEG 5,1,5,6
    SEG 1,3,5,3
    SEG 1,6,5,6
    .dh 0xFFFF
