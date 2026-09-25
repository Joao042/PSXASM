; ==========================================================
; PSX Face Animator - Gerado automaticamente por vc2asm.py
; Baseado nas especificacoes PSXSPX
; ==========================================================

.psx
.create "FaceAnim.exe", 0x80010000-0x800

.org 0x80010000-0x800

    .db "PS-X EXE"
    .dw 0                       ; zero
    .dw 0                       ; zero
    .dw 0x80010000              ; initial PC
    .dw 0xFFFFFFFF              ; initial GP
    .dw 0x80010000              ; destination in RAM
    .dw ProgramEnd-ProgramStart ; filesize
    .dw 0                       ; memfill start
    .dw 0                       ; memfill size
    .dw 0                       ; SP base
    .dw 0                       ; SP offset
    .dw 0x801FFF00              ; initial SP
    .dw 0                       ; reserved

.org 0x80010000

ProgramStart:

; ==========================================================
; INICIALIZACAO DA GPU
; ==========================================================

    lui     t3, 0x1F80           ; t3 = 1F800000h (IO base)

    ; GP1(00h) - Reset GPU
    li      t0, 0x00000000
    sw      t0, 0x1814(t3)

    ; GP1(03h) - Display Enable (bit0=0 liga)
    li      t0, 0x03000000
    sw      t0, 0x1814(t3)

    ; GP1(08h) - Display Mode 320x240 NTSC 15bpp
    li      t0, 0x08000001
    sw      t0, 0x1814(t3)

    ; GP1(06h) - Horizontal Display Range
    li      t0, 0x06C60260
    sw      t0, 0x1814(t3)

    ; GP1(07h) - Vertical Display Range
    li      t0, 0x07042018
    sw      t0, 0x1814(t3)

    ; GP0(E3h) - Drawing Area Top-Left (0,0)
    li      t0, 0xE3000000
    sw      t0, 0x1810(t3)

    ; GP0(E4h) - Drawing Area Bottom-Right (319,239)
    li      t0, 0xE403BD3F
    sw      t0, 0x1810(t3)

    ; GP0(E5h) - Drawing Offset (0,0)
    li      t0, 0xE5000000
    sw      t0, 0x1810(t3)

    ; GP0(E1h) - Texture Page (nao usado, mas seguro)
    li      t0, 0xE1000000
    sw      t0, 0x1810(t3)

    ; Stack pointer
    li      sp, 0x801FFF00

; ==========================================================
; SUB-ROTINA: Limpar tela (fundo preto)
; ==========================================================

ClearScreen:
    ; GP0(02h) - Fill Rectangle in VRAM
    li      t0, 0x02000000      ; comando fill (cor preta)
    sw      t0, 0x1810(t3)
    li      t0, 0x00000000      ; top-left (0,0)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00140      ; H=240, W=320
    sw      t0, 0x1810(t3)
    jr      ra
    nop

; ==========================================================
; SUB-ROTINA: Esperar GPU pronta
; ==========================================================

WaitGPU:
    ; Le GPUSTAT (1F801814h) ate bit26=1 (Ready to receive Cmd)
WaitGPU_Loop:
    lw      t0, 0x1814(t3)
    lui     t1, 0x0400          ; mascara bit26 (0x04000000)
    and     t0, t0, t1
    beqz    t0, WaitGPU_Loop
    nop
    jr      ra
    nop

; ==========================================================
; SUB-ROTINA: Renderizar um frame (a0 = ponteiro)
; ==========================================================

RenderFrame:
    ; Salva ra
    addiu   sp, sp, -8
    sw      ra, 0(sp)

    ; Limpa tela
    jal     ClearScreen
    nop

RenderFrame_Loop:
    lw      t0, 0(a0)           ; le word
    addiu   a0, a0, 4           ; avanca ponteiro
    li      t1, 0xFFFFFFFF
    beq     t0, t1, RenderFrame_Done
    nop

    ; Envia para GP0 (1F801810h)
    sw      t0, 0x1810(t3)
    j       RenderFrame_Loop
    nop

RenderFrame_Done:
    lw      ra, 0(sp)
    addiu   sp, sp, 8
    jr      ra
    nop

; ==========================================================
; SUB-ROTINA: Delay via contador (a0 = iteracoes)
; ==========================================================

Delay:
Delay_Loop:
    addiu   a0, a0, -1
    bgtz    a0, Delay_Loop
    nop
    jr      ra
    nop

; ==========================================================
; LOOP PRINCIPAL - Anima entre os frames
; ==========================================================

MainLoop:

    ; Reinicia indice do frame
    li      s0, 0               ; s0 = indice do frame atual

MainLoop_Frame:
    ; s1 = FrameTable[s0]
    la      t1, FrameTable
    sll     t2, s0, 2           ; t2 = s0 * 4
    addu    t1, t1, t2
    lw      s1, 0(t1)           ; s1 = ponteiro do frame
    beqz    s1, MainLoop_Restart
    nop

    ; Renderiza frame
    move    a0, s1
    jal     RenderFrame
    nop

    ; Delay entre frames (~30 vblanks)
    li      a0, 0x00080000
    jal     Delay
    nop

    ; Proximo frame
    addiu   s0, s0, 1
    j       MainLoop_Frame
    nop

MainLoop_Restart:
    j       MainLoop
    nop


; ==========================================================
; DADOS DOS FRAMES (na RAM, acima do codigo)
; ==========================================================

; Tabela de enderecos dos frames (usada pelo loop principal)
FrameTable:
    .dw Frame0_Data
    .dw Frame1_Data
    .dw Frame2_Data
    .dw Frame3_Data
    .dw Frame4_Data
    .dw Frame5_Data
    .dw Frame6_Data
    .dw Frame7_Data
    .dw Frame8_Data
    .dw Frame9_Data
    .dw Frame10_Data
    .dw Frame11_Data
    .dw Frame12_Data
    .dw Frame13_Data
    .dw Frame14_Data
    .dw Frame15_Data
    .dw Frame16_Data
    .dw Frame17_Data
    .dw Frame18_Data
    .dw Frame19_Data
    .dw Frame20_Data
    .dw Frame21_Data
    .dw 0                       ; terminador (NULL)
FrameTableEnd:

; --- Frame 0: rec0 (101 poligonos) ---
Frame0_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(154,114), (157,70), (169,70)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x0046009D
    .dw 0x004600A9
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(154,114), (169,70), (178,72)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x004600A9
    .dw 0x004800B2
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(154,114), (178,72), (187,75)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x004800B2
    .dw 0x004B00BB
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(154,114), (187,75), (192,79)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x004B00BB
    .dw 0x004F00C0
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(154,114), (192,79), (194,84)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x004F00C0
    .dw 0x005400C2
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(154,114), (194,84), (195,90)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x005400C2
    .dw 0x005A00C3
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(154,114), (195,90), (195,98)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x005A00C3
    .dw 0x006200C3
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(154,114), (195,98), (193,105)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x006200C3
    .dw 0x006900C1
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(154,114), (193,105), (192,113)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x006900C1
    .dw 0x007100C0
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(154,114), (192,113), (190,121)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x007100C0
    .dw 0x007900BE
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(154,114), (190,121), (186,130)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x007900BE
    .dw 0x008200BA
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(154,114), (186,130), (182,138)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x008200BA
    .dw 0x008A00B6
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(154,114), (182,138), (178,144)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x008A00B6
    .dw 0x009000B2
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(154,114), (178,144), (173,150)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x009000B2
    .dw 0x009600AD
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(154,114), (173,150), (169,154)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x009600AD
    .dw 0x009A00A9
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(154,114), (169,154), (165,158)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x009A00A9
    .dw 0x009E00A5
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(154,114), (165,158), (160,161)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x009E00A5
    .dw 0x00A100A0
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(154,114), (160,161), (153,162)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x00A100A0
    .dw 0x00A20099
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(154,114), (153,162), (146,161)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x00A20099
    .dw 0x00A10092
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(154,114), (146,161), (141,157)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x00A10092
    .dw 0x009D008D
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(154,114), (141,157), (137,153)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x009D008D
    .dw 0x00990089
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(154,114), (137,153), (134,148)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x00990089
    .dw 0x00940086
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(154,114), (134,148), (130,142)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x00940086
    .dw 0x008E0082
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(154,114), (130,142), (127,135)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x008E0082
    .dw 0x0087007F
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(154,114), (127,135), (124,127)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x0087007F
    .dw 0x007F007C
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(154,114), (124,127), (122,118)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x007F007C
    .dw 0x0076007A
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(154,114), (122,118), (121,110)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x0076007A
    .dw 0x006E0079
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(154,114), (121,110), (120,102)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x006E0079
    .dw 0x00660078
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(154,114), (120,102), (119,95)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x00660078
    .dw 0x005F0077
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(154,114), (119,95), (120,87)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x005F0077
    .dw 0x00570078
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(154,114), (120,87), (121,81)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x00570078
    .dw 0x00510079
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(154,114), (121,81), (123,76)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x00510079
    .dw 0x004C007B
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(154,114), (123,76), (128,72)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x004C007B
    .dw 0x00480080
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(154,114), (128,72), (136,70)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x00480080
    .dw 0x00460088
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(154,114), (136,70), (146,70)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x00460088
    .dw 0x00460092
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(154,114), (146,70), (157,70)]
    .dw 0x2099CCFF
    .dw 0x0072009A
    .dw 0x00460092
    .dw 0x0046009D
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(137,100), (130,99), (131,100)]
    .dw 0x20FFFFFF
    .dw 0x00640089
    .dw 0x00630082
    .dw 0x00640083
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(137,100), (131,100), (132,101)]
    .dw 0x20FFFFFF
    .dw 0x00640089
    .dw 0x00640083
    .dw 0x00650084
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(137,100), (132,101), (134,101)]
    .dw 0x20FFFFFF
    .dw 0x00640089
    .dw 0x00650084
    .dw 0x00650086
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(137,100), (134,101), (137,102)]
    .dw 0x20FFFFFF
    .dw 0x00640089
    .dw 0x00650086
    .dw 0x00660089
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(137,100), (137,102), (140,101)]
    .dw 0x20FFFFFF
    .dw 0x00640089
    .dw 0x00660089
    .dw 0x0065008C
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(137,100), (140,101), (143,101)]
    .dw 0x20FFFFFF
    .dw 0x00640089
    .dw 0x0065008C
    .dw 0x0065008F
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(137,100), (143,101), (145,101)]
    .dw 0x20FFFFFF
    .dw 0x00640089
    .dw 0x0065008F
    .dw 0x00650091
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(137,100), (146,101), (130,99)]
    .dw 0x20FFFFFF
    .dw 0x00640089
    .dw 0x00650092
    .dw 0x00630082
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(173,102), (168,102), (170,103)]
    .dw 0x20FFFFFF
    .dw 0x006600AD
    .dw 0x006600A8
    .dw 0x006700AA
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(173,102), (170,103), (173,104)]
    .dw 0x20FFFFFF
    .dw 0x006600AD
    .dw 0x006700AA
    .dw 0x006800AD
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(173,102), (173,104), (176,104)]
    .dw 0x20FFFFFF
    .dw 0x006600AD
    .dw 0x006800AD
    .dw 0x006800B0
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(173,102), (176,104), (178,103)]
    .dw 0x20FFFFFF
    .dw 0x006600AD
    .dw 0x006800B0
    .dw 0x006700B2
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(173,102), (178,103), (180,102)]
    .dw 0x20FFFFFF
    .dw 0x006600AD
    .dw 0x006700B2
    .dw 0x006600B4
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(173,102), (180,102), (181,101)]
    .dw 0x20FFFFFF
    .dw 0x006600AD
    .dw 0x006600B4
    .dw 0x006500B5
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(173,102), (181,101), (165,102)]
    .dw 0x20FFFFFF
    .dw 0x006600AD
    .dw 0x006500B5
    .dw 0x006600A5
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(133,87), (123,88), (126,85)]
    .dw 0x20403020
    .dw 0x00570085
    .dw 0x0058007B
    .dw 0x0055007E
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(133,87), (126,85), (130,84)]
    .dw 0x20403020
    .dw 0x00570085
    .dw 0x0055007E
    .dw 0x00540082
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(133,87), (130,84), (137,85)]
    .dw 0x20403020
    .dw 0x00570085
    .dw 0x00540082
    .dw 0x00550089
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(133,87), (137,85), (146,86)]
    .dw 0x20403020
    .dw 0x00570085
    .dw 0x00550089
    .dw 0x00560092
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(133,87), (146,86), (147,91)]
    .dw 0x20403020
    .dw 0x00570085
    .dw 0x00560092
    .dw 0x005B0093
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(133,87), (147,91), (138,88)]
    .dw 0x20403020
    .dw 0x00570085
    .dw 0x005B0093
    .dw 0x0058008A
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(133,87), (138,88), (131,87)]
    .dw 0x20403020
    .dw 0x00570085
    .dw 0x0058008A
    .dw 0x00570083
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(133,87), (131,87), (127,88)]
    .dw 0x20403020
    .dw 0x00570085
    .dw 0x00570083
    .dw 0x0058007F
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(133,87), (127,88), (125,90)]
    .dw 0x20403020
    .dw 0x00570085
    .dw 0x0058007F
    .dw 0x005A007D
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(133,87), (125,90), (123,88)]
    .dw 0x20403020
    .dw 0x00570085
    .dw 0x005A007D
    .dw 0x0058007B
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(179,88), (190,90), (188,87)]
    .dw 0x20403020
    .dw 0x005800B3
    .dw 0x005A00BE
    .dw 0x005700BC
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(179,88), (188,87), (182,86)]
    .dw 0x20403020
    .dw 0x005800B3
    .dw 0x005700BC
    .dw 0x005600B6
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(179,88), (182,86), (175,86)]
    .dw 0x20403020
    .dw 0x005800B3
    .dw 0x005600B6
    .dw 0x005600AF
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(179,88), (175,86), (166,87)]
    .dw 0x20403020
    .dw 0x005800B3
    .dw 0x005600AF
    .dw 0x005700A6
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(179,88), (166,87), (164,92)]
    .dw 0x20403020
    .dw 0x005800B3
    .dw 0x005700A6
    .dw 0x005C00A4
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(179,88), (164,92), (174,89)]
    .dw 0x20403020
    .dw 0x005800B3
    .dw 0x005C00A4
    .dw 0x005900AE
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(179,88), (174,89), (181,89)]
    .dw 0x20403020
    .dw 0x005800B3
    .dw 0x005900AE
    .dw 0x005900B5
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(179,88), (181,89), (185,90)]
    .dw 0x20403020
    .dw 0x005800B3
    .dw 0x005900B5
    .dw 0x005A00B9
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(179,88), (185,90), (188,93)]
    .dw 0x20403020
    .dw 0x005800B3
    .dw 0x005A00B9
    .dw 0x005D00BC
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(179,88), (188,93), (190,90)]
    .dw 0x20403020
    .dw 0x005800B3
    .dw 0x005D00BC
    .dw 0x005A00BE
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(154,124), (153,128), (153,130)]
    .dw 0x207799DD
    .dw 0x007C009A
    .dw 0x00800099
    .dw 0x00820099
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(154,124), (153,130), (144,126)]
    .dw 0x207799DD
    .dw 0x007C009A
    .dw 0x00820099
    .dw 0x007E0090
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(154,124), (144,126), (164,127)]
    .dw 0x207799DD
    .dw 0x007C009A
    .dw 0x007E0090
    .dw 0x007F00A4
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(154,124), (164,127), (155,99)]
    .dw 0x207799DD
    .dw 0x007C009A
    .dw 0x007F00A4
    .dw 0x0063009B
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(154,124), (155,99), (155,105)]
    .dw 0x207799DD
    .dw 0x007C009A
    .dw 0x0063009B
    .dw 0x0069009B
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(154,124), (155,105), (155,110)]
    .dw 0x207799DD
    .dw 0x007C009A
    .dw 0x0069009B
    .dw 0x006E009B
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(154,124), (155,110), (154,114)]
    .dw 0x207799DD
    .dw 0x007C009A
    .dw 0x006E009B
    .dw 0x0072009A
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(154,124), (154,114), (154,119)]
    .dw 0x207799DD
    .dw 0x007C009A
    .dw 0x0072009A
    .dw 0x0077009A
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(154,124), (154,119), (154,124)]
    .dw 0x207799DD
    .dw 0x007C009A
    .dw 0x0077009A
    .dw 0x007C009A
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(154,124), (154,124), (153,129)]
    .dw 0x207799DD
    .dw 0x007C009A
    .dw 0x007C009A
    .dw 0x00810099
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(154,124), (153,129), (153,129)]
    .dw 0x207799DD
    .dw 0x007C009A
    .dw 0x00810099
    .dw 0x00810099
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(153,143), (141,139), (142,141)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x008B008D
    .dw 0x008D008E
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(153,143), (142,141), (143,144)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x008D008E
    .dw 0x0090008F
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(153,143), (143,144), (145,147)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x0090008F
    .dw 0x00930091
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(153,143), (145,147), (148,149)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x00930091
    .dw 0x00950094
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(153,143), (148,149), (152,149)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x00950094
    .dw 0x00950098
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(153,143), (152,149), (157,149)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x00950098
    .dw 0x0095009D
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(153,143), (157,149), (160,147)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x0095009D
    .dw 0x009300A0
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(153,143), (160,147), (163,145)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x009300A0
    .dw 0x009100A3
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(153,143), (163,145), (165,143)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x009100A3
    .dw 0x008F00A5
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(153,143), (165,143), (167,141)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x008F00A5
    .dw 0x008D00A7
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(153,143), (167,141), (165,140)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x008D00A7
    .dw 0x008C00A5
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(153,143), (165,140), (164,140)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x008C00A5
    .dw 0x008C00A4
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(153,143), (164,140), (161,139)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x008C00A4
    .dw 0x008B00A1
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(153,143), (161,139), (157,138)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x008B00A1
    .dw 0x008A009D
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(153,143), (157,138), (153,139)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x008A009D
    .dw 0x008B0099
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(153,143), (153,139), (149,137)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x008B0099
    .dw 0x00890095
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(153,143), (149,137), (145,138)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x00890095
    .dw 0x008A0091
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(153,143), (145,138), (143,138)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x008A0091
    .dw 0x008A008F
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(153,143), (143,138), (142,139)]
    .dw 0x200000FF
    .dw 0x008F0099
    .dw 0x008A008F
    .dw 0x008B008E
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 1: rec1 (98 poligonos) ---
Frame1_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(157,115), (160,71), (171,72)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x004700A0
    .dw 0x004800AB
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(157,115), (171,72), (180,73)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x004800AB
    .dw 0x004900B4
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(157,115), (180,73), (188,76)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x004900B4
    .dw 0x004C00BC
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(157,115), (188,76), (192,80)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x004C00BC
    .dw 0x005000C0
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(157,115), (192,80), (193,86)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x005000C0
    .dw 0x005600C1
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(157,115), (193,86), (194,92)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x005600C1
    .dw 0x005C00C2
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(157,115), (194,92), (193,99)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x005C00C2
    .dw 0x006300C1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(157,115), (193,99), (192,106)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x006300C1
    .dw 0x006A00C0
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(157,115), (192,106), (190,114)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x006A00C0
    .dw 0x007200BE
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(157,115), (190,114), (188,122)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x007200BE
    .dw 0x007A00BC
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(157,115), (188,122), (185,131)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x007A00BC
    .dw 0x008300B9
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(157,115), (185,131), (181,139)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x008300B9
    .dw 0x008B00B5
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(157,115), (181,139), (177,145)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x008B00B5
    .dw 0x009100B1
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(157,115), (177,145), (173,151)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x009100B1
    .dw 0x009700AD
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(157,115), (173,151), (169,155)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x009700AD
    .dw 0x009B00A9
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(157,115), (169,155), (165,159)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x009B00A9
    .dw 0x009F00A5
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(157,115), (165,159), (160,162)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x009F00A5
    .dw 0x00A200A0
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(157,115), (160,162), (153,163)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x00A200A0
    .dw 0x00A30099
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(157,115), (153,163), (146,162)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x00A30099
    .dw 0x00A20092
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(157,115), (146,162), (142,158)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x00A20092
    .dw 0x009E008E
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(157,115), (142,158), (138,154)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x009E008E
    .dw 0x009A008A
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(157,115), (138,154), (134,149)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x009A008A
    .dw 0x00950086
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(157,115), (134,149), (130,143)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x00950086
    .dw 0x008F0082
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(157,115), (130,143), (127,136)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x008F0082
    .dw 0x0088007F
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(157,115), (127,136), (123,128)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x0088007F
    .dw 0x0080007B
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(157,115), (123,128), (121,119)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x0080007B
    .dw 0x00770079
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(157,115), (121,119), (120,110)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x00770079
    .dw 0x006E0078
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(157,115), (120,110), (120,102)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x006E0078
    .dw 0x00660078
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(157,115), (120,102), (119,95)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x00660078
    .dw 0x005F0077
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(157,115), (119,95), (120,88)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x005F0077
    .dw 0x00580078
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(157,115), (120,88), (122,82)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x00580078
    .dw 0x0052007A
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(157,115), (122,82), (125,77)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x0052007A
    .dw 0x004D007D
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(157,115), (125,77), (130,73)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x004D007D
    .dw 0x00490082
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(157,115), (130,73), (139,71)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x00490082
    .dw 0x0047008B
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(157,115), (139,71), (148,71)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x0047008B
    .dw 0x00470094
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(157,115), (148,71), (160,71)]
    .dw 0x2099CCFF
    .dw 0x0073009D
    .dw 0x00470094
    .dw 0x004700A0
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(139,101), (132,99), (133,101)]
    .dw 0x20FFFFFF
    .dw 0x0065008B
    .dw 0x00630084
    .dw 0x00650085
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(139,101), (134,101), (136,102)]
    .dw 0x20FFFFFF
    .dw 0x0065008B
    .dw 0x00650086
    .dw 0x00660088
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(139,101), (136,102), (139,102)]
    .dw 0x20FFFFFF
    .dw 0x0065008B
    .dw 0x00660088
    .dw 0x0066008B
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(139,101), (139,102), (142,102)]
    .dw 0x20FFFFFF
    .dw 0x0065008B
    .dw 0x0066008B
    .dw 0x0066008E
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(139,101), (142,102), (145,102)]
    .dw 0x20FFFFFF
    .dw 0x0065008B
    .dw 0x0066008E
    .dw 0x00660091
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(139,101), (145,102), (147,101)]
    .dw 0x20FFFFFF
    .dw 0x0065008B
    .dw 0x00660091
    .dw 0x00650093
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(139,101), (148,101), (132,99)]
    .dw 0x20FFFFFF
    .dw 0x0065008B
    .dw 0x00650094
    .dw 0x00630084
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(174,103), (168,102), (169,103)]
    .dw 0x20FFFFFF
    .dw 0x006700AE
    .dw 0x006600A8
    .dw 0x006700A9
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(174,103), (169,103), (172,104)]
    .dw 0x20FFFFFF
    .dw 0x006700AE
    .dw 0x006700A9
    .dw 0x006800AC
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(174,103), (172,104), (174,104)]
    .dw 0x20FFFFFF
    .dw 0x006700AE
    .dw 0x006800AC
    .dw 0x006800AE
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(174,103), (174,104), (177,104)]
    .dw 0x20FFFFFF
    .dw 0x006700AE
    .dw 0x006800AE
    .dw 0x006800B1
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(174,103), (177,104), (179,104)]
    .dw 0x20FFFFFF
    .dw 0x006700AE
    .dw 0x006800B1
    .dw 0x006800B3
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(174,103), (179,104), (181,103)]
    .dw 0x20FFFFFF
    .dw 0x006700AE
    .dw 0x006800B3
    .dw 0x006700B5
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(174,103), (182,103), (167,102)]
    .dw 0x20FFFFFF
    .dw 0x006700AE
    .dw 0x006700B6
    .dw 0x006600A7
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(135,88), (125,89), (128,86)]
    .dw 0x20403020
    .dw 0x00580087
    .dw 0x0059007D
    .dw 0x00560080
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(135,88), (128,86), (132,85)]
    .dw 0x20403020
    .dw 0x00580087
    .dw 0x00560080
    .dw 0x00550084
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(135,88), (132,85), (140,86)]
    .dw 0x20403020
    .dw 0x00580087
    .dw 0x00550084
    .dw 0x0056008C
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(135,88), (140,86), (148,88)]
    .dw 0x20403020
    .dw 0x00580087
    .dw 0x0056008C
    .dw 0x00580094
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(135,88), (148,88), (149,92)]
    .dw 0x20403020
    .dw 0x00580087
    .dw 0x00580094
    .dw 0x005C0095
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(135,88), (149,92), (140,89)]
    .dw 0x20403020
    .dw 0x00580087
    .dw 0x005C0095
    .dw 0x0059008C
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(135,88), (129,89), (126,91)]
    .dw 0x20403020
    .dw 0x00580087
    .dw 0x00590081
    .dw 0x005B007E
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(135,88), (126,91), (125,89)]
    .dw 0x20403020
    .dw 0x00580087
    .dw 0x005B007E
    .dw 0x0059007D
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(180,90), (191,91), (189,89)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005B00BF
    .dw 0x005900BD
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(180,90), (189,89), (184,87)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005900BD
    .dw 0x005700B8
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(180,90), (184,87), (177,88)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005700B8
    .dw 0x005800B1
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(180,90), (177,88), (168,88)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005800B1
    .dw 0x005800A8
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(180,90), (168,88), (166,93)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005800A8
    .dw 0x005D00A6
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(180,90), (166,93), (176,91)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005D00A6
    .dw 0x005B00B0
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(180,90), (176,91), (182,91)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005B00B0
    .dw 0x005B00B6
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(180,90), (182,91), (187,92)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005B00B6
    .dw 0x005C00BB
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(180,90), (187,92), (189,94)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005C00BB
    .dw 0x005E00BD
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(180,90), (189,94), (191,91)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005E00BD
    .dw 0x005B00BF
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(157,125), (156,129), (156,130)]
    .dw 0x207799DD
    .dw 0x007D009D
    .dw 0x0081009C
    .dw 0x0082009C
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(157,125), (156,130), (146,127)]
    .dw 0x207799DD
    .dw 0x007D009D
    .dw 0x0082009C
    .dw 0x007F0092
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(157,125), (146,127), (166,128)]
    .dw 0x207799DD
    .dw 0x007D009D
    .dw 0x007F0092
    .dw 0x008000A6
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(157,125), (166,128), (158,100)]
    .dw 0x207799DD
    .dw 0x007D009D
    .dw 0x008000A6
    .dw 0x0064009E
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(157,125), (158,100), (158,106)]
    .dw 0x207799DD
    .dw 0x007D009D
    .dw 0x0064009E
    .dw 0x006A009E
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(157,125), (158,106), (157,111)]
    .dw 0x207799DD
    .dw 0x007D009D
    .dw 0x006A009E
    .dw 0x006F009D
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(157,125), (157,111), (157,115)]
    .dw 0x207799DD
    .dw 0x007D009D
    .dw 0x006F009D
    .dw 0x0073009D
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(157,125), (157,115), (157,120)]
    .dw 0x207799DD
    .dw 0x007D009D
    .dw 0x0073009D
    .dw 0x0078009D
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(157,125), (157,120), (157,125)]
    .dw 0x207799DD
    .dw 0x007D009D
    .dw 0x0078009D
    .dw 0x007D009D
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(157,125), (157,125), (156,130)]
    .dw 0x207799DD
    .dw 0x007D009D
    .dw 0x007D009D
    .dw 0x0082009C
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(157,125), (156,130), (156,130)]
    .dw 0x207799DD
    .dw 0x007D009D
    .dw 0x0082009C
    .dw 0x0082009C
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(155,143), (142,140), (143,142)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x008C008E
    .dw 0x008E008F
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(155,143), (143,142), (144,144)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x008E008F
    .dw 0x00900090
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(155,143), (144,144), (147,147)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x00900090
    .dw 0x00930093
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(155,143), (147,147), (150,149)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x00930093
    .dw 0x00950096
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(155,143), (150,149), (154,150)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x00950096
    .dw 0x0096009A
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(155,143), (154,150), (159,150)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x0096009A
    .dw 0x0096009F
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(155,143), (159,150), (162,148)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x0096009F
    .dw 0x009400A2
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(155,143), (162,148), (165,146)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x009400A2
    .dw 0x009200A5
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(155,143), (165,146), (166,144)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x009200A5
    .dw 0x009000A6
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(155,143), (166,144), (167,142)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x009000A6
    .dw 0x008E00A7
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(155,143), (167,142), (167,141)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x008E00A7
    .dw 0x008D00A7
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(155,143), (167,141), (165,140)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x008D00A7
    .dw 0x008C00A5
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(155,143), (165,140), (163,139)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x008C00A5
    .dw 0x008B00A3
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(155,143), (163,139), (159,138)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x008B00A3
    .dw 0x008A009F
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(155,143), (159,138), (155,138)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x008A009F
    .dw 0x008A009B
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(155,143), (155,138), (151,137)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x008A009B
    .dw 0x00890097
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(155,143), (151,137), (147,137)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x00890097
    .dw 0x00890093
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(155,143), (147,137), (145,138)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x00890093
    .dw 0x008A0091
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(155,143), (145,138), (143,139)]
    .dw 0x200000FF
    .dw 0x008F009B
    .dw 0x008A0091
    .dw 0x008B008F
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 2: rec2 (95 poligonos) ---
Frame2_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(156,114), (159,71), (171,72)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x0047009F
    .dw 0x004800AB
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(156,114), (171,72), (180,74)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x004800AB
    .dw 0x004A00B4
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(156,114), (180,74), (187,77)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x004A00B4
    .dw 0x004D00BB
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(156,114), (187,77), (192,81)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x004D00BB
    .dw 0x005100C0
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(156,114), (192,81), (193,86)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x005100C0
    .dw 0x005600C1
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(156,114), (193,86), (194,92)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x005600C1
    .dw 0x005C00C2
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(156,114), (194,92), (193,99)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x005C00C2
    .dw 0x006300C1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(156,114), (193,99), (192,106)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x006300C1
    .dw 0x006A00C0
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(156,114), (192,106), (190,114)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x006A00C0
    .dw 0x007200BE
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(156,114), (190,114), (188,122)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x007200BE
    .dw 0x007A00BC
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(156,114), (188,122), (185,131)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x007A00BC
    .dw 0x008300B9
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(156,114), (185,131), (182,138)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x008300B9
    .dw 0x008A00B6
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(156,114), (182,138), (178,144)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x008A00B6
    .dw 0x009000B2
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(156,114), (178,144), (174,150)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x009000B2
    .dw 0x009600AE
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(156,114), (174,150), (170,154)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x009600AE
    .dw 0x009A00AA
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(156,114), (170,154), (166,159)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x009A00AA
    .dw 0x009F00A6
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(156,114), (166,159), (160,161)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x009F00A6
    .dw 0x00A100A0
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(156,114), (160,161), (153,162)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x00A100A0
    .dw 0x00A20099
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(156,114), (153,162), (147,161)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x00A20099
    .dw 0x00A10093
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(156,114), (147,161), (142,158)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x00A10093
    .dw 0x009E008E
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(156,114), (142,158), (137,153)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x009E008E
    .dw 0x00990089
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(156,114), (137,153), (134,149)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x00990089
    .dw 0x00950086
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(156,114), (134,149), (129,142)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x00950086
    .dw 0x008E0081
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(156,114), (129,142), (126,136)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x008E0081
    .dw 0x0088007E
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(156,114), (126,136), (123,128)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x0088007E
    .dw 0x0080007B
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(156,114), (123,128), (121,119)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x0080007B
    .dw 0x00770079
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(156,114), (121,119), (120,110)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x00770079
    .dw 0x006E0078
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(156,114), (120,110), (119,103)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x006E0078
    .dw 0x00670077
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(156,114), (119,103), (119,95)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x00670077
    .dw 0x005F0077
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(156,114), (119,95), (120,88)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x005F0077
    .dw 0x00580078
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(156,114), (120,88), (121,82)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x00580078
    .dw 0x00520079
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(156,114), (121,82), (124,77)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x00520079
    .dw 0x004D007C
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(156,114), (124,77), (129,74)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x004D007C
    .dw 0x004A0081
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(156,114), (129,74), (138,72)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x004A0081
    .dw 0x0048008A
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(156,114), (138,72), (148,71)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x0048008A
    .dw 0x00470094
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(156,114), (148,71), (159,71)]
    .dw 0x2099CCFF
    .dw 0x0072009C
    .dw 0x00470094
    .dw 0x0047009F
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(138,101), (132,100), (133,101)]
    .dw 0x20FFFFFF
    .dw 0x0065008A
    .dw 0x00640084
    .dw 0x00650085
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(138,101), (133,101), (135,102)]
    .dw 0x20FFFFFF
    .dw 0x0065008A
    .dw 0x00650085
    .dw 0x00660087
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(138,101), (135,102), (139,102)]
    .dw 0x20FFFFFF
    .dw 0x0065008A
    .dw 0x00660087
    .dw 0x0066008B
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(138,101), (139,102), (141,102)]
    .dw 0x20FFFFFF
    .dw 0x0065008A
    .dw 0x0066008B
    .dw 0x0066008D
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(138,101), (141,102), (144,101)]
    .dw 0x20FFFFFF
    .dw 0x0065008A
    .dw 0x0066008D
    .dw 0x00650090
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(138,101), (147,101), (131,100)]
    .dw 0x20FFFFFF
    .dw 0x0065008A
    .dw 0x00650093
    .dw 0x00640083
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(174,103), (169,103), (172,104)]
    .dw 0x20FFFFFF
    .dw 0x006700AE
    .dw 0x006700A9
    .dw 0x006800AC
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(174,103), (172,104), (175,104)]
    .dw 0x20FFFFFF
    .dw 0x006700AE
    .dw 0x006800AC
    .dw 0x006800AF
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(174,103), (175,104), (178,104)]
    .dw 0x20FFFFFF
    .dw 0x006700AE
    .dw 0x006800AF
    .dw 0x006800B2
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(174,103), (178,104), (180,104)]
    .dw 0x20FFFFFF
    .dw 0x006700AE
    .dw 0x006800B2
    .dw 0x006800B4
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(174,103), (180,104), (181,103)]
    .dw 0x20FFFFFF
    .dw 0x006700AE
    .dw 0x006800B4
    .dw 0x006700B5
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(134,88), (124,89), (127,86)]
    .dw 0x20403020
    .dw 0x00580086
    .dw 0x0059007C
    .dw 0x0056007F
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(134,88), (127,86), (132,85)]
    .dw 0x20403020
    .dw 0x00580086
    .dw 0x0056007F
    .dw 0x00550084
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(134,88), (132,85), (139,86)]
    .dw 0x20403020
    .dw 0x00580086
    .dw 0x00550084
    .dw 0x0056008B
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(134,88), (139,86), (148,88)]
    .dw 0x20403020
    .dw 0x00580086
    .dw 0x0056008B
    .dw 0x00580094
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(134,88), (148,88), (149,92)]
    .dw 0x20403020
    .dw 0x00580086
    .dw 0x00580094
    .dw 0x005C0095
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(134,88), (149,92), (140,89)]
    .dw 0x20403020
    .dw 0x00580086
    .dw 0x005C0095
    .dw 0x0059008C
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(134,88), (129,89), (126,91)]
    .dw 0x20403020
    .dw 0x00580086
    .dw 0x00590081
    .dw 0x005B007E
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(134,88), (126,91), (124,89)]
    .dw 0x20403020
    .dw 0x00580086
    .dw 0x005B007E
    .dw 0x0059007C
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(180,90), (191,92), (188,89)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005C00BF
    .dw 0x005900BC
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(180,90), (188,89), (184,88)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005900BC
    .dw 0x005800B8
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(180,90), (184,88), (176,88)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005800B8
    .dw 0x005800B0
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(180,90), (176,88), (168,88)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005800B0
    .dw 0x005800A8
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(180,90), (168,88), (166,93)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005800A8
    .dw 0x005D00A6
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(180,90), (166,93), (176,91)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005D00A6
    .dw 0x005B00B0
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(180,90), (176,91), (182,91)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005B00B0
    .dw 0x005B00B6
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(180,90), (182,91), (186,92)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005B00B6
    .dw 0x005C00BA
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(180,90), (186,92), (189,94)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005C00BA
    .dw 0x005E00BD
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(180,90), (189,94), (191,92)]
    .dw 0x20403020
    .dw 0x005A00B4
    .dw 0x005E00BD
    .dw 0x005C00BF
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(156,124), (156,128), (156,129)]
    .dw 0x207799DD
    .dw 0x007C009C
    .dw 0x0080009C
    .dw 0x0081009C
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(156,124), (156,129), (144,125)]
    .dw 0x207799DD
    .dw 0x007C009C
    .dw 0x0081009C
    .dw 0x007D0090
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(156,124), (144,125), (168,126)]
    .dw 0x207799DD
    .dw 0x007C009C
    .dw 0x007D0090
    .dw 0x007E00A8
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(156,124), (168,126), (158,100)]
    .dw 0x207799DD
    .dw 0x007C009C
    .dw 0x007E00A8
    .dw 0x0064009E
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(156,124), (158,100), (157,105)]
    .dw 0x207799DD
    .dw 0x007C009C
    .dw 0x0064009E
    .dw 0x0069009D
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(156,124), (157,105), (157,110)]
    .dw 0x207799DD
    .dw 0x007C009C
    .dw 0x0069009D
    .dw 0x006E009D
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(156,124), (157,110), (157,114)]
    .dw 0x207799DD
    .dw 0x007C009C
    .dw 0x006E009D
    .dw 0x0072009D
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(156,124), (157,114), (157,119)]
    .dw 0x207799DD
    .dw 0x007C009C
    .dw 0x0072009D
    .dw 0x0077009D
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(156,124), (157,119), (156,124)]
    .dw 0x207799DD
    .dw 0x007C009C
    .dw 0x0077009D
    .dw 0x007C009C
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(156,124), (156,124), (156,129)]
    .dw 0x207799DD
    .dw 0x007C009C
    .dw 0x007C009C
    .dw 0x0081009C
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(156,124), (156,129), (156,129)]
    .dw 0x207799DD
    .dw 0x007C009C
    .dw 0x0081009C
    .dw 0x0081009C
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(155,137), (137,133), (138,138)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x00850089
    .dw 0x008A008A
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(155,137), (138,138), (140,143)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x008A008A
    .dw 0x008F008C
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(155,137), (140,143), (143,148)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x008F008C
    .dw 0x0094008F
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(155,137), (143,148), (148,151)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x0094008F
    .dw 0x00970094
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(155,137), (148,151), (154,152)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x00970094
    .dw 0x0098009A
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(155,137), (154,152), (159,152)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x0098009A
    .dw 0x0098009F
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(155,137), (159,152), (164,149)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x0098009F
    .dw 0x009500A4
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(155,137), (164,149), (168,144)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x009500A4
    .dw 0x009000A8
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(155,137), (168,144), (170,140)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x009000A8
    .dw 0x008C00AA
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(155,137), (170,140), (172,136)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x008C00AA
    .dw 0x008800AC
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(155,137), (172,136), (171,135)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x008800AC
    .dw 0x008700AB
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(155,137), (171,135), (168,135)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x008700AB
    .dw 0x008700A8
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(155,137), (168,135), (165,135)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x008700A8
    .dw 0x008700A5
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(155,137), (165,135), (161,135)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x008700A5
    .dw 0x008700A1
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(155,137), (161,135), (156,135)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x008700A1
    .dw 0x0087009C
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(155,137), (156,135), (150,134)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x0087009C
    .dw 0x00860096
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(155,137), (150,134), (145,133)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x00860096
    .dw 0x00850091
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(155,137), (145,133), (142,133)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x00850091
    .dw 0x0085008E
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(155,137), (142,133), (139,133)]
    .dw 0x200000FF
    .dw 0x0089009B
    .dw 0x0085008E
    .dw 0x0085008B
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 3: rec3 (100 poligonos) ---
Frame3_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(157,113), (159,71), (170,72)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x0047009F
    .dw 0x004800AA
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(157,113), (170,72), (179,73)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x004800AA
    .dw 0x004900B3
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(157,113), (179,73), (187,76)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x004900B3
    .dw 0x004C00BB
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(157,113), (187,76), (191,80)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x004C00BB
    .dw 0x005000BF
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(157,113), (191,80), (193,85)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x005000BF
    .dw 0x005500C1
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(157,113), (193,85), (193,91)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x005500C1
    .dw 0x005B00C1
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(157,113), (193,91), (192,98)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x005B00C1
    .dw 0x006200C0
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(157,113), (192,98), (191,105)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x006200C0
    .dw 0x006900BF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(157,113), (191,105), (190,112)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x006900BF
    .dw 0x007000BE
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(157,113), (190,112), (188,120)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x007000BE
    .dw 0x007800BC
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(157,113), (188,120), (185,129)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x007800BC
    .dw 0x008100B9
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(157,113), (185,129), (181,136)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x008100B9
    .dw 0x008800B5
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(157,113), (181,136), (178,143)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x008800B5
    .dw 0x008F00B2
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(157,113), (178,143), (173,149)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x008F00B2
    .dw 0x009500AD
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(157,113), (173,149), (170,153)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x009500AD
    .dw 0x009900AA
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(157,113), (170,153), (165,158)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x009900AA
    .dw 0x009E00A5
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(157,113), (165,158), (160,161)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x009E00A5
    .dw 0x00A100A0
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(157,113), (160,161), (153,162)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x00A100A0
    .dw 0x00A20099
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(157,113), (153,162), (146,160)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x00A20099
    .dw 0x00A00092
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(157,113), (146,160), (141,157)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x00A00092
    .dw 0x009D008D
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(157,113), (141,157), (137,152)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x009D008D
    .dw 0x00980089
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(157,113), (137,152), (133,148)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x00980089
    .dw 0x00940085
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(157,113), (133,148), (128,141)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x00940085
    .dw 0x008D0080
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(157,113), (128,141), (125,134)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x008D0080
    .dw 0x0086007D
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(157,113), (125,134), (122,126)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x0086007D
    .dw 0x007E007A
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(157,113), (122,126), (120,117)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x007E007A
    .dw 0x00750078
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(157,113), (120,117), (119,109)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x00750078
    .dw 0x006D0077
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(157,113), (119,109), (119,101)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x006D0077
    .dw 0x00650077
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(157,113), (119,101), (119,94)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x00650077
    .dw 0x005E0077
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(157,113), (119,94), (119,87)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x005E0077
    .dw 0x00570077
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(157,113), (119,87), (121,81)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x00570077
    .dw 0x00510079
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(157,113), (121,81), (124,77)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x00510079
    .dw 0x004D007C
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(157,113), (124,77), (129,73)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x004D007C
    .dw 0x00490081
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(157,113), (129,73), (138,71)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x00490081
    .dw 0x0047008A
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(157,113), (138,71), (148,71)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x0047008A
    .dw 0x00470094
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(157,113), (148,71), (159,71)]
    .dw 0x2099CCFF
    .dw 0x0071009D
    .dw 0x00470094
    .dw 0x0047009F
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(138,99), (129,98), (131,99)]
    .dw 0x20FFFFFF
    .dw 0x0063008A
    .dw 0x00620081
    .dw 0x00630083
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(138,99), (131,99), (132,100)]
    .dw 0x20FFFFFF
    .dw 0x0063008A
    .dw 0x00630083
    .dw 0x00640084
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(138,99), (132,100), (135,100)]
    .dw 0x20FFFFFF
    .dw 0x0063008A
    .dw 0x00640084
    .dw 0x00640087
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(138,99), (135,100), (138,100)]
    .dw 0x20FFFFFF
    .dw 0x0063008A
    .dw 0x00640087
    .dw 0x0064008A
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(138,99), (138,100), (141,100)]
    .dw 0x20FFFFFF
    .dw 0x0063008A
    .dw 0x0064008A
    .dw 0x0064008D
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(138,99), (141,100), (144,100)]
    .dw 0x20FFFFFF
    .dw 0x0063008A
    .dw 0x0064008D
    .dw 0x00640090
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(138,99), (144,100), (146,100)]
    .dw 0x20FFFFFF
    .dw 0x0063008A
    .dw 0x00640090
    .dw 0x00640092
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(174,102), (168,101), (169,102)]
    .dw 0x20FFFFFF
    .dw 0x006600AE
    .dw 0x006500A8
    .dw 0x006600A9
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(174,102), (172,102), (175,103)]
    .dw 0x20FFFFFF
    .dw 0x006600AE
    .dw 0x006600AC
    .dw 0x006700AF
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(174,102), (175,103), (178,103)]
    .dw 0x20FFFFFF
    .dw 0x006600AE
    .dw 0x006700AF
    .dw 0x006700B2
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(174,102), (178,103), (180,103)]
    .dw 0x20FFFFFF
    .dw 0x006600AE
    .dw 0x006700B2
    .dw 0x006700B4
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(174,102), (180,103), (182,102)]
    .dw 0x20FFFFFF
    .dw 0x006600AE
    .dw 0x006700B4
    .dw 0x006600B6
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(174,102), (182,102), (183,101)]
    .dw 0x20FFFFFF
    .dw 0x006600AE
    .dw 0x006600B6
    .dw 0x006500B7
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(174,102), (183,101), (167,101)]
    .dw 0x20FFFFFF
    .dw 0x006600AE
    .dw 0x006500B7
    .dw 0x006500A7
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(134,87), (124,88), (126,85)]
    .dw 0x20403020
    .dw 0x00570086
    .dw 0x0058007C
    .dw 0x0055007E
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(134,87), (126,85), (131,85)]
    .dw 0x20403020
    .dw 0x00570086
    .dw 0x0055007E
    .dw 0x00550083
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(134,87), (131,85), (139,86)]
    .dw 0x20403020
    .dw 0x00570086
    .dw 0x00550083
    .dw 0x0056008B
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(134,87), (139,86), (148,87)]
    .dw 0x20403020
    .dw 0x00570086
    .dw 0x0056008B
    .dw 0x00570094
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(134,87), (148,87), (149,92)]
    .dw 0x20403020
    .dw 0x00570086
    .dw 0x00570094
    .dw 0x005C0095
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(134,87), (149,92), (139,89)]
    .dw 0x20403020
    .dw 0x00570086
    .dw 0x005C0095
    .dw 0x0059008B
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(134,87), (139,89), (132,88)]
    .dw 0x20403020
    .dw 0x00570086
    .dw 0x0059008B
    .dw 0x00580084
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(134,87), (132,88), (128,88)]
    .dw 0x20403020
    .dw 0x00570086
    .dw 0x00580084
    .dw 0x00580080
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(134,87), (128,88), (125,90)]
    .dw 0x20403020
    .dw 0x00570086
    .dw 0x00580080
    .dw 0x005A007D
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(134,87), (125,90), (124,88)]
    .dw 0x20403020
    .dw 0x00570086
    .dw 0x005A007D
    .dw 0x0058007C
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(180,89), (191,91), (188,88)]
    .dw 0x20403020
    .dw 0x005900B4
    .dw 0x005B00BF
    .dw 0x005800BC
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(180,89), (188,88), (184,87)]
    .dw 0x20403020
    .dw 0x005900B4
    .dw 0x005800BC
    .dw 0x005700B8
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(180,89), (184,87), (176,87)]
    .dw 0x20403020
    .dw 0x005900B4
    .dw 0x005700B8
    .dw 0x005700B0
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(180,89), (176,87), (168,88)]
    .dw 0x20403020
    .dw 0x005900B4
    .dw 0x005700B0
    .dw 0x005800A8
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(180,89), (168,88), (166,93)]
    .dw 0x20403020
    .dw 0x005900B4
    .dw 0x005800A8
    .dw 0x005D00A6
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(180,89), (166,93), (176,90)]
    .dw 0x20403020
    .dw 0x005900B4
    .dw 0x005D00A6
    .dw 0x005A00B0
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(180,89), (176,90), (182,90)]
    .dw 0x20403020
    .dw 0x005900B4
    .dw 0x005A00B0
    .dw 0x005A00B6
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(180,89), (182,90), (186,91)]
    .dw 0x20403020
    .dw 0x005900B4
    .dw 0x005A00B6
    .dw 0x005B00BA
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(180,89), (186,91), (189,93)]
    .dw 0x20403020
    .dw 0x005900B4
    .dw 0x005B00BA
    .dw 0x005D00BD
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(180,89), (189,93), (191,91)]
    .dw 0x20403020
    .dw 0x005900B4
    .dw 0x005D00BD
    .dw 0x005B00BF
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(157,124), (156,127), (156,128)]
    .dw 0x207799DD
    .dw 0x007C009D
    .dw 0x007F009C
    .dw 0x0080009C
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(157,124), (156,128), (144,124)]
    .dw 0x207799DD
    .dw 0x007C009D
    .dw 0x0080009C
    .dw 0x007C0090
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(157,124), (144,124), (168,125)]
    .dw 0x207799DD
    .dw 0x007C009D
    .dw 0x007C0090
    .dw 0x007D00A8
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(157,124), (168,125), (158,99)]
    .dw 0x207799DD
    .dw 0x007C009D
    .dw 0x007D00A8
    .dw 0x0063009E
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(157,124), (158,99), (157,105)]
    .dw 0x207799DD
    .dw 0x007C009D
    .dw 0x0063009E
    .dw 0x0069009D
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(157,124), (157,105), (157,110)]
    .dw 0x207799DD
    .dw 0x007C009D
    .dw 0x0069009D
    .dw 0x006E009D
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(157,124), (157,110), (157,114)]
    .dw 0x207799DD
    .dw 0x007C009D
    .dw 0x006E009D
    .dw 0x0072009D
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(157,124), (157,114), (157,118)]
    .dw 0x207799DD
    .dw 0x007C009D
    .dw 0x0072009D
    .dw 0x0076009D
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(157,124), (157,118), (157,124)]
    .dw 0x207799DD
    .dw 0x007C009D
    .dw 0x0076009D
    .dw 0x007C009D
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(157,124), (157,124), (156,128)]
    .dw 0x207799DD
    .dw 0x007C009D
    .dw 0x007C009D
    .dw 0x0080009C
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(157,124), (156,128), (156,128)]
    .dw 0x207799DD
    .dw 0x007C009D
    .dw 0x0080009C
    .dw 0x0080009C
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(155,134), (136,132), (136,137)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x00840088
    .dw 0x00890088
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(155,134), (136,137), (138,143)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x00890088
    .dw 0x008F008A
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(155,134), (138,143), (142,148)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x008F008A
    .dw 0x0094008E
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(155,134), (142,148), (147,152)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x0094008E
    .dw 0x00980093
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(155,134), (147,152), (153,153)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x00980093
    .dw 0x00990099
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(155,134), (153,153), (160,152)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x00990099
    .dw 0x009800A0
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(155,134), (160,152), (165,149)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x009800A0
    .dw 0x009500A5
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(155,134), (165,149), (169,145)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x009500A5
    .dw 0x009100A9
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(155,134), (169,145), (171,140)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x009100A9
    .dw 0x008C00AB
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(155,134), (171,140), (173,135)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x008C00AB
    .dw 0x008700AD
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(155,134), (173,135), (171,133)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x008700AD
    .dw 0x008500AB
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(155,134), (171,133), (169,132)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x008500AB
    .dw 0x008400A9
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(155,134), (169,132), (166,132)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x008400A9
    .dw 0x008400A6
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(155,134), (166,132), (161,132)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x008400A6
    .dw 0x008400A1
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(155,134), (161,132), (155,132)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x008400A1
    .dw 0x0084009B
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(155,134), (155,132), (149,131)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x0084009B
    .dw 0x00830095
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(155,134), (149,131), (144,130)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x00830095
    .dw 0x00820090
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(155,134), (144,130), (140,130)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x00820090
    .dw 0x0082008C
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(155,134), (140,130), (137,130)]
    .dw 0x200000FF
    .dw 0x0086009B
    .dw 0x0082008C
    .dw 0x00820089
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 4: rec4 (100 poligonos) ---
Frame4_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(159,113), (161,72), (172,72)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x004800A1
    .dw 0x004800AC
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(159,113), (172,72), (181,74)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x004800AC
    .dw 0x004A00B5
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(159,113), (181,74), (188,76)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x004A00B5
    .dw 0x004C00BC
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(159,113), (188,76), (192,80)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x004C00BC
    .dw 0x005000C0
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(159,113), (192,80), (194,84)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x005000C0
    .dw 0x005400C2
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(159,113), (194,84), (194,90)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x005400C2
    .dw 0x005A00C2
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(159,113), (194,90), (193,96)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x005A00C2
    .dw 0x006000C1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(159,113), (193,96), (192,103)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x006000C1
    .dw 0x006700C0
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(159,113), (192,103), (191,110)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x006700C0
    .dw 0x006E00BF
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(159,113), (191,110), (189,118)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x006E00BF
    .dw 0x007600BD
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(159,113), (189,118), (187,126)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x007600BD
    .dw 0x007E00BB
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(159,113), (187,126), (183,134)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x007E00BB
    .dw 0x008600B7
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(159,113), (183,134), (180,141)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x008600B7
    .dw 0x008D00B4
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(159,113), (180,141), (176,147)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x008D00B4
    .dw 0x009300B0
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(159,113), (176,147), (172,152)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x009300B0
    .dw 0x009800AC
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(159,113), (172,152), (168,156)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x009800AC
    .dw 0x009C00A8
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(159,113), (168,156), (162,159)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x009C00A8
    .dw 0x009F00A2
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(159,113), (162,159), (155,160)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x009F00A2
    .dw 0x00A0009B
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(159,113), (155,160), (148,159)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x00A0009B
    .dw 0x009F0094
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(159,113), (148,159), (143,156)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x009F0094
    .dw 0x009C008F
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(159,113), (143,156), (138,151)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x009C008F
    .dw 0x0097008A
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(159,113), (138,151), (134,146)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x0097008A
    .dw 0x00920086
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(159,113), (134,146), (130,139)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x00920086
    .dw 0x008B0082
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(159,113), (130,139), (126,132)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x008B0082
    .dw 0x0084007E
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(159,113), (126,132), (123,124)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x0084007E
    .dw 0x007C007B
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(159,113), (123,124), (121,115)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x007C007B
    .dw 0x00730079
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(159,113), (121,115), (120,107)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x00730079
    .dw 0x006B0078
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(159,113), (120,107), (120,100)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x006B0078
    .dw 0x00640078
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(159,113), (120,100), (120,93)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x00640078
    .dw 0x005D0078
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(159,113), (120,93), (121,86)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x005D0078
    .dw 0x00560079
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(159,113), (121,86), (123,81)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x00560079
    .dw 0x0051007B
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(159,113), (123,81), (126,76)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x0051007B
    .dw 0x004C007E
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(159,113), (126,76), (131,73)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x004C007E
    .dw 0x00490083
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(159,113), (131,73), (140,72)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x00490083
    .dw 0x0048008C
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(159,113), (140,72), (149,71)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x0048008C
    .dw 0x00470095
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(159,113), (149,71), (161,72)]
    .dw 0x2099CCFF
    .dw 0x0071009F
    .dw 0x00470095
    .dw 0x004800A1
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(140,98), (131,97), (133,98)]
    .dw 0x20FFFFFF
    .dw 0x0062008C
    .dw 0x00610083
    .dw 0x00620085
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(140,98), (133,98), (135,99)]
    .dw 0x20FFFFFF
    .dw 0x0062008C
    .dw 0x00620085
    .dw 0x00630087
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(140,98), (135,99), (137,99)]
    .dw 0x20FFFFFF
    .dw 0x0062008C
    .dw 0x00630087
    .dw 0x00630089
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(140,98), (137,99), (140,99)]
    .dw 0x20FFFFFF
    .dw 0x0062008C
    .dw 0x00630089
    .dw 0x0063008C
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(140,98), (140,99), (144,99)]
    .dw 0x20FFFFFF
    .dw 0x0062008C
    .dw 0x0063008C
    .dw 0x00630090
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(140,98), (144,99), (146,99)]
    .dw 0x20FFFFFF
    .dw 0x0062008C
    .dw 0x00630090
    .dw 0x00630092
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(140,98), (146,99), (148,99)]
    .dw 0x20FFFFFF
    .dw 0x0062008C
    .dw 0x00630092
    .dw 0x00630094
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(140,98), (148,99), (149,100)]
    .dw 0x20FFFFFF
    .dw 0x0062008C
    .dw 0x00630094
    .dw 0x00640095
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(140,98), (149,100), (131,97)]
    .dw 0x20FFFFFF
    .dw 0x0062008C
    .dw 0x00640095
    .dw 0x00610083
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(176,100), (171,101), (174,101)]
    .dw 0x20FFFFFF
    .dw 0x006400B0
    .dw 0x006500AB
    .dw 0x006500AE
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(176,100), (174,101), (176,101)]
    .dw 0x20FFFFFF
    .dw 0x006400B0
    .dw 0x006500AE
    .dw 0x006500B0
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(176,100), (176,101), (180,101)]
    .dw 0x20FFFFFF
    .dw 0x006400B0
    .dw 0x006500B0
    .dw 0x006500B4
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(176,100), (180,101), (182,101)]
    .dw 0x20FFFFFF
    .dw 0x006400B0
    .dw 0x006500B4
    .dw 0x006500B6
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(176,100), (183,101), (185,100)]
    .dw 0x20FFFFFF
    .dw 0x006400B0
    .dw 0x006500B7
    .dw 0x006400B9
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(176,100), (185,100), (169,101)]
    .dw 0x20FFFFFF
    .dw 0x006400B0
    .dw 0x006400B9
    .dw 0x006500A9
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(135,89), (125,88), (128,86)]
    .dw 0x20403020
    .dw 0x00590087
    .dw 0x0058007D
    .dw 0x00560080
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(135,89), (128,86), (133,86)]
    .dw 0x20403020
    .dw 0x00590087
    .dw 0x00560080
    .dw 0x00560085
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(135,89), (133,86), (141,88)]
    .dw 0x20403020
    .dw 0x00590087
    .dw 0x00560085
    .dw 0x0058008D
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(135,89), (141,88), (150,90)]
    .dw 0x20403020
    .dw 0x00590087
    .dw 0x0058008D
    .dw 0x005A0096
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(135,89), (150,90), (151,95)]
    .dw 0x20403020
    .dw 0x00590087
    .dw 0x005A0096
    .dw 0x005F0097
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(135,89), (151,95), (141,91)]
    .dw 0x20403020
    .dw 0x00590087
    .dw 0x005F0097
    .dw 0x005B008D
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(135,89), (141,91), (134,89)]
    .dw 0x20403020
    .dw 0x00590087
    .dw 0x005B008D
    .dw 0x00590086
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(135,89), (129,89), (127,90)]
    .dw 0x20403020
    .dw 0x00590087
    .dw 0x00590081
    .dw 0x005A007F
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(135,89), (127,90), (125,88)]
    .dw 0x20403020
    .dw 0x00590087
    .dw 0x005A007F
    .dw 0x0058007D
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(181,91), (192,92), (189,90)]
    .dw 0x20403020
    .dw 0x005B00B5
    .dw 0x005C00C0
    .dw 0x005A00BD
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(181,91), (189,90), (185,89)]
    .dw 0x20403020
    .dw 0x005B00B5
    .dw 0x005A00BD
    .dw 0x005900B9
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(181,91), (185,89), (178,89)]
    .dw 0x20403020
    .dw 0x005B00B5
    .dw 0x005900B9
    .dw 0x005900B2
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(181,91), (178,89), (169,90)]
    .dw 0x20403020
    .dw 0x005B00B5
    .dw 0x005900B2
    .dw 0x005A00A9
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(181,91), (169,90), (168,95)]
    .dw 0x20403020
    .dw 0x005B00B5
    .dw 0x005A00A9
    .dw 0x005F00A8
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(181,91), (168,95), (177,92)]
    .dw 0x20403020
    .dw 0x005B00B5
    .dw 0x005F00A8
    .dw 0x005C00B1
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(181,91), (177,92), (183,92)]
    .dw 0x20403020
    .dw 0x005B00B5
    .dw 0x005C00B1
    .dw 0x005C00B7
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(181,91), (183,92), (188,92)]
    .dw 0x20403020
    .dw 0x005B00B5
    .dw 0x005C00B7
    .dw 0x005C00BC
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(181,91), (188,92), (190,94)]
    .dw 0x20403020
    .dw 0x005B00B5
    .dw 0x005C00BC
    .dw 0x005E00BE
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(181,91), (190,94), (192,92)]
    .dw 0x20403020
    .dw 0x005B00B5
    .dw 0x005E00BE
    .dw 0x005C00C0
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(159,124), (159,127), (158,128)]
    .dw 0x207799DD
    .dw 0x007C009F
    .dw 0x007F009F
    .dw 0x0080009E
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(159,124), (158,128), (146,123)]
    .dw 0x207799DD
    .dw 0x007C009F
    .dw 0x0080009E
    .dw 0x007B0092
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(159,124), (146,123), (170,124)]
    .dw 0x207799DD
    .dw 0x007C009F
    .dw 0x007B0092
    .dw 0x007C00AA
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(159,124), (170,124), (160,100)]
    .dw 0x207799DD
    .dw 0x007C009F
    .dw 0x007C00AA
    .dw 0x006400A0
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(159,124), (160,100), (159,105)]
    .dw 0x207799DD
    .dw 0x007C009F
    .dw 0x006400A0
    .dw 0x0069009F
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(159,124), (159,105), (159,109)]
    .dw 0x207799DD
    .dw 0x007C009F
    .dw 0x0069009F
    .dw 0x006D009F
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(159,124), (159,109), (159,114)]
    .dw 0x207799DD
    .dw 0x007C009F
    .dw 0x006D009F
    .dw 0x0072009F
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(159,124), (159,114), (159,118)]
    .dw 0x207799DD
    .dw 0x007C009F
    .dw 0x0072009F
    .dw 0x0076009F
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(159,124), (159,118), (159,124)]
    .dw 0x207799DD
    .dw 0x007C009F
    .dw 0x0076009F
    .dw 0x007C009F
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(159,124), (159,124), (158,128)]
    .dw 0x207799DD
    .dw 0x007C009F
    .dw 0x007C009F
    .dw 0x0080009E
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(159,124), (158,128), (158,128)]
    .dw 0x207799DD
    .dw 0x007C009F
    .dw 0x0080009E
    .dw 0x0080009E
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(157,133), (138,129), (139,134)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x0081008A
    .dw 0x0086008B
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(157,133), (139,134), (141,139)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x0086008B
    .dw 0x008B008D
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(157,133), (141,139), (145,144)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x008B008D
    .dw 0x00900091
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(157,133), (145,144), (150,147)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x00900091
    .dw 0x00930096
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(157,133), (150,147), (155,148)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x00930096
    .dw 0x0094009B
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(157,133), (155,148), (161,147)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x0094009B
    .dw 0x009300A1
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(157,133), (161,147), (166,145)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x009300A1
    .dw 0x009100A6
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(157,133), (166,145), (170,141)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x009100A6
    .dw 0x008D00AA
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(157,133), (170,141), (173,136)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x008D00AA
    .dw 0x008800AD
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(157,133), (173,136), (175,131)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x008800AD
    .dw 0x008300AF
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(157,133), (175,131), (174,131)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x008300AF
    .dw 0x008300AE
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(157,133), (174,131), (171,130)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x008300AE
    .dw 0x008200AB
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(157,133), (171,130), (168,130)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x008200AB
    .dw 0x008200A8
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(157,133), (168,130), (163,130)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x008200A8
    .dw 0x008200A3
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(157,133), (163,130), (158,130)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x008200A3
    .dw 0x0082009E
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(157,133), (158,130), (152,129)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x0082009E
    .dw 0x00810098
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(157,133), (152,129), (147,129)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x00810098
    .dw 0x00810093
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(157,133), (147,129), (143,128)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x00810093
    .dw 0x0080008F
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(157,133), (143,128), (140,128)]
    .dw 0x200000FF
    .dw 0x0085009D
    .dw 0x0080008F
    .dw 0x0080008C
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 5: rec5 (95 poligonos) ---
Frame5_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(162,118), (164,76), (175,77)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x004C00A4
    .dw 0x004D00AF
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(162,118), (175,77), (184,78)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x004D00AF
    .dw 0x004E00B8
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(162,118), (184,78), (191,80)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x004E00B8
    .dw 0x005000BF
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(162,118), (191,80), (195,83)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x005000BF
    .dw 0x005300C3
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(162,118), (195,83), (196,87)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x005300C3
    .dw 0x005700C4
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(162,118), (196,87), (196,92)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x005700C4
    .dw 0x005C00C4
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(162,118), (196,92), (194,99)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x005C00C4
    .dw 0x006300C2
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(162,118), (194,99), (193,105)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x006300C2
    .dw 0x006900C1
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(162,118), (193,105), (192,112)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x006900C1
    .dw 0x007000C0
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(162,118), (192,112), (190,119)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x007000C0
    .dw 0x007700BE
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(162,118), (190,119), (188,128)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x007700BE
    .dw 0x008000BC
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(162,118), (188,128), (185,136)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x008000BC
    .dw 0x008800B9
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(162,118), (185,136), (182,142)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x008800B9
    .dw 0x008E00B6
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(162,118), (182,142), (177,148)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x008E00B6
    .dw 0x009400B1
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(162,118), (177,148), (174,153)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x009400B1
    .dw 0x009900AE
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(162,118), (174,153), (170,158)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x009900AE
    .dw 0x009E00AA
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(162,118), (170,158), (165,161)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x009E00AA
    .dw 0x00A100A5
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(162,118), (165,161), (158,162)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x00A100A5
    .dw 0x00A2009E
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(162,118), (158,162), (151,161)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x00A2009E
    .dw 0x00A10097
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(162,118), (151,161), (146,157)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x00A10097
    .dw 0x009D0092
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(162,118), (146,157), (141,153)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x009D0092
    .dw 0x0099008D
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(162,118), (141,153), (137,148)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x0099008D
    .dw 0x00940089
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(162,118), (137,148), (132,142)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x00940089
    .dw 0x008E0084
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(162,118), (132,142), (128,135)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x008E0084
    .dw 0x00870080
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(162,118), (128,135), (125,127)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x00870080
    .dw 0x007F007D
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(162,118), (125,127), (123,118)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x007F007D
    .dw 0x0076007B
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(162,118), (123,118), (122,110)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x0076007B
    .dw 0x006E007A
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(162,118), (122,110), (122,102)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x006E007A
    .dw 0x0066007A
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(162,118), (122,102), (122,96)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x0066007A
    .dw 0x0060007A
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(162,118), (122,96), (123,89)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x0060007A
    .dw 0x0059007B
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(162,118), (123,89), (125,84)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x0059007B
    .dw 0x0054007D
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(162,118), (125,84), (128,80)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x0054007D
    .dw 0x00500080
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(162,118), (128,80), (133,77)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x00500080
    .dw 0x004D0085
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(162,118), (133,77), (142,76)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x004D0085
    .dw 0x004C008E
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(162,118), (142,76), (152,75)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x004C008E
    .dw 0x004B0098
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(162,118), (152,75), (164,76)]
    .dw 0x2099CCFF
    .dw 0x007600A2
    .dw 0x004B0098
    .dw 0x004C00A4
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(142,102), (133,100), (135,101)]
    .dw 0x20FFFFFF
    .dw 0x0066008E
    .dw 0x00640085
    .dw 0x00650087
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(142,102), (135,101), (137,102)]
    .dw 0x20FFFFFF
    .dw 0x0066008E
    .dw 0x00650087
    .dw 0x00660089
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(142,102), (140,102), (143,103)]
    .dw 0x20FFFFFF
    .dw 0x0066008E
    .dw 0x0066008C
    .dw 0x0067008F
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(142,102), (143,103), (146,103)]
    .dw 0x20FFFFFF
    .dw 0x0066008E
    .dw 0x0067008F
    .dw 0x00670092
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(142,102), (146,103), (149,102)]
    .dw 0x20FFFFFF
    .dw 0x0066008E
    .dw 0x00670092
    .dw 0x00660095
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(142,102), (149,102), (150,103)]
    .dw 0x20FFFFFF
    .dw 0x0066008E
    .dw 0x00660095
    .dw 0x00670096
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(142,102), (151,103), (133,100)]
    .dw 0x20FFFFFF
    .dw 0x0066008E
    .dw 0x00670097
    .dw 0x00640085
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(179,104), (176,104), (179,105)]
    .dw 0x20FFFFFF
    .dw 0x006800B3
    .dw 0x006800B0
    .dw 0x006900B3
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(179,104), (179,105), (182,105)]
    .dw 0x20FFFFFF
    .dw 0x006800B3
    .dw 0x006900B3
    .dw 0x006900B6
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(179,104), (182,105), (185,104)]
    .dw 0x20FFFFFF
    .dw 0x006800B3
    .dw 0x006900B6
    .dw 0x006800B9
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(138,93), (127,91), (130,90)]
    .dw 0x20403020
    .dw 0x005D008A
    .dw 0x005B007F
    .dw 0x005A0082
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(138,93), (130,90), (135,90)]
    .dw 0x20403020
    .dw 0x005D008A
    .dw 0x005A0082
    .dw 0x005A0087
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(138,93), (135,90), (143,92)]
    .dw 0x20403020
    .dw 0x005D008A
    .dw 0x005A0087
    .dw 0x005C008F
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(138,93), (143,92), (152,95)]
    .dw 0x20403020
    .dw 0x005D008A
    .dw 0x005C008F
    .dw 0x005F0098
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(138,93), (152,95), (154,99)]
    .dw 0x20403020
    .dw 0x005D008A
    .dw 0x005F0098
    .dw 0x0063009A
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(138,93), (154,99), (144,95)]
    .dw 0x20403020
    .dw 0x005D008A
    .dw 0x0063009A
    .dw 0x005F0090
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(138,93), (144,95), (136,93)]
    .dw 0x20403020
    .dw 0x005D008A
    .dw 0x005F0090
    .dw 0x005D0088
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(138,93), (132,93), (129,94)]
    .dw 0x20403020
    .dw 0x005D008A
    .dw 0x005D0084
    .dw 0x005E0081
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(138,93), (129,94), (127,91)]
    .dw 0x20403020
    .dw 0x005D008A
    .dw 0x005E0081
    .dw 0x005B007F
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(185,95), (194,95), (192,93)]
    .dw 0x20403020
    .dw 0x005F00B9
    .dw 0x005F00C2
    .dw 0x005D00C0
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(185,95), (192,93), (188,93)]
    .dw 0x20403020
    .dw 0x005F00B9
    .dw 0x005D00C0
    .dw 0x005D00BC
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(185,95), (188,93), (181,94)]
    .dw 0x20403020
    .dw 0x005F00B9
    .dw 0x005D00BC
    .dw 0x005E00B5
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(185,95), (181,94), (173,95)]
    .dw 0x20403020
    .dw 0x005F00B9
    .dw 0x005E00B5
    .dw 0x005F00AD
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(185,95), (173,95), (171,99)]
    .dw 0x20403020
    .dw 0x005F00B9
    .dw 0x005F00AD
    .dw 0x006300AB
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(185,95), (171,99), (180,96)]
    .dw 0x20403020
    .dw 0x005F00B9
    .dw 0x006300AB
    .dw 0x006000B4
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(185,95), (180,96), (187,96)]
    .dw 0x20403020
    .dw 0x005F00B9
    .dw 0x006000B4
    .dw 0x006000BB
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(185,95), (187,96), (191,96)]
    .dw 0x20403020
    .dw 0x005F00B9
    .dw 0x006000BB
    .dw 0x006000BF
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(185,95), (191,96), (193,97)]
    .dw 0x20403020
    .dw 0x005F00B9
    .dw 0x006000BF
    .dw 0x006100C1
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(185,95), (193,97), (194,95)]
    .dw 0x20403020
    .dw 0x005F00B9
    .dw 0x006100C1
    .dw 0x005F00C2
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(162,128), (162,131), (161,131)]
    .dw 0x207799DD
    .dw 0x008000A2
    .dw 0x008300A2
    .dw 0x008300A1
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(162,128), (161,131), (149,126)]
    .dw 0x207799DD
    .dw 0x008000A2
    .dw 0x008300A1
    .dw 0x007E0095
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(162,128), (149,126), (173,128)]
    .dw 0x207799DD
    .dw 0x008000A2
    .dw 0x007E0095
    .dw 0x008000AD
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(162,128), (173,128), (163,104)]
    .dw 0x207799DD
    .dw 0x008000A2
    .dw 0x008000AD
    .dw 0x006800A3
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(162,128), (163,104), (163,109)]
    .dw 0x207799DD
    .dw 0x008000A2
    .dw 0x006800A3
    .dw 0x006D00A3
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(162,128), (163,109), (163,114)]
    .dw 0x207799DD
    .dw 0x008000A2
    .dw 0x006D00A3
    .dw 0x007200A3
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(162,128), (163,114), (163,118)]
    .dw 0x207799DD
    .dw 0x008000A2
    .dw 0x007200A3
    .dw 0x007600A3
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(162,128), (163,118), (163,123)]
    .dw 0x207799DD
    .dw 0x008000A2
    .dw 0x007600A3
    .dw 0x007B00A3
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(162,128), (163,123), (162,128)]
    .dw 0x207799DD
    .dw 0x008000A2
    .dw 0x007B00A3
    .dw 0x008000A2
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(162,128), (162,128), (162,132)]
    .dw 0x207799DD
    .dw 0x008000A2
    .dw 0x008000A2
    .dw 0x008400A2
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(162,128), (162,132), (162,132)]
    .dw 0x207799DD
    .dw 0x008000A2
    .dw 0x008400A2
    .dw 0x008400A2
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(160,136), (140,131), (142,136)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x0083008C
    .dw 0x0088008E
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(160,136), (142,136), (144,141)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x0088008E
    .dw 0x008D0090
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(160,136), (144,141), (148,146)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x008D0090
    .dw 0x00920094
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(160,136), (148,146), (153,149)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x00920094
    .dw 0x00950099
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(160,136), (153,149), (158,150)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x00950099
    .dw 0x0096009E
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(160,136), (158,150), (164,149)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x0096009E
    .dw 0x009500A4
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(160,136), (164,149), (168,147)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x009500A4
    .dw 0x009300A8
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(160,136), (168,147), (172,142)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x009300A8
    .dw 0x008E00AC
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(160,136), (172,142), (175,137)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x008E00AC
    .dw 0x008900AF
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(160,136), (175,137), (178,133)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x008900AF
    .dw 0x008500B2
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(160,136), (178,133), (176,132)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x008500B2
    .dw 0x008400B0
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(160,136), (176,132), (173,132)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x008400B0
    .dw 0x008400AD
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(160,136), (173,132), (170,133)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x008400AD
    .dw 0x008500AA
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(160,136), (170,133), (165,133)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x008500AA
    .dw 0x008500A5
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(160,136), (165,133), (160,134)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x008500A5
    .dw 0x008600A0
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(160,136), (160,134), (155,133)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x008600A0
    .dw 0x0085009B
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(160,136), (155,133), (149,132)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x0085009B
    .dw 0x00840095
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(160,136), (149,132), (146,131)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x00840095
    .dw 0x00830092
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(160,136), (146,131), (143,131)]
    .dw 0x200000FF
    .dw 0x008800A0
    .dw 0x00830092
    .dw 0x0083008F
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 6: rec6 (100 poligonos) ---
Frame6_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(159,121), (162,73), (174,74)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x004900A2
    .dw 0x004A00AE
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(159,121), (174,74), (183,75)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x004A00AE
    .dw 0x004B00B7
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(159,121), (183,75), (191,77)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x004B00B7
    .dw 0x004D00BF
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(159,121), (191,77), (195,80)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x004D00BF
    .dw 0x005000C3
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(159,121), (195,80), (196,85)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x005000C3
    .dw 0x005500C4
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(159,121), (196,85), (196,91)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x005500C4
    .dw 0x005B00C4
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(159,121), (196,91), (195,98)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x005B00C4
    .dw 0x006200C3
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(159,121), (195,98), (193,105)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x006200C3
    .dw 0x006900C1
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(159,121), (193,105), (191,113)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x006900C1
    .dw 0x007100BF
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(159,121), (191,113), (188,121)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x007100BF
    .dw 0x007900BC
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(159,121), (188,121), (185,131)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x007900BC
    .dw 0x008300B9
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(159,121), (185,131), (181,139)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x008300B9
    .dw 0x008B00B5
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(159,121), (181,139), (177,147)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x008B00B5
    .dw 0x009300B1
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(159,121), (177,147), (173,153)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x009300B1
    .dw 0x009900AD
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(159,121), (173,153), (170,158)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x009900AD
    .dw 0x009E00AA
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(159,121), (170,158), (166,163)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x009E00AA
    .dw 0x00A300A6
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(159,121), (166,163), (161,166)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x00A300A6
    .dw 0x00A600A1
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(159,121), (161,166), (155,167)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x00A600A1
    .dw 0x00A7009B
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(159,121), (155,167), (148,166)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x00A7009B
    .dw 0x00A60094
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(159,121), (148,166), (143,163)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x00A60094
    .dw 0x00A3008F
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(159,121), (143,163), (139,158)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x00A3008F
    .dw 0x009E008B
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(159,121), (139,158), (135,153)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x009E008B
    .dw 0x00990087
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(159,121), (135,153), (131,146)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x00990087
    .dw 0x00920083
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(159,121), (131,146), (128,138)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x00920083
    .dw 0x008A0080
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(159,121), (128,138), (125,129)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x008A0080
    .dw 0x0081007D
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(159,121), (125,129), (122,119)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x0081007D
    .dw 0x0077007A
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(159,121), (122,119), (121,110)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x0077007A
    .dw 0x006E0079
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(159,121), (121,110), (120,102)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x006E0079
    .dw 0x00660078
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(159,121), (120,102), (120,94)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x00660078
    .dw 0x005E0078
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(159,121), (120,94), (121,87)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x005E0078
    .dw 0x00570079
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(159,121), (121,87), (123,82)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x00570079
    .dw 0x0052007B
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(159,121), (123,82), (126,77)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x0052007B
    .dw 0x004D007E
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(159,121), (126,77), (131,74)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x004D007E
    .dw 0x004A0083
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(159,121), (131,74), (140,73)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x004A0083
    .dw 0x0049008C
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(159,121), (140,73), (150,73)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x0049008C
    .dw 0x00490096
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(159,121), (150,73), (162,73)]
    .dw 0x2099CCFF
    .dw 0x0079009F
    .dw 0x00490096
    .dw 0x004900A2
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(142,104), (134,102), (135,103)]
    .dw 0x20FFFFFF
    .dw 0x0068008E
    .dw 0x00660086
    .dw 0x00670087
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(142,104), (135,103), (137,104)]
    .dw 0x20FFFFFF
    .dw 0x0068008E
    .dw 0x00670087
    .dw 0x00680089
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(142,104), (137,104), (139,105)]
    .dw 0x20FFFFFF
    .dw 0x0068008E
    .dw 0x00680089
    .dw 0x0069008B
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(142,104), (139,105), (142,105)]
    .dw 0x20FFFFFF
    .dw 0x0068008E
    .dw 0x0069008B
    .dw 0x0069008E
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(142,104), (142,105), (145,105)]
    .dw 0x20FFFFFF
    .dw 0x0068008E
    .dw 0x0069008E
    .dw 0x00690091
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(142,104), (145,105), (148,105)]
    .dw 0x20FFFFFF
    .dw 0x0068008E
    .dw 0x00690091
    .dw 0x00690094
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(142,104), (150,105), (134,102)]
    .dw 0x20FFFFFF
    .dw 0x0068008E
    .dw 0x00690096
    .dw 0x00660086
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(176,105), (169,105), (171,106)]
    .dw 0x20FFFFFF
    .dw 0x006900B0
    .dw 0x006900A9
    .dw 0x006A00AB
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(176,105), (171,106), (173,106)]
    .dw 0x20FFFFFF
    .dw 0x006900B0
    .dw 0x006A00AB
    .dw 0x006A00AD
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(176,105), (173,106), (176,107)]
    .dw 0x20FFFFFF
    .dw 0x006900B0
    .dw 0x006A00AD
    .dw 0x006B00B0
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(176,105), (176,107), (179,107)]
    .dw 0x20FFFFFF
    .dw 0x006900B0
    .dw 0x006B00B0
    .dw 0x006B00B3
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(176,105), (179,107), (181,106)]
    .dw 0x20FFFFFF
    .dw 0x006900B0
    .dw 0x006B00B3
    .dw 0x006A00B5
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(176,105), (181,106), (183,105)]
    .dw 0x20FFFFFF
    .dw 0x006900B0
    .dw 0x006A00B5
    .dw 0x006900B7
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(176,105), (183,105), (184,104)]
    .dw 0x20FFFFFF
    .dw 0x006900B0
    .dw 0x006900B7
    .dw 0x006800B8
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(176,105), (184,104), (169,105)]
    .dw 0x20FFFFFF
    .dw 0x006900B0
    .dw 0x006800B8
    .dw 0x006900A9
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(136,91), (126,91), (129,89)]
    .dw 0x20403020
    .dw 0x005B0088
    .dw 0x005B007E
    .dw 0x00590081
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(136,91), (129,89), (134,88)]
    .dw 0x20403020
    .dw 0x005B0088
    .dw 0x00590081
    .dw 0x00580086
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(136,91), (134,88), (141,90)]
    .dw 0x20403020
    .dw 0x005B0088
    .dw 0x00580086
    .dw 0x005A008D
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(136,91), (141,90), (150,92)]
    .dw 0x20403020
    .dw 0x005B0088
    .dw 0x005A008D
    .dw 0x005C0096
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(136,91), (150,92), (151,97)]
    .dw 0x20403020
    .dw 0x005B0088
    .dw 0x005C0096
    .dw 0x00610097
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(136,91), (141,93), (135,92)]
    .dw 0x20403020
    .dw 0x005B0088
    .dw 0x005D008D
    .dw 0x005C0087
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(136,91), (135,92), (130,92)]
    .dw 0x20403020
    .dw 0x005B0088
    .dw 0x005C0087
    .dw 0x005C0082
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(136,91), (130,92), (128,94)]
    .dw 0x20403020
    .dw 0x005B0088
    .dw 0x005C0082
    .dw 0x005E0080
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(136,91), (128,94), (126,91)]
    .dw 0x20403020
    .dw 0x005B0088
    .dw 0x005E0080
    .dw 0x005B007E
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(183,93), (193,94), (191,91)]
    .dw 0x20403020
    .dw 0x005D00B7
    .dw 0x005E00C1
    .dw 0x005B00BF
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(183,93), (191,91), (186,90)]
    .dw 0x20403020
    .dw 0x005D00B7
    .dw 0x005B00BF
    .dw 0x005A00BA
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(183,93), (186,90), (179,91)]
    .dw 0x20403020
    .dw 0x005D00B7
    .dw 0x005A00BA
    .dw 0x005B00B3
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(183,93), (179,91), (170,92)]
    .dw 0x20403020
    .dw 0x005D00B7
    .dw 0x005B00B3
    .dw 0x005C00AA
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(183,93), (170,92), (169,97)]
    .dw 0x20403020
    .dw 0x005D00B7
    .dw 0x005C00AA
    .dw 0x006100A9
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(183,93), (169,97), (178,94)]
    .dw 0x20403020
    .dw 0x005D00B7
    .dw 0x006100A9
    .dw 0x005E00B2
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(183,93), (178,94), (185,94)]
    .dw 0x20403020
    .dw 0x005D00B7
    .dw 0x005E00B2
    .dw 0x005E00B9
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(183,93), (185,94), (189,94)]
    .dw 0x20403020
    .dw 0x005D00B7
    .dw 0x005E00B9
    .dw 0x005E00BD
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(183,93), (189,94), (191,96)]
    .dw 0x20403020
    .dw 0x005D00B7
    .dw 0x005E00BD
    .dw 0x006000BF
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(183,93), (191,96), (193,94)]
    .dw 0x20403020
    .dw 0x005D00B7
    .dw 0x006000BF
    .dw 0x005E00C1
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(159,133), (159,136), (158,138)]
    .dw 0x207799DD
    .dw 0x0085009F
    .dw 0x0088009F
    .dw 0x008A009E
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(159,133), (158,138), (149,134)]
    .dw 0x207799DD
    .dw 0x0085009F
    .dw 0x008A009E
    .dw 0x00860095
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(159,133), (149,134), (167,135)]
    .dw 0x207799DD
    .dw 0x0085009F
    .dw 0x00860095
    .dw 0x008700A7
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(159,133), (167,135), (160,104)]
    .dw 0x207799DD
    .dw 0x0085009F
    .dw 0x008700A7
    .dw 0x006800A0
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(159,133), (160,104), (160,111)]
    .dw 0x207799DD
    .dw 0x0085009F
    .dw 0x006800A0
    .dw 0x006F00A0
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(159,133), (160,111), (160,117)]
    .dw 0x207799DD
    .dw 0x0085009F
    .dw 0x006F00A0
    .dw 0x007500A0
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(159,133), (160,117), (160,122)]
    .dw 0x207799DD
    .dw 0x0085009F
    .dw 0x007500A0
    .dw 0x007A00A0
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(159,133), (160,122), (160,127)]
    .dw 0x207799DD
    .dw 0x0085009F
    .dw 0x007A00A0
    .dw 0x007F00A0
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(159,133), (160,127), (159,133)]
    .dw 0x207799DD
    .dw 0x0085009F
    .dw 0x007F00A0
    .dw 0x0085009F
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(159,133), (159,133), (159,137)]
    .dw 0x207799DD
    .dw 0x0085009F
    .dw 0x0085009F
    .dw 0x0089009F
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(159,133), (159,137), (159,137)]
    .dw 0x207799DD
    .dw 0x0085009F
    .dw 0x0089009F
    .dw 0x0089009F
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(158,146), (147,146), (148,147)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x00920093
    .dw 0x00930094
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(158,146), (148,147), (149,148)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x00930094
    .dw 0x00940095
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(158,146), (149,148), (152,149)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x00940095
    .dw 0x00950098
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(158,146), (152,149), (155,151)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x00950098
    .dw 0x0097009B
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(158,146), (155,151), (158,151)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x0097009B
    .dw 0x0097009E
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(158,146), (158,151), (161,151)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x0097009E
    .dw 0x009700A1
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(158,146), (161,151), (163,150)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x009700A1
    .dw 0x009600A3
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(158,146), (163,150), (165,149)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x009600A3
    .dw 0x009500A5
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(158,146), (165,149), (166,148)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x009500A5
    .dw 0x009400A6
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(158,146), (166,148), (167,146)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x009400A6
    .dw 0x009200A7
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(158,146), (167,146), (166,145)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x009200A7
    .dw 0x009100A6
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(158,146), (166,145), (165,144)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x009100A6
    .dw 0x009000A5
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(158,146), (165,144), (164,144)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x009000A5
    .dw 0x009000A4
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(158,146), (164,144), (161,143)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x009000A4
    .dw 0x008F00A1
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(158,146), (161,143), (158,143)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x008F00A1
    .dw 0x008F009E
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(158,146), (158,143), (155,142)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x008F009E
    .dw 0x008E009B
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(158,146), (155,142), (151,143)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x008E009B
    .dw 0x008F0097
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(158,146), (151,143), (149,144)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x008F0097
    .dw 0x00900095
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(158,146), (149,144), (148,145)]
    .dw 0x200000FF
    .dw 0x0092009E
    .dw 0x00900095
    .dw 0x00910094
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 7: rec7 (104 poligonos) ---
Frame7_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(154,115), (156,70), (168,71)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x0046009C
    .dw 0x004700A8
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(154,115), (168,71), (177,72)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x004700A8
    .dw 0x004800B1
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(154,115), (177,72), (185,75)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x004800B1
    .dw 0x004B00B9
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(154,115), (185,75), (190,79)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x004B00B9
    .dw 0x004F00BE
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(154,115), (190,79), (192,85)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x004F00BE
    .dw 0x005500C0
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(154,115), (192,85), (193,91)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x005500C0
    .dw 0x005B00C1
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(154,115), (193,91), (192,99)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x005B00C1
    .dw 0x006300C0
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(154,115), (192,99), (191,107)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x006300C0
    .dw 0x006B00BF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(154,115), (191,107), (190,115)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x006B00BF
    .dw 0x007300BE
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(154,115), (190,115), (188,123)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x007300BE
    .dw 0x007B00BC
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(154,115), (188,123), (185,132)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x007B00BC
    .dw 0x008400B9
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(154,115), (185,132), (181,140)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x008400B9
    .dw 0x008C00B5
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(154,115), (181,140), (177,146)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x008C00B5
    .dw 0x009200B1
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(154,115), (177,146), (172,152)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x009200B1
    .dw 0x009800AC
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(154,115), (172,152), (168,156)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x009800AC
    .dw 0x009C00A8
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(154,115), (168,156), (164,160)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x009C00A8
    .dw 0x00A000A4
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(154,115), (164,160), (159,163)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x00A000A4
    .dw 0x00A3009F
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(154,115), (159,163), (153,164)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x00A3009F
    .dw 0x00A40099
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(154,115), (153,164), (146,163)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x00A40099
    .dw 0x00A30092
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(154,115), (146,163), (141,160)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x00A30092
    .dw 0x00A0008D
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(154,115), (141,160), (138,156)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x00A0008D
    .dw 0x009C008A
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(154,115), (138,156), (134,151)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x009C008A
    .dw 0x00970086
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(154,115), (134,151), (130,145)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x00970086
    .dw 0x00910082
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(154,115), (130,145), (126,138)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x00910082
    .dw 0x008A007E
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(154,115), (126,138), (123,131)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x008A007E
    .dw 0x0083007B
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(154,115), (123,131), (121,121)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x0083007B
    .dw 0x00790079
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(154,115), (121,121), (119,113)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x00790079
    .dw 0x00710077
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(154,115), (119,113), (119,105)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x00710077
    .dw 0x00690077
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(154,115), (119,105), (118,98)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x00690077
    .dw 0x00620076
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(154,115), (118,98), (119,90)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x00620076
    .dw 0x005A0077
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(154,115), (119,90), (120,84)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x005A0077
    .dw 0x00540078
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(154,115), (120,84), (123,78)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x00540078
    .dw 0x004E007B
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(154,115), (123,78), (127,74)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x004E007B
    .dw 0x004A007F
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(154,115), (127,74), (135,71)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x004A007F
    .dw 0x00470087
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(154,115), (135,71), (145,70)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x00470087
    .dw 0x00460091
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(154,115), (145,70), (156,70)]
    .dw 0x2099CCFF
    .dw 0x0073009A
    .dw 0x00460091
    .dw 0x0046009C
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(136,103), (128,100), (129,102)]
    .dw 0x20FFFFFF
    .dw 0x00670088
    .dw 0x00640080
    .dw 0x00660081
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(136,103), (129,102), (131,103)]
    .dw 0x20FFFFFF
    .dw 0x00670088
    .dw 0x00660081
    .dw 0x00670083
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(136,103), (131,103), (133,104)]
    .dw 0x20FFFFFF
    .dw 0x00670088
    .dw 0x00670083
    .dw 0x00680085
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(136,103), (133,104), (136,104)]
    .dw 0x20FFFFFF
    .dw 0x00670088
    .dw 0x00680085
    .dw 0x00680088
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(136,103), (136,104), (139,104)]
    .dw 0x20FFFFFF
    .dw 0x00670088
    .dw 0x00680088
    .dw 0x0068008B
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(136,103), (139,104), (142,104)]
    .dw 0x20FFFFFF
    .dw 0x00670088
    .dw 0x0068008B
    .dw 0x0068008E
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(136,103), (142,104), (144,104)]
    .dw 0x20FFFFFF
    .dw 0x00670088
    .dw 0x0068008E
    .dw 0x00680090
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(136,103), (144,104), (145,103)]
    .dw 0x20FFFFFF
    .dw 0x00670088
    .dw 0x00680090
    .dw 0x00670091
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(136,103), (145,103), (128,100)]
    .dw 0x20FFFFFF
    .dw 0x00670088
    .dw 0x00670091
    .dw 0x00640080
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(173,104), (165,104), (166,105)]
    .dw 0x20FFFFFF
    .dw 0x006800AD
    .dw 0x006800A5
    .dw 0x006900A6
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(173,104), (166,105), (168,105)]
    .dw 0x20FFFFFF
    .dw 0x006800AD
    .dw 0x006900A6
    .dw 0x006900A8
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(173,104), (168,105), (170,106)]
    .dw 0x20FFFFFF
    .dw 0x006800AD
    .dw 0x006900A8
    .dw 0x006A00AA
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(173,104), (170,106), (173,106)]
    .dw 0x20FFFFFF
    .dw 0x006800AD
    .dw 0x006A00AA
    .dw 0x006A00AD
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(173,104), (173,106), (177,105)]
    .dw 0x20FFFFFF
    .dw 0x006800AD
    .dw 0x006A00AD
    .dw 0x006900B1
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(173,104), (177,105), (179,105)]
    .dw 0x20FFFFFF
    .dw 0x006800AD
    .dw 0x006900B1
    .dw 0x006900B3
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(173,104), (179,105), (180,104)]
    .dw 0x20FFFFFF
    .dw 0x006800AD
    .dw 0x006900B3
    .dw 0x006800B4
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(173,104), (180,104), (181,102)]
    .dw 0x20FFFFFF
    .dw 0x006800AD
    .dw 0x006800B4
    .dw 0x006600B5
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(173,104), (181,102), (165,104)]
    .dw 0x20FFFFFF
    .dw 0x006800AD
    .dw 0x006600B5
    .dw 0x006800A5
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(132,88), (122,89), (125,86)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x0059007A
    .dw 0x0056007D
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(132,88), (125,86), (129,85)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x0056007D
    .dw 0x00550081
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(132,88), (129,85), (136,87)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x00550081
    .dw 0x00570088
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(132,88), (136,87), (145,88)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x00570088
    .dw 0x00580091
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(132,88), (145,88), (146,93)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x00580091
    .dw 0x005D0092
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(132,88), (146,93), (137,90)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x005D0092
    .dw 0x005A0089
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(132,88), (137,90), (130,88)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x005A0089
    .dw 0x00580082
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(132,88), (130,88), (126,89)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x00580082
    .dw 0x0059007E
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(132,88), (126,89), (124,91)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x0059007E
    .dw 0x005B007C
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(132,88), (124,91), (122,89)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x005B007C
    .dw 0x0059007A
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(178,88), (189,89), (187,86)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005900BD
    .dw 0x005600BB
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(178,88), (187,86), (182,85)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005600BB
    .dw 0x005500B6
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(178,88), (182,85), (175,86)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005500B6
    .dw 0x005600AF
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(178,88), (175,86), (165,87)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005600AF
    .dw 0x005700A5
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(178,88), (165,87), (164,93)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005700A5
    .dw 0x005D00A4
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(178,88), (164,93), (174,89)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005D00A4
    .dw 0x005900AE
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(178,88), (174,89), (181,89)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005900AE
    .dw 0x005900B5
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(178,88), (181,89), (185,89)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005900B5
    .dw 0x005900B9
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(178,88), (185,89), (187,92)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005900B9
    .dw 0x005C00BB
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(178,88), (187,92), (189,89)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005C00BB
    .dw 0x005900BD
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(154,126), (154,129), (153,131)]
    .dw 0x207799DD
    .dw 0x007E009A
    .dw 0x0081009A
    .dw 0x00830099
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(154,126), (153,131), (142,127)]
    .dw 0x207799DD
    .dw 0x007E009A
    .dw 0x00830099
    .dw 0x007F008E
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(154,126), (142,127), (165,128)]
    .dw 0x207799DD
    .dw 0x007E009A
    .dw 0x007F008E
    .dw 0x008000A5
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(154,126), (165,128), (155,100)]
    .dw 0x207799DD
    .dw 0x007E009A
    .dw 0x008000A5
    .dw 0x0064009B
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(154,126), (155,100), (155,106)]
    .dw 0x207799DD
    .dw 0x007E009A
    .dw 0x0064009B
    .dw 0x006A009B
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(154,126), (155,106), (154,111)]
    .dw 0x207799DD
    .dw 0x007E009A
    .dw 0x006A009B
    .dw 0x006F009A
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(154,126), (154,111), (154,115)]
    .dw 0x207799DD
    .dw 0x007E009A
    .dw 0x006F009A
    .dw 0x0073009A
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(154,126), (154,115), (154,120)]
    .dw 0x207799DD
    .dw 0x007E009A
    .dw 0x0073009A
    .dw 0x0078009A
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(154,126), (154,120), (154,126)]
    .dw 0x207799DD
    .dw 0x007E009A
    .dw 0x0078009A
    .dw 0x007E009A
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(154,126), (154,126), (153,131)]
    .dw 0x207799DD
    .dw 0x007E009A
    .dw 0x007E009A
    .dw 0x00830099
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(154,126), (153,131), (153,131)]
    .dw 0x207799DD
    .dw 0x007E009A
    .dw 0x00830099
    .dw 0x00830099
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(153,140), (136,136), (137,141)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x00880088
    .dw 0x008D0089
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(153,140), (137,141), (139,146)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x008D0089
    .dw 0x0092008B
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(153,140), (139,146), (142,150)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x0092008B
    .dw 0x0096008E
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(153,140), (142,150), (146,154)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x0096008E
    .dw 0x009A0092
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(153,140), (146,154), (152,155)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x009A0092
    .dw 0x009B0098
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(153,140), (152,155), (158,154)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x009B0098
    .dw 0x009A009E
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(153,140), (158,154), (163,151)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x009A009E
    .dw 0x009700A3
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(153,140), (163,151), (166,147)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x009700A3
    .dw 0x009300A6
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(153,140), (166,147), (169,142)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x009300A6
    .dw 0x008E00A9
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(153,140), (169,142), (170,138)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x008E00A9
    .dw 0x008A00AA
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(153,140), (170,138), (169,138)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x008A00AA
    .dw 0x008A00A9
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(153,140), (169,138), (166,137)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x008A00A9
    .dw 0x008900A6
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(153,140), (166,137), (163,137)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x008900A6
    .dw 0x008900A3
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(153,140), (163,137), (158,136)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x008900A3
    .dw 0x0088009E
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(153,140), (158,136), (153,137)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x0088009E
    .dw 0x00890099
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(153,140), (153,137), (148,136)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x00890099
    .dw 0x00880094
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(153,140), (148,136), (143,136)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x00880094
    .dw 0x0088008F
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(153,140), (143,136), (140,136)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x0088008F
    .dw 0x0088008C
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(153,140), (140,136), (138,136)]
    .dw 0x200000FF
    .dw 0x008C0099
    .dw 0x0088008C
    .dw 0x0088008A
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 8: rec8 (101 poligonos) ---
Frame8_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(153,116), (156,73), (167,73)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x0049009C
    .dw 0x004900A7
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(153,116), (167,73), (177,74)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x004900A7
    .dw 0x004A00B1
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(153,116), (177,74), (185,77)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x004A00B1
    .dw 0x004D00B9
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(153,116), (185,77), (189,80)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x004D00B9
    .dw 0x005000BD
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(153,116), (189,80), (192,85)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x005000BD
    .dw 0x005500C0
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(153,116), (192,85), (192,90)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x005500C0
    .dw 0x005A00C0
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(153,116), (192,90), (192,97)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x005A00C0
    .dw 0x006100C0
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(153,116), (192,97), (191,104)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x006100C0
    .dw 0x006800BF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(153,116), (191,104), (190,111)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x006800BF
    .dw 0x006F00BE
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(153,116), (190,111), (189,119)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x006F00BE
    .dw 0x007700BD
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(153,116), (189,119), (186,128)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x007700BD
    .dw 0x008000BA
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(153,116), (186,128), (182,136)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x008000BA
    .dw 0x008800B6
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(153,116), (182,136), (178,143)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x008800B6
    .dw 0x008F00B2
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(153,116), (178,143), (174,149)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x008F00B2
    .dw 0x009500AE
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(153,116), (174,149), (169,154)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x009500AE
    .dw 0x009A00A9
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(153,116), (169,154), (165,159)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x009A00A9
    .dw 0x009F00A5
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(153,116), (165,159), (159,162)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x009F00A5
    .dw 0x00A2009F
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(153,116), (159,162), (152,163)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x00A2009F
    .dw 0x00A30098
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(153,116), (152,163), (145,161)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x00A30098
    .dw 0x00A10091
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(153,116), (145,161), (140,158)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x00A10091
    .dw 0x009E008C
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(153,116), (140,158), (136,153)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x009E008C
    .dw 0x00990088
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(153,116), (136,153), (133,148)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x00990088
    .dw 0x00940085
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(153,116), (133,148), (128,141)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x00940085
    .dw 0x008D0080
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(153,116), (128,141), (125,134)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x008D0080
    .dw 0x0086007D
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(153,116), (125,134), (122,126)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x0086007D
    .dw 0x007E007A
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(153,116), (122,126), (120,117)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x007E007A
    .dw 0x00750078
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(153,116), (120,117), (119,109)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x00750078
    .dw 0x006D0077
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(153,116), (119,109), (119,101)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x006D0077
    .dw 0x00650077
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(153,116), (119,101), (119,94)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x00650077
    .dw 0x005E0077
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(153,116), (119,94), (119,88)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x005E0077
    .dw 0x00580077
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(153,116), (119,88), (120,83)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x00580077
    .dw 0x00530078
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(153,116), (120,83), (123,78)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x00530078
    .dw 0x004E007B
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(153,116), (123,78), (127,75)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x004E007B
    .dw 0x004B007F
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(153,116), (127,75), (135,73)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x004B007F
    .dw 0x00490087
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(153,116), (135,73), (144,73)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x00490087
    .dw 0x00490090
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(153,116), (144,73), (156,73)]
    .dw 0x2099CCFF
    .dw 0x00740099
    .dw 0x00490090
    .dw 0x0049009C
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(137,101), (129,99), (130,100)]
    .dw 0x20FFFFFF
    .dw 0x00650089
    .dw 0x00630081
    .dw 0x00640082
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(137,101), (130,100), (132,101)]
    .dw 0x20FFFFFF
    .dw 0x00650089
    .dw 0x00640082
    .dw 0x00650084
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(137,101), (132,101), (134,102)]
    .dw 0x20FFFFFF
    .dw 0x00650089
    .dw 0x00650084
    .dw 0x00660086
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(137,101), (134,102), (137,102)]
    .dw 0x20FFFFFF
    .dw 0x00650089
    .dw 0x00660086
    .dw 0x00660089
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(137,101), (137,102), (140,102)]
    .dw 0x20FFFFFF
    .dw 0x00650089
    .dw 0x00660089
    .dw 0x0066008C
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(137,101), (140,102), (142,102)]
    .dw 0x20FFFFFF
    .dw 0x00650089
    .dw 0x0066008C
    .dw 0x0066008E
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(137,101), (142,102), (144,102)]
    .dw 0x20FFFFFF
    .dw 0x00650089
    .dw 0x0066008E
    .dw 0x00660090
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(137,101), (145,102), (129,99)]
    .dw 0x20FFFFFF
    .dw 0x00650089
    .dw 0x00660091
    .dw 0x00630081
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(172,102), (165,103), (167,103)]
    .dw 0x20FFFFFF
    .dw 0x006600AC
    .dw 0x006700A5
    .dw 0x006700A7
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(172,102), (167,103), (169,104)]
    .dw 0x20FFFFFF
    .dw 0x006600AC
    .dw 0x006700A7
    .dw 0x006800A9
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(172,102), (169,104), (172,104)]
    .dw 0x20FFFFFF
    .dw 0x006600AC
    .dw 0x006800A9
    .dw 0x006800AC
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(172,102), (172,104), (175,103)]
    .dw 0x20FFFFFF
    .dw 0x006600AC
    .dw 0x006800AC
    .dw 0x006700AF
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(172,102), (175,103), (177,103)]
    .dw 0x20FFFFFF
    .dw 0x006600AC
    .dw 0x006700AF
    .dw 0x006700B1
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(172,102), (177,103), (179,102)]
    .dw 0x20FFFFFF
    .dw 0x006600AC
    .dw 0x006700B1
    .dw 0x006600B3
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(172,102), (179,102), (180,101)]
    .dw 0x20FFFFFF
    .dw 0x006600AC
    .dw 0x006600B3
    .dw 0x006500B4
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(132,91), (122,91), (125,89)]
    .dw 0x20403020
    .dw 0x005B0084
    .dw 0x005B007A
    .dw 0x0059007D
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(132,91), (125,89), (129,89)]
    .dw 0x20403020
    .dw 0x005B0084
    .dw 0x0059007D
    .dw 0x00590081
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(132,91), (129,89), (136,90)]
    .dw 0x20403020
    .dw 0x005B0084
    .dw 0x00590081
    .dw 0x005A0088
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(132,91), (136,90), (145,93)]
    .dw 0x20403020
    .dw 0x005B0084
    .dw 0x005A0088
    .dw 0x005D0091
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(132,91), (145,93), (146,97)]
    .dw 0x20403020
    .dw 0x005B0084
    .dw 0x005D0091
    .dw 0x00610092
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(132,91), (146,97), (137,93)]
    .dw 0x20403020
    .dw 0x005B0084
    .dw 0x00610092
    .dw 0x005D0089
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(132,91), (137,93), (131,92)]
    .dw 0x20403020
    .dw 0x005B0084
    .dw 0x005D0089
    .dw 0x005C0083
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(132,91), (131,92), (126,91)]
    .dw 0x20403020
    .dw 0x005B0084
    .dw 0x005C0083
    .dw 0x005B007E
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(132,91), (126,91), (123,93)]
    .dw 0x20403020
    .dw 0x005B0084
    .dw 0x005B007E
    .dw 0x005D007B
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(132,91), (123,93), (122,91)]
    .dw 0x20403020
    .dw 0x005B0084
    .dw 0x005D007B
    .dw 0x005B007A
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(178,92), (189,92), (187,90)]
    .dw 0x20403020
    .dw 0x005C00B2
    .dw 0x005C00BD
    .dw 0x005A00BB
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(178,92), (187,90), (181,89)]
    .dw 0x20403020
    .dw 0x005C00B2
    .dw 0x005A00BB
    .dw 0x005900B5
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(178,92), (181,89), (174,91)]
    .dw 0x20403020
    .dw 0x005C00B2
    .dw 0x005900B5
    .dw 0x005B00AE
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(178,92), (174,91), (165,92)]
    .dw 0x20403020
    .dw 0x005C00B2
    .dw 0x005B00AE
    .dw 0x005C00A5
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(178,92), (165,92), (163,97)]
    .dw 0x20403020
    .dw 0x005C00B2
    .dw 0x005C00A5
    .dw 0x006100A3
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(178,92), (163,97), (173,94)]
    .dw 0x20403020
    .dw 0x005C00B2
    .dw 0x006100A3
    .dw 0x005E00AD
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(178,92), (173,94), (180,92)]
    .dw 0x20403020
    .dw 0x005C00B2
    .dw 0x005E00AD
    .dw 0x005C00B4
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(178,92), (180,92), (184,93)]
    .dw 0x20403020
    .dw 0x005C00B2
    .dw 0x005C00B4
    .dw 0x005D00B8
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(178,92), (184,93), (187,94)]
    .dw 0x20403020
    .dw 0x005C00B2
    .dw 0x005D00B8
    .dw 0x005E00BB
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(178,92), (187,94), (189,92)]
    .dw 0x20403020
    .dw 0x005C00B2
    .dw 0x005E00BB
    .dw 0x005C00BD
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(153,127), (153,130), (153,131)]
    .dw 0x207799DD
    .dw 0x007F0099
    .dw 0x00820099
    .dw 0x00830099
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(153,127), (153,131), (141,126)]
    .dw 0x207799DD
    .dw 0x007F0099
    .dw 0x00830099
    .dw 0x007E008D
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(153,127), (141,126), (165,127)]
    .dw 0x207799DD
    .dw 0x007F0099
    .dw 0x007E008D
    .dw 0x007F00A5
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(153,127), (165,127), (154,102)]
    .dw 0x207799DD
    .dw 0x007F0099
    .dw 0x007F00A5
    .dw 0x0066009A
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(153,127), (154,102), (154,107)]
    .dw 0x207799DD
    .dw 0x007F0099
    .dw 0x0066009A
    .dw 0x006B009A
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(153,127), (154,107), (154,112)]
    .dw 0x207799DD
    .dw 0x007F0099
    .dw 0x006B009A
    .dw 0x0070009A
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(153,127), (154,112), (154,116)]
    .dw 0x207799DD
    .dw 0x007F0099
    .dw 0x0070009A
    .dw 0x0074009A
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(153,127), (154,116), (153,121)]
    .dw 0x207799DD
    .dw 0x007F0099
    .dw 0x0074009A
    .dw 0x00790099
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(153,127), (153,121), (153,127)]
    .dw 0x207799DD
    .dw 0x007F0099
    .dw 0x00790099
    .dw 0x007F0099
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(153,127), (153,127), (153,131)]
    .dw 0x207799DD
    .dw 0x007F0099
    .dw 0x007F0099
    .dw 0x00830099
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(153,127), (153,131), (153,131)]
    .dw 0x207799DD
    .dw 0x007F0099
    .dw 0x00830099
    .dw 0x00830099
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(153,135), (135,130), (136,136)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x00820087
    .dw 0x00880088
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(153,135), (136,136), (138,141)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x00880088
    .dw 0x008D008A
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(153,135), (138,141), (141,147)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x008D008A
    .dw 0x0093008D
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(153,135), (141,147), (146,150)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x0093008D
    .dw 0x00960092
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(153,135), (146,150), (152,151)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x00960092
    .dw 0x00970098
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(153,135), (152,151), (158,151)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x00970098
    .dw 0x0097009E
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(153,135), (158,151), (163,148)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x0097009E
    .dw 0x009400A3
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(153,135), (163,148), (167,143)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x009400A3
    .dw 0x008F00A7
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(153,135), (167,143), (169,138)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x008F00A7
    .dw 0x008A00A9
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(153,135), (169,138), (171,134)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x008A00A9
    .dw 0x008600AB
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(153,135), (171,134), (170,133)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x008600AB
    .dw 0x008500AA
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(153,135), (170,133), (167,132)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x008500AA
    .dw 0x008400A7
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(153,135), (167,132), (164,132)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x008400A7
    .dw 0x008400A4
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(153,135), (164,132), (159,132)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x008400A4
    .dw 0x0084009F
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(153,135), (159,132), (153,133)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x0084009F
    .dw 0x00850099
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(153,135), (153,133), (148,131)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x00850099
    .dw 0x00830094
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(153,135), (148,131), (143,130)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x00830094
    .dw 0x0082008F
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(153,135), (143,130), (139,130)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x0082008F
    .dw 0x0082008B
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(153,135), (139,130), (137,130)]
    .dw 0x200000FF
    .dw 0x00870099
    .dw 0x0082008B
    .dw 0x00820089
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 9: rec9 (101 poligonos) ---
Frame9_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(152,115), (156,70), (167,71)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x0046009C
    .dw 0x004700A7
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(152,115), (167,71), (177,72)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x004700A7
    .dw 0x004800B1
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(152,115), (177,72), (185,75)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x004800B1
    .dw 0x004B00B9
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(152,115), (185,75), (190,80)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x004B00B9
    .dw 0x005000BE
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(152,115), (190,80), (192,85)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x005000BE
    .dw 0x005500C0
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(152,115), (192,85), (193,92)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x005500C0
    .dw 0x005C00C1
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(152,115), (193,92), (192,99)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x005C00C1
    .dw 0x006300C0
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(152,115), (192,99), (191,107)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x006300C0
    .dw 0x006B00BF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(152,115), (191,107), (189,115)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x006B00BF
    .dw 0x007300BD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(152,115), (189,115), (187,123)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x007300BD
    .dw 0x007B00BB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(152,115), (187,123), (184,132)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x007B00BB
    .dw 0x008400B8
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(152,115), (184,132), (180,141)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x008400B8
    .dw 0x008D00B4
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(152,115), (180,141), (176,147)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x008D00B4
    .dw 0x009300B0
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(152,115), (176,147), (171,153)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x009300B0
    .dw 0x009900AB
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(152,115), (171,153), (167,158)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x009900AB
    .dw 0x009E00A7
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(152,115), (167,158), (163,162)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x009E00A7
    .dw 0x00A200A3
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(152,115), (163,162), (157,166)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x00A200A3
    .dw 0x00A6009D
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(152,115), (157,166), (150,166)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x00A6009D
    .dw 0x00A60096
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(152,115), (150,166), (144,165)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x00A60096
    .dw 0x00A50090
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(152,115), (144,165), (139,161)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x00A50090
    .dw 0x00A1008B
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(152,115), (139,161), (135,156)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x00A1008B
    .dw 0x009C0087
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(152,115), (135,156), (132,151)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x009C0087
    .dw 0x00970084
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(152,115), (132,151), (128,145)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x00970084
    .dw 0x00910080
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(152,115), (128,145), (125,138)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x00910080
    .dw 0x008A007D
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(152,115), (125,138), (123,129)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x008A007D
    .dw 0x0081007B
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(152,115), (123,129), (120,120)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x0081007B
    .dw 0x00780078
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(152,115), (120,120), (120,112)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x00780078
    .dw 0x00700078
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(152,115), (120,112), (119,104)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x00700078
    .dw 0x00680077
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(152,115), (119,104), (119,96)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x00680077
    .dw 0x00600077
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(152,115), (119,96), (119,88)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x00600077
    .dw 0x00580077
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(152,115), (119,88), (120,82)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x00580077
    .dw 0x00520078
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(152,115), (120,82), (123,77)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x00520078
    .dw 0x004D007B
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(152,115), (123,77), (127,73)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x004D007B
    .dw 0x0049007F
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(152,115), (127,73), (135,71)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x0049007F
    .dw 0x00470087
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(152,115), (135,71), (144,70)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x00470087
    .dw 0x00460090
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(152,115), (144,70), (156,70)]
    .dw 0x2099CCFF
    .dw 0x00730098
    .dw 0x00460090
    .dw 0x0046009C
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(136,102), (128,100), (129,101)]
    .dw 0x20FFFFFF
    .dw 0x00660088
    .dw 0x00640080
    .dw 0x00650081
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(136,102), (129,101), (131,102)]
    .dw 0x20FFFFFF
    .dw 0x00660088
    .dw 0x00650081
    .dw 0x00660083
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(136,102), (131,102), (133,103)]
    .dw 0x20FFFFFF
    .dw 0x00660088
    .dw 0x00660083
    .dw 0x00670085
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(136,102), (133,103), (136,103)]
    .dw 0x20FFFFFF
    .dw 0x00660088
    .dw 0x00670085
    .dw 0x00670088
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(136,102), (136,103), (139,103)]
    .dw 0x20FFFFFF
    .dw 0x00660088
    .dw 0x00670088
    .dw 0x0067008B
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(136,102), (139,103), (142,103)]
    .dw 0x20FFFFFF
    .dw 0x00660088
    .dw 0x0067008B
    .dw 0x0067008E
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(136,102), (142,103), (144,103)]
    .dw 0x20FFFFFF
    .dw 0x00660088
    .dw 0x0067008E
    .dw 0x00670090
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(136,102), (144,103), (144,102)]
    .dw 0x20FFFFFF
    .dw 0x00660088
    .dw 0x00670090
    .dw 0x00660090
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(136,102), (144,102), (128,100)]
    .dw 0x20FFFFFF
    .dw 0x00660088
    .dw 0x00660090
    .dw 0x00640080
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(172,103), (165,103), (167,104)]
    .dw 0x20FFFFFF
    .dw 0x006700AC
    .dw 0x006700A5
    .dw 0x006800A7
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(172,103), (167,104), (169,104)]
    .dw 0x20FFFFFF
    .dw 0x006700AC
    .dw 0x006800A7
    .dw 0x006800A9
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(172,103), (169,104), (172,105)]
    .dw 0x20FFFFFF
    .dw 0x006700AC
    .dw 0x006800A9
    .dw 0x006900AC
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(172,103), (172,105), (175,104)]
    .dw 0x20FFFFFF
    .dw 0x006700AC
    .dw 0x006900AC
    .dw 0x006800AF
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(172,103), (175,104), (177,104)]
    .dw 0x20FFFFFF
    .dw 0x006700AC
    .dw 0x006800AF
    .dw 0x006800B1
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(172,103), (177,104), (179,103)]
    .dw 0x20FFFFFF
    .dw 0x006700AC
    .dw 0x006800B1
    .dw 0x006700B3
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(172,103), (179,103), (180,101)]
    .dw 0x20FFFFFF
    .dw 0x006700AC
    .dw 0x006700B3
    .dw 0x006500B4
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(172,103), (180,101), (165,103)]
    .dw 0x20FFFFFF
    .dw 0x006700AC
    .dw 0x006500B4
    .dw 0x006700A5
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(131,88), (122,88), (125,86)]
    .dw 0x20403020
    .dw 0x00580083
    .dw 0x0058007A
    .dw 0x0056007D
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(131,88), (125,86), (129,85)]
    .dw 0x20403020
    .dw 0x00580083
    .dw 0x0056007D
    .dw 0x00550081
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(131,88), (129,85), (136,86)]
    .dw 0x20403020
    .dw 0x00580083
    .dw 0x00550081
    .dw 0x00560088
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(131,88), (136,86), (144,88)]
    .dw 0x20403020
    .dw 0x00580083
    .dw 0x00560088
    .dw 0x00580090
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(131,88), (144,88), (145,93)]
    .dw 0x20403020
    .dw 0x00580083
    .dw 0x00580090
    .dw 0x005D0091
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(131,88), (145,93), (136,89)]
    .dw 0x20403020
    .dw 0x00580083
    .dw 0x005D0091
    .dw 0x00590088
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(131,88), (126,88), (124,91)]
    .dw 0x20403020
    .dw 0x00580083
    .dw 0x0058007E
    .dw 0x005B007C
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(131,88), (124,91), (122,88)]
    .dw 0x20403020
    .dw 0x00580083
    .dw 0x005B007C
    .dw 0x0058007A
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(178,88), (188,89), (186,86)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005900BC
    .dw 0x005600BA
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(178,88), (186,86), (181,85)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005600BA
    .dw 0x005500B5
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(178,88), (181,85), (174,86)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005500B5
    .dw 0x005600AE
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(178,88), (174,86), (165,87)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005600AE
    .dw 0x005700A5
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(178,88), (165,87), (164,93)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005700A5
    .dw 0x005D00A4
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(178,88), (164,93), (173,89)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005D00A4
    .dw 0x005900AD
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(178,88), (173,89), (180,89)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005900AD
    .dw 0x005900B4
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(178,88), (180,89), (184,89)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005900B4
    .dw 0x005900B8
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(178,88), (184,89), (186,92)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005900B8
    .dw 0x005C00BA
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(178,88), (186,92), (188,89)]
    .dw 0x20403020
    .dw 0x005800B2
    .dw 0x005C00BA
    .dw 0x005900BC
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(152,125), (152,129), (152,131)]
    .dw 0x207799DD
    .dw 0x007D0098
    .dw 0x00810098
    .dw 0x00830098
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(152,125), (152,131), (141,127)]
    .dw 0x207799DD
    .dw 0x007D0098
    .dw 0x00830098
    .dw 0x007F008D
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(152,125), (141,127), (163,128)]
    .dw 0x207799DD
    .dw 0x007D0098
    .dw 0x007F008D
    .dw 0x008000A3
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(152,125), (163,128), (154,100)]
    .dw 0x207799DD
    .dw 0x007D0098
    .dw 0x008000A3
    .dw 0x0064009A
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(152,125), (154,100), (154,106)]
    .dw 0x207799DD
    .dw 0x007D0098
    .dw 0x0064009A
    .dw 0x006A009A
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(152,125), (154,106), (153,111)]
    .dw 0x207799DD
    .dw 0x007D0098
    .dw 0x006A009A
    .dw 0x006F0099
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(152,125), (153,111), (153,115)]
    .dw 0x207799DD
    .dw 0x007D0098
    .dw 0x006F0099
    .dw 0x00730099
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(152,125), (153,115), (152,120)]
    .dw 0x207799DD
    .dw 0x007D0098
    .dw 0x00730099
    .dw 0x00780098
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(152,125), (152,120), (152,125)]
    .dw 0x207799DD
    .dw 0x007D0098
    .dw 0x00780098
    .dw 0x007D0098
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(152,125), (152,125), (152,130)]
    .dw 0x207799DD
    .dw 0x007D0098
    .dw 0x007D0098
    .dw 0x00820098
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(152,125), (152,130), (152,131)]
    .dw 0x207799DD
    .dw 0x007D0098
    .dw 0x00820098
    .dw 0x00830098
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(151,137), (135,138), (135,143)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x008A0087
    .dw 0x008F0087
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(151,137), (135,143), (136,148)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x008F0087
    .dw 0x00940088
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(151,137), (136,148), (139,153)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x00940088
    .dw 0x0099008B
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(151,137), (139,153), (143,156)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x0099008B
    .dw 0x009C008F
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(151,137), (143,156), (150,157)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x009C008F
    .dw 0x009D0096
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(151,137), (150,157), (156,157)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x009D0096
    .dw 0x009D009C
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(151,137), (156,157), (161,155)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x009D009C
    .dw 0x009B00A1
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(151,137), (161,155), (165,150)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x009B00A1
    .dw 0x009600A5
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(151,137), (165,150), (168,146)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x009600A5
    .dw 0x009200A8
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(151,137), (168,146), (169,142)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x009200A8
    .dw 0x008E00A9
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(151,137), (169,142), (168,139)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x008E00A9
    .dw 0x008B00A8
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(151,137), (168,139), (166,137)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x008B00A8
    .dw 0x008900A6
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(151,137), (166,137), (162,135)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x008900A6
    .dw 0x008700A2
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(151,137), (162,135), (157,134)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x008700A2
    .dw 0x0086009D
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(151,137), (157,134), (151,134)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x0086009D
    .dw 0x00860097
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(151,137), (151,134), (145,133)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x00860097
    .dw 0x00850091
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(151,137), (145,133), (141,134)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x00850091
    .dw 0x0086008D
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(151,137), (141,134), (138,135)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x0086008D
    .dw 0x0087008A
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(151,137), (138,135), (136,136)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x0087008A
    .dw 0x00880088
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 10: rec10 (101 poligonos) ---
Frame10_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(152,121), (154,70), (166,70)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x0046009A
    .dw 0x004600A6
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(152,121), (166,70), (176,70)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x004600A6
    .dw 0x004600B0
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(152,121), (176,70), (185,72)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x004600B0
    .dw 0x004800B9
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(152,121), (185,72), (189,76)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x004800B9
    .dw 0x004C00BD
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(152,121), (189,76), (192,81)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x004C00BD
    .dw 0x005100C0
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(152,121), (192,81), (193,87)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x005100C0
    .dw 0x005700C1
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(152,121), (193,87), (193,94)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x005700C1
    .dw 0x005E00C1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(152,121), (193,94), (191,102)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x005E00C1
    .dw 0x006600BF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(152,121), (191,102), (190,110)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x006600BF
    .dw 0x006E00BE
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(152,121), (190,110), (187,120)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x006E00BE
    .dw 0x007800BB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(152,121), (187,120), (184,130)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x007800BB
    .dw 0x008200B8
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(152,121), (184,130), (180,139)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x008200B8
    .dw 0x008B00B4
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(152,121), (180,139), (175,147)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x008B00B4
    .dw 0x009300AF
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(152,121), (175,147), (171,154)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x009300AF
    .dw 0x009A00AB
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(152,121), (171,154), (167,159)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x009A00AB
    .dw 0x009F00A7
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(152,121), (167,159), (163,163)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x009F00A7
    .dw 0x00A300A3
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(152,121), (163,163), (158,166)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x00A300A3
    .dw 0x00A6009E
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(152,121), (158,166), (151,167)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x00A6009E
    .dw 0x00A70097
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(152,121), (151,167), (145,166)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x00A70097
    .dw 0x00A60091
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(152,121), (145,166), (140,162)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x00A60091
    .dw 0x00A2008C
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(152,121), (140,162), (137,158)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x00A2008C
    .dw 0x009E0089
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(152,121), (137,158), (133,152)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x009E0089
    .dw 0x00980085
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(152,121), (133,152), (130,145)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x00980085
    .dw 0x00910082
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(152,121), (130,145), (127,137)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x00910082
    .dw 0x0089007F
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(152,121), (127,137), (124,128)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x0089007F
    .dw 0x0080007C
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(152,121), (124,128), (121,118)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x0080007C
    .dw 0x00760079
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(152,121), (121,118), (120,108)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x00760079
    .dw 0x006C0078
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(152,121), (120,108), (119,100)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x006C0078
    .dw 0x00640077
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(152,121), (119,100), (118,92)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x00640077
    .dw 0x005C0076
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(152,121), (118,92), (118,85)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x005C0076
    .dw 0x00550076
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(152,121), (118,85), (119,79)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x00550076
    .dw 0x004F0077
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(152,121), (119,79), (121,74)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x004F0077
    .dw 0x004A0079
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(152,121), (121,74), (126,71)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x004A0079
    .dw 0x0047007E
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(152,121), (126,71), (134,69)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x0047007E
    .dw 0x00450086
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(152,121), (134,69), (143,69)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x00450086
    .dw 0x0045008F
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(152,121), (143,69), (154,70)]
    .dw 0x2099CCFF
    .dw 0x00790098
    .dw 0x0045008F
    .dw 0x0046009A
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(135,103), (128,100), (129,102)]
    .dw 0x20FFFFFF
    .dw 0x00670087
    .dw 0x00640080
    .dw 0x00660081
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(135,103), (129,102), (130,103)]
    .dw 0x20FFFFFF
    .dw 0x00670087
    .dw 0x00660081
    .dw 0x00670082
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(135,103), (130,103), (132,104)]
    .dw 0x20FFFFFF
    .dw 0x00670087
    .dw 0x00670082
    .dw 0x00680084
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(135,103), (132,104), (135,105)]
    .dw 0x20FFFFFF
    .dw 0x00670087
    .dw 0x00680084
    .dw 0x00690087
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(135,103), (135,105), (138,105)]
    .dw 0x20FFFFFF
    .dw 0x00670087
    .dw 0x00690087
    .dw 0x0069008A
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(135,103), (138,105), (141,104)]
    .dw 0x20FFFFFF
    .dw 0x00670087
    .dw 0x0069008A
    .dw 0x0068008D
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(135,103), (141,104), (143,104)]
    .dw 0x20FFFFFF
    .dw 0x00670087
    .dw 0x0068008D
    .dw 0x0068008F
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(135,103), (144,104), (128,100)]
    .dw 0x20FFFFFF
    .dw 0x00670087
    .dw 0x00680090
    .dw 0x00640080
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(171,105), (166,105), (168,106)]
    .dw 0x20FFFFFF
    .dw 0x006900AB
    .dw 0x006900A6
    .dw 0x006A00A8
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(171,105), (168,106), (172,107)]
    .dw 0x20FFFFFF
    .dw 0x006900AB
    .dw 0x006A00A8
    .dw 0x006B00AC
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(171,105), (172,107), (175,106)]
    .dw 0x20FFFFFF
    .dw 0x006900AB
    .dw 0x006B00AC
    .dw 0x006A00AF
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(171,105), (175,106), (177,105)]
    .dw 0x20FFFFFF
    .dw 0x006900AB
    .dw 0x006A00AF
    .dw 0x006900B1
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(171,105), (177,105), (178,104)]
    .dw 0x20FFFFFF
    .dw 0x006900AB
    .dw 0x006900B1
    .dw 0x006800B2
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(171,105), (178,104), (180,102)]
    .dw 0x20FFFFFF
    .dw 0x006900AB
    .dw 0x006800B2
    .dw 0x006600B4
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(171,105), (180,102), (163,105)]
    .dw 0x20FFFFFF
    .dw 0x006900AB
    .dw 0x006600B4
    .dw 0x006900A3
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(131,89), (122,89), (124,87)]
    .dw 0x20403020
    .dw 0x00590083
    .dw 0x0059007A
    .dw 0x0057007C
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(131,89), (124,87), (128,86)]
    .dw 0x20403020
    .dw 0x00590083
    .dw 0x0057007C
    .dw 0x00560080
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(131,89), (128,86), (135,88)]
    .dw 0x20403020
    .dw 0x00590083
    .dw 0x00560080
    .dw 0x00580087
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(131,89), (135,88), (144,90)]
    .dw 0x20403020
    .dw 0x00590083
    .dw 0x00580087
    .dw 0x005A0090
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(131,89), (144,90), (145,95)]
    .dw 0x20403020
    .dw 0x00590083
    .dw 0x005A0090
    .dw 0x005F0091
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(131,89), (145,95), (136,91)]
    .dw 0x20403020
    .dw 0x00590083
    .dw 0x005F0091
    .dw 0x005B0088
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(131,89), (136,91), (129,90)]
    .dw 0x20403020
    .dw 0x00590083
    .dw 0x005B0088
    .dw 0x005A0081
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(131,89), (129,90), (125,90)]
    .dw 0x20403020
    .dw 0x00590083
    .dw 0x005A0081
    .dw 0x005A007D
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(131,89), (125,90), (123,92)]
    .dw 0x20403020
    .dw 0x00590083
    .dw 0x005A007D
    .dw 0x005C007B
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(131,89), (123,92), (122,89)]
    .dw 0x20403020
    .dw 0x00590083
    .dw 0x005C007B
    .dw 0x0059007A
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(177,90), (188,90), (186,87)]
    .dw 0x20403020
    .dw 0x005A00B1
    .dw 0x005A00BC
    .dw 0x005700BA
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(177,90), (186,87), (180,86)]
    .dw 0x20403020
    .dw 0x005A00B1
    .dw 0x005700BA
    .dw 0x005600B4
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(177,90), (180,86), (173,88)]
    .dw 0x20403020
    .dw 0x005A00B1
    .dw 0x005600B4
    .dw 0x005800AD
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(177,90), (173,88), (163,90)]
    .dw 0x20403020
    .dw 0x005A00B1
    .dw 0x005800AD
    .dw 0x005A00A3
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(177,90), (163,90), (162,95)]
    .dw 0x20403020
    .dw 0x005A00B1
    .dw 0x005A00A3
    .dw 0x005F00A2
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(177,90), (162,95), (172,91)]
    .dw 0x20403020
    .dw 0x005A00B1
    .dw 0x005F00A2
    .dw 0x005B00AC
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(177,90), (172,91), (179,90)]
    .dw 0x20403020
    .dw 0x005A00B1
    .dw 0x005B00AC
    .dw 0x005A00B3
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(177,90), (179,90), (183,91)]
    .dw 0x20403020
    .dw 0x005A00B1
    .dw 0x005A00B3
    .dw 0x005B00B7
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(177,90), (183,91), (186,93)]
    .dw 0x20403020
    .dw 0x005A00B1
    .dw 0x005B00B7
    .dw 0x005D00BA
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(177,90), (186,93), (188,90)]
    .dw 0x20403020
    .dw 0x005A00B1
    .dw 0x005D00BA
    .dw 0x005A00BC
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(151,133), (151,137), (151,138)]
    .dw 0x207799DD
    .dw 0x00850097
    .dw 0x00890097
    .dw 0x008A0097
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(151,133), (151,138), (143,134)]
    .dw 0x207799DD
    .dw 0x00850097
    .dw 0x008A0097
    .dw 0x0086008F
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(151,133), (143,134), (161,135)]
    .dw 0x207799DD
    .dw 0x00850097
    .dw 0x0086008F
    .dw 0x008700A1
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(151,133), (161,135), (153,103)]
    .dw 0x207799DD
    .dw 0x00850097
    .dw 0x008700A1
    .dw 0x00670099
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(151,133), (153,103), (153,110)]
    .dw 0x207799DD
    .dw 0x00850097
    .dw 0x00670099
    .dw 0x006E0099
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(151,133), (153,110), (152,116)]
    .dw 0x207799DD
    .dw 0x00850097
    .dw 0x006E0099
    .dw 0x00740098
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(151,133), (152,116), (152,122)]
    .dw 0x207799DD
    .dw 0x00850097
    .dw 0x00740098
    .dw 0x007A0098
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(151,133), (152,122), (152,127)]
    .dw 0x207799DD
    .dw 0x00850097
    .dw 0x007A0098
    .dw 0x007F0098
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(151,133), (152,127), (151,133)]
    .dw 0x207799DD
    .dw 0x00850097
    .dw 0x007F0098
    .dw 0x00850097
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(151,133), (151,133), (151,138)]
    .dw 0x207799DD
    .dw 0x00850097
    .dw 0x00850097
    .dw 0x008A0097
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(151,133), (151,138), (151,138)]
    .dw 0x207799DD
    .dw 0x00850097
    .dw 0x008A0097
    .dw 0x008A0097
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(153,147), (143,146), (144,148)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x0092008F
    .dw 0x00940090
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(153,147), (144,148), (144,151)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x00940090
    .dw 0x00970090
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(153,147), (144,151), (146,153)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x00970090
    .dw 0x00990092
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(153,147), (146,153), (149,155)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x00990092
    .dw 0x009B0095
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(153,147), (149,155), (152,156)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x009B0095
    .dw 0x009C0098
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(153,147), (152,156), (155,156)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x009C0098
    .dw 0x009C009B
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(153,147), (155,156), (158,154)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x009C009B
    .dw 0x009A009E
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(153,147), (158,154), (159,151)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x009A009E
    .dw 0x0097009F
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(153,147), (159,151), (160,149)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x0097009F
    .dw 0x009500A0
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(153,147), (160,149), (161,147)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x009500A0
    .dw 0x009300A1
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(153,147), (161,147), (161,145)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x009300A1
    .dw 0x009100A1
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(153,147), (161,145), (160,144)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x009100A1
    .dw 0x009000A0
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(153,147), (160,144), (159,143)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x009000A0
    .dw 0x008F009F
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(153,147), (159,143), (156,143)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x008F009F
    .dw 0x008F009C
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(153,147), (156,143), (153,143)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x008F009C
    .dw 0x008F0099
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(153,147), (153,143), (150,143)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x008F0099
    .dw 0x008F0096
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(153,147), (150,143), (147,143)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x008F0096
    .dw 0x008F0093
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(153,147), (147,143), (144,144)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x008F0093
    .dw 0x00900090
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(153,147), (144,144), (143,145)]
    .dw 0x200000FF
    .dw 0x00930099
    .dw 0x00900090
    .dw 0x0091008F
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 11: rec11 (100 poligonos) ---
Frame11_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(152,117), (154,73), (166,74)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x0049009A
    .dw 0x004A00A6
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(152,117), (166,74), (175,75)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x004A00A6
    .dw 0x004B00AF
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(152,117), (175,75), (183,77)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x004B00AF
    .dw 0x004D00B7
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(152,117), (183,77), (188,81)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x004D00B7
    .dw 0x005100BC
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(152,117), (188,81), (190,86)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x005100BC
    .dw 0x005600BE
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(152,117), (190,86), (190,91)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x005600BE
    .dw 0x005B00BE
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(152,117), (190,91), (190,98)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x005B00BE
    .dw 0x006200BE
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(152,117), (190,98), (189,105)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x006200BE
    .dw 0x006900BD
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(152,117), (189,105), (187,112)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x006900BD
    .dw 0x007000BB
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(152,117), (187,112), (185,120)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x007000BB
    .dw 0x007800B9
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(152,117), (185,120), (182,128)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x007800B9
    .dw 0x008000B6
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(152,117), (182,128), (179,136)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x008000B6
    .dw 0x008800B3
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(152,117), (179,136), (175,142)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x008800B3
    .dw 0x008E00AF
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(152,117), (175,142), (170,148)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x008E00AF
    .dw 0x009400AA
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(152,117), (170,148), (166,152)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x009400AA
    .dw 0x009800A6
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(152,117), (166,152), (162,157)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x009800A6
    .dw 0x009D00A2
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(152,117), (162,157), (157,160)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x009D00A2
    .dw 0x00A0009D
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(152,117), (157,160), (151,160)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x00A0009D
    .dw 0x00A00097
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(152,117), (151,160), (145,159)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x00A00097
    .dw 0x009F0091
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(152,117), (145,159), (140,156)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x009F0091
    .dw 0x009C008C
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(152,117), (140,156), (136,152)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x009C008C
    .dw 0x00980088
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(152,117), (136,152), (133,147)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x00980088
    .dw 0x00930085
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(152,117), (133,147), (129,141)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x00930085
    .dw 0x008D0081
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(152,117), (129,141), (126,134)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x008D0081
    .dw 0x0086007E
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(152,117), (126,134), (122,126)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x0086007E
    .dw 0x007E007A
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(152,117), (122,126), (120,118)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x007E007A
    .dw 0x00760078
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(152,117), (120,118), (119,110)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x00760078
    .dw 0x006E0077
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(152,117), (119,110), (118,103)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x006E0077
    .dw 0x00670076
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(152,117), (118,103), (118,96)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x00670076
    .dw 0x00600076
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(152,117), (118,96), (118,89)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x00600076
    .dw 0x00590076
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(152,117), (118,89), (119,84)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x00590076
    .dw 0x00540077
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(152,117), (119,84), (121,79)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x00540077
    .dw 0x004F0079
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(152,117), (121,79), (125,75)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x004F0079
    .dw 0x004B007D
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(152,117), (125,75), (133,74)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x004B007D
    .dw 0x004A0085
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(152,117), (133,74), (143,73)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x004A0085
    .dw 0x0049008F
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(152,117), (143,73), (154,73)]
    .dw 0x2099CCFF
    .dw 0x00750098
    .dw 0x0049008F
    .dw 0x0049009A
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(135,103), (127,101), (128,102)]
    .dw 0x20FFFFFF
    .dw 0x00670087
    .dw 0x0065007F
    .dw 0x00660080
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(135,103), (128,102), (129,103)]
    .dw 0x20FFFFFF
    .dw 0x00670087
    .dw 0x00660080
    .dw 0x00670081
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(135,103), (129,103), (132,104)]
    .dw 0x20FFFFFF
    .dw 0x00670087
    .dw 0x00670081
    .dw 0x00680084
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(135,103), (132,104), (135,104)]
    .dw 0x20FFFFFF
    .dw 0x00670087
    .dw 0x00680084
    .dw 0x00680087
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(135,103), (135,104), (138,104)]
    .dw 0x20FFFFFF
    .dw 0x00670087
    .dw 0x00680087
    .dw 0x0068008A
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(135,103), (138,104), (141,104)]
    .dw 0x20FFFFFF
    .dw 0x00670087
    .dw 0x0068008A
    .dw 0x0068008D
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(135,103), (143,104), (127,101)]
    .dw 0x20FFFFFF
    .dw 0x00670087
    .dw 0x0068008F
    .dw 0x0065007F
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(170,104), (163,105), (165,105)]
    .dw 0x20FFFFFF
    .dw 0x006800AA
    .dw 0x006900A3
    .dw 0x006900A5
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(170,104), (165,105), (168,106)]
    .dw 0x20FFFFFF
    .dw 0x006800AA
    .dw 0x006900A5
    .dw 0x006A00A8
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(170,104), (168,106), (171,106)]
    .dw 0x20FFFFFF
    .dw 0x006800AA
    .dw 0x006A00A8
    .dw 0x006A00AB
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(170,104), (171,106), (174,105)]
    .dw 0x20FFFFFF
    .dw 0x006800AA
    .dw 0x006A00AB
    .dw 0x006900AE
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(170,104), (174,105), (176,105)]
    .dw 0x20FFFFFF
    .dw 0x006800AA
    .dw 0x006900AE
    .dw 0x006900B0
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(170,104), (176,105), (177,104)]
    .dw 0x20FFFFFF
    .dw 0x006800AA
    .dw 0x006900B0
    .dw 0x006800B1
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(170,104), (177,104), (179,103)]
    .dw 0x20FFFFFF
    .dw 0x006800AA
    .dw 0x006800B1
    .dw 0x006700B3
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(170,104), (179,103), (163,105)]
    .dw 0x20FFFFFF
    .dw 0x006800AA
    .dw 0x006700B3
    .dw 0x006900A3
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(130,91), (121,91), (123,89)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x005B0079
    .dw 0x0059007B
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(130,91), (123,89), (128,88)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x0059007B
    .dw 0x00580080
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(130,91), (128,88), (135,90)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x00580080
    .dw 0x005A0087
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(130,91), (135,90), (143,92)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x005A0087
    .dw 0x005C008F
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(130,91), (143,92), (145,96)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x005C008F
    .dw 0x00600091
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(130,91), (145,96), (135,93)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x00600091
    .dw 0x005D0087
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(130,91), (135,93), (129,91)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x005D0087
    .dw 0x005B0081
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(130,91), (124,92), (122,93)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x005C007C
    .dw 0x005D007A
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(130,91), (122,93), (121,91)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x005D007A
    .dw 0x005B0079
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(176,91), (187,92), (185,89)]
    .dw 0x20403020
    .dw 0x005B00B0
    .dw 0x005C00BB
    .dw 0x005900B9
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(176,91), (185,89), (180,88)]
    .dw 0x20403020
    .dw 0x005B00B0
    .dw 0x005900B9
    .dw 0x005800B4
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(176,91), (180,88), (173,89)]
    .dw 0x20403020
    .dw 0x005B00B0
    .dw 0x005800B4
    .dw 0x005900AD
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(176,91), (173,89), (163,91)]
    .dw 0x20403020
    .dw 0x005B00B0
    .dw 0x005900AD
    .dw 0x005B00A3
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(176,91), (163,91), (162,96)]
    .dw 0x20403020
    .dw 0x005B00B0
    .dw 0x005B00A3
    .dw 0x006000A2
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(176,91), (162,96), (172,92)]
    .dw 0x20403020
    .dw 0x005B00B0
    .dw 0x006000A2
    .dw 0x005C00AC
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(176,91), (172,92), (178,92)]
    .dw 0x20403020
    .dw 0x005B00B0
    .dw 0x005C00AC
    .dw 0x005C00B2
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(176,91), (178,92), (183,92)]
    .dw 0x20403020
    .dw 0x005B00B0
    .dw 0x005C00B2
    .dw 0x005C00B7
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(176,91), (183,92), (185,94)]
    .dw 0x20403020
    .dw 0x005B00B0
    .dw 0x005C00B7
    .dw 0x005E00B9
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(176,91), (185,94), (187,92)]
    .dw 0x20403020
    .dw 0x005B00B0
    .dw 0x005E00B9
    .dw 0x005C00BB
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(152,128), (151,131), (151,132)]
    .dw 0x207799DD
    .dw 0x00800098
    .dw 0x00830097
    .dw 0x00840097
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(152,128), (151,132), (140,127)]
    .dw 0x207799DD
    .dw 0x00800098
    .dw 0x00840097
    .dw 0x007F008C
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(152,128), (140,127), (163,128)]
    .dw 0x207799DD
    .dw 0x00800098
    .dw 0x007F008C
    .dw 0x008000A3
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(152,128), (163,128), (153,102)]
    .dw 0x207799DD
    .dw 0x00800098
    .dw 0x008000A3
    .dw 0x00660099
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(152,128), (153,102), (153,108)]
    .dw 0x207799DD
    .dw 0x00800098
    .dw 0x00660099
    .dw 0x006C0099
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(152,128), (153,108), (152,113)]
    .dw 0x207799DD
    .dw 0x00800098
    .dw 0x006C0099
    .dw 0x00710098
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(152,128), (152,113), (152,118)]
    .dw 0x207799DD
    .dw 0x00800098
    .dw 0x00710098
    .dw 0x00760098
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(152,128), (152,118), (152,122)]
    .dw 0x207799DD
    .dw 0x00800098
    .dw 0x00760098
    .dw 0x007A0098
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(152,128), (152,122), (152,128)]
    .dw 0x207799DD
    .dw 0x00800098
    .dw 0x007A0098
    .dw 0x00800098
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(152,128), (152,128), (151,132)]
    .dw 0x207799DD
    .dw 0x00800098
    .dw 0x00800098
    .dw 0x00840097
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(152,128), (151,132), (151,132)]
    .dw 0x207799DD
    .dw 0x00800098
    .dw 0x00840097
    .dw 0x00840097
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(150,138), (134,134), (135,138)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x00860086
    .dw 0x008A0087
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(150,138), (135,138), (137,143)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x008A0087
    .dw 0x008F0089
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(150,138), (137,143), (140,147)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x008F0089
    .dw 0x0093008C
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(150,138), (140,147), (144,150)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x0093008C
    .dw 0x00960090
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(150,138), (144,150), (149,151)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x00960090
    .dw 0x00970095
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(150,138), (149,151), (155,150)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x00970095
    .dw 0x0096009B
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(150,138), (155,150), (160,148)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x0096009B
    .dw 0x009400A0
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(150,138), (160,148), (164,144)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x009400A0
    .dw 0x009000A4
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(150,138), (164,144), (167,140)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x009000A4
    .dw 0x008C00A7
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(150,138), (167,140), (169,137)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x008C00A7
    .dw 0x008900A9
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(150,138), (169,137), (167,136)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x008900A9
    .dw 0x008800A7
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(150,138), (167,136), (164,136)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x008800A7
    .dw 0x008800A4
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(150,138), (164,136), (161,136)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x008800A4
    .dw 0x008800A1
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(150,138), (161,136), (156,136)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x008800A1
    .dw 0x0088009C
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(150,138), (156,136), (151,137)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x0088009C
    .dw 0x00890097
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(150,138), (151,137), (145,135)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x00890097
    .dw 0x00870091
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(150,138), (145,135), (141,135)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x00870091
    .dw 0x0087008D
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(150,138), (141,135), (138,134)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x0087008D
    .dw 0x0086008A
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(150,138), (138,134), (136,134)]
    .dw 0x200000FF
    .dw 0x008A0096
    .dw 0x0086008A
    .dw 0x00860088
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 12: rec12 (101 poligonos) ---
Frame12_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(150,117), (152,70), (164,71)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x00460098
    .dw 0x004700A4
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(150,117), (164,71), (174,72)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x004700A4
    .dw 0x004800AE
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(150,117), (174,72), (183,74)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x004800AE
    .dw 0x004A00B7
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(150,117), (183,74), (188,78)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x004A00B7
    .dw 0x004E00BC
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(150,117), (188,78), (190,84)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x004E00BC
    .dw 0x005400BE
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(150,117), (190,84), (191,89)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x005400BE
    .dw 0x005900BF
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(150,117), (191,89), (191,97)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x005900BF
    .dw 0x006100BF
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(150,117), (191,97), (190,104)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x006100BF
    .dw 0x006800BE
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(150,117), (190,104), (188,112)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x006800BE
    .dw 0x007000BC
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(150,117), (188,112), (186,121)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x007000BC
    .dw 0x007900BA
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(150,117), (186,121), (183,130)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x007900BA
    .dw 0x008200B7
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(150,117), (183,130), (179,138)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x008200B7
    .dw 0x008A00B3
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(150,117), (179,138), (175,145)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x008A00B3
    .dw 0x009100AF
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(150,117), (175,145), (170,151)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x009100AF
    .dw 0x009700AA
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(150,117), (170,151), (167,155)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x009700AA
    .dw 0x009B00A7
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(150,117), (167,155), (162,159)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x009B00A7
    .dw 0x009F00A2
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(150,117), (162,159), (157,162)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x009F00A2
    .dw 0x00A2009D
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(150,117), (157,162), (151,163)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x00A2009D
    .dw 0x00A30097
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(150,117), (151,163), (145,161)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x00A30097
    .dw 0x00A10091
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(150,117), (145,161), (141,158)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x00A10091
    .dw 0x009E008D
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(150,117), (141,158), (137,154)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x009E008D
    .dw 0x009A0089
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(150,117), (137,154), (134,149)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x009A0089
    .dw 0x00950086
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(150,117), (134,149), (130,143)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x00950086
    .dw 0x008F0082
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(150,117), (130,143), (127,136)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x008F0082
    .dw 0x0088007F
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(150,117), (127,136), (124,128)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x0088007F
    .dw 0x0080007C
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(150,117), (124,128), (121,119)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x0080007C
    .dw 0x00770079
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(150,117), (121,119), (119,110)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x00770079
    .dw 0x006E0077
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(150,117), (119,110), (118,102)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x006E0077
    .dw 0x00660076
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(150,117), (118,102), (117,95)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x00660076
    .dw 0x005F0075
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(150,117), (117,95), (117,88)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x005F0075
    .dw 0x00580075
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(150,117), (117,88), (118,82)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x00580075
    .dw 0x00520076
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(150,117), (118,82), (120,77)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x00520076
    .dw 0x004D0078
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(150,117), (120,77), (124,73)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x004D0078
    .dw 0x0049007C
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(150,117), (124,73), (132,71)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x0049007C
    .dw 0x00470084
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(150,117), (132,71), (141,70)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x00470084
    .dw 0x0046008D
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(150,117), (141,70), (152,70)]
    .dw 0x2099CCFF
    .dw 0x00750096
    .dw 0x0046008D
    .dw 0x00460098
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(134,103), (126,101), (127,102)]
    .dw 0x20FFFFFF
    .dw 0x00670086
    .dw 0x0065007E
    .dw 0x0066007F
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(134,103), (127,102), (129,104)]
    .dw 0x20FFFFFF
    .dw 0x00670086
    .dw 0x0066007F
    .dw 0x00680081
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(134,103), (129,104), (131,105)]
    .dw 0x20FFFFFF
    .dw 0x00670086
    .dw 0x00680081
    .dw 0x00690083
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(134,103), (131,105), (134,105)]
    .dw 0x20FFFFFF
    .dw 0x00670086
    .dw 0x00690083
    .dw 0x00690086
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(134,103), (134,105), (137,105)]
    .dw 0x20FFFFFF
    .dw 0x00670086
    .dw 0x00690086
    .dw 0x00690089
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(134,103), (137,105), (140,105)]
    .dw 0x20FFFFFF
    .dw 0x00670086
    .dw 0x00690089
    .dw 0x0069008C
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(134,103), (140,105), (142,104)]
    .dw 0x20FFFFFF
    .dw 0x00670086
    .dw 0x0069008C
    .dw 0x0068008E
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(134,103), (142,104), (126,101)]
    .dw 0x20FFFFFF
    .dw 0x00670086
    .dw 0x0068008E
    .dw 0x0065007E
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(170,105), (162,105), (163,106)]
    .dw 0x20FFFFFF
    .dw 0x006900AA
    .dw 0x006900A2
    .dw 0x006A00A3
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(170,105), (163,106), (165,106)]
    .dw 0x20FFFFFF
    .dw 0x006900AA
    .dw 0x006A00A3
    .dw 0x006A00A5
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(170,105), (165,106), (167,107)]
    .dw 0x20FFFFFF
    .dw 0x006900AA
    .dw 0x006A00A5
    .dw 0x006B00A7
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(170,105), (167,107), (170,107)]
    .dw 0x20FFFFFF
    .dw 0x006900AA
    .dw 0x006B00A7
    .dw 0x006B00AA
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(170,105), (170,107), (173,106)]
    .dw 0x20FFFFFF
    .dw 0x006900AA
    .dw 0x006B00AA
    .dw 0x006A00AD
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(170,105), (173,106), (175,105)]
    .dw 0x20FFFFFF
    .dw 0x006900AA
    .dw 0x006A00AD
    .dw 0x006900AF
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(170,105), (175,105), (177,104)]
    .dw 0x20FFFFFF
    .dw 0x006900AA
    .dw 0x006900AF
    .dw 0x006800B1
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(170,105), (177,104), (178,103)]
    .dw 0x20FFFFFF
    .dw 0x006900AA
    .dw 0x006800B1
    .dw 0x006700B2
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(170,105), (178,103), (162,105)]
    .dw 0x20FFFFFF
    .dw 0x006900AA
    .dw 0x006700B2
    .dw 0x006900A2
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(130,89), (120,89), (123,87)]
    .dw 0x20403020
    .dw 0x00590082
    .dw 0x00590078
    .dw 0x0057007B
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(130,89), (123,87), (128,86)]
    .dw 0x20403020
    .dw 0x00590082
    .dw 0x0057007B
    .dw 0x00560080
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(130,89), (128,86), (134,87)]
    .dw 0x20403020
    .dw 0x00590082
    .dw 0x00560080
    .dw 0x00570086
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(130,89), (134,87), (143,89)]
    .dw 0x20403020
    .dw 0x00590082
    .dw 0x00570086
    .dw 0x0059008F
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(130,89), (143,89), (144,94)]
    .dw 0x20403020
    .dw 0x00590082
    .dw 0x0059008F
    .dw 0x005E0090
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(130,89), (144,94), (135,90)]
    .dw 0x20403020
    .dw 0x00590082
    .dw 0x005E0090
    .dw 0x005A0087
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(130,89), (124,90), (122,92)]
    .dw 0x20403020
    .dw 0x00590082
    .dw 0x005A007C
    .dw 0x005C007A
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(130,89), (122,92), (120,89)]
    .dw 0x20403020
    .dw 0x00590082
    .dw 0x005C007A
    .dw 0x00590078
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(175,89), (186,90), (184,88)]
    .dw 0x20403020
    .dw 0x005900AF
    .dw 0x005A00BA
    .dw 0x005800B8
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(175,89), (184,88), (179,86)]
    .dw 0x20403020
    .dw 0x005900AF
    .dw 0x005800B8
    .dw 0x005600B3
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(175,89), (179,86), (171,87)]
    .dw 0x20403020
    .dw 0x005900AF
    .dw 0x005600B3
    .dw 0x005700AB
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(175,89), (171,87), (162,89)]
    .dw 0x20403020
    .dw 0x005900AF
    .dw 0x005700AB
    .dw 0x005900A2
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(175,89), (162,89), (160,94)]
    .dw 0x20403020
    .dw 0x005900AF
    .dw 0x005900A2
    .dw 0x005E00A0
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(175,89), (160,94), (170,91)]
    .dw 0x20403020
    .dw 0x005900AF
    .dw 0x005E00A0
    .dw 0x005B00AA
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(175,89), (170,91), (177,90)]
    .dw 0x20403020
    .dw 0x005900AF
    .dw 0x005B00AA
    .dw 0x005A00B1
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(175,89), (177,90), (182,91)]
    .dw 0x20403020
    .dw 0x005900AF
    .dw 0x005A00B1
    .dw 0x005B00B6
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(175,89), (182,91), (184,93)]
    .dw 0x20403020
    .dw 0x005900AF
    .dw 0x005B00B6
    .dw 0x005D00B8
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(175,89), (184,93), (186,90)]
    .dw 0x20403020
    .dw 0x005900AF
    .dw 0x005D00B8
    .dw 0x005A00BA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(150,128), (150,131), (150,133)]
    .dw 0x207799DD
    .dw 0x00800096
    .dw 0x00830096
    .dw 0x00850096
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(150,128), (150,133), (142,130)]
    .dw 0x207799DD
    .dw 0x00800096
    .dw 0x00850096
    .dw 0x0082008E
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(150,128), (142,130), (160,130)]
    .dw 0x207799DD
    .dw 0x00800096
    .dw 0x0082008E
    .dw 0x008200A0
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(150,128), (160,130), (151,101)]
    .dw 0x207799DD
    .dw 0x00800096
    .dw 0x008200A0
    .dw 0x00650097
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(150,128), (151,101), (151,108)]
    .dw 0x207799DD
    .dw 0x00800096
    .dw 0x00650097
    .dw 0x006C0097
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(150,128), (151,108), (151,113)]
    .dw 0x207799DD
    .dw 0x00800096
    .dw 0x006C0097
    .dw 0x00710097
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(150,128), (151,113), (150,118)]
    .dw 0x207799DD
    .dw 0x00800096
    .dw 0x00710097
    .dw 0x00760096
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(150,128), (150,118), (150,123)]
    .dw 0x207799DD
    .dw 0x00800096
    .dw 0x00760096
    .dw 0x007B0096
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(150,128), (150,123), (150,128)]
    .dw 0x207799DD
    .dw 0x00800096
    .dw 0x007B0096
    .dw 0x00800096
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(150,128), (150,128), (150,132)]
    .dw 0x207799DD
    .dw 0x00800096
    .dw 0x00800096
    .dw 0x00840096
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(150,128), (150,132), (150,133)]
    .dw 0x207799DD
    .dw 0x00800096
    .dw 0x00840096
    .dw 0x00850096
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(150,144), (139,143), (140,144)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x008F008B
    .dw 0x0090008C
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(150,144), (140,144), (142,145)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x0090008C
    .dw 0x0091008E
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(150,144), (142,145), (144,146)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x0091008E
    .dw 0x00920090
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(150,144), (144,146), (147,147)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x00920090
    .dw 0x00930093
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(150,144), (147,147), (150,148)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x00930093
    .dw 0x00940096
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(150,144), (150,148), (153,148)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x00940096
    .dw 0x00940099
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(150,144), (153,148), (156,147)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x00940099
    .dw 0x0093009C
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(150,144), (156,147), (158,146)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x0093009C
    .dw 0x0092009E
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(150,144), (158,146), (160,145)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x0092009E
    .dw 0x009100A0
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(150,144), (160,145), (161,144)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x009100A0
    .dw 0x009000A1
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(150,144), (161,144), (160,143)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x009000A1
    .dw 0x008F00A0
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(150,144), (160,143), (159,142)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x008F00A0
    .dw 0x008E009F
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(150,144), (159,142), (157,141)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x008E009F
    .dw 0x008D009D
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(150,144), (157,141), (154,140)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x008D009D
    .dw 0x008C009A
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(150,144), (154,140), (150,141)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x008C009A
    .dw 0x008D0096
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(150,144), (150,141), (147,140)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x008D0096
    .dw 0x008C0093
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(150,144), (147,140), (144,140)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x008C0093
    .dw 0x008C0090
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(150,144), (144,140), (142,141)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x008C0090
    .dw 0x008D008E
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(150,144), (142,141), (140,142)]
    .dw 0x200000FF
    .dw 0x00900096
    .dw 0x008D008E
    .dw 0x008E008C
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 13: rec13 (102 poligonos) ---
Frame13_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(151,121), (153,72), (165,72)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x00480099
    .dw 0x004800A5
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(151,121), (165,72), (175,73)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x004800A5
    .dw 0x004900AF
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(151,121), (175,73), (183,75)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x004900AF
    .dw 0x004B00B7
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(151,121), (183,75), (188,79)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x004B00B7
    .dw 0x004F00BC
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(151,121), (188,79), (190,84)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x004F00BC
    .dw 0x005400BE
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(151,121), (190,84), (191,89)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x005400BE
    .dw 0x005900BF
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(151,121), (191,89), (191,96)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x005900BF
    .dw 0x006000BF
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(151,121), (191,96), (190,104)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x006000BF
    .dw 0x006800BE
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(151,121), (190,104), (188,112)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x006800BE
    .dw 0x007000BC
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(151,121), (188,112), (186,121)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x007000BC
    .dw 0x007900BA
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(151,121), (186,121), (183,131)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x007900BA
    .dw 0x008300B7
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(151,121), (183,131), (179,140)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x008300B7
    .dw 0x008C00B3
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(151,121), (179,140), (175,147)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x008C00B3
    .dw 0x009300AF
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(151,121), (175,147), (170,154)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x009300AF
    .dw 0x009A00AA
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(151,121), (170,154), (166,159)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x009A00AA
    .dw 0x009F00A6
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(151,121), (166,159), (162,163)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x009F00A6
    .dw 0x00A300A2
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(151,121), (162,163), (157,167)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x00A300A2
    .dw 0x00A7009D
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(151,121), (157,167), (150,167)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x00A7009D
    .dw 0x00A70096
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(151,121), (150,167), (144,166)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x00A70096
    .dw 0x00A60090
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(151,121), (144,166), (140,162)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x00A60090
    .dw 0x00A2008C
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(151,121), (140,162), (136,158)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x00A2008C
    .dw 0x009E0088
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(151,121), (136,158), (133,152)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x009E0088
    .dw 0x00980085
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(151,121), (133,152), (129,145)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x00980085
    .dw 0x00910081
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(151,121), (129,145), (126,138)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x00910081
    .dw 0x008A007E
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(151,121), (126,138), (123,129)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x008A007E
    .dw 0x0081007B
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(151,121), (123,129), (120,119)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x0081007B
    .dw 0x00770078
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(151,121), (120,119), (119,110)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x00770078
    .dw 0x006E0077
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(151,121), (119,110), (118,102)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x006E0077
    .dw 0x00660076
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(151,121), (118,102), (117,94)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x00660076
    .dw 0x005E0075
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(151,121), (117,94), (117,87)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x005E0075
    .dw 0x00570075
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(151,121), (117,87), (118,82)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x00570075
    .dw 0x00520076
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(151,121), (118,82), (120,77)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x00520076
    .dw 0x004D0078
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(151,121), (120,77), (124,74)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x004D0078
    .dw 0x004A007C
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(151,121), (124,74), (132,72)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x004A007C
    .dw 0x00480084
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(151,121), (132,72), (142,72)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x00480084
    .dw 0x0048008E
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(151,121), (142,72), (153,72)]
    .dw 0x2099CCFF
    .dw 0x00790097
    .dw 0x0048008E
    .dw 0x00480099
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (126,102), (127,103)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x0066007E
    .dw 0x0067007F
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (127,103), (128,104)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x0067007F
    .dw 0x00680080
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (128,104), (130,105)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x00680080
    .dw 0x00690082
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (130,105), (134,106)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x00690082
    .dw 0x006A0086
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (134,106), (137,106)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x006A0086
    .dw 0x006A0089
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (137,106), (140,105)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x006A0089
    .dw 0x0069008C
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (140,105), (142,105)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x0069008C
    .dw 0x0069008E
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (142,105), (126,102)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x0069008E
    .dw 0x0066007E
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(169,106), (162,106), (164,107)]
    .dw 0x20FFFFFF
    .dw 0x006A00A9
    .dw 0x006A00A2
    .dw 0x006B00A4
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(169,106), (164,107), (167,107)]
    .dw 0x20FFFFFF
    .dw 0x006A00A9
    .dw 0x006B00A4
    .dw 0x006B00A7
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(169,106), (167,107), (170,108)]
    .dw 0x20FFFFFF
    .dw 0x006A00A9
    .dw 0x006B00A7
    .dw 0x006C00AA
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(169,106), (170,108), (173,107)]
    .dw 0x20FFFFFF
    .dw 0x006A00A9
    .dw 0x006C00AA
    .dw 0x006B00AD
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(169,106), (173,107), (175,106)]
    .dw 0x20FFFFFF
    .dw 0x006A00A9
    .dw 0x006B00AD
    .dw 0x006A00AF
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(169,106), (175,106), (176,105)]
    .dw 0x20FFFFFF
    .dw 0x006A00A9
    .dw 0x006A00AF
    .dw 0x006900B0
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(169,106), (176,105), (178,104)]
    .dw 0x20FFFFFF
    .dw 0x006A00A9
    .dw 0x006900B0
    .dw 0x006800B2
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(169,106), (178,104), (162,106)]
    .dw 0x20FFFFFF
    .dw 0x006A00A9
    .dw 0x006800B2
    .dw 0x006A00A2
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(129,91), (120,92), (123,89)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x005C0078
    .dw 0x0059007B
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(129,91), (123,89), (127,89)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x0059007B
    .dw 0x0059007F
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(129,91), (127,89), (134,90)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x0059007F
    .dw 0x005A0086
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(129,91), (134,90), (142,92)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x005A0086
    .dw 0x005C008E
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(129,91), (142,92), (144,96)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x005C008E
    .dw 0x00600090
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(129,91), (144,96), (134,93)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x00600090
    .dw 0x005D0086
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(129,91), (134,93), (128,92)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x005D0086
    .dw 0x005C0080
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(129,91), (128,92), (124,92)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x005C0080
    .dw 0x005C007C
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(129,91), (124,92), (121,94)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x005C007C
    .dw 0x005E0079
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(129,91), (121,94), (120,92)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x005E0079
    .dw 0x005C0078
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(175,92), (187,93), (184,90)]
    .dw 0x20403020
    .dw 0x005C00AF
    .dw 0x005D00BB
    .dw 0x005A00B8
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(175,92), (184,90), (179,89)]
    .dw 0x20403020
    .dw 0x005C00AF
    .dw 0x005A00B8
    .dw 0x005900B3
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(175,92), (179,89), (171,90)]
    .dw 0x20403020
    .dw 0x005C00AF
    .dw 0x005900B3
    .dw 0x005A00AB
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(175,92), (171,90), (162,91)]
    .dw 0x20403020
    .dw 0x005C00AF
    .dw 0x005A00AB
    .dw 0x005B00A2
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(175,92), (162,91), (161,97)]
    .dw 0x20403020
    .dw 0x005C00AF
    .dw 0x005B00A2
    .dw 0x006100A1
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(175,92), (161,97), (170,93)]
    .dw 0x20403020
    .dw 0x005C00AF
    .dw 0x006100A1
    .dw 0x005D00AA
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(175,92), (170,93), (177,93)]
    .dw 0x20403020
    .dw 0x005C00AF
    .dw 0x005D00AA
    .dw 0x005D00B1
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(175,92), (177,93), (182,93)]
    .dw 0x20403020
    .dw 0x005C00AF
    .dw 0x005D00B1
    .dw 0x005D00B6
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(175,92), (182,93), (185,95)]
    .dw 0x20403020
    .dw 0x005C00AF
    .dw 0x005D00B6
    .dw 0x005F00B9
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(175,92), (185,95), (187,93)]
    .dw 0x20403020
    .dw 0x005C00AF
    .dw 0x005F00B9
    .dw 0x005D00BB
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(150,134), (150,137), (150,138)]
    .dw 0x207799DD
    .dw 0x00860096
    .dw 0x00890096
    .dw 0x008A0096
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(150,134), (150,138), (141,134)]
    .dw 0x207799DD
    .dw 0x00860096
    .dw 0x008A0096
    .dw 0x0086008D
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(150,134), (141,134), (160,135)]
    .dw 0x207799DD
    .dw 0x00860096
    .dw 0x0086008D
    .dw 0x008700A0
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(150,134), (160,135), (152,104)]
    .dw 0x207799DD
    .dw 0x00860096
    .dw 0x008700A0
    .dw 0x00680098
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(150,134), (152,104), (152,111)]
    .dw 0x207799DD
    .dw 0x00860096
    .dw 0x00680098
    .dw 0x006F0098
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(150,134), (152,111), (151,117)]
    .dw 0x207799DD
    .dw 0x00860096
    .dw 0x006F0098
    .dw 0x00750097
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(150,134), (151,117), (151,122)]
    .dw 0x207799DD
    .dw 0x00860096
    .dw 0x00750097
    .dw 0x007A0097
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(150,134), (151,122), (151,128)]
    .dw 0x207799DD
    .dw 0x00860096
    .dw 0x007A0097
    .dw 0x00800097
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(150,134), (151,128), (150,134)]
    .dw 0x207799DD
    .dw 0x00860096
    .dw 0x00800097
    .dw 0x00860096
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(150,134), (150,134), (150,138)]
    .dw 0x207799DD
    .dw 0x00860096
    .dw 0x00860096
    .dw 0x008A0096
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(150,134), (150,138), (150,138)]
    .dw 0x207799DD
    .dw 0x00860096
    .dw 0x008A0096
    .dw 0x008A0096
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(150,148), (138,145), (139,149)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x0091008A
    .dw 0x0095008B
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(150,148), (139,149), (140,153)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x0095008B
    .dw 0x0099008C
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(150,148), (140,153), (143,157)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x0099008C
    .dw 0x009D008F
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(150,148), (143,157), (146,160)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x009D008F
    .dw 0x00A00092
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(150,148), (146,160), (151,162)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x00A00092
    .dw 0x00A20097
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(150,148), (151,162), (155,161)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x00A20097
    .dw 0x00A1009B
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(150,148), (155,161), (159,158)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x00A1009B
    .dw 0x009E009F
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(150,148), (159,158), (162,154)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x009E009F
    .dw 0x009A00A2
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(150,148), (162,154), (164,150)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x009A00A2
    .dw 0x009600A4
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(150,148), (164,150), (165,147)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x009600A4
    .dw 0x009300A5
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(150,148), (165,147), (164,146)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x009300A5
    .dw 0x009200A4
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(150,148), (164,146), (161,146)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x009200A4
    .dw 0x009200A1
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(150,148), (161,146), (158,146)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x009200A1
    .dw 0x0092009E
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(150,148), (158,146), (155,145)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x0092009E
    .dw 0x0091009B
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(150,148), (155,145), (150,146)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x0091009B
    .dw 0x00920096
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(150,148), (150,146), (146,145)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x00920096
    .dw 0x00910092
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(150,148), (146,145), (143,145)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x00910092
    .dw 0x0091008F
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(150,148), (143,145), (141,144)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x0091008F
    .dw 0x0090008D
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(150,148), (141,144), (139,145)]
    .dw 0x200000FF
    .dw 0x00940096
    .dw 0x0090008D
    .dw 0x0091008B
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 14: rec14 (96 poligonos) ---
Frame14_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(150,119), (153,79), (164,80)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x004F0099
    .dw 0x005000A4
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(150,119), (164,80), (173,81)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x005000A4
    .dw 0x005100AD
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(150,119), (173,81), (181,83)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x005100AD
    .dw 0x005300B5
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(150,119), (181,83), (185,86)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x005300B5
    .dw 0x005600B9
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(150,119), (185,86), (188,90)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x005600B9
    .dw 0x005A00BC
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(150,119), (188,90), (189,95)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x005A00BC
    .dw 0x005F00BD
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(150,119), (189,95), (189,101)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x005F00BD
    .dw 0x006500BD
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(150,119), (189,101), (188,107)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x006500BD
    .dw 0x006B00BC
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(150,119), (188,107), (187,114)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x006B00BC
    .dw 0x007200BB
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(150,119), (187,114), (186,121)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x007200BB
    .dw 0x007900BA
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(150,119), (186,121), (183,130)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x007900BA
    .dw 0x008200B7
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(150,119), (183,130), (179,137)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x008200B7
    .dw 0x008900B3
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(150,119), (179,137), (175,143)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x008900B3
    .dw 0x008F00AF
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(150,119), (175,143), (171,149)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x008F00AF
    .dw 0x009500AB
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(150,119), (171,149), (166,154)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x009500AB
    .dw 0x009A00A6
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(150,119), (166,154), (162,158)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x009A00A6
    .dw 0x009E00A2
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(150,119), (162,158), (157,161)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x009E00A2
    .dw 0x00A1009D
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(150,119), (157,161), (150,161)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x00A1009D
    .dw 0x00A10096
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(150,119), (150,161), (144,160)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x00A10096
    .dw 0x00A00090
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(150,119), (144,160), (139,157)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x00A00090
    .dw 0x009D008B
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(150,119), (139,157), (135,152)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x009D008B
    .dw 0x00980087
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(150,119), (135,152), (132,148)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x00980087
    .dw 0x00940084
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(150,119), (132,148), (128,142)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x00940084
    .dw 0x008E0080
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(150,119), (128,142), (125,135)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x008E0080
    .dw 0x0087007D
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(150,119), (125,135), (122,128)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x0087007D
    .dw 0x0080007A
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(150,119), (122,128), (120,119)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x0080007A
    .dw 0x00770078
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(150,119), (120,119), (119,112)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x00770078
    .dw 0x00700077
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(150,119), (119,112), (119,105)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x00700077
    .dw 0x00690077
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(150,119), (119,105), (119,99)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x00690077
    .dw 0x00630077
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(150,119), (119,99), (119,92)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x00630077
    .dw 0x005C0077
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(150,119), (119,92), (120,88)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x005C0077
    .dw 0x00580078
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(150,119), (120,88), (122,84)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x00580078
    .dw 0x0054007A
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(150,119), (122,84), (126,81)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x0054007A
    .dw 0x0051007E
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(150,119), (126,81), (133,80)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x0051007E
    .dw 0x00500085
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(150,119), (133,80), (142,79)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x00500085
    .dw 0x004F008E
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(150,119), (142,79), (153,79)]
    .dw 0x2099CCFF
    .dw 0x00770096
    .dw 0x004F008E
    .dw 0x004F0099
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(134,105), (128,105), (130,106)]
    .dw 0x20FFFFFF
    .dw 0x00690086
    .dw 0x00690080
    .dw 0x006A0082
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(134,105), (130,106), (132,106)]
    .dw 0x20FFFFFF
    .dw 0x00690086
    .dw 0x006A0082
    .dw 0x006A0084
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(134,105), (132,106), (135,106)]
    .dw 0x20FFFFFF
    .dw 0x00690086
    .dw 0x006A0084
    .dw 0x006A0087
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(134,105), (135,106), (138,106)]
    .dw 0x20FFFFFF
    .dw 0x00690086
    .dw 0x006A0087
    .dw 0x006A008A
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(134,105), (138,106), (140,106)]
    .dw 0x20FFFFFF
    .dw 0x00690086
    .dw 0x006A008A
    .dw 0x006A008C
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(134,105), (142,106), (127,105)]
    .dw 0x20FFFFFF
    .dw 0x00690086
    .dw 0x006A008E
    .dw 0x0069007F
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(169,107), (164,107), (166,108)]
    .dw 0x20FFFFFF
    .dw 0x006B00A9
    .dw 0x006B00A4
    .dw 0x006C00A6
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(169,107), (166,108), (169,108)]
    .dw 0x20FFFFFF
    .dw 0x006B00A9
    .dw 0x006C00A6
    .dw 0x006C00A9
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(169,107), (169,108), (172,108)]
    .dw 0x20FFFFFF
    .dw 0x006B00A9
    .dw 0x006C00A9
    .dw 0x006C00AC
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(169,107), (172,108), (174,108)]
    .dw 0x20FFFFFF
    .dw 0x006B00A9
    .dw 0x006C00AC
    .dw 0x006C00AE
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(169,107), (174,108), (176,107)]
    .dw 0x20FFFFFF
    .dw 0x006B00A9
    .dw 0x006C00AE
    .dw 0x006B00B0
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(131,97), (122,97), (124,95)]
    .dw 0x20403020
    .dw 0x00610083
    .dw 0x0061007A
    .dw 0x005F007C
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(131,97), (124,95), (129,95)]
    .dw 0x20403020
    .dw 0x00610083
    .dw 0x005F007C
    .dw 0x005F0081
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(131,97), (129,95), (136,96)]
    .dw 0x20403020
    .dw 0x00610083
    .dw 0x005F0081
    .dw 0x00600088
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(131,97), (136,96), (143,98)]
    .dw 0x20403020
    .dw 0x00610083
    .dw 0x00600088
    .dw 0x0062008F
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(131,97), (143,98), (144,102)]
    .dw 0x20403020
    .dw 0x00610083
    .dw 0x0062008F
    .dw 0x00660090
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(131,97), (136,99), (130,98)]
    .dw 0x20403020
    .dw 0x00610083
    .dw 0x00630088
    .dw 0x00620082
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(131,97), (130,98), (126,98)]
    .dw 0x20403020
    .dw 0x00610083
    .dw 0x00620082
    .dw 0x0062007E
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(131,97), (126,98), (123,99)]
    .dw 0x20403020
    .dw 0x00610083
    .dw 0x0062007E
    .dw 0x0063007B
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(131,97), (123,99), (122,97)]
    .dw 0x20403020
    .dw 0x00610083
    .dw 0x0063007B
    .dw 0x0061007A
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(173,99), (184,99), (181,98)]
    .dw 0x20403020
    .dw 0x006300AD
    .dw 0x006300B8
    .dw 0x006200B5
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(173,99), (181,98), (176,97)]
    .dw 0x20403020
    .dw 0x006300AD
    .dw 0x006200B5
    .dw 0x006100B0
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(173,99), (176,97), (169,98)]
    .dw 0x20403020
    .dw 0x006300AD
    .dw 0x006100B0
    .dw 0x006200A9
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(173,99), (169,98), (160,99)]
    .dw 0x20403020
    .dw 0x006300AD
    .dw 0x006200A9
    .dw 0x006300A0
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(173,99), (160,99), (159,103)]
    .dw 0x20403020
    .dw 0x006300AD
    .dw 0x006300A0
    .dw 0x0067009F
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(173,99), (159,103), (168,101)]
    .dw 0x20403020
    .dw 0x006300AD
    .dw 0x0067009F
    .dw 0x006500A8
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(173,99), (168,101), (175,100)]
    .dw 0x20403020
    .dw 0x006300AD
    .dw 0x006500A8
    .dw 0x006400AF
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(173,99), (175,100), (179,100)]
    .dw 0x20403020
    .dw 0x006300AD
    .dw 0x006400AF
    .dw 0x006400B3
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(173,99), (179,100), (182,101)]
    .dw 0x20403020
    .dw 0x006300AD
    .dw 0x006400B3
    .dw 0x006500B6
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(173,99), (182,101), (184,99)]
    .dw 0x20403020
    .dw 0x006300AD
    .dw 0x006500B6
    .dw 0x006300B8
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(150,129), (150,132), (151,133)]
    .dw 0x207799DD
    .dw 0x00810096
    .dw 0x00840096
    .dw 0x00850097
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(150,129), (151,133), (139,128)]
    .dw 0x207799DD
    .dw 0x00810096
    .dw 0x00850097
    .dw 0x0080008B
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(150,129), (139,128), (163,129)]
    .dw 0x207799DD
    .dw 0x00810096
    .dw 0x0080008B
    .dw 0x008100A3
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(150,129), (163,129), (152,106)]
    .dw 0x207799DD
    .dw 0x00810096
    .dw 0x008100A3
    .dw 0x006A0098
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(150,129), (152,106), (151,111)]
    .dw 0x207799DD
    .dw 0x00810096
    .dw 0x006A0098
    .dw 0x006F0097
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(150,129), (151,111), (151,115)]
    .dw 0x207799DD
    .dw 0x00810096
    .dw 0x006F0097
    .dw 0x00730097
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(150,129), (151,115), (151,120)]
    .dw 0x207799DD
    .dw 0x00810096
    .dw 0x00730097
    .dw 0x00780097
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(150,129), (151,120), (151,124)]
    .dw 0x207799DD
    .dw 0x00810096
    .dw 0x00780097
    .dw 0x007C0097
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(150,129), (151,124), (150,129)]
    .dw 0x207799DD
    .dw 0x00810096
    .dw 0x007C0097
    .dw 0x00810096
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(150,129), (150,129), (150,133)]
    .dw 0x207799DD
    .dw 0x00810096
    .dw 0x00810096
    .dw 0x00850096
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(150,129), (150,133), (150,133)]
    .dw 0x207799DD
    .dw 0x00810096
    .dw 0x00850096
    .dw 0x00850096
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(151,137), (133,132), (134,137)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x00840085
    .dw 0x00890086
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(151,137), (134,137), (137,142)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x00890086
    .dw 0x008E0089
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(151,137), (137,142), (140,146)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x008E0089
    .dw 0x0092008C
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(151,137), (140,146), (144,149)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x0092008C
    .dw 0x00950090
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(151,137), (144,149), (149,149)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x00950090
    .dw 0x00950095
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(151,137), (149,149), (155,149)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x00950095
    .dw 0x0095009B
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(151,137), (155,149), (160,146)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x0095009B
    .dw 0x009200A0
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(151,137), (160,146), (164,142)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x009200A0
    .dw 0x008E00A4
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(151,137), (164,142), (167,138)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x008E00A4
    .dw 0x008A00A7
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(151,137), (167,138), (170,134)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x008A00A7
    .dw 0x008600AA
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(151,137), (170,134), (168,134)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x008600AA
    .dw 0x008600A8
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(151,137), (168,134), (165,134)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x008600A8
    .dw 0x008600A5
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(151,137), (165,134), (161,134)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x008600A5
    .dw 0x008600A1
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(151,137), (161,134), (156,135)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x008600A1
    .dw 0x0087009C
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(151,137), (156,135), (151,135)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x0087009C
    .dw 0x00870097
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(151,137), (151,135), (146,134)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x00870097
    .dw 0x00860092
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(151,137), (146,134), (141,133)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x00860092
    .dw 0x0085008D
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(151,137), (141,133), (138,133)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x0085008D
    .dw 0x0085008A
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(151,137), (138,133), (135,132)]
    .dw 0x200000FF
    .dw 0x00890097
    .dw 0x0085008A
    .dw 0x00840087
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 15: rec15 (104 poligonos) ---
Frame15_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(150,116), (152,72), (164,72)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x00480098
    .dw 0x004800A4
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(150,116), (164,72), (174,73)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x004800A4
    .dw 0x004900AE
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(150,116), (174,73), (182,76)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x004900AE
    .dw 0x004C00B6
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(150,116), (182,76), (187,80)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x004C00B6
    .dw 0x005000BB
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(150,116), (187,80), (189,86)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x005000BB
    .dw 0x005600BD
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(150,116), (189,86), (190,92)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x005600BD
    .dw 0x005C00BE
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(150,116), (190,92), (190,99)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x005C00BE
    .dw 0x006300BE
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(150,116), (190,99), (189,106)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x006300BE
    .dw 0x006A00BD
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(150,116), (189,106), (188,114)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x006A00BD
    .dw 0x007200BC
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(150,116), (188,114), (185,122)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x007200BC
    .dw 0x007A00B9
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(150,116), (185,122), (182,131)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x007A00B9
    .dw 0x008300B6
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(150,116), (182,131), (178,139)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x008300B6
    .dw 0x008B00B2
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(150,116), (178,139), (174,145)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x008B00B2
    .dw 0x009100AE
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(150,116), (174,145), (170,151)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x009100AE
    .dw 0x009700AA
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(150,116), (170,151), (166,155)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x009700AA
    .dw 0x009B00A6
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(150,116), (166,155), (161,159)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x009B00A6
    .dw 0x009F00A1
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(150,116), (161,159), (156,162)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x009F00A1
    .dw 0x00A2009C
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(150,116), (156,162), (150,162)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x00A2009C
    .dw 0x00A20096
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(150,116), (150,162), (144,161)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x00A20096
    .dw 0x00A10090
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(150,116), (144,161), (139,158)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x00A10090
    .dw 0x009E008B
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(150,116), (139,158), (136,154)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x009E008B
    .dw 0x009A0088
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(150,116), (136,154), (133,149)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x009A0088
    .dw 0x00950085
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(150,116), (133,149), (129,143)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x00950085
    .dw 0x008F0081
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(150,116), (129,143), (126,137)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x008F0081
    .dw 0x0089007E
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(150,116), (126,137), (123,129)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x0089007E
    .dw 0x0081007B
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(150,116), (123,129), (120,120)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x0081007B
    .dw 0x00780078
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(150,116), (120,120), (119,112)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x00780078
    .dw 0x00700077
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(150,116), (119,112), (118,104)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x00700077
    .dw 0x00680076
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(150,116), (118,104), (117,97)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x00680076
    .dw 0x00610075
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(150,116), (117,97), (117,89)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x00610075
    .dw 0x00590075
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(150,116), (117,89), (118,84)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x00590075
    .dw 0x00540076
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(150,116), (118,84), (120,78)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x00540076
    .dw 0x004E0078
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(150,116), (120,78), (124,74)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x004E0078
    .dw 0x004A007C
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(150,116), (124,74), (132,72)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x004A007C
    .dw 0x00480084
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(150,116), (132,72), (141,72)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x00480084
    .dw 0x0048008D
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(150,116), (141,72), (152,72)]
    .dw 0x2099CCFF
    .dw 0x00740096
    .dw 0x0048008D
    .dw 0x00480098
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (127,102), (128,103)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x0066007F
    .dw 0x00670080
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (128,103), (129,104)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x00670080
    .dw 0x00680081
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (129,104), (131,105)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x00680081
    .dw 0x00690083
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (131,105), (134,105)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x00690083
    .dw 0x00690086
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (134,105), (137,105)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x00690086
    .dw 0x00690089
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (137,105), (140,105)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x00690089
    .dw 0x0069008C
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (140,105), (142,105)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x0069008C
    .dw 0x0069008E
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (142,105), (142,104)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x0069008E
    .dw 0x0068008E
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(134,104), (142,104), (127,102)]
    .dw 0x20FFFFFF
    .dw 0x00680086
    .dw 0x0068008E
    .dw 0x0066007F
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(169,105), (161,105), (162,106)]
    .dw 0x20FFFFFF
    .dw 0x006900A9
    .dw 0x006900A1
    .dw 0x006A00A2
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(169,105), (162,106), (164,106)]
    .dw 0x20FFFFFF
    .dw 0x006900A9
    .dw 0x006A00A2
    .dw 0x006A00A4
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(169,105), (164,106), (167,107)]
    .dw 0x20FFFFFF
    .dw 0x006900A9
    .dw 0x006A00A4
    .dw 0x006B00A7
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(169,105), (167,107), (170,107)]
    .dw 0x20FFFFFF
    .dw 0x006900A9
    .dw 0x006B00A7
    .dw 0x006B00AA
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(169,105), (170,107), (173,107)]
    .dw 0x20FFFFFF
    .dw 0x006900A9
    .dw 0x006B00AA
    .dw 0x006B00AD
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(169,105), (173,107), (175,106)]
    .dw 0x20FFFFFF
    .dw 0x006900A9
    .dw 0x006B00AD
    .dw 0x006A00AF
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(169,105), (175,106), (176,105)]
    .dw 0x20FFFFFF
    .dw 0x006900A9
    .dw 0x006A00AF
    .dw 0x006900B0
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(169,105), (176,105), (178,103)]
    .dw 0x20FFFFFF
    .dw 0x006900A9
    .dw 0x006900B0
    .dw 0x006700B2
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(169,105), (178,103), (161,105)]
    .dw 0x20FFFFFF
    .dw 0x006900A9
    .dw 0x006700B2
    .dw 0x006900A1
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(129,89), (120,90), (123,87)]
    .dw 0x20403020
    .dw 0x00590081
    .dw 0x005A0078
    .dw 0x0057007B
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(129,89), (123,87), (127,86)]
    .dw 0x20403020
    .dw 0x00590081
    .dw 0x0057007B
    .dw 0x0056007F
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(129,89), (127,86), (134,88)]
    .dw 0x20403020
    .dw 0x00590081
    .dw 0x0056007F
    .dw 0x00580086
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(129,89), (134,88), (142,90)]
    .dw 0x20403020
    .dw 0x00590081
    .dw 0x00580086
    .dw 0x005A008E
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(129,89), (142,90), (143,95)]
    .dw 0x20403020
    .dw 0x00590081
    .dw 0x005A008E
    .dw 0x005F008F
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(129,89), (143,95), (134,91)]
    .dw 0x20403020
    .dw 0x00590081
    .dw 0x005F008F
    .dw 0x005B0086
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(129,89), (134,91), (128,90)]
    .dw 0x20403020
    .dw 0x00590081
    .dw 0x005B0086
    .dw 0x005A0080
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(129,89), (128,90), (124,90)]
    .dw 0x20403020
    .dw 0x00590081
    .dw 0x005A0080
    .dw 0x005A007C
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(129,89), (124,90), (122,92)]
    .dw 0x20403020
    .dw 0x00590081
    .dw 0x005A007C
    .dw 0x005C007A
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(129,89), (122,92), (120,90)]
    .dw 0x20403020
    .dw 0x00590081
    .dw 0x005C007A
    .dw 0x005A0078
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(175,90), (186,91), (183,88)]
    .dw 0x20403020
    .dw 0x005A00AF
    .dw 0x005B00BA
    .dw 0x005800B7
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(175,90), (183,88), (178,87)]
    .dw 0x20403020
    .dw 0x005A00AF
    .dw 0x005800B7
    .dw 0x005700B2
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(175,90), (178,87), (171,88)]
    .dw 0x20403020
    .dw 0x005A00AF
    .dw 0x005700B2
    .dw 0x005800AB
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(175,90), (171,88), (162,89)]
    .dw 0x20403020
    .dw 0x005A00AF
    .dw 0x005800AB
    .dw 0x005900A2
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(175,90), (162,89), (160,95)]
    .dw 0x20403020
    .dw 0x005A00AF
    .dw 0x005900A2
    .dw 0x005F00A0
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(175,90), (160,95), (170,91)]
    .dw 0x20403020
    .dw 0x005A00AF
    .dw 0x005F00A0
    .dw 0x005B00AA
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(175,90), (170,91), (177,90)]
    .dw 0x20403020
    .dw 0x005A00AF
    .dw 0x005B00AA
    .dw 0x005A00B1
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(175,90), (177,90), (181,91)]
    .dw 0x20403020
    .dw 0x005A00AF
    .dw 0x005A00B1
    .dw 0x005B00B5
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(175,90), (181,91), (184,93)]
    .dw 0x20403020
    .dw 0x005A00AF
    .dw 0x005B00B5
    .dw 0x005D00B8
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(175,90), (184,93), (186,91)]
    .dw 0x20403020
    .dw 0x005A00AF
    .dw 0x005D00B8
    .dw 0x005B00BA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(149,127), (149,130), (150,132)]
    .dw 0x207799DD
    .dw 0x007F0095
    .dw 0x00820095
    .dw 0x00840096
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(149,127), (150,132), (140,129)]
    .dw 0x207799DD
    .dw 0x007F0095
    .dw 0x00840096
    .dw 0x0081008C
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(149,127), (140,129), (160,130)]
    .dw 0x207799DD
    .dw 0x007F0095
    .dw 0x0081008C
    .dw 0x008200A0
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(149,127), (160,130), (151,101)]
    .dw 0x207799DD
    .dw 0x007F0095
    .dw 0x008200A0
    .dw 0x00650097
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(149,127), (151,101), (151,108)]
    .dw 0x207799DD
    .dw 0x007F0095
    .dw 0x00650097
    .dw 0x006C0097
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(149,127), (151,108), (150,113)]
    .dw 0x207799DD
    .dw 0x007F0095
    .dw 0x006C0097
    .dw 0x00710096
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(149,127), (150,113), (150,117)]
    .dw 0x207799DD
    .dw 0x007F0095
    .dw 0x00710096
    .dw 0x00750096
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(149,127), (150,117), (150,122)]
    .dw 0x207799DD
    .dw 0x007F0095
    .dw 0x00750096
    .dw 0x007A0096
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(149,127), (150,122), (149,127)]
    .dw 0x207799DD
    .dw 0x007F0095
    .dw 0x007A0096
    .dw 0x007F0095
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(149,127), (149,127), (149,132)]
    .dw 0x207799DD
    .dw 0x007F0095
    .dw 0x007F0095
    .dw 0x00840095
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(149,127), (149,132), (149,132)]
    .dw 0x207799DD
    .dw 0x007F0095
    .dw 0x00840095
    .dw 0x00840095
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(150,140), (136,140), (136,143)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x008C0088
    .dw 0x008F0088
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(150,140), (136,143), (137,146)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x008F0088
    .dw 0x00920089
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(150,140), (137,146), (140,149)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x00920089
    .dw 0x0095008C
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(150,140), (140,149), (144,151)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x0095008C
    .dw 0x00970090
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(150,140), (144,151), (149,152)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x00970090
    .dw 0x00980095
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(150,140), (149,152), (154,152)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x00980095
    .dw 0x0098009A
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(150,140), (154,152), (159,150)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x0098009A
    .dw 0x0096009F
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(150,140), (159,150), (162,147)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x0096009F
    .dw 0x009300A2
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(150,140), (162,147), (165,145)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x009300A2
    .dw 0x009100A5
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(150,140), (165,145), (166,143)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x009100A5
    .dw 0x008F00A6
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(150,140), (166,143), (165,141)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x008F00A6
    .dw 0x008D00A5
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(150,140), (165,141), (163,140)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x008D00A5
    .dw 0x008C00A3
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(150,140), (163,140), (160,139)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x008C00A3
    .dw 0x008B00A0
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(150,140), (160,139), (155,138)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x008B00A0
    .dw 0x008A009B
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(150,140), (155,138), (150,138)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x008A009B
    .dw 0x008A0096
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(150,140), (150,138), (146,137)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x008A0096
    .dw 0x00890092
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(150,140), (146,137), (141,137)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x00890092
    .dw 0x0089008D
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(150,140), (141,137), (138,138)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x0089008D
    .dw 0x008A008A
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(150,140), (138,138), (137,139)]
    .dw 0x200000FF
    .dw 0x008C0096
    .dw 0x008A008A
    .dw 0x008B0089
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 16: rec16 (101 poligonos) ---
Frame16_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(151,113), (154,68), (165,68)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x0044009A
    .dw 0x004400A5
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(151,113), (165,68), (175,69)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x004400A5
    .dw 0x004500AF
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(151,113), (175,69), (184,72)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x004500AF
    .dw 0x004800B8
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(151,113), (184,72), (188,76)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x004800B8
    .dw 0x004C00BC
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(151,113), (188,76), (191,82)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x004C00BC
    .dw 0x005200BF
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(151,113), (191,82), (192,88)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x005200BF
    .dw 0x005800C0
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(151,113), (192,88), (192,96)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x005800C0
    .dw 0x006000C0
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(151,113), (192,96), (190,103)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x006000C0
    .dw 0x006700BE
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(151,113), (190,103), (189,111)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x006700BE
    .dw 0x006F00BD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(151,113), (189,111), (187,120)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x006F00BD
    .dw 0x007800BB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(151,113), (187,120), (183,129)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x007800BB
    .dw 0x008100B7
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(151,113), (183,129), (179,137)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x008100B7
    .dw 0x008900B3
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(151,113), (179,137), (175,143)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x008900B3
    .dw 0x008F00AF
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(151,113), (175,143), (170,149)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x008F00AF
    .dw 0x009500AA
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(151,113), (170,149), (166,153)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x009500AA
    .dw 0x009900A6
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(151,113), (166,153), (162,157)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x009900A6
    .dw 0x009D00A2
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(151,113), (162,157), (157,160)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x009D00A2
    .dw 0x00A0009D
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(151,113), (157,160), (151,160)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x00A0009D
    .dw 0x00A00097
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(151,113), (151,160), (144,159)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x00A00097
    .dw 0x009F0090
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(151,113), (144,159), (140,156)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x009F0090
    .dw 0x009C008C
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(151,113), (140,156), (136,152)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x009C008C
    .dw 0x00980088
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(151,113), (136,152), (133,147)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x00980088
    .dw 0x00930085
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(151,113), (133,147), (129,141)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x00930085
    .dw 0x008D0081
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(151,113), (129,141), (126,135)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x008D0081
    .dw 0x0087007E
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(151,113), (126,135), (123,127)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x0087007E
    .dw 0x007F007B
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(151,113), (123,127), (121,118)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x007F007B
    .dw 0x00760079
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(151,113), (121,118), (119,109)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x00760079
    .dw 0x006D0077
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(151,113), (119,109), (119,101)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x006D0077
    .dw 0x00650077
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(151,113), (119,101), (118,94)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x00650077
    .dw 0x005E0076
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(151,113), (118,94), (118,86)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x005E0076
    .dw 0x00560076
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(151,113), (118,86), (119,80)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x00560076
    .dw 0x00500077
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(151,113), (119,80), (121,75)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x00500077
    .dw 0x004B0079
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(151,113), (121,75), (126,70)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x004B0079
    .dw 0x0046007E
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(151,113), (126,70), (133,68)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x0046007E
    .dw 0x00440085
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(151,113), (133,68), (143,67)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x00440085
    .dw 0x0043008F
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(151,113), (143,67), (154,68)]
    .dw 0x2099CCFF
    .dw 0x00710097
    .dw 0x0043008F
    .dw 0x0044009A
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(134,101), (127,98), (128,100)]
    .dw 0x20FFFFFF
    .dw 0x00650086
    .dw 0x0062007F
    .dw 0x00640080
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(134,101), (128,100), (129,101)]
    .dw 0x20FFFFFF
    .dw 0x00650086
    .dw 0x00640080
    .dw 0x00650081
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(134,101), (129,101), (131,102)]
    .dw 0x20FFFFFF
    .dw 0x00650086
    .dw 0x00650081
    .dw 0x00660083
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(134,101), (131,102), (134,103)]
    .dw 0x20FFFFFF
    .dw 0x00650086
    .dw 0x00660083
    .dw 0x00670086
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(134,101), (134,103), (137,102)]
    .dw 0x20FFFFFF
    .dw 0x00650086
    .dw 0x00670086
    .dw 0x00660089
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(134,101), (137,102), (140,102)]
    .dw 0x20FFFFFF
    .dw 0x00650086
    .dw 0x00660089
    .dw 0x0066008C
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(134,101), (140,102), (142,102)]
    .dw 0x20FFFFFF
    .dw 0x00650086
    .dw 0x0066008C
    .dw 0x0066008E
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(134,101), (143,102), (127,98)]
    .dw 0x20FFFFFF
    .dw 0x00650086
    .dw 0x0066008F
    .dw 0x0062007F
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(171,102), (163,102), (164,103)]
    .dw 0x20FFFFFF
    .dw 0x006600AB
    .dw 0x006600A3
    .dw 0x006700A4
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(171,102), (164,103), (166,103)]
    .dw 0x20FFFFFF
    .dw 0x006600AB
    .dw 0x006700A4
    .dw 0x006700A6
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(171,102), (166,103), (169,104)]
    .dw 0x20FFFFFF
    .dw 0x006600AB
    .dw 0x006700A6
    .dw 0x006800A9
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(171,102), (169,104), (171,104)]
    .dw 0x20FFFFFF
    .dw 0x006600AB
    .dw 0x006800A9
    .dw 0x006800AB
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(171,102), (171,104), (175,103)]
    .dw 0x20FFFFFF
    .dw 0x006600AB
    .dw 0x006800AB
    .dw 0x006700AF
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(171,102), (175,103), (177,102)]
    .dw 0x20FFFFFF
    .dw 0x006600AB
    .dw 0x006700AF
    .dw 0x006600B1
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(171,102), (177,102), (178,101)]
    .dw 0x20FFFFFF
    .dw 0x006600AB
    .dw 0x006600B1
    .dw 0x006500B2
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(171,102), (178,101), (179,100)]
    .dw 0x20FFFFFF
    .dw 0x006600AB
    .dw 0x006500B2
    .dw 0x006400B3
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(171,102), (179,100), (163,102)]
    .dw 0x20FFFFFF
    .dw 0x006600AB
    .dw 0x006400B3
    .dw 0x006600A3
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(131,85), (122,86), (124,83)]
    .dw 0x20403020
    .dw 0x00550083
    .dw 0x0056007A
    .dw 0x0053007C
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(131,85), (124,83), (129,82)]
    .dw 0x20403020
    .dw 0x00550083
    .dw 0x0053007C
    .dw 0x00520081
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(131,85), (129,82), (135,83)]
    .dw 0x20403020
    .dw 0x00550083
    .dw 0x00520081
    .dw 0x00530087
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(131,85), (135,83), (144,85)]
    .dw 0x20403020
    .dw 0x00550083
    .dw 0x00530087
    .dw 0x00550090
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(131,85), (144,85), (145,90)]
    .dw 0x20403020
    .dw 0x00550083
    .dw 0x00550090
    .dw 0x005A0091
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(131,85), (145,90), (136,86)]
    .dw 0x20403020
    .dw 0x00550083
    .dw 0x005A0091
    .dw 0x00560088
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(131,85), (126,86), (123,88)]
    .dw 0x20403020
    .dw 0x00550083
    .dw 0x0056007E
    .dw 0x0058007B
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(131,85), (123,88), (122,86)]
    .dw 0x20403020
    .dw 0x00550083
    .dw 0x0058007B
    .dw 0x0056007A
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(176,85), (187,87), (184,84)]
    .dw 0x20403020
    .dw 0x005500B0
    .dw 0x005700BB
    .dw 0x005400B8
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(176,85), (184,84), (179,82)]
    .dw 0x20403020
    .dw 0x005500B0
    .dw 0x005400B8
    .dw 0x005200B3
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(176,85), (179,82), (172,83)]
    .dw 0x20403020
    .dw 0x005500B0
    .dw 0x005200B3
    .dw 0x005300AC
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(176,85), (172,83), (163,84)]
    .dw 0x20403020
    .dw 0x005500B0
    .dw 0x005300AC
    .dw 0x005400A3
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(176,85), (163,84), (162,90)]
    .dw 0x20403020
    .dw 0x005500B0
    .dw 0x005400A3
    .dw 0x005A00A2
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(176,85), (162,90), (171,86)]
    .dw 0x20403020
    .dw 0x005500B0
    .dw 0x005A00A2
    .dw 0x005600AB
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(176,85), (171,86), (178,86)]
    .dw 0x20403020
    .dw 0x005500B0
    .dw 0x005600AB
    .dw 0x005600B2
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(176,85), (178,86), (182,87)]
    .dw 0x20403020
    .dw 0x005500B0
    .dw 0x005600B2
    .dw 0x005700B6
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(176,85), (182,87), (185,89)]
    .dw 0x20403020
    .dw 0x005500B0
    .dw 0x005700B6
    .dw 0x005900B9
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(176,85), (185,89), (187,87)]
    .dw 0x20403020
    .dw 0x005500B0
    .dw 0x005900B9
    .dw 0x005700BB
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(151,124), (150,127), (151,129)]
    .dw 0x207799DD
    .dw 0x007C0097
    .dw 0x007F0096
    .dw 0x00810097
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(151,124), (151,129), (141,126)]
    .dw 0x207799DD
    .dw 0x007C0097
    .dw 0x00810097
    .dw 0x007E008D
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(151,124), (141,126), (161,127)]
    .dw 0x207799DD
    .dw 0x007C0097
    .dw 0x007E008D
    .dw 0x007F00A1
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(151,124), (161,127), (153,97)]
    .dw 0x207799DD
    .dw 0x007C0097
    .dw 0x007F00A1
    .dw 0x00610099
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(151,124), (153,97), (152,104)]
    .dw 0x207799DD
    .dw 0x007C0097
    .dw 0x00610099
    .dw 0x00680098
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(151,124), (152,104), (152,109)]
    .dw 0x207799DD
    .dw 0x007C0097
    .dw 0x00680098
    .dw 0x006D0098
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(151,124), (152,109), (151,114)]
    .dw 0x207799DD
    .dw 0x007C0097
    .dw 0x006D0098
    .dw 0x00720097
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(151,124), (151,114), (151,118)]
    .dw 0x207799DD
    .dw 0x007C0097
    .dw 0x00720097
    .dw 0x00760097
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(151,124), (151,118), (151,124)]
    .dw 0x207799DD
    .dw 0x007C0097
    .dw 0x00760097
    .dw 0x007C0097
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(151,124), (151,124), (150,129)]
    .dw 0x207799DD
    .dw 0x007C0097
    .dw 0x007C0097
    .dw 0x00810096
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(151,124), (150,129), (151,129)]
    .dw 0x207799DD
    .dw 0x007C0097
    .dw 0x00810096
    .dw 0x00810097
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(151,139), (138,140), (139,142)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x008C008A
    .dw 0x008E008B
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(151,139), (139,142), (140,145)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x008E008B
    .dw 0x0091008C
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(151,139), (140,145), (142,148)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x0091008C
    .dw 0x0094008E
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(151,139), (142,148), (146,150)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x0094008E
    .dw 0x00960092
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(151,139), (146,150), (151,151)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x00960092
    .dw 0x00970097
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(151,139), (151,151), (155,151)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x00970097
    .dw 0x0097009B
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(151,139), (155,151), (159,149)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x0097009B
    .dw 0x0095009F
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(151,139), (159,149), (162,146)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x0095009F
    .dw 0x009200A2
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(151,139), (162,146), (163,143)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x009200A2
    .dw 0x008F00A3
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(151,139), (163,143), (164,141)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x008F00A3
    .dw 0x008D00A4
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(151,139), (164,141), (163,140)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x008D00A4
    .dw 0x008C00A3
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(151,139), (163,140), (161,138)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x008C00A3
    .dw 0x008A00A1
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(151,139), (161,138), (159,137)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x008A00A1
    .dw 0x0089009F
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(151,139), (159,137), (155,136)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x0089009F
    .dw 0x0088009B
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(151,139), (155,136), (151,137)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x0088009B
    .dw 0x00890097
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(151,139), (151,137), (147,136)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x00890097
    .dw 0x00880093
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(151,139), (147,136), (143,136)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x00880093
    .dw 0x0088008F
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(151,139), (143,136), (141,137)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x0088008F
    .dw 0x0089008D
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(151,139), (141,137), (139,138)]
    .dw 0x200000FF
    .dw 0x008B0097
    .dw 0x0089008D
    .dw 0x008A008B
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 17: rec17 (102 poligonos) ---
Frame17_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(150,112), (152,66), (164,66)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x00420098
    .dw 0x004200A4
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(150,112), (164,66), (174,68)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x004200A4
    .dw 0x004400AE
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(150,112), (174,68), (183,70)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x004400AE
    .dw 0x004600B7
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(150,112), (183,70), (188,75)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x004600B7
    .dw 0x004B00BC
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(150,112), (188,75), (191,81)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x004B00BC
    .dw 0x005100BF
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(150,112), (191,81), (192,87)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x005100BF
    .dw 0x005700C0
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(150,112), (192,87), (192,95)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x005700C0
    .dw 0x005F00C0
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(150,112), (192,95), (191,103)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x005F00C0
    .dw 0x006700BF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(150,112), (191,103), (189,112)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x006700BF
    .dw 0x007000BD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(150,112), (189,112), (187,120)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x007000BD
    .dw 0x007800BB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(150,112), (187,120), (183,130)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x007800BB
    .dw 0x008200B7
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(150,112), (183,130), (179,138)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x008200B7
    .dw 0x008A00B3
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(150,112), (179,138), (175,145)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x008A00B3
    .dw 0x009100AF
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(150,112), (175,145), (171,151)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x009100AF
    .dw 0x009700AB
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(150,112), (171,151), (167,155)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x009700AB
    .dw 0x009B00A7
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(150,112), (167,155), (162,160)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x009B00A7
    .dw 0x00A000A2
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(150,112), (162,160), (157,163)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x00A000A2
    .dw 0x00A3009D
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(150,112), (157,163), (151,164)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x00A3009D
    .dw 0x00A40097
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(150,112), (151,164), (144,162)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x00A40097
    .dw 0x00A20090
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(150,112), (144,162), (140,159)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x00A20090
    .dw 0x009F008C
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(150,112), (140,159), (137,154)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x009F008C
    .dw 0x009A0089
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(150,112), (137,154), (134,149)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x009A0089
    .dw 0x00950086
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(150,112), (134,149), (130,143)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x00950086
    .dw 0x008F0082
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(150,112), (130,143), (127,136)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x008F0082
    .dw 0x0088007F
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(150,112), (127,136), (124,128)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x0088007F
    .dw 0x0080007C
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(150,112), (124,128), (122,118)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x0080007C
    .dw 0x0076007A
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(150,112), (122,118), (120,109)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x0076007A
    .dw 0x006D0078
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(150,112), (120,109), (119,101)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x006D0078
    .dw 0x00650077
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(150,112), (119,101), (118,94)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x00650077
    .dw 0x005E0076
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(150,112), (118,94), (118,86)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x005E0076
    .dw 0x00560076
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(150,112), (118,86), (119,79)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x00560076
    .dw 0x004F0077
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(150,112), (119,79), (121,73)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x004F0077
    .dw 0x00490079
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(150,112), (121,73), (125,69)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x00490079
    .dw 0x0045007D
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(150,112), (125,69), (132,67)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x0045007D
    .dw 0x00430084
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(150,112), (132,67), (141,66)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x00430084
    .dw 0x0042008D
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(150,112), (141,66), (152,66)]
    .dw 0x2099CCFF
    .dw 0x00700096
    .dw 0x0042008D
    .dw 0x00420098
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(134,100), (127,97), (128,99)]
    .dw 0x20FFFFFF
    .dw 0x00640086
    .dw 0x0061007F
    .dw 0x00630080
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(134,100), (128,99), (129,100)]
    .dw 0x20FFFFFF
    .dw 0x00640086
    .dw 0x00630080
    .dw 0x00640081
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(134,100), (129,100), (131,101)]
    .dw 0x20FFFFFF
    .dw 0x00640086
    .dw 0x00640081
    .dw 0x00650083
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(134,100), (131,101), (134,102)]
    .dw 0x20FFFFFF
    .dw 0x00640086
    .dw 0x00650083
    .dw 0x00660086
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(134,100), (134,102), (137,102)]
    .dw 0x20FFFFFF
    .dw 0x00640086
    .dw 0x00660086
    .dw 0x00660089
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(134,100), (137,102), (140,101)]
    .dw 0x20FFFFFF
    .dw 0x00640086
    .dw 0x00660089
    .dw 0x0065008C
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(134,100), (140,101), (142,101)]
    .dw 0x20FFFFFF
    .dw 0x00640086
    .dw 0x0065008C
    .dw 0x0065008E
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(134,100), (142,101), (143,100)]
    .dw 0x20FFFFFF
    .dw 0x00640086
    .dw 0x0065008E
    .dw 0x0064008F
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(134,100), (143,100), (127,97)]
    .dw 0x20FFFFFF
    .dw 0x00640086
    .dw 0x0064008F
    .dw 0x0061007F
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(170,101), (163,101), (163,102)]
    .dw 0x20FFFFFF
    .dw 0x006500AA
    .dw 0x006500A3
    .dw 0x006600A3
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(170,101), (163,102), (165,102)]
    .dw 0x20FFFFFF
    .dw 0x006500AA
    .dw 0x006600A3
    .dw 0x006600A5
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(170,101), (165,102), (168,103)]
    .dw 0x20FFFFFF
    .dw 0x006500AA
    .dw 0x006600A5
    .dw 0x006700A8
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(170,101), (168,103), (171,103)]
    .dw 0x20FFFFFF
    .dw 0x006500AA
    .dw 0x006700A8
    .dw 0x006700AB
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(170,101), (171,103), (174,103)]
    .dw 0x20FFFFFF
    .dw 0x006500AA
    .dw 0x006700AB
    .dw 0x006700AE
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(170,101), (174,103), (176,102)]
    .dw 0x20FFFFFF
    .dw 0x006500AA
    .dw 0x006700AE
    .dw 0x006600B0
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(170,101), (176,102), (178,101)]
    .dw 0x20FFFFFF
    .dw 0x006500AA
    .dw 0x006600B0
    .dw 0x006500B2
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(170,101), (178,101), (179,99)]
    .dw 0x20FFFFFF
    .dw 0x006500AA
    .dw 0x006500B2
    .dw 0x006300B3
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(170,101), (179,99), (163,101)]
    .dw 0x20FFFFFF
    .dw 0x006500AA
    .dw 0x006300B3
    .dw 0x006500A3
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(130,83), (122,84), (124,81)]
    .dw 0x20403020
    .dw 0x00530082
    .dw 0x0054007A
    .dw 0x0051007C
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(130,83), (124,81), (128,80)]
    .dw 0x20403020
    .dw 0x00530082
    .dw 0x0051007C
    .dw 0x00500080
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(130,83), (128,80), (134,81)]
    .dw 0x20403020
    .dw 0x00530082
    .dw 0x00500080
    .dw 0x00510086
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(130,83), (134,81), (143,83)]
    .dw 0x20403020
    .dw 0x00530082
    .dw 0x00510086
    .dw 0x0053008F
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(130,83), (143,83), (144,88)]
    .dw 0x20403020
    .dw 0x00530082
    .dw 0x0053008F
    .dw 0x00580090
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(130,83), (144,88), (135,84)]
    .dw 0x20403020
    .dw 0x00530082
    .dw 0x00580090
    .dw 0x00540087
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(130,83), (125,84), (123,87)]
    .dw 0x20403020
    .dw 0x00530082
    .dw 0x0054007D
    .dw 0x0057007B
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(130,83), (123,87), (122,84)]
    .dw 0x20403020
    .dw 0x00530082
    .dw 0x0057007B
    .dw 0x0054007A
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(175,84), (187,86), (184,82)]
    .dw 0x20403020
    .dw 0x005400AF
    .dw 0x005600BB
    .dw 0x005200B8
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(175,84), (184,82), (179,81)]
    .dw 0x20403020
    .dw 0x005400AF
    .dw 0x005200B8
    .dw 0x005100B3
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(175,84), (179,81), (171,81)]
    .dw 0x20403020
    .dw 0x005400AF
    .dw 0x005100B3
    .dw 0x005100AB
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(175,84), (171,81), (162,82)]
    .dw 0x20403020
    .dw 0x005400AF
    .dw 0x005100AB
    .dw 0x005200A2
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(175,84), (162,82), (161,88)]
    .dw 0x20403020
    .dw 0x005400AF
    .dw 0x005200A2
    .dw 0x005800A1
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(175,84), (161,88), (171,85)]
    .dw 0x20403020
    .dw 0x005400AF
    .dw 0x005800A1
    .dw 0x005500AB
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(175,84), (171,85), (177,84)]
    .dw 0x20403020
    .dw 0x005400AF
    .dw 0x005500AB
    .dw 0x005400B1
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(175,84), (177,84), (182,86)]
    .dw 0x20403020
    .dw 0x005400AF
    .dw 0x005400B1
    .dw 0x005600B6
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(175,84), (182,86), (185,88)]
    .dw 0x20403020
    .dw 0x005400AF
    .dw 0x005600B6
    .dw 0x005800B9
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(175,84), (185,88), (187,86)]
    .dw 0x20403020
    .dw 0x005400AF
    .dw 0x005800B9
    .dw 0x005600BB
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(150,123), (150,126), (150,129)]
    .dw 0x207799DD
    .dw 0x007B0096
    .dw 0x007E0096
    .dw 0x00810096
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(150,123), (150,129), (141,126)]
    .dw 0x207799DD
    .dw 0x007B0096
    .dw 0x00810096
    .dw 0x007E008D
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(150,123), (141,126), (159,127)]
    .dw 0x207799DD
    .dw 0x007B0096
    .dw 0x007E008D
    .dw 0x007F009F
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(150,123), (159,127), (151,96)]
    .dw 0x207799DD
    .dw 0x007B0096
    .dw 0x007F009F
    .dw 0x00600097
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(150,123), (151,96), (151,103)]
    .dw 0x207799DD
    .dw 0x007B0096
    .dw 0x00600097
    .dw 0x00670097
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(150,123), (151,103), (151,108)]
    .dw 0x207799DD
    .dw 0x007B0096
    .dw 0x00670097
    .dw 0x006C0097
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(150,123), (151,108), (150,113)]
    .dw 0x207799DD
    .dw 0x007B0096
    .dw 0x006C0097
    .dw 0x00710096
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(150,123), (150,113), (150,117)]
    .dw 0x207799DD
    .dw 0x007B0096
    .dw 0x00710096
    .dw 0x00750096
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(150,123), (150,117), (150,123)]
    .dw 0x207799DD
    .dw 0x007B0096
    .dw 0x00750096
    .dw 0x007B0096
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(150,123), (150,123), (150,128)]
    .dw 0x207799DD
    .dw 0x007B0096
    .dw 0x007B0096
    .dw 0x00800096
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(150,123), (150,128), (150,128)]
    .dw 0x207799DD
    .dw 0x007B0096
    .dw 0x00800096
    .dw 0x00800096
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(149,139), (139,144), (139,147)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x0090008B
    .dw 0x0093008B
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(149,139), (139,147), (140,150)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x0093008B
    .dw 0x0096008C
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(149,139), (140,150), (141,153)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x0096008C
    .dw 0x0099008D
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(149,139), (141,153), (144,154)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x0099008D
    .dw 0x009A0090
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(149,139), (144,154), (148,155)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x009A0090
    .dw 0x009B0094
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(149,139), (148,155), (153,154)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x009B0094
    .dw 0x009A0099
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(149,139), (153,154), (157,153)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x009A0099
    .dw 0x0099009D
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(149,139), (157,153), (160,150)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x0099009D
    .dw 0x009600A0
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(149,139), (160,150), (162,148)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x009600A0
    .dw 0x009400A2
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(149,139), (162,148), (163,145)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x009400A2
    .dw 0x009100A3
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(149,139), (163,145), (162,142)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x009100A3
    .dw 0x008E00A2
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(149,139), (162,142), (160,140)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x008E00A2
    .dw 0x008C00A0
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(149,139), (160,140), (158,138)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x008C00A0
    .dw 0x008A009E
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(149,139), (158,138), (153,136)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x008A009E
    .dw 0x00880099
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(149,139), (153,136), (149,136)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x00880099
    .dw 0x00880095
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(149,139), (149,136), (146,136)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x00880095
    .dw 0x00880092
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(149,139), (146,136), (142,137)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x00880092
    .dw 0x0089008E
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(149,139), (142,137), (140,139)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x0089008E
    .dw 0x008B008C
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(149,139), (140,139), (139,142)]
    .dw 0x200000FF
    .dw 0x008B0095
    .dw 0x008B008C
    .dw 0x008E008B
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 18: rec18 (100 poligonos) ---
Frame18_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(152,107), (154,60), (166,61)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x003C009A
    .dw 0x003D00A6
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(152,107), (166,61), (175,62)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x003D00A6
    .dw 0x003E00AF
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(152,107), (175,62), (183,65)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x003E00AF
    .dw 0x004100B7
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(152,107), (183,65), (188,69)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x004100B7
    .dw 0x004500BC
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(152,107), (188,69), (190,76)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x004500BC
    .dw 0x004C00BE
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(152,107), (190,76), (191,82)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x004C00BE
    .dw 0x005200BF
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(152,107), (191,82), (191,90)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x005200BF
    .dw 0x005A00BF
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(152,107), (191,90), (190,98)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x005A00BF
    .dw 0x006200BE
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(152,107), (190,98), (189,106)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x006200BE
    .dw 0x006A00BD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(152,107), (189,106), (186,115)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x006A00BD
    .dw 0x007300BA
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(152,107), (186,115), (183,125)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x007300BA
    .dw 0x007D00B7
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(152,107), (183,125), (179,133)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x007D00B7
    .dw 0x008500B3
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(152,107), (179,133), (175,140)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x008500B3
    .dw 0x008C00AF
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(152,107), (175,140), (170,146)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x008C00AF
    .dw 0x009200AA
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(152,107), (170,146), (167,151)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x009200AA
    .dw 0x009700A7
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(152,107), (167,151), (163,155)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x009700A7
    .dw 0x009B00A3
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(152,107), (163,155), (158,158)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x009B00A3
    .dw 0x009E009E
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(152,107), (158,158), (151,159)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x009E009E
    .dw 0x009F0097
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(152,107), (151,159), (145,158)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x009F0097
    .dw 0x009E0091
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(152,107), (145,158), (141,155)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x009E0091
    .dw 0x009B008D
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(152,107), (141,155), (137,150)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x009B008D
    .dw 0x00960089
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(152,107), (137,150), (134,145)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x00960089
    .dw 0x00910086
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(152,107), (134,145), (130,139)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x00910086
    .dw 0x008B0082
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(152,107), (130,139), (127,132)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x008B0082
    .dw 0x0084007F
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(152,107), (127,132), (124,123)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x0084007F
    .dw 0x007B007C
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(152,107), (124,123), (121,113)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x007B007C
    .dw 0x00710079
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(152,107), (121,113), (120,104)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x00710079
    .dw 0x00680078
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(152,107), (120,104), (119,96)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x00680078
    .dw 0x00600077
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(152,107), (119,96), (118,88)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x00600077
    .dw 0x00580076
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(152,107), (118,88), (118,80)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x00580076
    .dw 0x00500076
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(152,107), (118,80), (119,74)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x00500076
    .dw 0x004A0077
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(152,107), (119,74), (122,68)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x004A0077
    .dw 0x0044007A
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(152,107), (122,68), (126,63)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x0044007A
    .dw 0x003F007E
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(152,107), (126,63), (134,61)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x003F007E
    .dw 0x003D0086
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(152,107), (134,61), (143,60)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x003D0086
    .dw 0x003C008F
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(152,107), (143,60), (154,60)]
    .dw 0x2099CCFF
    .dw 0x006B0098
    .dw 0x003C008F
    .dw 0x003C009A
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(135,94), (128,92), (129,93)]
    .dw 0x20FFFFFF
    .dw 0x005E0087
    .dw 0x005C0080
    .dw 0x005D0081
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(135,94), (129,93), (130,94)]
    .dw 0x20FFFFFF
    .dw 0x005E0087
    .dw 0x005D0081
    .dw 0x005E0082
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(135,94), (130,94), (132,95)]
    .dw 0x20FFFFFF
    .dw 0x005E0087
    .dw 0x005E0082
    .dw 0x005F0084
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(135,94), (132,95), (135,96)]
    .dw 0x20FFFFFF
    .dw 0x005E0087
    .dw 0x005F0084
    .dw 0x00600087
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(135,94), (135,96), (138,96)]
    .dw 0x20FFFFFF
    .dw 0x005E0087
    .dw 0x00600087
    .dw 0x0060008A
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(135,94), (138,96), (141,95)]
    .dw 0x20FFFFFF
    .dw 0x005E0087
    .dw 0x0060008A
    .dw 0x005F008D
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(135,94), (141,95), (143,95)]
    .dw 0x20FFFFFF
    .dw 0x005E0087
    .dw 0x005F008D
    .dw 0x005F008F
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(135,94), (144,95), (128,92)]
    .dw 0x20FFFFFF
    .dw 0x005E0087
    .dw 0x005F0090
    .dw 0x005C0080
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(171,96), (164,96), (166,97)]
    .dw 0x20FFFFFF
    .dw 0x006000AB
    .dw 0x006000A4
    .dw 0x006100A6
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(171,96), (166,97), (169,97)]
    .dw 0x20FFFFFF
    .dw 0x006000AB
    .dw 0x006100A6
    .dw 0x006100A9
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(171,96), (169,97), (172,98)]
    .dw 0x20FFFFFF
    .dw 0x006000AB
    .dw 0x006100A9
    .dw 0x006200AC
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(171,96), (172,98), (175,97)]
    .dw 0x20FFFFFF
    .dw 0x006000AB
    .dw 0x006200AC
    .dw 0x006100AF
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(171,96), (175,97), (177,96)]
    .dw 0x20FFFFFF
    .dw 0x006000AB
    .dw 0x006100AF
    .dw 0x006000B1
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(171,96), (177,96), (178,95)]
    .dw 0x20FFFFFF
    .dw 0x006000AB
    .dw 0x006000B1
    .dw 0x005F00B2
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(171,96), (178,95), (179,94)]
    .dw 0x20FFFFFF
    .dw 0x006000AB
    .dw 0x005F00B2
    .dw 0x005E00B3
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(171,96), (179,94), (164,96)]
    .dw 0x20FFFFFF
    .dw 0x006000AB
    .dw 0x005E00B3
    .dw 0x006000A4
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(132,77), (123,78), (125,75)]
    .dw 0x20403020
    .dw 0x004D0084
    .dw 0x004E007B
    .dw 0x004B007D
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(132,77), (125,75), (130,73)]
    .dw 0x20403020
    .dw 0x004D0084
    .dw 0x004B007D
    .dw 0x00490082
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(132,77), (130,73), (136,74)]
    .dw 0x20403020
    .dw 0x004D0084
    .dw 0x00490082
    .dw 0x004A0088
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(132,77), (136,74), (145,76)]
    .dw 0x20403020
    .dw 0x004D0084
    .dw 0x004A0088
    .dw 0x004C0091
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(132,77), (145,76), (146,82)]
    .dw 0x20403020
    .dw 0x004D0084
    .dw 0x004C0091
    .dw 0x00520092
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(132,77), (146,82), (137,77)]
    .dw 0x20403020
    .dw 0x004D0084
    .dw 0x00520092
    .dw 0x004D0089
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(132,77), (126,78), (124,81)]
    .dw 0x20403020
    .dw 0x004D0084
    .dw 0x004E007E
    .dw 0x0051007C
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(132,77), (124,81), (123,78)]
    .dw 0x20403020
    .dw 0x004D0084
    .dw 0x0051007C
    .dw 0x004E007B
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(176,78), (187,80), (184,76)]
    .dw 0x20403020
    .dw 0x004E00B0
    .dw 0x005000BB
    .dw 0x004C00B8
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(176,78), (184,76), (179,75)]
    .dw 0x20403020
    .dw 0x004E00B0
    .dw 0x004C00B8
    .dw 0x004B00B3
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(176,78), (179,75), (172,75)]
    .dw 0x20403020
    .dw 0x004E00B0
    .dw 0x004B00B3
    .dw 0x004B00AC
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(176,78), (172,75), (163,76)]
    .dw 0x20403020
    .dw 0x004E00B0
    .dw 0x004B00AC
    .dw 0x004C00A3
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(176,78), (163,76), (162,82)]
    .dw 0x20403020
    .dw 0x004E00B0
    .dw 0x004C00A3
    .dw 0x005200A2
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(176,78), (162,82), (172,79)]
    .dw 0x20403020
    .dw 0x004E00B0
    .dw 0x005200A2
    .dw 0x004F00AC
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(176,78), (172,79), (178,78)]
    .dw 0x20403020
    .dw 0x004E00B0
    .dw 0x004F00AC
    .dw 0x004E00B2
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(176,78), (178,78), (182,80)]
    .dw 0x20403020
    .dw 0x004E00B0
    .dw 0x004E00B2
    .dw 0x005000B6
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(176,78), (182,80), (185,83)]
    .dw 0x20403020
    .dw 0x004E00B0
    .dw 0x005000B6
    .dw 0x005300B9
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(176,78), (185,83), (187,80)]
    .dw 0x20403020
    .dw 0x004E00B0
    .dw 0x005300B9
    .dw 0x005000BB
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(152,118), (152,122), (152,124)]
    .dw 0x207799DD
    .dw 0x00760098
    .dw 0x007A0098
    .dw 0x007C0098
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(152,118), (152,124), (142,121)]
    .dw 0x207799DD
    .dw 0x00760098
    .dw 0x007C0098
    .dw 0x0079008E
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(152,118), (142,121), (162,122)]
    .dw 0x207799DD
    .dw 0x00760098
    .dw 0x0079008E
    .dw 0x007A00A2
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(152,118), (162,122), (153,91)]
    .dw 0x207799DD
    .dw 0x00760098
    .dw 0x007A00A2
    .dw 0x005B0099
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(152,118), (153,91), (153,98)]
    .dw 0x207799DD
    .dw 0x00760098
    .dw 0x005B0099
    .dw 0x00620099
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(152,118), (153,98), (153,103)]
    .dw 0x207799DD
    .dw 0x00760098
    .dw 0x00620099
    .dw 0x00670099
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(152,118), (153,103), (153,108)]
    .dw 0x207799DD
    .dw 0x00760098
    .dw 0x00670099
    .dw 0x006C0099
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(152,118), (153,108), (152,113)]
    .dw 0x207799DD
    .dw 0x00760098
    .dw 0x006C0099
    .dw 0x00710098
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(152,118), (152,113), (152,118)]
    .dw 0x207799DD
    .dw 0x00760098
    .dw 0x00710098
    .dw 0x00760098
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(152,118), (152,118), (152,124)]
    .dw 0x207799DD
    .dw 0x00760098
    .dw 0x00760098
    .dw 0x007C0098
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(152,118), (152,124), (152,124)]
    .dw 0x207799DD
    .dw 0x00760098
    .dw 0x007C0098
    .dw 0x007C0098
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(151,132), (138,135), (138,140)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x0087008A
    .dw 0x008C008A
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(151,132), (138,140), (139,145)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x008C008A
    .dw 0x0091008B
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(151,132), (139,145), (142,150)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x0091008B
    .dw 0x0096008E
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(151,132), (142,150), (145,153)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x0096008E
    .dw 0x00990091
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(151,132), (145,153), (151,155)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x00990091
    .dw 0x009B0097
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(151,132), (151,155), (157,154)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x009B0097
    .dw 0x009A009D
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(151,132), (157,154), (161,151)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x009A009D
    .dw 0x009700A1
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(151,132), (161,151), (164,146)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x009700A1
    .dw 0x009200A4
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(151,132), (164,146), (166,142)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x009200A4
    .dw 0x008E00A6
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(151,132), (166,142), (167,137)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x008E00A6
    .dw 0x008900A7
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(151,132), (167,137), (166,134)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x008900A7
    .dw 0x008600A6
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(151,132), (166,134), (164,131)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x008600A6
    .dw 0x008300A4
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(151,132), (164,131), (161,130)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x008300A4
    .dw 0x008200A1
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(151,132), (161,130), (156,128)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x008200A1
    .dw 0x0080009C
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(151,132), (156,128), (151,129)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x0080009C
    .dw 0x00810097
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(151,132), (151,129), (146,128)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x00810097
    .dw 0x00800092
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(151,132), (146,128), (142,129)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x00800092
    .dw 0x0081008E
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(151,132), (142,129), (139,130)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x0081008E
    .dw 0x0082008B
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(151,132), (139,130), (138,132)]
    .dw 0x200000FF
    .dw 0x00840097
    .dw 0x0082008B
    .dw 0x0084008A
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 19: rec19 (100 poligonos) ---
Frame19_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(153,105), (156,60), (166,61)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x003C009C
    .dw 0x003D00A6
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(153,105), (166,61), (175,62)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x003D00A6
    .dw 0x003E00AF
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(153,105), (175,62), (184,65)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x003E00AF
    .dw 0x004100B8
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(153,105), (184,65), (188,69)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x004100B8
    .dw 0x004500BC
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(153,105), (188,69), (191,75)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x004500BC
    .dw 0x004B00BF
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(153,105), (191,75), (192,81)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x004B00BF
    .dw 0x005100C0
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(153,105), (192,81), (192,89)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x005100C0
    .dw 0x005900C0
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(153,105), (192,89), (191,97)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x005900C0
    .dw 0x006100BF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(153,105), (191,97), (189,105)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x006100BF
    .dw 0x006900BD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(153,105), (189,105), (187,114)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x006900BD
    .dw 0x007200BB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(153,105), (187,114), (184,124)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x007200BB
    .dw 0x007C00B8
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(153,105), (184,124), (180,133)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x007C00B8
    .dw 0x008500B4
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(153,105), (180,133), (176,139)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x008500B4
    .dw 0x008B00B0
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(153,105), (176,139), (172,145)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x008B00B0
    .dw 0x009100AC
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(153,105), (172,145), (168,150)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x009100AC
    .dw 0x009600A8
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(153,105), (168,150), (164,154)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x009600A8
    .dw 0x009A00A4
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(153,105), (164,154), (159,157)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x009A00A4
    .dw 0x009D009F
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(153,105), (159,157), (152,158)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x009D009F
    .dw 0x009E0098
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(153,105), (152,158), (146,157)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x009E0098
    .dw 0x009D0092
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(153,105), (146,157), (141,154)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x009D0092
    .dw 0x009A008D
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(153,105), (141,154), (137,149)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x009A008D
    .dw 0x00950089
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(153,105), (137,149), (134,144)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x00950089
    .dw 0x00900086
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(153,105), (134,144), (131,138)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x00900086
    .dw 0x008A0083
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(153,105), (131,138), (128,131)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x008A0083
    .dw 0x00830080
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(153,105), (128,131), (124,122)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x00830080
    .dw 0x007A007C
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(153,105), (124,122), (122,112)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x007A007C
    .dw 0x0070007A
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(153,105), (122,112), (120,103)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x0070007A
    .dw 0x00670078
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(153,105), (120,103), (119,95)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x00670078
    .dw 0x005F0077
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(153,105), (119,95), (119,87)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x005F0077
    .dw 0x00570077
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(153,105), (119,87), (119,79)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x00570077
    .dw 0x004F0077
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(153,105), (119,79), (121,73)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x004F0077
    .dw 0x00490079
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(153,105), (121,73), (123,67)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x00490079
    .dw 0x0043007B
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(153,105), (123,67), (128,63)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x0043007B
    .dw 0x003F0080
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(153,105), (128,63), (136,61)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x003F0080
    .dw 0x003D0088
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(153,105), (136,61), (145,60)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x003D0088
    .dw 0x003C0091
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(153,105), (145,60), (156,60)]
    .dw 0x2099CCFF
    .dw 0x00690099
    .dw 0x003C0091
    .dw 0x003C009C
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(137,93), (129,91), (130,92)]
    .dw 0x20FFFFFF
    .dw 0x005D0089
    .dw 0x005B0081
    .dw 0x005C0082
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(137,93), (130,92), (132,93)]
    .dw 0x20FFFFFF
    .dw 0x005D0089
    .dw 0x005C0082
    .dw 0x005D0084
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(137,93), (132,93), (134,94)]
    .dw 0x20FFFFFF
    .dw 0x005D0089
    .dw 0x005D0084
    .dw 0x005E0086
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(137,93), (134,94), (137,95)]
    .dw 0x20FFFFFF
    .dw 0x005D0089
    .dw 0x005E0086
    .dw 0x005F0089
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(137,93), (137,95), (140,94)]
    .dw 0x20FFFFFF
    .dw 0x005D0089
    .dw 0x005F0089
    .dw 0x005E008C
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(137,93), (140,94), (143,94)]
    .dw 0x20FFFFFF
    .dw 0x005D0089
    .dw 0x005E008C
    .dw 0x005E008F
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(137,93), (143,94), (145,94)]
    .dw 0x20FFFFFF
    .dw 0x005D0089
    .dw 0x005E008F
    .dw 0x005E0091
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(137,93), (146,94), (129,91)]
    .dw 0x20FFFFFF
    .dw 0x005D0089
    .dw 0x005E0092
    .dw 0x005B0081
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(171,94), (167,94), (169,95)]
    .dw 0x20FFFFFF
    .dw 0x005E00AB
    .dw 0x005E00A7
    .dw 0x005F00A9
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(171,94), (169,95), (172,96)]
    .dw 0x20FFFFFF
    .dw 0x005E00AB
    .dw 0x005F00A9
    .dw 0x006000AC
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(171,94), (172,96), (175,95)]
    .dw 0x20FFFFFF
    .dw 0x005E00AB
    .dw 0x006000AC
    .dw 0x005F00AF
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(171,94), (175,95), (177,95)]
    .dw 0x20FFFFFF
    .dw 0x005E00AB
    .dw 0x005F00AF
    .dw 0x005F00B1
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(171,94), (177,95), (178,94)]
    .dw 0x20FFFFFF
    .dw 0x005E00AB
    .dw 0x005F00B1
    .dw 0x005E00B2
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(171,94), (178,94), (179,92)]
    .dw 0x20FFFFFF
    .dw 0x005E00AB
    .dw 0x005E00B2
    .dw 0x005C00B3
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(171,94), (179,92), (164,94)]
    .dw 0x20FFFFFF
    .dw 0x005E00AB
    .dw 0x005C00B3
    .dw 0x005E00A4
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(133,78), (124,79), (126,76)]
    .dw 0x20403020
    .dw 0x004E0085
    .dw 0x004F007C
    .dw 0x004C007E
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(133,78), (126,76), (131,75)]
    .dw 0x20403020
    .dw 0x004E0085
    .dw 0x004C007E
    .dw 0x004B0083
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(133,78), (131,75), (137,76)]
    .dw 0x20403020
    .dw 0x004E0085
    .dw 0x004B0083
    .dw 0x004C0089
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(133,78), (137,76), (146,77)]
    .dw 0x20403020
    .dw 0x004E0085
    .dw 0x004C0089
    .dw 0x004D0092
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(133,78), (146,77), (147,83)]
    .dw 0x20403020
    .dw 0x004E0085
    .dw 0x004D0092
    .dw 0x00530093
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(133,78), (147,83), (138,79)]
    .dw 0x20403020
    .dw 0x004E0085
    .dw 0x00530093
    .dw 0x004F008A
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(133,78), (138,79), (131,78)]
    .dw 0x20403020
    .dw 0x004E0085
    .dw 0x004F008A
    .dw 0x004E0083
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(133,78), (131,78), (127,79)]
    .dw 0x20403020
    .dw 0x004E0085
    .dw 0x004E0083
    .dw 0x004F007F
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(133,78), (127,79), (125,82)]
    .dw 0x20403020
    .dw 0x004E0085
    .dw 0x004F007F
    .dw 0x0052007D
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(133,78), (125,82), (124,79)]
    .dw 0x20403020
    .dw 0x004E0085
    .dw 0x0052007D
    .dw 0x004F007C
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(177,79), (187,81), (185,78)]
    .dw 0x20403020
    .dw 0x004F00B1
    .dw 0x005100BB
    .dw 0x004E00B9
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(177,79), (185,78), (180,76)]
    .dw 0x20403020
    .dw 0x004F00B1
    .dw 0x004E00B9
    .dw 0x004C00B4
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(177,79), (180,76), (173,76)]
    .dw 0x20403020
    .dw 0x004F00B1
    .dw 0x004C00B4
    .dw 0x004C00AD
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(177,79), (173,76), (164,77)]
    .dw 0x20403020
    .dw 0x004F00B1
    .dw 0x004C00AD
    .dw 0x004D00A4
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(177,79), (164,77), (163,82)]
    .dw 0x20403020
    .dw 0x004F00B1
    .dw 0x004D00A4
    .dw 0x005200A3
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(177,79), (163,82), (172,79)]
    .dw 0x20403020
    .dw 0x004F00B1
    .dw 0x005200A3
    .dw 0x004F00AC
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(177,79), (179,79), (183,81)]
    .dw 0x20403020
    .dw 0x004F00B1
    .dw 0x004F00B3
    .dw 0x005100B7
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(177,79), (183,81), (185,83)]
    .dw 0x20403020
    .dw 0x004F00B1
    .dw 0x005100B7
    .dw 0x005300B9
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(177,79), (185,83), (187,81)]
    .dw 0x20403020
    .dw 0x004F00B1
    .dw 0x005300B9
    .dw 0x005100BB
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(153,116), (153,120), (153,122)]
    .dw 0x207799DD
    .dw 0x00740099
    .dw 0x00780099
    .dw 0x007A0099
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(153,116), (153,122), (144,120)]
    .dw 0x207799DD
    .dw 0x00740099
    .dw 0x007A0099
    .dw 0x00780090
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(153,116), (144,120), (162,121)]
    .dw 0x207799DD
    .dw 0x00740099
    .dw 0x00780090
    .dw 0x007900A2
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(153,116), (162,121), (155,90)]
    .dw 0x207799DD
    .dw 0x00740099
    .dw 0x007900A2
    .dw 0x005A009B
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(153,116), (155,90), (154,96)]
    .dw 0x207799DD
    .dw 0x00740099
    .dw 0x005A009B
    .dw 0x0060009A
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(153,116), (154,96), (154,101)]
    .dw 0x207799DD
    .dw 0x00740099
    .dw 0x0060009A
    .dw 0x0065009A
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(153,116), (154,101), (154,106)]
    .dw 0x207799DD
    .dw 0x00740099
    .dw 0x0065009A
    .dw 0x006A009A
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(153,116), (154,106), (153,111)]
    .dw 0x207799DD
    .dw 0x00740099
    .dw 0x006A009A
    .dw 0x006F0099
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(153,116), (153,111), (153,116)]
    .dw 0x207799DD
    .dw 0x00740099
    .dw 0x006F0099
    .dw 0x00740099
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(153,116), (153,116), (153,122)]
    .dw 0x207799DD
    .dw 0x00740099
    .dw 0x00740099
    .dw 0x007A0099
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(153,116), (153,122), (153,122)]
    .dw 0x207799DD
    .dw 0x00740099
    .dw 0x007A0099
    .dw 0x007A0099
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(152,134), (144,137), (144,139)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x00890090
    .dw 0x008B0090
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(152,134), (144,139), (145,142)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x008B0090
    .dw 0x008E0091
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(152,134), (145,142), (147,145)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x008E0091
    .dw 0x00910093
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(152,134), (147,145), (149,147)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x00910093
    .dw 0x00930095
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(152,134), (149,147), (152,148)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x00930095
    .dw 0x00940098
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(152,134), (152,148), (156,147)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x00940098
    .dw 0x0093009C
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(152,134), (156,147), (159,146)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x0093009C
    .dw 0x0092009F
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(152,134), (159,146), (161,143)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x0092009F
    .dw 0x008F00A1
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(152,134), (161,143), (162,140)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x008F00A1
    .dw 0x008C00A2
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(152,134), (162,140), (162,138)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x008C00A2
    .dw 0x008A00A2
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(152,134), (162,138), (162,136)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x008A00A2
    .dw 0x008800A2
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(152,134), (162,136), (161,134)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x008800A2
    .dw 0x008600A1
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(152,134), (161,134), (159,131)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x008600A1
    .dw 0x0083009F
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(152,134), (159,131), (156,130)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x0083009F
    .dw 0x0082009C
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(152,134), (156,130), (152,130)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x0082009C
    .dw 0x00820098
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(152,134), (152,130), (149,129)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x00820098
    .dw 0x00810095
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(152,134), (149,129), (146,130)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x00810095
    .dw 0x00820092
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(152,134), (146,130), (145,132)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x00820092
    .dw 0x00840091
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(152,134), (145,132), (144,135)]
    .dw 0x200000FF
    .dw 0x00860098
    .dw 0x00840091
    .dw 0x00870090
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 20: rec20 (99 poligonos) ---
Frame20_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(153,108), (155,63), (166,63)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x003F009B
    .dw 0x003F00A6
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(153,108), (166,63), (175,64)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x003F00A6
    .dw 0x004000AF
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(153,108), (175,64), (183,67)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x004000AF
    .dw 0x004300B7
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(153,108), (183,67), (188,71)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x004300B7
    .dw 0x004700BC
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(153,108), (188,71), (190,76)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x004700BC
    .dw 0x004C00BE
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(153,108), (190,76), (191,82)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x004C00BE
    .dw 0x005200BF
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(153,108), (191,82), (191,89)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x005200BF
    .dw 0x005900BF
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(153,108), (191,89), (190,97)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x005900BF
    .dw 0x006100BE
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(153,108), (190,97), (188,104)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x006100BE
    .dw 0x006800BC
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(153,108), (188,104), (186,113)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x006800BC
    .dw 0x007100BA
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(153,108), (186,113), (182,122)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x007100BA
    .dw 0x007A00B6
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(153,108), (182,122), (179,131)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x007A00B6
    .dw 0x008300B3
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(153,108), (179,131), (175,138)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x008300B3
    .dw 0x008A00AF
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(153,108), (175,138), (171,144)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x008A00AF
    .dw 0x009000AB
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(153,108), (171,144), (167,149)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x009000AB
    .dw 0x009500A7
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(153,108), (167,149), (164,153)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x009500A7
    .dw 0x009900A4
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(153,108), (164,153), (159,157)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x009900A4
    .dw 0x009D009F
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(153,108), (159,157), (152,158)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x009D009F
    .dw 0x009E0098
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(153,108), (152,158), (146,156)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x009E0098
    .dw 0x009C0092
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(153,108), (146,156), (141,153)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x009C0092
    .dw 0x0099008D
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(153,108), (141,153), (137,148)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x0099008D
    .dw 0x00940089
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(153,108), (137,148), (134,143)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x00940089
    .dw 0x008F0086
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(153,108), (134,143), (131,137)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x008F0086
    .dw 0x00890083
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(153,108), (131,137), (127,130)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x00890083
    .dw 0x0082007F
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(153,108), (127,130), (124,121)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x0082007F
    .dw 0x0079007C
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(153,108), (124,121), (121,112)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x0079007C
    .dw 0x00700079
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(153,108), (121,112), (120,103)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x00700079
    .dw 0x00670078
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(153,108), (120,103), (119,95)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x00670078
    .dw 0x005F0077
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(153,108), (119,95), (118,88)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x005F0077
    .dw 0x00580076
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(153,108), (118,88), (119,81)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x00580076
    .dw 0x00510077
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(153,108), (119,81), (120,75)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x00510077
    .dw 0x004B0078
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(153,108), (120,75), (123,70)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x004B0078
    .dw 0x0046007B
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(153,108), (123,70), (127,66)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x0046007B
    .dw 0x0042007F
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(153,108), (127,66), (135,64)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x0042007F
    .dw 0x00400087
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(153,108), (135,64), (144,63)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x00400087
    .dw 0x003F0090
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(153,108), (144,63), (155,63)]
    .dw 0x2099CCFF
    .dw 0x006C0099
    .dw 0x003F0090
    .dw 0x003F009B
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(136,94), (129,92), (130,94)]
    .dw 0x20FFFFFF
    .dw 0x005E0088
    .dw 0x005C0081
    .dw 0x005E0082
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(136,94), (130,94), (132,95)]
    .dw 0x20FFFFFF
    .dw 0x005E0088
    .dw 0x005E0082
    .dw 0x005F0084
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(136,94), (132,95), (134,96)]
    .dw 0x20FFFFFF
    .dw 0x005E0088
    .dw 0x005F0084
    .dw 0x00600086
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(136,94), (134,96), (137,96)]
    .dw 0x20FFFFFF
    .dw 0x005E0088
    .dw 0x00600086
    .dw 0x00600089
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(136,94), (137,96), (139,96)]
    .dw 0x20FFFFFF
    .dw 0x005E0088
    .dw 0x00600089
    .dw 0x0060008B
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(136,94), (139,96), (142,95)]
    .dw 0x20FFFFFF
    .dw 0x005E0088
    .dw 0x0060008B
    .dw 0x005F008E
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(136,94), (142,95), (144,95)]
    .dw 0x20FFFFFF
    .dw 0x005E0088
    .dw 0x005F008E
    .dw 0x005F0090
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(136,94), (145,95), (129,92)]
    .dw 0x20FFFFFF
    .dw 0x005E0088
    .dw 0x005F0091
    .dw 0x005C0081
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(171,95), (164,95), (165,96)]
    .dw 0x20FFFFFF
    .dw 0x005F00AB
    .dw 0x005F00A4
    .dw 0x006000A5
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(171,95), (166,96), (169,96)]
    .dw 0x20FFFFFF
    .dw 0x005F00AB
    .dw 0x006000A6
    .dw 0x006000A9
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(171,95), (169,96), (172,97)]
    .dw 0x20FFFFFF
    .dw 0x005F00AB
    .dw 0x006000A9
    .dw 0x006100AC
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(171,95), (172,97), (175,96)]
    .dw 0x20FFFFFF
    .dw 0x005F00AB
    .dw 0x006100AC
    .dw 0x006000AF
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(171,95), (175,96), (176,95)]
    .dw 0x20FFFFFF
    .dw 0x005F00AB
    .dw 0x006000AF
    .dw 0x005F00B0
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(171,95), (178,95), (179,93)]
    .dw 0x20FFFFFF
    .dw 0x005F00AB
    .dw 0x005F00B2
    .dw 0x005D00B3
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(171,95), (179,93), (164,95)]
    .dw 0x20FFFFFF
    .dw 0x005F00AB
    .dw 0x005D00B3
    .dw 0x005F00A4
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(132,81), (123,82), (126,79)]
    .dw 0x20403020
    .dw 0x00510084
    .dw 0x0052007B
    .dw 0x004F007E
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(132,81), (126,79), (130,78)]
    .dw 0x20403020
    .dw 0x00510084
    .dw 0x004F007E
    .dw 0x004E0082
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(132,81), (130,78), (137,78)]
    .dw 0x20403020
    .dw 0x00510084
    .dw 0x004E0082
    .dw 0x004E0089
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(132,81), (137,78), (145,80)]
    .dw 0x20403020
    .dw 0x00510084
    .dw 0x004E0089
    .dw 0x00500091
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(132,81), (145,80), (146,85)]
    .dw 0x20403020
    .dw 0x00510084
    .dw 0x00500091
    .dw 0x00550092
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(132,81), (146,85), (137,82)]
    .dw 0x20403020
    .dw 0x00510084
    .dw 0x00550092
    .dw 0x00520089
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(132,81), (127,82), (125,84)]
    .dw 0x20403020
    .dw 0x00510084
    .dw 0x0052007F
    .dw 0x0054007D
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(132,81), (125,84), (123,82)]
    .dw 0x20403020
    .dw 0x00510084
    .dw 0x0054007D
    .dw 0x0052007B
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(176,81), (187,83), (184,80)]
    .dw 0x20403020
    .dw 0x005100B0
    .dw 0x005300BB
    .dw 0x005000B8
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(176,81), (184,80), (179,78)]
    .dw 0x20403020
    .dw 0x005100B0
    .dw 0x005000B8
    .dw 0x004E00B3
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(176,81), (179,78), (172,78)]
    .dw 0x20403020
    .dw 0x005100B0
    .dw 0x004E00B3
    .dw 0x004E00AC
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(176,81), (172,78), (164,80)]
    .dw 0x20403020
    .dw 0x005100B0
    .dw 0x004E00AC
    .dw 0x005000A4
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(176,81), (164,80), (162,85)]
    .dw 0x20403020
    .dw 0x005100B0
    .dw 0x005000A4
    .dw 0x005500A2
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(176,81), (162,85), (172,82)]
    .dw 0x20403020
    .dw 0x005100B0
    .dw 0x005500A2
    .dw 0x005200AC
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(176,81), (172,82), (178,81)]
    .dw 0x20403020
    .dw 0x005100B0
    .dw 0x005200AC
    .dw 0x005100B2
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(176,81), (178,81), (182,83)]
    .dw 0x20403020
    .dw 0x005100B0
    .dw 0x005100B2
    .dw 0x005300B6
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(176,81), (182,83), (185,85)]
    .dw 0x20403020
    .dw 0x005100B0
    .dw 0x005300B6
    .dw 0x005500B9
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(176,81), (185,85), (187,83)]
    .dw 0x20403020
    .dw 0x005100B0
    .dw 0x005500B9
    .dw 0x005300BB
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(153,120), (153,123), (153,125)]
    .dw 0x207799DD
    .dw 0x00780099
    .dw 0x007B0099
    .dw 0x007D0099
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(153,120), (153,125), (144,122)]
    .dw 0x207799DD
    .dw 0x00780099
    .dw 0x007D0099
    .dw 0x007A0090
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(153,120), (144,122), (162,122)]
    .dw 0x207799DD
    .dw 0x00780099
    .dw 0x007A0090
    .dw 0x007A00A2
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(153,120), (162,122), (154,92)]
    .dw 0x207799DD
    .dw 0x00780099
    .dw 0x007A00A2
    .dw 0x005C009A
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(153,120), (154,92), (154,99)]
    .dw 0x207799DD
    .dw 0x00780099
    .dw 0x005C009A
    .dw 0x0063009A
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(153,120), (154,99), (154,104)]
    .dw 0x207799DD
    .dw 0x00780099
    .dw 0x0063009A
    .dw 0x0068009A
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(153,120), (154,104), (154,109)]
    .dw 0x207799DD
    .dw 0x00780099
    .dw 0x0068009A
    .dw 0x006D009A
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(153,120), (154,109), (153,114)]
    .dw 0x207799DD
    .dw 0x00780099
    .dw 0x006D009A
    .dw 0x00720099
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(153,120), (153,114), (153,120)]
    .dw 0x207799DD
    .dw 0x00780099
    .dw 0x00720099
    .dw 0x00780099
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(153,120), (153,120), (153,124)]
    .dw 0x207799DD
    .dw 0x00780099
    .dw 0x00780099
    .dw 0x007C0099
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(153,120), (153,124), (153,125)]
    .dw 0x207799DD
    .dw 0x00780099
    .dw 0x007C0099
    .dw 0x007D0099
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(153,134), (141,137), (142,141)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x0089008D
    .dw 0x008D008E
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(153,134), (142,141), (143,145)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x008D008E
    .dw 0x0091008F
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(153,134), (143,145), (145,149)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x0091008F
    .dw 0x00950091
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(153,134), (145,149), (149,152)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x00950091
    .dw 0x00980095
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(153,134), (149,152), (153,153)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x00980095
    .dw 0x00990099
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(153,134), (153,153), (157,152)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x00990099
    .dw 0x0098009D
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(153,134), (157,152), (161,149)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x0098009D
    .dw 0x009500A1
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(153,134), (161,149), (163,145)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x009500A1
    .dw 0x009100A3
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(153,134), (163,145), (164,141)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x009100A3
    .dw 0x008D00A4
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(153,134), (164,141), (165,137)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x008D00A4
    .dw 0x008900A5
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(153,134), (165,137), (164,135)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x008900A5
    .dw 0x008700A4
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(153,134), (164,135), (163,134)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x008700A4
    .dw 0x008600A3
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(153,134), (163,134), (161,133)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x008600A3
    .dw 0x008500A1
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(153,134), (161,133), (157,132)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x008500A1
    .dw 0x0084009D
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(153,134), (157,132), (154,132)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x0084009D
    .dw 0x0084009A
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(153,134), (154,132), (150,131)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x0084009A
    .dw 0x00830096
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(153,134), (150,131), (146,132)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x00830096
    .dw 0x00840092
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(153,134), (146,132), (144,133)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x00840092
    .dw 0x00850090
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(153,134), (144,133), (142,135)]
    .dw 0x200000FF
    .dw 0x00860099
    .dw 0x00850090
    .dw 0x0087008E
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; --- Frame 21: rec21 (92 poligonos) ---
Frame21_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(153,110), (153,71), (164,71)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x00470099
    .dw 0x004700A4
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(153,110), (164,71), (172,72)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x004700A4
    .dw 0x004800AC
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(153,110), (172,72), (180,74)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x004800AC
    .dw 0x004A00B4
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(153,110), (180,74), (184,77)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x004A00B4
    .dw 0x004D00B8
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(153,110), (184,77), (186,82)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x004D00B8
    .dw 0x005200BA
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(153,110), (186,82), (188,87)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x005200BA
    .dw 0x005700BC
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(153,110), (188,87), (188,94)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x005700BC
    .dw 0x005E00BC
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(153,110), (188,94), (187,100)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x005E00BC
    .dw 0x006400BB
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(153,110), (187,100), (185,107)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x006400BB
    .dw 0x006B00B9
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(153,110), (185,107), (184,115)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x006B00B9
    .dw 0x007300B8
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(153,110), (184,115), (181,123)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x007300B8
    .dw 0x007B00B5
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(153,110), (181,123), (177,131)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x007B00B5
    .dw 0x008300B1
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(153,110), (177,131), (174,137)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x008300B1
    .dw 0x008900AE
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(153,110), (174,137), (170,142)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x008900AE
    .dw 0x008E00AA
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(153,110), (170,142), (167,147)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x008E00AA
    .dw 0x009300A7
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(153,110), (167,147), (163,151)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x009300A7
    .dw 0x009700A3
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(153,110), (163,151), (159,154)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x009700A3
    .dw 0x009A009F
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(153,110), (159,154), (152,155)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x009A009F
    .dw 0x009B0098
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(153,110), (152,155), (146,154)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x009B0098
    .dw 0x009A0092
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(153,110), (146,154), (141,151)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x009A0092
    .dw 0x0097008D
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(153,110), (141,151), (138,147)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x0097008D
    .dw 0x0093008A
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(153,110), (138,147), (134,143)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x0093008A
    .dw 0x008F0086
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(153,110), (134,143), (130,137)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x008F0086
    .dw 0x00890082
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(153,110), (130,137), (127,131)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x00890082
    .dw 0x0083007F
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(153,110), (127,131), (123,124)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x0083007F
    .dw 0x007C007B
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(153,110), (123,124), (121,115)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x007C007B
    .dw 0x00730079
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(153,110), (121,115), (119,108)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x00730079
    .dw 0x006C0077
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(153,110), (119,108), (119,101)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x006C0077
    .dw 0x00650077
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(153,110), (119,101), (118,94)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x00650077
    .dw 0x005E0076
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(153,110), (118,94), (119,87)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x005E0076
    .dw 0x00570077
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(153,110), (119,87), (120,82)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x00570077
    .dw 0x00520078
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(153,110), (120,82), (123,78)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x00520078
    .dw 0x004E007B
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(153,110), (123,78), (127,74)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x004E007B
    .dw 0x004A007F
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(153,110), (127,74), (135,72)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x004A007F
    .dw 0x00480087
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(153,110), (135,72), (143,71)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x00480087
    .dw 0x0047008F
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(153,110), (143,71), (153,71)]
    .dw 0x2099CCFF
    .dw 0x006E0099
    .dw 0x0047008F
    .dw 0x00470099
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(136,98), (130,98), (132,99)]
    .dw 0x20FFFFFF
    .dw 0x00620088
    .dw 0x00620082
    .dw 0x00630084
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(136,98), (132,99), (134,99)]
    .dw 0x20FFFFFF
    .dw 0x00620088
    .dw 0x00630084
    .dw 0x00630086
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(136,98), (134,99), (137,99)]
    .dw 0x20FFFFFF
    .dw 0x00620088
    .dw 0x00630086
    .dw 0x00630089
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(136,98), (137,99), (139,98)]
    .dw 0x20FFFFFF
    .dw 0x00620088
    .dw 0x00630089
    .dw 0x0062008B
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(169,98), (164,98), (167,99)]
    .dw 0x20FFFFFF
    .dw 0x006200A9
    .dw 0x006200A4
    .dw 0x006300A7
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(169,98), (167,99), (169,100)]
    .dw 0x20FFFFFF
    .dw 0x006200A9
    .dw 0x006300A7
    .dw 0x006400A9
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(169,98), (169,100), (172,100)]
    .dw 0x20FFFFFF
    .dw 0x006200A9
    .dw 0x006400A9
    .dw 0x006400AC
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(169,98), (172,100), (174,99)]
    .dw 0x20FFFFFF
    .dw 0x006200A9
    .dw 0x006400AC
    .dw 0x006300AE
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(169,98), (174,99), (176,99)]
    .dw 0x20FFFFFF
    .dw 0x006200A9
    .dw 0x006300AE
    .dw 0x006300B0
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(169,98), (176,99), (177,98)]
    .dw 0x20FFFFFF
    .dw 0x006200A9
    .dw 0x006300B0
    .dw 0x006200B1
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(132,88), (123,88), (125,86)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x0058007B
    .dw 0x0056007D
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(132,88), (125,86), (130,85)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x0056007D
    .dw 0x00550082
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(132,88), (130,85), (136,86)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x00550082
    .dw 0x00560088
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(132,88), (136,86), (145,87)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x00560088
    .dw 0x00570091
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(132,88), (145,87), (146,91)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x00570091
    .dw 0x005B0092
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(132,88), (127,89), (124,91)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x0059007F
    .dw 0x005B007C
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(132,88), (124,91), (123,88)]
    .dw 0x20403020
    .dw 0x00580084
    .dw 0x005B007C
    .dw 0x0058007B
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(173,88), (184,88), (181,86)]
    .dw 0x20403020
    .dw 0x005800AD
    .dw 0x005800B8
    .dw 0x005600B5
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(173,88), (181,86), (176,85)]
    .dw 0x20403020
    .dw 0x005800AD
    .dw 0x005600B5
    .dw 0x005500B0
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(173,88), (176,85), (170,86)]
    .dw 0x20403020
    .dw 0x005800AD
    .dw 0x005500B0
    .dw 0x005600AA
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(173,88), (170,86), (162,87)]
    .dw 0x20403020
    .dw 0x005800AD
    .dw 0x005600AA
    .dw 0x005700A2
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(173,88), (162,87), (161,91)]
    .dw 0x20403020
    .dw 0x005800AD
    .dw 0x005700A2
    .dw 0x005B00A1
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(173,88), (169,89), (175,88)]
    .dw 0x20403020
    .dw 0x005800AD
    .dw 0x005900A9
    .dw 0x005800AF
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(173,88), (175,88), (179,89)]
    .dw 0x20403020
    .dw 0x005800AD
    .dw 0x005800AF
    .dw 0x005900B3
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(173,88), (179,89), (182,91)]
    .dw 0x20403020
    .dw 0x005800AD
    .dw 0x005900B3
    .dw 0x005B00B6
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(173,88), (182,91), (184,88)]
    .dw 0x20403020
    .dw 0x005800AD
    .dw 0x005B00B6
    .dw 0x005800B8
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(153,119), (153,123), (153,124)]
    .dw 0x207799DD
    .dw 0x00770099
    .dw 0x007B0099
    .dw 0x007C0099
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(153,119), (153,124), (143,121)]
    .dw 0x207799DD
    .dw 0x00770099
    .dw 0x007C0099
    .dw 0x0079008F
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(153,119), (143,121), (162,121)]
    .dw 0x207799DD
    .dw 0x00770099
    .dw 0x0079008F
    .dw 0x007900A2
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(153,119), (162,121), (153,97)]
    .dw 0x207799DD
    .dw 0x00770099
    .dw 0x007900A2
    .dw 0x00610099
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(153,119), (153,97), (153,102)]
    .dw 0x207799DD
    .dw 0x00770099
    .dw 0x00610099
    .dw 0x00660099
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(153,119), (153,102), (153,106)]
    .dw 0x207799DD
    .dw 0x00770099
    .dw 0x00660099
    .dw 0x006A0099
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(153,119), (153,106), (153,110)]
    .dw 0x207799DD
    .dw 0x00770099
    .dw 0x006A0099
    .dw 0x006E0099
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(153,119), (153,110), (153,115)]
    .dw 0x207799DD
    .dw 0x00770099
    .dw 0x006E0099
    .dw 0x00730099
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(153,119), (153,115), (153,119)]
    .dw 0x207799DD
    .dw 0x00770099
    .dw 0x00730099
    .dw 0x00770099
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(153,119), (153,119), (153,124)]
    .dw 0x207799DD
    .dw 0x00770099
    .dw 0x00770099
    .dw 0x007C0099
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(153,119), (153,124), (153,124)]
    .dw 0x207799DD
    .dw 0x00770099
    .dw 0x007C0099
    .dw 0x007C0099
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(152,133), (140,135), (141,138)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x0087008C
    .dw 0x008A008D
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(152,133), (141,138), (142,141)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x008A008D
    .dw 0x008D008E
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(152,133), (142,141), (145,145)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x008D008E
    .dw 0x00910091
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(152,133), (145,145), (148,147)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x00910091
    .dw 0x00930094
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(152,133), (148,147), (153,148)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x00930094
    .dw 0x00940099
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(152,133), (153,148), (158,147)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x00940099
    .dw 0x0093009E
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(152,133), (158,147), (161,145)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x0093009E
    .dw 0x009100A1
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(152,133), (161,145), (164,141)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x009100A1
    .dw 0x008D00A4
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(152,133), (164,141), (165,138)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x008D00A4
    .dw 0x008A00A5
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(152,133), (165,138), (165,135)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x008A00A5
    .dw 0x008700A5
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(152,133), (165,135), (164,133)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x008700A5
    .dw 0x008500A4
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(152,133), (164,133), (163,132)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x008500A4
    .dw 0x008400A3
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(152,133), (163,132), (160,131)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x008400A3
    .dw 0x008300A0
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(152,133), (160,131), (156,130)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x008300A0
    .dw 0x0082009C
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(152,133), (156,130), (152,130)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x0082009C
    .dw 0x00820098
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(152,133), (152,130), (148,130)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x00820098
    .dw 0x00820094
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(152,133), (148,130), (145,131)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x00820094
    .dw 0x00830091
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(152,133), (145,131), (142,132)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x00830091
    .dw 0x0084008E
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(152,133), (142,132), (141,134)]
    .dw 0x200000FF
    .dw 0x00850098
    .dw 0x0084008E
    .dw 0x0086008D
    .dw 0xFFFFFFFF              ; FIM DO FRAME


ProgramEnd:
