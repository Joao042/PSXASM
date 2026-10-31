.psx
.create "RelPSX\mdec.exe", 0x80010000-0x800

MDEC0       equ 0x1F801820
MDEC1       equ 0x1F801824
DMA0_MADR   equ 0x1F801080
DMA0_BCR    equ 0x1F801084
DMA0_CHCR   equ 0x1F801088
DMA1_MADR   equ 0x1F801090
DMA1_BCR    equ 0x1F801094
DMA1_CHCR   equ 0x1F801098
DPCR        equ 0x1F8010F0
DICR        equ 0x1F8010F4

.org 0x80010000-0x800
    .db "PS-X EXE"
    .dw 0
    .dw 0
    .dw 0x80010000
    .dw 0xFFFFFFFF
    .dw 0x80010000
    .dw ProgramFim - ProgramInicio
    .dw 0
    .dw 0
    .dw 0
    .dw 0
    .dw 0x801FFF00

.org 0x80010000

ProgramInicio:
    lui     t3, 0x1F80

    ; Setup GPU
    li      t0, 0x00000000
    sw      t0, 0x1814(t3)
    nop
    nop
    nop
    nop
    li      t0, 0x03000000
    sw      t0, 0x1814(t3)
    li      t0, 0x08000001
    sw      t0, 0x1814(t3)
    li      t0, 0x06C60260
    sw      t0, 0x1814(t3)
    li      t0, 0x07042018
    sw      t0, 0x1814(t3)
    li      t0, 0xE1000400
    sw      t0, 0x1810(t3)
    li      t0, 0xE3000000
    sw      t0, 0x1810(t3)
    li      t0, 0xE403BD3F
    sw      t0, 0x1810(t3)
    li      t0, 0xE5000000
    sw      t0, 0x1810(t3)

    li      sp, 0x801FFF00

    ; Reset MDEC
    li      t0, 0x80000000
    sw      t0, 0x1824(t3)
    nop
    nop
    nop
    nop

    ; Enable DMA requests
    li      t0, 0x60000000
    sw      t0, 0x1824(t3)

    ; DPCR
    li      t0, 0x0C0A8088
    sw      t0, 0x10F0(t3)
    sw      zero, 0x10F4(t3)

    ; MDEC(2): Quant tables
    li      t0, 0x40000001
    sw      t0, 0x1820(t3)
    nop
    nop
    la      t1, QuantTableLuma
    li      t2, 64
    jal     DMA_SendToMDEC
    nop
    la      t1, QuantTableChroma
    li      t2, 64
    jal     DMA_SendToMDEC
    nop

    ; MDEC(3): Scale table
    li      t0, 0x60000000
    sw      t0, 0x1820(t3)
    nop
    nop
    la      t1, ScaleTable
    li      t2, 128
    jal     DMA_SendToMDEC
    nop

    ; Limpar tela
    jal     ClearScreen
    nop

    ; ============================================================
    ; Loop principal: 16x16 = 256 macroblocks
    ; ============================================================
    li      s0, 0

RenderRow:
    li      s1, 0

RenderCol:
    ; ----------------------------------------------------------
    ; Gera RLE para o macroblock atual
    ; Y=200, Cr=s1*16, Cb=s0*16
    ; ----------------------------------------------------------
    jal     GenerateRLE
    nop

    ; ----------------------------------------------------------
    ; Configura DMA1 (MDEC.Out → OutputBuffer)
    ; ----------------------------------------------------------
    la      t1, OutputBuffer
    li      t2, 192
    jal     DMA_SetupReadFromMDEC
    nop

    ; ----------------------------------------------------------
    ; MDEC(1) - Decode
    ; num_params = 8 (9 words = 36 bytes de RLE)
    ; ----------------------------------------------------------
    li      t0, 0x3E000008
    sw      t0, 0x1820(t3)
    nop
    nop

    ; ----------------------------------------------------------
    ; Envia RLE via DMA0 (36 bytes)
    ; ----------------------------------------------------------
    la      t1, GeneratedRLE
    li      t2, 36
    jal     DMA_SendToMDEC
    nop

    ; ----------------------------------------------------------
    ; Aguarda MDEC e DMA1
    ; ----------------------------------------------------------
    jal     WaitMDEC_Ready
    nop
    jal     DMA_WaitChannel1
    nop

    ; ----------------------------------------------------------
    ; Desenha macroblock na posição (s1*16, s0*16)
    ; ----------------------------------------------------------
    sll     a0, s1, 4
    sll     a1, s0, 4
    jal     DrawMacroblockAt
    nop

    ; Próxima coluna
    addiu   s1, s1, 1
    sltiu   t0, s1, 16
    bne     t0, zero, RenderCol
    nop

    ; Próxima linha
    addiu   s0, s0, 1
    sltiu   t0, s0, 16
    bne     t0, zero, RenderRow
    nop

MainLoop:
    jal     WaitVBlank
    nop
    j       MainLoop
    nop

; ============================================================
; GenerateRLE
; Gera 36 bytes de RLE (6 blocos × [DCT][EOB])
;
; DCT: (Q << 10) | (DC & 0x3FF)    Q=0, DC=valor
; EOB: 0xFE00
;
; Y = 200 (luma alta)
; Cr = s1 * 16
; Cb = s0 * 16
; ============================================================
GenerateRLE:
    la      t0, GeneratedRLE

    ; --- Bloco Cr (DC = s1 * 16) ---
    sll     t1, s1, 4
    andi    t1, t1, 0x3FF
    sh      t1, 0(t0)                   ; DCT
    li      t2, 0xFE00
    sh      t2, 2(t0)                   ; EOB
    addiu   t0, t0, 4

    ; --- Bloco Cb (DC = s0 * 16) ---
    sll     t1, s0, 4
    andi    t1, t1, 0x3FF
    sh      t1, 0(t0)
    sh      t2, 2(t0)
    addiu   t0, t0, 4

    ; --- Bloco Y1 (DC = 200) ---
    li      t1, 200
    sh      t1, 0(t0)
    sh      t2, 2(t0)
    addiu   t0, t0, 4

    ; --- Bloco Y2 (DC = 200) ---
    sh      t1, 0(t0)
    sh      t2, 2(t0)
    addiu   t0, t0, 4

    ; --- Bloco Y3 (DC = 200) ---
    sh      t1, 0(t0)
    sh      t2, 2(t0)
    addiu   t0, t0, 4

    ; --- Bloco Y4 (DC = 200) ---
    sh      t1, 0(t0)
    sh      t2, 2(t0)
    addiu   t0, t0, 4

    ; Total = 24 bytes... falta mais 12 para 36
    ; Vamos adicionar mais 3 EOB como padding
    sh      t2, 0(t0)
    sh      t2, 2(t0)
    addiu   t0, t0, 4
    sh      t2, 0(t0)
    sh      t2, 2(t0)
    addiu   t0, t0, 4
    sh      t2, 0(t0)
    sh      t2, 2(t0)

    jr      ra
    nop

; ============================================================
; DrawMacroblockAt
; ============================================================
DrawMacroblockAt:
    lui     t0, 0x1F80

    li      t1, 0xA0000000
    sw      t1, 0x1810(t0)

    sll     t2, a1, 16
    andi    t3, a0, 0xFFFF
    or      t2, t2, t3
    sw      t2, 0x1810(t0)

    li      t1, 0x00100010
    sw      t1, 0x1810(t0)

    la      a0, OutputBuffer
    li      a1, 128
DrawMB_Loop2:
    lw      t2, 0(a0)
    sw      t2, 0x1810(t0)
    addiu   a0, a0, 4
    addiu   a1, a1, -1
    bne     a1, zero, DrawMB_Loop2
    nop

    jr      ra
    nop

; ============================================================
; DMA_SendToMDEC
; ============================================================
DMA_SendToMDEC:
    lui     t0, 0x1F80
    sw      t1, 0x1080(t0)
    srl     t3, t2, 2
    sw      t3, 0x1084(t0)
    li      t4, 0x11000001
    sw      t4, 0x1088(t0)

DMA_Send_Wait:
    lw      t5, 0x1088(t0)
    andi    t5, t5, 0x0100
    bne     t5, zero, DMA_Send_Wait
    nop

DMA_Send_WaitMDEC:
    lw      t5, 0x1824(t0)
    andi    t5, t5, 0x0400
    bne     t5, zero, DMA_Send_WaitMDEC
    nop

    jr      ra
    nop

; ============================================================
; DMA_SetupReadFromMDEC
; ============================================================
DMA_SetupReadFromMDEC:
    lui     t0, 0x1F80
    sw      t1, 0x1090(t0)
    srl     t3, t2, 5
    addiu   t3, t3, -1
    sll     t3, t3, 16
    ori     t3, t3, 32
    sw      t3, 0x1094(t0)
    li      t4, 0x11000000
    sw      t4, 0x1098(t0)
    jr      ra
    nop

; ============================================================
; DMA_WaitChannel1
; ============================================================
DMA_WaitChannel1:
    lui     t0, 0x1F80
DMA_Wait1_Loop:
    lw      t5, 0x1098(t0)
    andi    t5, t5, 0x0100
    bne     t5, zero, DMA_Wait1_Loop
    nop
    jr      ra
    nop

; ============================================================
; WaitMDEC_Ready
; ============================================================
WaitMDEC_Ready:
    lui     t0, 0x1F80
WaitMDEC_Loop:
    lw      t1, 0x1824(t0)
    andi    t1, t1, 0x0800
    bne     t1, zero, WaitMDEC_Loop
    nop
    jr      ra
    nop

; ============================================================
; ClearScreen
; ============================================================
ClearScreen:
    lui     t0, 0x1F80
ClearCS_Wait:
    lw      t1, 0x1814(t0)
    nop
    srl     t1, t1, 26
    andi    t1, t1, 0x01
    bne     t1, zero, ClearCS_Wait
    nop
    li      t1, 0x02000000
    sw      t1, 0x1810(t0)
    li      t1, 0x00000000
    sw      t1, 0x1810(t0)
    li      t1, 0x00F00140
    sw      t1, 0x1810(t0)
    jr      ra
    nop

; ============================================================
; WaitVBlank
; ============================================================
WaitVBlank:
WaitVBlankLoop:
    lw      t1, 0x1070(t3)
    nop
    andi    t1, t1, 0x0001
    beq     t1, zero, WaitVBlankLoop
    nop
    li      t1, 0xFFFFFFFE
    sw      t1, 0x1070(t3)
    jr      ra
    nop

; ============================================================
; Dados
; ============================================================
.align 4
QuantTableLuma:
    .db 0x02,0x01,0x01,0x01,0x01,0x01,0x13,0x01
    .db 0x16,0x16,0x16,0x16,0x16,0x16,0x1A,0x18
    .db 0x1A,0x18,0x18,0x1A,0x1A,0x1A,0x1A,0x1A
    .db 0x1B,0x1B,0x1D,0x1D,0x22,0x22,0x22,0x1D
    .db 0x1D,0x1D,0x1B,0x1B,0x1D,0x1D,0x2D,0x2D
    .db 0x2D,0x22,0x22,0x25,0x25,0x25,0x23,0x23
    .db 0x22,0x23,0x26,0x26,0x28,0x28,0x28,0x30
    .db 0x30,0x2E,0x2E,0x38,0x38,0x3A,0x45,0x45
    .db 0x53

.align 4
QuantTableChroma:
    .db 0x02,0x01,0x01,0x01,0x01,0x01,0x13,0x01
    .db 0x16,0x16,0x16,0x16,0x16,0x16,0x1A,0x18
    .db 0x1A,0x18,0x18,0x1A,0x1A,0x1A,0x1A,0x1A
    .db 0x1B,0x1B,0x1D,0x1D,0x22,0x22,0x22,0x1D
    .db 0x1D,0x1D,0x1B,0x1B,0x1D,0x1D,0x2D,0x2D
    .db 0x2D,0x22,0x22,0x25,0x25,0x25,0x23,0x23
    .db 0x22,0x23,0x26,0x26,0x28,0x28,0x28,0x30
    .db 0x30,0x2E,0x2E,0x38,0x38,0x3A,0x45,0x45
    .db 0x53

.align 4
ScaleTable:
    .dh 0x5A82,0x5A82,0x5A82,0x5A82,0x5A82,0x5A82,0x5A82,0x5A82
    .dh 0x7D8A,0x6A60,0x471C,0x18F8,0xE70F,0x8BE3,0x9592,0x8275
    .dh 0x7641,0x30FB,0xCF04,0x89BE,0x89BE,0xCF04,0x30FB,0x7641
    .dh 0x6A60,0xE707,0x8275,0x8BE3,0x471C,0x7D8A,0x18F8,0x9592
    .dh 0x5A82,0xA57D,0xA57D,0x5A82,0x5A82,0xA57D,0xA57D,0x5A82
    .dh 0x471C,0x8275,0x18F8,0x6A60,0x9592,0xE707,0x7D8A,0x8BE3
    .dh 0x30FB,0x89BE,0x7641,0xCF04,0xCF04,0x7641,0x89BE,0x30FB
    .dh 0x18F8,0x8BE3,0x6A60,0x8275,0x7D8A,0x9592,0x471C,0xE707

.align 4
GeneratedRLE:
    .skip 64

.align 4
OutputBuffer:
    .skip 512

ProgramFim:
.close