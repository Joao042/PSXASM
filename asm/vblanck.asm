.psx
.create "RelPSX\vblanck.exe", 0x80010000-0x800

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
    li      t0, 0x06C60260          ; X1=260h, X2=C60h
    sw      t0, 0x1814(t3)
    li      t0, 0x07036038          ; Y1=56, Y2=216 (160 linhas)
    sw      t0, 0x1814(t3)

    li      t0, 0xE1000000
    sw      t0, 0x1810(t3)
    li      t0, 0xE3000000          ; area TL (0,0)
    sw      t0, 0x1810(t3)
    li      t0, 0xE4027D3F          ; area BR (319,159)
    sw      t0, 0x1810(t3)
    li      t0, 0xE5000000          ; offset (0,0)
    sw      t0, 0x1810(t3)

    li      t0, 0x04000002          ; DMA CPU->GPU
    sw      t0, 0x1814(t3)
    lw      t0, 0x10F0(t3)
    nop
    ori     t0, t0, 0x0800          ; habilita canal 2
    sw      t0, 0x10F0(t3)

    li      s1, 0                   ; posição X do triângulo
    li      s0, LIST

MainLoop:
    ; ===== CENA =====
    ; P1 @00: Fill azul-escuro, linhas 0..127
    li      t0, 0x030A0010
    sw      t0, 0x00(s0)
    li      t0, 0x02300000
    sw      t0, 0x04(s0)
    sw      zero, 0x08(s0)          ; (0,0)
    li      t0, 0x00800140          ; 320x128
    sw      t0, 0x0C(s0)

    ; P2 @10: Fill cinza da faixa de status, linhas 128..159
    li      t0, 0x030A0020
    sw      t0, 0x10(s0)
    li      t0, 0x02404040
    sw      t0, 0x14(s0)
    li      t0, 0x00800000          ; (0,128)
    sw      t0, 0x18(s0)
    li      t0, 0x00200140          ; 320x32
    sw      t0, 0x1C(s0)

    ; P3 @20: triângulo amarelo (animado)
    li      t0, 0x040A0034
    sw      t0, 0x20(s0)
    li      t0, 0x2000FFFF
    sw      t0, 0x24(s0)
    addiu   t0, s1, 60              ; V1 (x+60, 10)
    lui     t1, 0x000A
    or      t0, t0, t1
    sw      t0, 0x28(s0)
    lui     t1, 0x0075              ; Y=117
    or      t0, s1, t1              ; V2 (x, 117)
    sw      t0, 0x2C(s0)
    addiu   t0, s1, 120
    or      t0, t0, t1              ; V3 (x+120, 117)
    sw      t0, 0x30(s0)

    ; P4 @34: retângulo verde 32x20 em (10,10)
    li      t0, 0x030A0044
    sw      t0, 0x34(s0)
    li      t0, 0x6000FF00
    sw      t0, 0x38(s0)
    li      t0, 0x000A000A
    sw      t0, 0x3C(s0)
    li      t0, 0x00140020
    sw      t0, 0x40(s0)

    ; ===== HUD =====
    ; P5 @44: linha amarela separadora em y=128
    li      t0, 0x030A0054
    sw      t0, 0x44(s0)
    li      t0, 0x4000FFFF
    sw      t0, 0x48(s0)
    li      t0, 0x00800000          ; (0,128)
    sw      t0, 0x4C(s0)
    li      t0, 0x0080013F          ; (319,128)
    sw      t0, 0x50(s0)

    ; P6 @54: moldura branca da barra, (6,138) 200x12
    li      t0, 0x030A0064
    sw      t0, 0x54(s0)
    li      t0, 0x60FFFFFF
    sw      t0, 0x58(s0)
    li      t0, 0x008A0006
    sw      t0, 0x5C(s0)
    li      t0, 0x000C00C8
    sw      t0, 0x60(s0)

    ; P7 @64: interior escuro, (7,139) 198x10
    li      t0, 0x030A0074
    sw      t0, 0x64(s0)
    li      t0, 0x60202020
    sw      t0, 0x68(s0)
    li      t0, 0x008B0007
    sw      t0, 0x6C(s0)
    li      t0, 0x000A00C6
    sw      t0, 0x70(s0)

    ; P8 @74: barra ciano, (8,140), largura = x+4, altura 8
    li      t0, 0x03FFFFFF          ; fim da lista
    sw      t0, 0x74(s0)
    li      t0, 0x60FFFF00
    sw      t0, 0x78(s0)
    li      t0, 0x008C0008
    sw      t0, 0x7C(s0)
    addiu   t0, s1, 4               ; largura
    lui     t1, 0x0008              ; altura 8
    or      t0, t0, t1
    sw      t0, 0x80(s0)

    ; anima: x += 2, volta a 0 ao chegar a 190
    addiu   s1, s1, 2
    slti    t0, s1, 190
    bnez    t0, @@ok
    nop
    li      s1, 0
@@ok:

    WaitVBlank

    sw      s0, 0x10A0(t3)          ; MADR
    sw      zero, 0x10A4(t3)        ; BCR
    li      t0, 0x01000401          ; linked list, RAM->GPU, start
    sw      t0, 0x10A8(t3)

    WaitDMA2
    WaitGPUIdle

    j       MainLoop
    nop

    .align 2048
ProgramEnd:
    .close