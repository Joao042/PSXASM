; ==========================================================
; PSX Face Animator - Gerado por vc2asm.py
; Baseado nas especificacoes PSXSPX
; ==========================================================

.psx
.create "\RelPSX\FaceAnim.exe", 0x80010000-0x800

.org 0x80010000-0x800

    .db "PS-X EXE"
    .dw 0                       ; zero
    .dw 0                       ; zero
    .dw 0x80010000              ; initial PC
    .dw 0                       ; initial GP (R28)
    .dw 0x80010000              ; destination in RAM
    .dw ProgramEnd-ProgramStart ; filesize
    .dw 0                       ; memfill start
    .dw 0                       ; memfill size
    .dw 0x801FFF00              ; initial SP base
    .dw 0                       ; initial SP offset
    .dw 0                       ; reserved
    .dw 0                       ; reserved

.org 0x80010000

ProgramStart:

; ==========================================================
; INICIALIZACAO DA GPU
; ==========================================================

    ; s7 = base dos I/O ports (callee-saved, sobrevive a tudo)
    lui     s7, 0x1F80           ; s7 = 0x1F800000
    li      sp, 0x801FFF00       ; stack pointer

    ; GP1(00h) - Reset GPU
    li      t0, 0x00000000
    sw      t0, 0x1814(s7)

    ; GP1(03h) - Display Enable (bit0=0 = ON)
    li      t0, 0x03000000
    sw      t0, 0x1814(s7)

    ; GP1(08h) - Display Mode 320x240 NTSC 15bpp
    li      t0, 0x08000001
    sw      t0, 0x1814(s7)

    ; GP1(06h) - Horizontal Display Range
    li      t0, 0x06C60260
    sw      t0, 0x1814(s7)

    ; GP1(07h) - Vertical Display Range
    li      t0, 0x07042018
    sw      t0, 0x1814(s7)

    ; GP0(E3h) - Drawing Area Top-Left (0,0)
    li      t0, 0xE3000000
    sw      t0, 0x1810(s7)

    ; GP0(E4h) - Drawing Area Bottom-Right (319,239)
    li      t0, 0xE403BD3F
    sw      t0, 0x1810(s7)

    ; GP0(E5h) - Drawing Offset (0,0)
    li      t0, 0xE5000000
    sw      t0, 0x1810(s7)

    ; GP0(E6h) - Mask Bit Setting (off)
    li      t0, 0xE6000000
    sw      t0, 0x1810(s7)


; ==========================================================
; SUB: ClearScreen - fill VRAM com preto
; ==========================================================

ClearScreen:
    li      t0, 0x02000000       ; GP0(02h) Fill Rectangle
    sw      t0, 0x1810(s7)
    li      t0, 0x00000000       ; XY = (0,0)
    sw      t0, 0x1810(s7)
    li      t0, 0x00F00140       ; H=240, W=320
    sw      t0, 0x1810(s7)
    jr      ra
    nop

; ==========================================================
; SUB: WaitGPU - espera FIFO GP0 ficar pronto
; ==========================================================

; Le GPUSTAT (1F801814h) ate bit26=1 (Ready to receive Cmd)
WaitGPU:
    lui     t1, 0x0400           ; t1 = mascara bit26
WaitGPU_Lop:
    lw      t2, 0x1814(s7)       ; le GPUSTAT em t2
    nop                          ; <-- load delay: espera
    and     t2, t2, t1           ; t2 = GPUSTAT & bit26
    beqz    t2, WaitGPU_Lop
    nop                          ; <-- branch delay slot
    jr      ra
    nop                          ; <-- branch delay slot

; ==========================================================
; SUB: RenderFrame - a0 = ptr para lista de words
; ==========================================================

; USA t9 (nao s0!) para nao destruir o indice do MainFrame.
; Salva/restaura ra e t9. s7/s0/s1 sao preservados.
RenderFrame:
    addiu   sp, sp, -8
    sw      ra, 0(sp)
    sw      t9, 4(sp)
    move    t9, a0               ; t9 = ptr atual

    ; Limpa tela antes de desenhar
    jal     ClearScreen
    nop

RenderLoop:
    lw      t0, 0(t9)            ; le word do frame
    nop                          ; <-- load delay
    addiu   t9, t9, 4            ; avanca ponteiro
    li      t1, 0xFFFFFFFF
    beq     t0, t1, RenderDone   ; fim do frame?
    nop                          ; <-- branch delay slot

    ; Espera FIFO da GPU ter espaco
    jal     WaitGPU
    nop

    ; Envia word para GP0
    sw      t0, 0x1810(s7)
    j       RenderLoop
    nop                          ; <-- branch delay slot

RenderDone:
    lw      ra, 0(sp)
    lw      t9, 4(sp)
    addiu   sp, sp, 8
    jr      ra
    nop                          ; <-- branch delay slot

; ==========================================================
; SUB: Delay - a0 = numero de iteracoes
; ==========================================================

Delay:
DelayLoop:
    addiu   a0, a0, -1
    bgtz    a0, DelayLoop
    nop                          ; <-- branch delay slot
    jr      ra
    nop                          ; <-- branch delay slot

; ==========================================================
; LOOP PRINCIPAL - anima entre os frames
; ==========================================================

; s0 = indice do frame (preservado entre chamadas)
; s1 = ponteiro do frame atual (preservado)
MainLoop:
    li      s0, 0                ; s0 = indice do frame

MainFrame:
    la      t1, FrameTable
    sll     t2, s0, 2            ; t2 = s0 * 4
    addu    t1, t1, t2
    lw      s1, 0(t1)            ; s1 = ptr do frame
    nop                          ; <-- load delay
    beqz    s1, MainRestart      ; fim da tabela?
    nop                          ; <-- branch delay slot

    ; Renderiza frame atual
    move    a0, s1
    jal     RenderFrame
    nop

    ; Delay entre frames (~0.05s a 33MHz)
    li      a0, 0x00080000
    jal     Delay
    nop

    ; Proximo frame
    addiu   s0, s0, 1
    j       MainFrame
    nop                          ; <-- branch delay slot

MainRestart:
    j       MainLoop
    nop                          ; <-- branch delay slot

; ==========================================================
; DADOS DOS FRAMES (dentro do range do EXE)
; ==========================================================

    .align 4                     ; alinhamento p/ lw

; Tabela de ponteiros para cada frame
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
    .dw Frame22_Data
    .dw Frame23_Data
    .dw Frame24_Data
    .dw Frame25_Data
    .dw 0                       ; terminador NULL

; ---- Frame 0 (rec0, 103 polys) ----
Frame0_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(154,127), (117,122), (117,112)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x007A0075
    .dw 0x00700075
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(154,127), (117,112), (118,101)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00700075
    .dw 0x00650076
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(154,127), (118,101), (119,93)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00650076
    .dw 0x005D0077
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(154,127), (119,93), (122,85)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x005D0077
    .dw 0x0055007A
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(154,127), (122,85), (127,78)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x0055007A
    .dw 0x004E007F
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(154,127), (127,78), (136,75)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x004E007F
    .dw 0x004B0088
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(154,127), (136,75), (147,73)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x004B0088
    .dw 0x00490093
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(154,127), (147,73), (160,73)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00490093
    .dw 0x004900A0
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(154,127), (160,73), (174,74)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x004900A0
    .dw 0x004A00AE
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(154,127), (174,74), (186,77)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x004A00AE
    .dw 0x004D00BA
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(154,127), (186,77), (197,82)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x004D00BA
    .dw 0x005200C5
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(154,127), (197,82), (203,89)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x005200C5
    .dw 0x005900CB
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(154,127), (203,89), (207,97)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x005900CB
    .dw 0x006100CF
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(154,127), (207,97), (209,106)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x006100CF
    .dw 0x006A00D1
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(154,127), (209,106), (210,117)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x006A00D1
    .dw 0x007500D2
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(154,127), (210,117), (209,127)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x007500D2
    .dw 0x007F00D1
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(154,127), (209,127), (207,138)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x007F00D1
    .dw 0x008A00CF
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(154,127), (207,138), (204,149)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x008A00CF
    .dw 0x009500CC
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(154,127), (204,149), (200,160)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x009500CC
    .dw 0x00A000C8
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(154,127), (200,160), (194,170)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00A000C8
    .dw 0x00AA00C2
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(154,127), (194,170), (188,177)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00AA00C2
    .dw 0x00B100BC
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(154,127), (188,177), (181,184)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00B100BC
    .dw 0x00B800B5
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(154,127), (181,184), (176,188)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00B800B5
    .dw 0x00BC00B0
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(154,127), (176,188), (169,192)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00BC00B0
    .dw 0x00C000A9
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(154,127), (169,192), (162,195)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00C000A9
    .dw 0x00C300A2
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(154,127), (162,195), (153,195)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00C300A2
    .dw 0x00C30099
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(154,127), (153,195), (145,193)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00C30099
    .dw 0x00C10091
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(154,127), (145,193), (140,189)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00C10091
    .dw 0x00BD008C
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(154,127), (140,189), (135,184)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00BD008C
    .dw 0x00B80087
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(154,127), (135,184), (132,179)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00B80087
    .dw 0x00B30084
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(154,127), (132,179), (127,172)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00B30084
    .dw 0x00AC007F
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(154,127), (127,172), (124,164)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00AC007F
    .dw 0x00A4007C
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(154,127), (124,164), (121,155)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00A4007C
    .dw 0x009B0079
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(154,127), (121,155), (118,143)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x009B0079
    .dw 0x008F0076
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(154,127), (118,143), (117,132)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x008F0076
    .dw 0x00840075
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(154,127), (117,132), (117,122)]
    .dw 0x2099CCFF
    .dw 0x007F009A
    .dw 0x00840075
    .dw 0x007A0075
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(136,115), (128,114), (127,112)]
    .dw 0x20FFFFFF
    .dw 0x00730088
    .dw 0x00720080
    .dw 0x0070007F
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(136,115), (127,112), (147,115)]
    .dw 0x20FFFFFF
    .dw 0x00730088
    .dw 0x0070007F
    .dw 0x00730093
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(136,115), (147,115), (146,116)]
    .dw 0x20FFFFFF
    .dw 0x00730088
    .dw 0x00730093
    .dw 0x00740092
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(136,115), (146,116), (143,116)]
    .dw 0x20FFFFFF
    .dw 0x00730088
    .dw 0x00740092
    .dw 0x0074008F
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(136,115), (143,116), (140,116)]
    .dw 0x20FFFFFF
    .dw 0x00730088
    .dw 0x0074008F
    .dw 0x0074008C
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(136,115), (140,116), (136,116)]
    .dw 0x20FFFFFF
    .dw 0x00730088
    .dw 0x0074008C
    .dw 0x00740088
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(136,115), (136,116), (132,116)]
    .dw 0x20FFFFFF
    .dw 0x00730088
    .dw 0x00740088
    .dw 0x00740084
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(136,115), (132,116), (130,115)]
    .dw 0x20FFFFFF
    .dw 0x00730088
    .dw 0x00740084
    .dw 0x00730082
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(136,115), (130,115), (128,114)]
    .dw 0x20FFFFFF
    .dw 0x00730088
    .dw 0x00730082
    .dw 0x00720080
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(181,116), (170,115), (192,115)]
    .dw 0x20FFFFFF
    .dw 0x007400B5
    .dw 0x007300AA
    .dw 0x007300C0
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(181,116), (192,115), (191,116)]
    .dw 0x20FFFFFF
    .dw 0x007400B5
    .dw 0x007300C0
    .dw 0x007400BF
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(181,116), (191,116), (189,117)]
    .dw 0x20FFFFFF
    .dw 0x007400B5
    .dw 0x007400BF
    .dw 0x007500BD
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(181,116), (189,117), (186,118)]
    .dw 0x20FFFFFF
    .dw 0x007400B5
    .dw 0x007500BD
    .dw 0x007600BA
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(181,116), (186,118), (182,118)]
    .dw 0x20FFFFFF
    .dw 0x007400B5
    .dw 0x007600BA
    .dw 0x007600B6
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(181,116), (182,118), (178,118)]
    .dw 0x20FFFFFF
    .dw 0x007400B5
    .dw 0x007600B6
    .dw 0x007600B2
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(181,116), (178,118), (174,117)]
    .dw 0x20FFFFFF
    .dw 0x007400B5
    .dw 0x007600B2
    .dw 0x007500AE
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(181,116), (174,117), (172,116)]
    .dw 0x20FFFFFF
    .dw 0x007400B5
    .dw 0x007500AE
    .dw 0x007400AC
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(181,116), (172,116), (170,115)]
    .dw 0x20FFFFFF
    .dw 0x007400B5
    .dw 0x007400AC
    .dw 0x007300AA
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(131,94), (123,92), (128,89)]
    .dw 0x20403020
    .dw 0x005E0083
    .dw 0x005C007B
    .dw 0x00590080
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(131,94), (128,89), (136,90)]
    .dw 0x20403020
    .dw 0x005E0083
    .dw 0x00590080
    .dw 0x005A0088
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(131,94), (136,90), (146,92)]
    .dw 0x20403020
    .dw 0x005E0083
    .dw 0x005A0088
    .dw 0x005C0092
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(131,94), (146,92), (136,94)]
    .dw 0x20403020
    .dw 0x005E0083
    .dw 0x005C0092
    .dw 0x005E0088
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(131,94), (136,94), (147,99)]
    .dw 0x20403020
    .dw 0x005E0083
    .dw 0x005E0088
    .dw 0x00630093
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(131,94), (147,99), (122,99)]
    .dw 0x20403020
    .dw 0x005E0083
    .dw 0x00630093
    .dw 0x0063007A
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(131,94), (122,99), (121,96)]
    .dw 0x20403020
    .dw 0x005E0083
    .dw 0x0063007A
    .dw 0x00600079
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(131,94), (121,96), (125,95)]
    .dw 0x20403020
    .dw 0x005E0083
    .dw 0x00600079
    .dw 0x005F007D
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(131,94), (125,95), (129,94)]
    .dw 0x20403020
    .dw 0x005E0083
    .dw 0x005F007D
    .dw 0x005E0081
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(131,94), (129,94), (123,92)]
    .dw 0x20403020
    .dw 0x005E0083
    .dw 0x005E0081
    .dw 0x005C007B
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(189,95), (172,92), (184,91)]
    .dw 0x20403020
    .dw 0x005F00BD
    .dw 0x005C00AC
    .dw 0x005B00B8
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(189,95), (184,91), (194,91)]
    .dw 0x20403020
    .dw 0x005F00BD
    .dw 0x005B00B8
    .dw 0x005B00C2
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(189,95), (194,91), (200,94)]
    .dw 0x20403020
    .dw 0x005F00BD
    .dw 0x005B00C2
    .dw 0x005E00C8
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(189,95), (200,94), (192,95)]
    .dw 0x20403020
    .dw 0x005F00BD
    .dw 0x005E00C8
    .dw 0x005F00C0
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(189,95), (192,95), (197,97)]
    .dw 0x20403020
    .dw 0x005F00BD
    .dw 0x005F00C0
    .dw 0x006100C5
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(189,95), (197,97), (202,99)]
    .dw 0x20403020
    .dw 0x005F00BD
    .dw 0x006100C5
    .dw 0x006300CA
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(189,95), (202,99), (200,101)]
    .dw 0x20403020
    .dw 0x005F00BD
    .dw 0x006300CA
    .dw 0x006500C8
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(189,95), (200,101), (170,99)]
    .dw 0x20403020
    .dw 0x005F00BD
    .dw 0x006500C8
    .dw 0x006300AA
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(189,95), (170,99), (183,95)]
    .dw 0x20403020
    .dw 0x005F00BD
    .dw 0x006300AA
    .dw 0x005F00B7
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(189,95), (183,95), (172,92)]
    .dw 0x20403020
    .dw 0x005F00BD
    .dw 0x005F00B7
    .dw 0x005C00AC
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(153,139), (153,144), (154,147)]
    .dw 0x207799DD
    .dw 0x008B0099
    .dw 0x00900099
    .dw 0x0093009A
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(153,139), (154,147), (141,143)]
    .dw 0x207799DD
    .dw 0x008B0099
    .dw 0x0093009A
    .dw 0x008F008D
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(153,139), (141,143), (169,145)]
    .dw 0x207799DD
    .dw 0x008B0099
    .dw 0x008F008D
    .dw 0x009100A9
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(153,139), (169,145), (157,110)]
    .dw 0x207799DD
    .dw 0x008B0099
    .dw 0x009100A9
    .dw 0x006E009D
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(153,139), (157,110), (156,116)]
    .dw 0x207799DD
    .dw 0x008B0099
    .dw 0x006E009D
    .dw 0x0074009C
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(153,139), (156,116), (156,122)]
    .dw 0x207799DD
    .dw 0x008B0099
    .dw 0x0074009C
    .dw 0x007A009C
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(153,139), (156,122), (155,127)]
    .dw 0x207799DD
    .dw 0x008B0099
    .dw 0x007A009C
    .dw 0x007F009B
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(153,139), (155,127), (154,132)]
    .dw 0x207799DD
    .dw 0x008B0099
    .dw 0x007F009B
    .dw 0x0084009A
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(153,139), (153,146), (154,147)]
    .dw 0x207799DD
    .dw 0x008B0099
    .dw 0x00920099
    .dw 0x0093009A
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(154,158), (135,157), (136,155)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x009D0087
    .dw 0x009B0088
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(154,158), (136,155), (139,154)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x009B0088
    .dw 0x009A008B
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(154,158), (139,154), (142,153)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x009A008B
    .dw 0x0099008E
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(154,158), (142,153), (148,153)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x0099008E
    .dw 0x00990094
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(154,158), (148,153), (154,155)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00990094
    .dw 0x009B009A
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(154,158), (154,155), (162,154)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x009B009A
    .dw 0x009A00A2
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(154,158), (162,154), (169,156)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x009A00A2
    .dw 0x009C00A9
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(154,158), (169,156), (173,158)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x009C00A9
    .dw 0x009E00AD
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(154,158), (173,158), (177,160)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x009E00AD
    .dw 0x00A000B1
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(154,158), (177,160), (179,162)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00A000B1
    .dw 0x00A200B3
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(154,158), (179,162), (176,167)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00A200B3
    .dw 0x00A700B0
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(154,158), (176,167), (173,171)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00A700B0
    .dw 0x00AB00AD
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(154,158), (173,171), (167,176)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00AB00AD
    .dw 0x00B000A7
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(154,158), (167,176), (160,179)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00B000A7
    .dw 0x00B300A0
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(154,158), (160,179), (153,180)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00B300A0
    .dw 0x00B40099
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(154,158), (153,180), (146,178)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00B40099
    .dw 0x00B20092
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(154,158), (146,178), (140,174)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00B20092
    .dw 0x00AE008C
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(154,158), (140,174), (137,168)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00AE008C
    .dw 0x00A80089
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(154,158), (137,168), (136,163)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00A80089
    .dw 0x00A30088
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(154,158), (136,163), (135,157)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00A30088
    .dw 0x009D0087
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 1 (rec1, 100 polys) ----
Frame1_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(155,121), (120,120), (121,110)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00780078
    .dw 0x006E0079
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(155,121), (121,110), (122,100)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x006E0079
    .dw 0x0064007A
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(155,121), (122,100), (124,91)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x0064007A
    .dw 0x005B007C
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(155,121), (124,91), (127,83)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x005B007C
    .dw 0x0053007F
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(155,121), (127,83), (132,76)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x0053007F
    .dw 0x004C0084
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(155,121), (132,76), (141,72)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x004C0084
    .dw 0x0048008D
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(155,121), (141,72), (151,71)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x0048008D
    .dw 0x00470097
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(155,121), (151,71), (163,71)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00470097
    .dw 0x004700A3
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(155,121), (163,71), (177,72)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x004700A3
    .dw 0x004800B1
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(155,121), (177,72), (189,75)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x004800B1
    .dw 0x004B00BD
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(155,121), (189,75), (200,81)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x004B00BD
    .dw 0x005100C8
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(155,121), (200,81), (207,89)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x005100C8
    .dw 0x005900CF
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(155,121), (207,89), (211,98)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x005900CF
    .dw 0x006200D3
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(155,121), (211,98), (213,107)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x006200D3
    .dw 0x006B00D5
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(155,121), (213,107), (213,118)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x006B00D5
    .dw 0x007600D5
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(155,121), (213,118), (212,129)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x007600D5
    .dw 0x008100D4
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(155,121), (212,129), (209,139)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x008100D4
    .dw 0x008B00D1
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(155,121), (209,139), (206,150)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x008B00D1
    .dw 0x009600CE
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(155,121), (206,150), (200,162)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x009600CE
    .dw 0x00A200C8
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(155,121), (200,162), (194,171)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00A200C8
    .dw 0x00AB00C2
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(155,121), (194,171), (188,178)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00AB00C2
    .dw 0x00B200BC
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(155,121), (188,178), (180,184)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00B200BC
    .dw 0x00B800B4
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(155,121), (180,184), (174,188)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00B800B4
    .dw 0x00BC00AE
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(155,121), (174,188), (168,191)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00BC00AE
    .dw 0x00BF00A8
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(155,121), (168,191), (160,194)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00BF00A8
    .dw 0x00C200A0
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(155,121), (160,194), (151,193)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00C200A0
    .dw 0x00C10097
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(155,121), (151,193), (143,191)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00C10097
    .dw 0x00BF008F
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(155,121), (143,191), (138,187)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00BF008F
    .dw 0x00BB008A
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(155,121), (138,187), (134,182)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00BB008A
    .dw 0x00B60086
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(155,121), (134,182), (131,177)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00B60086
    .dw 0x00B10083
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(155,121), (131,177), (127,170)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00B10083
    .dw 0x00AA007F
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(155,121), (127,170), (125,162)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00AA007F
    .dw 0x00A2007D
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(155,121), (125,162), (122,153)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00A2007D
    .dw 0x0099007A
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(155,121), (122,153), (120,141)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x0099007A
    .dw 0x008D0078
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(155,121), (120,141), (120,130)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x008D0078
    .dw 0x00820078
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(155,121), (120,130), (120,120)]
    .dw 0x2099CCFF
    .dw 0x0079009B
    .dw 0x00820078
    .dw 0x00780078
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(138,111), (131,110), (130,109)]
    .dw 0x20FFFFFF
    .dw 0x006F008A
    .dw 0x006E0083
    .dw 0x006D0082
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(138,111), (130,109), (148,112)]
    .dw 0x20FFFFFF
    .dw 0x006F008A
    .dw 0x006D0082
    .dw 0x00700094
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(138,111), (148,112), (147,113)]
    .dw 0x20FFFFFF
    .dw 0x006F008A
    .dw 0x00700094
    .dw 0x00710093
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(138,111), (147,113), (145,113)]
    .dw 0x20FFFFFF
    .dw 0x006F008A
    .dw 0x00710093
    .dw 0x00710091
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(138,111), (145,113), (142,113)]
    .dw 0x20FFFFFF
    .dw 0x006F008A
    .dw 0x00710091
    .dw 0x0071008E
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(138,111), (142,113), (138,113)]
    .dw 0x20FFFFFF
    .dw 0x006F008A
    .dw 0x0071008E
    .dw 0x0071008A
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(138,111), (138,113), (134,112)]
    .dw 0x20FFFFFF
    .dw 0x006F008A
    .dw 0x0071008A
    .dw 0x00700086
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(138,111), (134,112), (132,111)]
    .dw 0x20FFFFFF
    .dw 0x006F008A
    .dw 0x00700086
    .dw 0x006F0084
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(138,111), (132,111), (131,110)]
    .dw 0x20FFFFFF
    .dw 0x006F008A
    .dw 0x006F0084
    .dw 0x006E0083
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (171,113), (193,114)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007100AB
    .dw 0x007200C1
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (193,114), (192,115)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007200C1
    .dw 0x007300C0
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (192,115), (190,116)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007300C0
    .dw 0x007400BE
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (190,116), (187,116)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007400BE
    .dw 0x007400BB
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (187,116), (183,116)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007400BB
    .dw 0x007400B7
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (183,116), (179,116)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007400B7
    .dw 0x007400B3
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (179,116), (172,114)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007400B3
    .dw 0x007200AC
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (175,114), (171,113)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007200AF
    .dw 0x007100AB
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(134,90), (127,88), (132,86)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x0058007F
    .dw 0x00560084
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(134,90), (132,86), (139,87)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x00560084
    .dw 0x0057008B
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(134,90), (139,87), (149,89)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x0057008B
    .dw 0x00590095
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(134,90), (149,89), (140,91)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x00590095
    .dw 0x005B008C
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(134,90), (140,91), (150,96)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x005B008C
    .dw 0x00600096
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(134,90), (150,96), (126,95)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x00600096
    .dw 0x005F007E
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(134,90), (126,95), (125,93)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x005F007E
    .dw 0x005D007D
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(134,90), (125,93), (128,91)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x005D007D
    .dw 0x005B0080
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(134,90), (133,90), (127,88)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x005A0085
    .dw 0x0058007F
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(191,93), (174,90), (187,89)]
    .dw 0x20403020
    .dw 0x005D00BF
    .dw 0x005A00AE
    .dw 0x005900BB
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(191,93), (187,89), (196,89)]
    .dw 0x20403020
    .dw 0x005D00BF
    .dw 0x005900BB
    .dw 0x005900C4
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(191,93), (196,89), (203,92)]
    .dw 0x20403020
    .dw 0x005D00BF
    .dw 0x005900C4
    .dw 0x005C00CB
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(191,93), (203,92), (194,93)]
    .dw 0x20403020
    .dw 0x005D00BF
    .dw 0x005C00CB
    .dw 0x005D00C2
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(191,93), (194,93), (200,96)]
    .dw 0x20403020
    .dw 0x005D00BF
    .dw 0x005D00C2
    .dw 0x006000C8
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(191,93), (200,96), (205,98)]
    .dw 0x20403020
    .dw 0x005D00BF
    .dw 0x006000C8
    .dw 0x006200CD
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(191,93), (205,98), (203,100)]
    .dw 0x20403020
    .dw 0x005D00BF
    .dw 0x006200CD
    .dw 0x006400CB
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(191,93), (203,100), (172,97)]
    .dw 0x20403020
    .dw 0x005D00BF
    .dw 0x006400CB
    .dw 0x006100AC
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(191,93), (172,97), (185,93)]
    .dw 0x20403020
    .dw 0x005D00BF
    .dw 0x006100AC
    .dw 0x005D00B9
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(191,93), (185,93), (174,90)]
    .dw 0x20403020
    .dw 0x005D00BF
    .dw 0x005D00B9
    .dw 0x005A00AE
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(152,132), (152,137), (153,141)]
    .dw 0x207799DD
    .dw 0x00840098
    .dw 0x00890098
    .dw 0x008D0099
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(152,132), (153,141), (141,138)]
    .dw 0x207799DD
    .dw 0x00840098
    .dw 0x008D0099
    .dw 0x008A008D
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(152,132), (141,138), (168,141)]
    .dw 0x207799DD
    .dw 0x00840098
    .dw 0x008A008D
    .dw 0x008D00A8
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(152,132), (168,141), (159,106)]
    .dw 0x207799DD
    .dw 0x00840098
    .dw 0x008D00A8
    .dw 0x006A009F
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(152,132), (159,106), (158,112)]
    .dw 0x207799DD
    .dw 0x00840098
    .dw 0x006A009F
    .dw 0x0070009E
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(152,132), (158,112), (156,117)]
    .dw 0x207799DD
    .dw 0x00840098
    .dw 0x0070009E
    .dw 0x0075009C
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(152,132), (156,117), (155,122)]
    .dw 0x207799DD
    .dw 0x00840098
    .dw 0x0075009C
    .dw 0x007A009B
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(152,132), (155,122), (154,126)]
    .dw 0x207799DD
    .dw 0x00840098
    .dw 0x007A009B
    .dw 0x007E009A
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(150,154), (135,153), (136,151)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x00990087
    .dw 0x00970088
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(150,154), (136,151), (139,150)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x00970088
    .dw 0x0096008B
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(150,154), (139,150), (143,149)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x0096008B
    .dw 0x0095008F
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(150,154), (143,149), (148,151)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x0095008F
    .dw 0x00970094
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(150,154), (148,151), (155,151)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x00970094
    .dw 0x0097009B
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(150,154), (155,151), (164,153)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x0097009B
    .dw 0x009900A4
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(150,154), (164,153), (170,155)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x009900A4
    .dw 0x009B00AA
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(150,154), (170,155), (175,157)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x009B00AA
    .dw 0x009D00AF
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(150,154), (175,157), (178,161)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x009D00AF
    .dw 0x00A100B2
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(150,154), (178,161), (175,166)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x00A100B2
    .dw 0x00A600AF
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(150,154), (175,166), (171,171)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x00A600AF
    .dw 0x00AB00AB
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(150,154), (171,171), (164,176)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x00AB00AB
    .dw 0x00B000A4
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(150,154), (164,176), (157,178)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x00B000A4
    .dw 0x00B2009D
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(150,154), (157,178), (149,178)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x00B2009D
    .dw 0x00B20095
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(150,154), (149,178), (143,176)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x00B20095
    .dw 0x00B0008F
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(150,154), (143,176), (139,171)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x00B0008F
    .dw 0x00AB008B
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(150,154), (139,171), (137,166)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x00AB008B
    .dw 0x00A60089
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(150,154), (137,166), (136,161)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x00A60089
    .dw 0x00A10088
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(150,154), (136,161), (135,156)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x00A10088
    .dw 0x009C0087
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(150,154), (135,156), (135,153)]
    .dw 0x200000FF
    .dw 0x009A0096
    .dw 0x009C0087
    .dw 0x00990087
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 2 (rec2, 99 polys) ----
Frame2_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(144,119), (120,116), (121,106)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00740078
    .dw 0x006A0079
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(144,119), (121,106), (121,96)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x006A0079
    .dw 0x00600079
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(144,119), (121,96), (122,87)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00600079
    .dw 0x0057007A
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(144,119), (122,87), (125,79)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x0057007A
    .dw 0x004F007D
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(144,119), (125,79), (130,73)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x004F007D
    .dw 0x00490082
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(144,119), (130,73), (137,69)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00490082
    .dw 0x00450089
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(144,119), (137,69), (146,68)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00450089
    .dw 0x00440092
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(144,119), (146,68), (158,68)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00440092
    .dw 0x0044009E
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(144,119), (158,68), (172,70)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x0044009E
    .dw 0x004600AC
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(144,119), (172,70), (184,74)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x004600AC
    .dw 0x004A00B8
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(144,119), (184,74), (196,80)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x004A00B8
    .dw 0x005000C4
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(144,119), (196,80), (204,88)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x005000C4
    .dw 0x005800CC
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(144,119), (204,88), (209,98)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x005800CC
    .dw 0x006200D1
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(144,119), (209,98), (211,108)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x006200D1
    .dw 0x006C00D3
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(144,119), (211,108), (211,119)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x006C00D3
    .dw 0x007700D3
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(144,119), (211,119), (210,130)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x007700D3
    .dw 0x008200D2
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(144,119), (210,130), (207,140)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x008200D2
    .dw 0x008C00CF
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(144,119), (207,140), (202,151)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x008C00CF
    .dw 0x009700CA
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(144,119), (202,151), (195,162)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x009700CA
    .dw 0x00A200C3
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(144,119), (195,162), (187,171)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00A200C3
    .dw 0x00AB00BB
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(144,119), (187,171), (179,178)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00AB00BB
    .dw 0x00B200B3
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(144,119), (179,178), (170,183)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00B200B3
    .dw 0x00B700AA
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(144,119), (170,183), (163,186)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00B700AA
    .dw 0x00BA00A3
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(144,119), (163,186), (155,189)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00BA00A3
    .dw 0x00BD009B
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(144,119), (155,189), (147,190)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00BD009B
    .dw 0x00BE0093
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(144,119), (147,190), (138,189)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00BE0093
    .dw 0x00BD008A
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(144,119), (138,189), (131,185)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00BD008A
    .dw 0x00B90083
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(144,119), (131,185), (127,181)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00B90083
    .dw 0x00B5007F
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(144,119), (127,181), (125,176)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00B5007F
    .dw 0x00B0007D
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(144,119), (125,176), (123,171)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00B0007D
    .dw 0x00AB007B
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(144,119), (123,171), (121,164)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00AB007B
    .dw 0x00A40079
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(144,119), (121,164), (121,157)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00A40079
    .dw 0x009D0079
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(144,119), (121,157), (120,147)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x009D0079
    .dw 0x00930078
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(144,119), (120,147), (119,136)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00930078
    .dw 0x00880077
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(144,119), (119,136), (119,126)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x00880077
    .dw 0x007E0077
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(144,119), (119,126), (120,116)]
    .dw 0x2099CCFF
    .dw 0x00770090
    .dw 0x007E0077
    .dw 0x00740078
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(133,108), (126,107), (126,106)]
    .dw 0x20FFFFFF
    .dw 0x006C0085
    .dw 0x006B007E
    .dw 0x006A007E
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(133,108), (126,106), (143,109)]
    .dw 0x20FFFFFF
    .dw 0x006C0085
    .dw 0x006A007E
    .dw 0x006D008F
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(133,108), (143,109), (141,110)]
    .dw 0x20FFFFFF
    .dw 0x006C0085
    .dw 0x006D008F
    .dw 0x006E008D
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(133,108), (141,110), (139,110)]
    .dw 0x20FFFFFF
    .dw 0x006C0085
    .dw 0x006E008D
    .dw 0x006E008B
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(133,108), (139,110), (136,110)]
    .dw 0x20FFFFFF
    .dw 0x006C0085
    .dw 0x006E008B
    .dw 0x006E0088
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(133,108), (136,110), (132,110)]
    .dw 0x20FFFFFF
    .dw 0x006C0085
    .dw 0x006E0088
    .dw 0x006E0084
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(133,108), (132,110), (129,109)]
    .dw 0x20FFFFFF
    .dw 0x006C0085
    .dw 0x006E0084
    .dw 0x006D0081
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(133,108), (129,109), (127,108)]
    .dw 0x20FFFFFF
    .dw 0x006C0085
    .dw 0x006D0081
    .dw 0x006C007F
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(133,108), (127,108), (126,107)]
    .dw 0x20FFFFFF
    .dw 0x006C0085
    .dw 0x006C007F
    .dw 0x006B007E
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(175,114), (166,113), (165,112)]
    .dw 0x20FFFFFF
    .dw 0x007200AF
    .dw 0x007100A6
    .dw 0x007000A5
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(175,114), (165,112), (187,114)]
    .dw 0x20FFFFFF
    .dw 0x007200AF
    .dw 0x007000A5
    .dw 0x007200BB
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(175,114), (187,114), (185,115)]
    .dw 0x20FFFFFF
    .dw 0x007200AF
    .dw 0x007200BB
    .dw 0x007300B9
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(175,114), (185,115), (183,115)]
    .dw 0x20FFFFFF
    .dw 0x007200AF
    .dw 0x007300B9
    .dw 0x007300B7
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(175,114), (183,115), (180,116)]
    .dw 0x20FFFFFF
    .dw 0x007200AF
    .dw 0x007300B7
    .dw 0x007400B4
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(175,114), (180,116), (176,115)]
    .dw 0x20FFFFFF
    .dw 0x007200AF
    .dw 0x007400B4
    .dw 0x007300B0
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(175,114), (176,115), (172,115)]
    .dw 0x20FFFFFF
    .dw 0x007200AF
    .dw 0x007300B0
    .dw 0x007300AC
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(175,114), (172,115), (168,114)]
    .dw 0x20FFFFFF
    .dw 0x007200AF
    .dw 0x007300AC
    .dw 0x007200A8
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(175,114), (168,114), (166,113)]
    .dw 0x20FFFFFF
    .dw 0x007200AF
    .dw 0x007200A8
    .dw 0x007100A6
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(129,88), (123,86), (128,84)]
    .dw 0x20403020
    .dw 0x00580081
    .dw 0x0056007B
    .dw 0x00540080
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(129,88), (128,84), (134,85)]
    .dw 0x20403020
    .dw 0x00580081
    .dw 0x00540080
    .dw 0x00550086
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(129,88), (134,85), (142,88)]
    .dw 0x20403020
    .dw 0x00580081
    .dw 0x00550086
    .dw 0x0058008E
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(129,88), (142,88), (134,89)]
    .dw 0x20403020
    .dw 0x00580081
    .dw 0x0058008E
    .dw 0x00590086
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(129,88), (134,89), (143,94)]
    .dw 0x20403020
    .dw 0x00580081
    .dw 0x00590086
    .dw 0x005E008F
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(129,88), (143,94), (122,93)]
    .dw 0x20403020
    .dw 0x00580081
    .dw 0x005E008F
    .dw 0x005D007A
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(129,88), (122,93), (121,91)]
    .dw 0x20403020
    .dw 0x00580081
    .dw 0x005D007A
    .dw 0x005B0079
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(129,88), (121,91), (124,89)]
    .dw 0x20403020
    .dw 0x00580081
    .dw 0x005B0079
    .dw 0x0059007C
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(129,88), (128,88), (123,86)]
    .dw 0x20403020
    .dw 0x00580081
    .dw 0x00580080
    .dw 0x0056007B
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(184,93), (177,92), (165,89)]
    .dw 0x20403020
    .dw 0x005D00B8
    .dw 0x005C00B1
    .dw 0x005900A5
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(184,93), (165,89), (178,88)]
    .dw 0x20403020
    .dw 0x005D00B8
    .dw 0x005900A5
    .dw 0x005800B2
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(184,93), (178,88), (188,89)]
    .dw 0x20403020
    .dw 0x005D00B8
    .dw 0x005800B2
    .dw 0x005900BC
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(184,93), (188,89), (196,93)]
    .dw 0x20403020
    .dw 0x005D00B8
    .dw 0x005900BC
    .dw 0x005D00C4
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(184,93), (186,93), (200,99)]
    .dw 0x20403020
    .dw 0x005D00B8
    .dw 0x005D00BA
    .dw 0x006300C8
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(184,93), (192,96), (197,101)]
    .dw 0x20403020
    .dw 0x005D00B8
    .dw 0x006000C0
    .dw 0x006500C5
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(184,93), (197,101), (163,96)]
    .dw 0x20403020
    .dw 0x005D00B8
    .dw 0x006500C5
    .dw 0x006000A3
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(184,93), (163,96), (177,92)]
    .dw 0x20403020
    .dw 0x005D00B8
    .dw 0x006000A3
    .dw 0x005C00B1
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(140,129), (139,134), (141,139)]
    .dw 0x207799DD
    .dw 0x0081008C
    .dw 0x0086008B
    .dw 0x008B008D
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(140,129), (141,139), (131,134)]
    .dw 0x207799DD
    .dw 0x0081008C
    .dw 0x008B008D
    .dw 0x00860083
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(140,129), (131,134), (157,139)]
    .dw 0x207799DD
    .dw 0x0081008C
    .dw 0x00860083
    .dw 0x008B009D
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(140,129), (157,139), (151,104)]
    .dw 0x207799DD
    .dw 0x0081008C
    .dw 0x008B009D
    .dw 0x00680097
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(140,129), (151,104), (149,110)]
    .dw 0x207799DD
    .dw 0x0081008C
    .dw 0x00680097
    .dw 0x006E0095
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(140,129), (149,110), (147,115)]
    .dw 0x207799DD
    .dw 0x0081008C
    .dw 0x006E0095
    .dw 0x00730093
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(140,129), (147,115), (144,119)]
    .dw 0x207799DD
    .dw 0x0081008C
    .dw 0x00730093
    .dw 0x00770090
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(140,129), (140,137), (141,138)]
    .dw 0x207799DD
    .dw 0x0081008C
    .dw 0x0089008C
    .dw 0x008A008D
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(138,150), (126,149), (126,147)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x0095007E
    .dw 0x0093007E
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(138,150), (126,147), (127,144)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x0093007E
    .dw 0x0090007F
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(138,150), (127,144), (130,144)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x0090007F
    .dw 0x00900082
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(138,150), (130,144), (135,146)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x00900082
    .dw 0x00920087
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(138,150), (135,146), (142,146)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x00920087
    .dw 0x0092008E
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(138,150), (142,146), (152,150)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x0092008E
    .dw 0x00960098
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(138,150), (152,150), (159,154)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x00960098
    .dw 0x009A009F
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(138,150), (159,154), (165,157)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x009A009F
    .dw 0x009D00A5
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(138,150), (165,157), (169,162)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x009D00A5
    .dw 0x00A200A9
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(138,150), (169,162), (166,166)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x00A200A9
    .dw 0x00A600A6
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(138,150), (166,166), (161,171)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x00A600A6
    .dw 0x00AB00A1
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(138,150), (161,171), (153,175)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x00AB00A1
    .dw 0x00AF0099
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(138,150), (153,175), (145,176)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x00AF0099
    .dw 0x00B00091
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(138,150), (145,176), (137,175)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x00B00091
    .dw 0x00AF0089
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(138,150), (137,175), (131,172)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x00AF0089
    .dw 0x00AC0083
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(138,150), (131,172), (128,168)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x00AC0083
    .dw 0x00A80080
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(138,150), (128,168), (127,162)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x00A80080
    .dw 0x00A2007F
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(138,150), (127,162), (127,158)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x00A2007F
    .dw 0x009E007F
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(138,150), (127,158), (127,153)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x009E007F
    .dw 0x0099007F
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(138,150), (127,153), (126,149)]
    .dw 0x200000FF
    .dw 0x0096008A
    .dw 0x0099007F
    .dw 0x0095007E
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 3 (rec3, 101 polys) ----
Frame3_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(135,117), (121,115), (122,105)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00730079
    .dw 0x0069007A
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(135,117), (122,105), (121,95)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x0069007A
    .dw 0x005F0079
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(135,117), (121,95), (122,86)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x005F0079
    .dw 0x0056007A
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(135,117), (122,86), (124,78)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x0056007A
    .dw 0x004E007C
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(135,117), (124,78), (128,72)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x004E007C
    .dw 0x00480080
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(135,117), (128,72), (134,68)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00480080
    .dw 0x00440086
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(135,117), (134,68), (141,66)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00440086
    .dw 0x0042008D
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(135,117), (141,66), (152,67)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x0042008D
    .dw 0x00430098
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(135,117), (152,67), (166,69)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00430098
    .dw 0x004500A6
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(135,117), (166,69), (179,73)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x004500A6
    .dw 0x004900B3
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(135,117), (179,73), (192,80)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x004900B3
    .dw 0x005000C0
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(135,117), (192,80), (201,89)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x005000C0
    .dw 0x005900C9
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(135,117), (201,89), (207,99)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x005900C9
    .dw 0x006300CF
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(135,117), (207,99), (210,109)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x006300CF
    .dw 0x006D00D2
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(135,117), (210,109), (210,121)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x006D00D2
    .dw 0x007900D2
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(135,117), (210,121), (208,131)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x007900D2
    .dw 0x008300D0
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(135,117), (208,131), (205,142)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x008300D0
    .dw 0x008E00CD
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(135,117), (205,142), (200,153)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x008E00CD
    .dw 0x009900C8
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(135,117), (200,153), (192,164)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x009900C8
    .dw 0x00A400C0
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(135,117), (192,164), (182,173)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00A400C0
    .dw 0x00AD00B6
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(135,117), (182,173), (173,179)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00AD00B6
    .dw 0x00B300AD
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(135,117), (173,179), (163,184)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00B300AD
    .dw 0x00B800A3
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(135,117), (163,184), (154,187)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00B800A3
    .dw 0x00BB009A
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(135,117), (154,187), (146,189)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00BB009A
    .dw 0x00BD0092
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(135,117), (146,189), (137,190)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00BD0092
    .dw 0x00BE0089
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(135,117), (137,190), (128,189)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00BE0089
    .dw 0x00BD0080
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(135,117), (128,189), (122,185)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00BD0080
    .dw 0x00B9007A
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(135,117), (122,185), (119,180)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00B9007A
    .dw 0x00B40077
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(135,117), (119,180), (118,175)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00B40077
    .dw 0x00AF0076
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(135,117), (118,175), (118,169)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00AF0076
    .dw 0x00A90076
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(135,117), (118,169), (118,162)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00A90076
    .dw 0x00A20076
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(135,117), (118,162), (118,155)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00A20076
    .dw 0x009B0076
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(135,117), (118,155), (118,146)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x009B0076
    .dw 0x00920076
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(135,117), (118,146), (119,134)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00920076
    .dw 0x00860077
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(135,117), (119,134), (120,124)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x00860077
    .dw 0x007C0078
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(135,117), (120,124), (121,115)]
    .dw 0x2099CCFF
    .dw 0x00750087
    .dw 0x007C0078
    .dw 0x00730079
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(128,106), (122,105), (122,104)]
    .dw 0x20FFFFFF
    .dw 0x006A0080
    .dw 0x0069007A
    .dw 0x0068007A
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(128,106), (122,104), (137,107)]
    .dw 0x20FFFFFF
    .dw 0x006A0080
    .dw 0x0068007A
    .dw 0x006B0089
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(128,106), (137,107), (136,108)]
    .dw 0x20FFFFFF
    .dw 0x006A0080
    .dw 0x006B0089
    .dw 0x006C0088
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(128,106), (136,108), (134,108)]
    .dw 0x20FFFFFF
    .dw 0x006A0080
    .dw 0x006C0088
    .dw 0x006C0086
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(128,106), (134,108), (131,108)]
    .dw 0x20FFFFFF
    .dw 0x006A0080
    .dw 0x006C0086
    .dw 0x006C0083
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(128,106), (131,108), (127,108)]
    .dw 0x20FFFFFF
    .dw 0x006A0080
    .dw 0x006C0083
    .dw 0x006C007F
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(128,106), (127,108), (124,107)]
    .dw 0x20FFFFFF
    .dw 0x006A0080
    .dw 0x006C007F
    .dw 0x006B007C
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(128,106), (124,107), (123,106)]
    .dw 0x20FFFFFF
    .dw 0x006A0080
    .dw 0x006B007C
    .dw 0x006A007B
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(128,106), (123,106), (122,105)]
    .dw 0x20FFFFFF
    .dw 0x006A0080
    .dw 0x006A007B
    .dw 0x0069007A
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(168,112), (159,111), (180,113)]
    .dw 0x20FFFFFF
    .dw 0x007000A8
    .dw 0x006F009F
    .dw 0x007100B4
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(168,112), (180,113), (178,114)]
    .dw 0x20FFFFFF
    .dw 0x007000A8
    .dw 0x007100B4
    .dw 0x007200B2
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(168,112), (178,114), (176,114)]
    .dw 0x20FFFFFF
    .dw 0x007000A8
    .dw 0x007200B2
    .dw 0x007200B0
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(168,112), (176,114), (173,114)]
    .dw 0x20FFFFFF
    .dw 0x007000A8
    .dw 0x007200B0
    .dw 0x007200AD
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(168,112), (173,114), (169,114)]
    .dw 0x20FFFFFF
    .dw 0x007000A8
    .dw 0x007200AD
    .dw 0x007200A9
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(168,112), (169,114), (165,113)]
    .dw 0x20FFFFFF
    .dw 0x007000A8
    .dw 0x007200A9
    .dw 0x007100A5
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(168,112), (165,113), (161,112)]
    .dw 0x20FFFFFF
    .dw 0x007000A8
    .dw 0x007100A5
    .dw 0x007000A1
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(168,112), (161,112), (158,111)]
    .dw 0x20FFFFFF
    .dw 0x007000A8
    .dw 0x007000A1
    .dw 0x006F009E
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(125,87), (120,85), (123,83)]
    .dw 0x20403020
    .dw 0x0057007D
    .dw 0x00550078
    .dw 0x0053007B
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(125,87), (123,83), (128,83)]
    .dw 0x20403020
    .dw 0x0057007D
    .dw 0x0053007B
    .dw 0x00530080
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(125,87), (128,83), (135,85)]
    .dw 0x20403020
    .dw 0x0057007D
    .dw 0x00530080
    .dw 0x00550087
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(125,87), (135,85), (128,87)]
    .dw 0x20403020
    .dw 0x0057007D
    .dw 0x00550087
    .dw 0x00570080
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(125,87), (128,87), (136,92)]
    .dw 0x20403020
    .dw 0x0057007D
    .dw 0x00570080
    .dw 0x005C0088
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(125,87), (136,92), (119,92)]
    .dw 0x20403020
    .dw 0x0057007D
    .dw 0x005C0088
    .dw 0x005C0077
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(125,87), (119,92), (119,89)]
    .dw 0x20403020
    .dw 0x0057007D
    .dw 0x005C0077
    .dw 0x00590077
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(125,87), (119,89), (120,88)]
    .dw 0x20403020
    .dw 0x0057007D
    .dw 0x00590077
    .dw 0x00580078
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(125,87), (120,88), (123,87)]
    .dw 0x20403020
    .dw 0x0057007D
    .dw 0x00580078
    .dw 0x0057007B
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(125,87), (123,87), (120,85)]
    .dw 0x20403020
    .dw 0x0057007D
    .dw 0x0057007B
    .dw 0x00550078
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(177,92), (169,91), (158,87)]
    .dw 0x20403020
    .dw 0x005C00B1
    .dw 0x005B00A9
    .dw 0x0057009E
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(177,92), (158,87), (170,87)]
    .dw 0x20403020
    .dw 0x005C00B1
    .dw 0x0057009E
    .dw 0x005700AA
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(177,92), (170,87), (181,88)]
    .dw 0x20403020
    .dw 0x005C00B1
    .dw 0x005700AA
    .dw 0x005800B5
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(177,92), (181,88), (189,92)]
    .dw 0x20403020
    .dw 0x005C00B1
    .dw 0x005800B5
    .dw 0x005C00BD
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(177,92), (178,92), (185,95)]
    .dw 0x20403020
    .dw 0x005C00B1
    .dw 0x005C00B2
    .dw 0x005F00B9
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(177,92), (185,95), (194,99)]
    .dw 0x20403020
    .dw 0x005C00B1
    .dw 0x005F00B9
    .dw 0x006300C2
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(177,92), (194,99), (190,100)]
    .dw 0x20403020
    .dw 0x005C00B1
    .dw 0x006300C2
    .dw 0x006400BE
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(177,92), (190,100), (156,94)]
    .dw 0x20403020
    .dw 0x005C00B1
    .dw 0x006400BE
    .dw 0x005E009C
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(177,92), (156,94), (169,91)]
    .dw 0x20403020
    .dw 0x005C00B1
    .dw 0x005E009C
    .dw 0x005B00A9
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(129,127), (128,132), (132,137)]
    .dw 0x207799DD
    .dw 0x007F0081
    .dw 0x00840080
    .dw 0x00890084
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(129,127), (132,137), (123,133)]
    .dw 0x207799DD
    .dw 0x007F0081
    .dw 0x00890084
    .dw 0x0085007B
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(129,127), (123,133), (148,139)]
    .dw 0x207799DD
    .dw 0x007F0081
    .dw 0x0085007B
    .dw 0x008B0094
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(129,127), (148,139), (144,102)]
    .dw 0x207799DD
    .dw 0x007F0081
    .dw 0x008B0094
    .dw 0x00660090
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(129,127), (144,102), (141,108)]
    .dw 0x207799DD
    .dw 0x007F0081
    .dw 0x00660090
    .dw 0x006C008D
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(129,127), (141,108), (138,113)]
    .dw 0x207799DD
    .dw 0x007F0081
    .dw 0x006C008D
    .dw 0x0071008A
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(129,127), (138,113), (135,117)]
    .dw 0x207799DD
    .dw 0x007F0081
    .dw 0x0071008A
    .dw 0x00750087
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(129,127), (135,117), (132,121)]
    .dw 0x207799DD
    .dw 0x007F0081
    .dw 0x00750087
    .dw 0x00790084
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(129,127), (129,134), (130,136)]
    .dw 0x207799DD
    .dw 0x007F0081
    .dw 0x00860081
    .dw 0x00880082
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(128,148), (120,147), (119,144)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x00930078
    .dw 0x00900077
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(128,148), (119,144), (119,142)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x00900077
    .dw 0x008E0077
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(128,148), (119,142), (121,141)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x008E0077
    .dw 0x008D0079
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(128,148), (121,141), (125,143)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x008D0079
    .dw 0x008F007D
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(128,148), (125,143), (132,144)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x008F007D
    .dw 0x00900084
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(128,148), (132,144), (141,148)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x00900084
    .dw 0x0094008D
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(128,148), (141,148), (148,152)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x0094008D
    .dw 0x00980094
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(128,148), (148,152), (155,156)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x00980094
    .dw 0x009C009B
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(128,148), (155,156), (159,160)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x009C009B
    .dw 0x00A0009F
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(128,148), (159,160), (155,165)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x00A0009F
    .dw 0x00A5009B
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(128,148), (155,165), (150,169)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x00A5009B
    .dw 0x00A90096
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(128,148), (150,169), (142,173)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x00A90096
    .dw 0x00AD008E
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(128,148), (142,173), (134,174)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x00AD008E
    .dw 0x00AE0086
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(128,148), (134,174), (127,173)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x00AE0086
    .dw 0x00AD007F
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(128,148), (127,173), (122,169)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x00AD007F
    .dw 0x00A9007A
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(128,148), (122,169), (120,165)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x00A9007A
    .dw 0x00A50078
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(128,148), (120,165), (121,159)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x00A50078
    .dw 0x009F0079
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(128,148), (121,159), (121,155)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x009F0079
    .dw 0x009B0079
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(128,148), (121,155), (122,151)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x009B0079
    .dw 0x0097007A
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(128,148), (122,151), (120,147)]
    .dw 0x200000FF
    .dw 0x00940080
    .dw 0x0097007A
    .dw 0x00930078
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 4 (rec4, 100 polys) ----
Frame4_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(129,115), (121,105), (121,95)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00690079
    .dw 0x005F0079
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(129,115), (121,95), (121,86)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x005F0079
    .dw 0x00560079
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(129,115), (121,86), (123,77)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00560079
    .dw 0x004D007B
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(129,115), (123,77), (126,71)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x004D007B
    .dw 0x0047007E
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(129,115), (126,71), (131,67)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x0047007E
    .dw 0x00430083
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(129,115), (131,67), (138,65)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00430083
    .dw 0x0041008A
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(129,115), (138,65), (148,66)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x0041008A
    .dw 0x00420094
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(129,115), (148,66), (162,68)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00420094
    .dw 0x004400A2
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(129,115), (162,68), (174,72)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x004400A2
    .dw 0x004800AE
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(129,115), (174,72), (187,79)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x004800AE
    .dw 0x004F00BB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(129,115), (187,79), (196,88)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x004F00BB
    .dw 0x005800C4
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(129,115), (196,88), (202,99)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x005800C4
    .dw 0x006300CA
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(129,115), (202,99), (205,110)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x006300CA
    .dw 0x006E00CD
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(129,115), (205,110), (205,122)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x006E00CD
    .dw 0x007A00CD
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(129,115), (205,122), (203,133)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x007A00CD
    .dw 0x008500CB
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(129,115), (203,133), (200,144)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x008500CB
    .dw 0x009000C8
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(129,115), (200,144), (195,155)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x009000C8
    .dw 0x009B00C3
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(129,115), (195,155), (187,167)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x009B00C3
    .dw 0x00A700BB
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(129,115), (187,167), (177,175)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00A700BB
    .dw 0x00AF00B1
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(129,115), (177,175), (167,181)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00AF00B1
    .dw 0x00B500A7
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(129,115), (167,181), (156,185)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00B500A7
    .dw 0x00B9009C
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(129,115), (156,185), (148,188)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00B9009C
    .dw 0x00BC0094
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(129,115), (148,188), (139,190)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00BC0094
    .dw 0x00BE008B
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(129,115), (139,190), (130,190)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00BE008B
    .dw 0x00BE0082
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(129,115), (130,190), (121,188)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00BE0082
    .dw 0x00BC0079
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(129,115), (121,188), (116,184)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00BC0079
    .dw 0x00B80074
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(129,115), (116,184), (113,180)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00B80074
    .dw 0x00B40071
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(129,115), (113,180), (113,175)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00B40071
    .dw 0x00AF0071
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(129,115), (113,175), (113,170)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00AF0071
    .dw 0x00AA0071
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(129,115), (113,170), (113,163)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00AA0071
    .dw 0x00A30071
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(129,115), (113,163), (115,156)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00A30071
    .dw 0x009C0073
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(129,115), (115,156), (116,147)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x009C0073
    .dw 0x00930074
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(129,115), (116,147), (117,135)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00930074
    .dw 0x00870075
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(129,115), (117,135), (119,125)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00870075
    .dw 0x007D0077
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(129,115), (119,125), (121,115)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x007D0077
    .dw 0x00730079
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(129,115), (121,115), (121,105)]
    .dw 0x2099CCFF
    .dw 0x00730081
    .dw 0x00730079
    .dw 0x00690079
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (120,104), (120,103)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x00680078
    .dw 0x00670078
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (120,103), (133,106)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x00670078
    .dw 0x006A0085
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (133,106), (132,107)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x006A0085
    .dw 0x006B0084
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (132,107), (130,107)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x006B0084
    .dw 0x006B0082
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (130,107), (127,108)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x006B0082
    .dw 0x006C007F
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (127,108), (124,107)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x006C007F
    .dw 0x006B007C
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (124,107), (122,106)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x006B007C
    .dw 0x006A007A
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (122,106), (120,105)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x006A007A
    .dw 0x00690078
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (120,105), (120,104)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x00690078
    .dw 0x00680078
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(163,112), (157,111), (153,110)]
    .dw 0x20FFFFFF
    .dw 0x007000A3
    .dw 0x006F009D
    .dw 0x006E0099
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(163,112), (153,110), (155,110)]
    .dw 0x20FFFFFF
    .dw 0x007000A3
    .dw 0x006E0099
    .dw 0x006E009B
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(163,112), (155,110), (174,112)]
    .dw 0x20FFFFFF
    .dw 0x007000A3
    .dw 0x006E009B
    .dw 0x007000AE
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(163,112), (174,112), (172,113)]
    .dw 0x20FFFFFF
    .dw 0x007000A3
    .dw 0x007000AE
    .dw 0x007100AC
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(163,112), (172,113), (170,113)]
    .dw 0x20FFFFFF
    .dw 0x007000A3
    .dw 0x007100AC
    .dw 0x007100AA
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(163,112), (170,113), (167,114)]
    .dw 0x20FFFFFF
    .dw 0x007000A3
    .dw 0x007100AA
    .dw 0x007200A7
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(163,112), (167,114), (163,113)]
    .dw 0x20FFFFFF
    .dw 0x007000A3
    .dw 0x007200A7
    .dw 0x007100A3
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(163,112), (163,113), (160,112)]
    .dw 0x20FFFFFF
    .dw 0x007000A3
    .dw 0x007100A3
    .dw 0x007000A0
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(163,112), (160,112), (157,111)]
    .dw 0x20FFFFFF
    .dw 0x007000A3
    .dw 0x007000A0
    .dw 0x006F009D
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(122,86), (119,84), (121,82)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x00540077
    .dw 0x00520079
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(122,86), (121,82), (125,82)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x00520079
    .dw 0x0052007D
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(122,86), (125,82), (132,84)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x0052007D
    .dw 0x00540084
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(122,86), (132,84), (125,86)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x00540084
    .dw 0x0056007D
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(122,86), (125,86), (132,91)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x0056007D
    .dw 0x005B0084
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(122,86), (132,91), (117,91)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x005B0084
    .dw 0x005B0075
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(122,86), (117,91), (118,89)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x005B0075
    .dw 0x00590076
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(122,86), (118,89), (118,87)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x00590076
    .dw 0x00570076
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(122,86), (121,86), (119,84)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x00560079
    .dw 0x00540077
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(171,91), (163,90), (152,86)]
    .dw 0x20403020
    .dw 0x005B00AB
    .dw 0x005A00A3
    .dw 0x00560098
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(171,91), (152,86), (164,85)]
    .dw 0x20403020
    .dw 0x005B00AB
    .dw 0x00560098
    .dw 0x005500A4
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(171,91), (164,85), (175,87)]
    .dw 0x20403020
    .dw 0x005B00AB
    .dw 0x005500A4
    .dw 0x005700AF
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(171,91), (172,90), (183,91)]
    .dw 0x20403020
    .dw 0x005B00AB
    .dw 0x005A00AC
    .dw 0x005B00B7
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(171,91), (183,91), (179,94)]
    .dw 0x20403020
    .dw 0x005B00AB
    .dw 0x005B00B7
    .dw 0x005E00B3
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(171,91), (179,94), (188,98)]
    .dw 0x20403020
    .dw 0x005B00AB
    .dw 0x005E00B3
    .dw 0x006200BC
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(171,91), (188,98), (184,100)]
    .dw 0x20403020
    .dw 0x005B00AB
    .dw 0x006200BC
    .dw 0x006400B8
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(171,91), (184,100), (150,93)]
    .dw 0x20403020
    .dw 0x005B00AB
    .dw 0x006400B8
    .dw 0x005D0096
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(171,91), (150,93), (163,90)]
    .dw 0x20403020
    .dw 0x005B00AB
    .dw 0x005D0096
    .dw 0x005A00A3
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(123,125), (122,129), (126,136)]
    .dw 0x207799DD
    .dw 0x007D007B
    .dw 0x0081007A
    .dw 0x0088007E
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(123,125), (126,136), (118,132)]
    .dw 0x207799DD
    .dw 0x007D007B
    .dw 0x0088007E
    .dw 0x00840076
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(123,125), (118,132), (141,138)]
    .dw 0x207799DD
    .dw 0x007D007B
    .dw 0x00840076
    .dw 0x008A008D
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(123,125), (141,138), (139,101)]
    .dw 0x207799DD
    .dw 0x007D007B
    .dw 0x008A008D
    .dw 0x0065008B
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(123,125), (135,107), (132,111)]
    .dw 0x207799DD
    .dw 0x007D007B
    .dw 0x006B0087
    .dw 0x006F0084
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(123,125), (132,111), (129,115)]
    .dw 0x207799DD
    .dw 0x007D007B
    .dw 0x006F0084
    .dw 0x00730081
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(123,125), (129,115), (126,119)]
    .dw 0x207799DD
    .dw 0x007D007B
    .dw 0x00730081
    .dw 0x0077007E
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(123,125), (123,132), (124,134)]
    .dw 0x207799DD
    .dw 0x007D007B
    .dw 0x0084007B
    .dw 0x0086007C
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(123,146), (115,143), (115,140)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x008F0073
    .dw 0x008C0073
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(123,146), (115,140), (116,139)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x008C0073
    .dw 0x008B0074
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(123,146), (116,139), (120,141)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x008B0074
    .dw 0x008D0078
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(123,146), (120,141), (126,142)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x008D0078
    .dw 0x008E007E
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(123,146), (126,142), (135,147)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x008E007E
    .dw 0x00930087
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(123,146), (135,147), (143,151)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00930087
    .dw 0x0097008F
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(123,146), (143,151), (149,155)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x0097008F
    .dw 0x009B0095
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(123,146), (149,155), (153,160)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x009B0095
    .dw 0x00A00099
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(123,146), (153,160), (149,164)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00A00099
    .dw 0x00A40095
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(123,146), (149,164), (144,168)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00A40095
    .dw 0x00A80090
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(123,146), (144,168), (136,172)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00A80090
    .dw 0x00AC0088
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(123,146), (136,172), (128,173)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00AC0088
    .dw 0x00AD0080
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(123,146), (128,173), (121,172)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00AD0080
    .dw 0x00AC0079
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(123,146), (121,172), (117,168)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00AC0079
    .dw 0x00A80075
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(123,146), (117,168), (116,164)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00A80075
    .dw 0x00A40074
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(123,146), (116,164), (117,158)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00A40074
    .dw 0x009E0075
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(123,146), (117,158), (118,154)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x009E0075
    .dw 0x009A0076
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(123,146), (118,154), (118,151)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x009A0076
    .dw 0x00970076
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(123,146), (118,151), (116,146)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00970076
    .dw 0x00920074
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(123,146), (116,146), (115,143)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00920074
    .dw 0x008F0073
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 5 (rec5, 100 polys) ----
Frame5_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(128,115), (121,106), (120,95)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x006A0079
    .dw 0x005F0078
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(128,115), (120,95), (120,86)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x005F0078
    .dw 0x00560078
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(128,115), (120,86), (122,77)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00560078
    .dw 0x004D007A
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(128,115), (122,77), (125,71)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x004D007A
    .dw 0x0047007D
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(128,115), (125,71), (130,67)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x0047007D
    .dw 0x00430082
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(128,115), (130,67), (137,65)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00430082
    .dw 0x00410089
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(128,115), (137,65), (147,66)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00410089
    .dw 0x00420093
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(128,115), (147,66), (160,68)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00420093
    .dw 0x004400A0
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(128,115), (160,68), (172,72)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x004400A0
    .dw 0x004800AC
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(128,115), (172,72), (185,79)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x004800AC
    .dw 0x004F00B9
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(128,115), (185,79), (194,88)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x004F00B9
    .dw 0x005800C2
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(128,115), (194,88), (201,99)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x005800C2
    .dw 0x006300C9
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(128,115), (201,99), (204,109)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x006300C9
    .dw 0x006D00CC
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(128,115), (204,109), (204,122)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x006D00CC
    .dw 0x007A00CC
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(128,115), (204,122), (203,133)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x007A00CC
    .dw 0x008500CB
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(128,115), (203,133), (199,144)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x008500CB
    .dw 0x009000C7
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(128,115), (199,144), (195,156)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x009000C7
    .dw 0x009C00C3
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(128,115), (195,156), (187,167)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x009C00C3
    .dw 0x00A700BB
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(128,115), (187,167), (177,176)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00A700BB
    .dw 0x00B000B1
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(128,115), (177,176), (167,182)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00B000B1
    .dw 0x00B600A7
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(128,115), (167,182), (156,186)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00B600A7
    .dw 0x00BA009C
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(128,115), (156,186), (147,189)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00BA009C
    .dw 0x00BD0093
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(128,115), (147,189), (138,191)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00BD0093
    .dw 0x00BF008A
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(128,115), (138,191), (129,191)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00BF008A
    .dw 0x00BF0081
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(128,115), (129,191), (120,189)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00BF0081
    .dw 0x00BD0078
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(128,115), (120,189), (115,185)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00BD0078
    .dw 0x00B90073
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(128,115), (115,185), (112,181)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00B90073
    .dw 0x00B50070
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(128,115), (112,181), (112,176)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00B50070
    .dw 0x00B00070
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(128,115), (112,176), (112,171)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00B00070
    .dw 0x00AB0070
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(128,115), (112,171), (112,165)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00AB0070
    .dw 0x00A50070
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(128,115), (112,165), (114,158)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00A50070
    .dw 0x009E0072
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(128,115), (114,158), (115,148)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x009E0072
    .dw 0x00940073
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(128,115), (115,148), (116,136)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00940073
    .dw 0x00880074
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(128,115), (116,136), (118,126)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00880074
    .dw 0x007E0076
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(128,115), (118,126), (120,116)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x007E0076
    .dw 0x00740078
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(128,115), (120,116), (121,106)]
    .dw 0x2099CCFF
    .dw 0x00730080
    .dw 0x00740078
    .dw 0x006A0079
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (120,104), (120,103)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x00680078
    .dw 0x00670078
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (120,103), (133,106)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x00670078
    .dw 0x006A0085
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (132,106), (130,107)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x006A0084
    .dw 0x006B0082
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (130,107), (127,107)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x006B0082
    .dw 0x006B007F
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (127,107), (124,107)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x006B007F
    .dw 0x006B007C
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (124,107), (121,106)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x006B007C
    .dw 0x006A0079
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (121,106), (120,105)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x006A0079
    .dw 0x00690078
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(125,105), (120,105), (120,104)]
    .dw 0x20FFFFFF
    .dw 0x0069007D
    .dw 0x00690078
    .dw 0x00680078
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(161,112), (155,111), (152,110)]
    .dw 0x20FFFFFF
    .dw 0x007000A1
    .dw 0x006F009B
    .dw 0x006E0098
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(161,112), (152,110), (153,110)]
    .dw 0x20FFFFFF
    .dw 0x007000A1
    .dw 0x006E0098
    .dw 0x006E0099
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(161,112), (153,110), (172,112)]
    .dw 0x20FFFFFF
    .dw 0x007000A1
    .dw 0x006E0099
    .dw 0x007000AC
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(161,112), (172,112), (170,113)]
    .dw 0x20FFFFFF
    .dw 0x007000A1
    .dw 0x007000AC
    .dw 0x007100AA
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(161,112), (170,113), (168,113)]
    .dw 0x20FFFFFF
    .dw 0x007000A1
    .dw 0x007100AA
    .dw 0x007100A8
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(161,112), (168,113), (165,114)]
    .dw 0x20FFFFFF
    .dw 0x007000A1
    .dw 0x007100A8
    .dw 0x007200A5
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(161,112), (165,114), (161,113)]
    .dw 0x20FFFFFF
    .dw 0x007000A1
    .dw 0x007200A5
    .dw 0x007100A1
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(161,112), (161,113), (158,112)]
    .dw 0x20FFFFFF
    .dw 0x007000A1
    .dw 0x007100A1
    .dw 0x0070009E
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(161,112), (158,112), (155,111)]
    .dw 0x20FFFFFF
    .dw 0x007000A1
    .dw 0x0070009E
    .dw 0x006F009B
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(122,86), (119,85), (121,82)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x00550077
    .dw 0x00520079
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(122,86), (121,82), (125,82)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x00520079
    .dw 0x0052007D
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(122,86), (125,82), (131,84)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x0052007D
    .dw 0x00540083
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(122,86), (131,84), (125,86)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x00540083
    .dw 0x0056007D
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(122,86), (125,86), (132,91)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x0056007D
    .dw 0x005B0084
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(122,86), (132,91), (118,90)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x005B0084
    .dw 0x005A0076
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(122,86), (117,91), (118,87)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x005B0075
    .dw 0x00570076
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(122,86), (118,87), (120,86)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x00570076
    .dw 0x00560078
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(122,86), (120,86), (119,85)]
    .dw 0x20403020
    .dw 0x0056007A
    .dw 0x00560078
    .dw 0x00550077
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(169,91), (161,90), (151,86)]
    .dw 0x20403020
    .dw 0x005B00A9
    .dw 0x005A00A1
    .dw 0x00560097
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(169,91), (151,86), (162,86)]
    .dw 0x20403020
    .dw 0x005B00A9
    .dw 0x00560097
    .dw 0x005600A2
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(169,91), (162,86), (173,87)]
    .dw 0x20403020
    .dw 0x005B00A9
    .dw 0x005600A2
    .dw 0x005700AD
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(169,91), (173,87), (182,91)]
    .dw 0x20403020
    .dw 0x005B00A9
    .dw 0x005700AD
    .dw 0x005B00B6
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(169,91), (170,91), (177,94)]
    .dw 0x20403020
    .dw 0x005B00A9
    .dw 0x005B00AA
    .dw 0x005E00B1
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(169,91), (177,94), (187,98)]
    .dw 0x20403020
    .dw 0x005B00A9
    .dw 0x005E00B1
    .dw 0x006200BB
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(169,91), (187,98), (182,100)]
    .dw 0x20403020
    .dw 0x005B00A9
    .dw 0x006200BB
    .dw 0x006400B6
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(169,91), (182,100), (149,93)]
    .dw 0x20403020
    .dw 0x005B00A9
    .dw 0x006400B6
    .dw 0x005D0095
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(169,91), (149,93), (161,90)]
    .dw 0x20403020
    .dw 0x005B00A9
    .dw 0x005D0095
    .dw 0x005A00A1
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(122,124), (121,129), (125,135)]
    .dw 0x207799DD
    .dw 0x007C007A
    .dw 0x00810079
    .dw 0x0087007D
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(122,124), (125,135), (118,132)]
    .dw 0x207799DD
    .dw 0x007C007A
    .dw 0x0087007D
    .dw 0x00840076
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(122,124), (118,132), (140,138)]
    .dw 0x207799DD
    .dw 0x007C007A
    .dw 0x00840076
    .dw 0x008A008C
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(122,124), (140,138), (137,101)]
    .dw 0x207799DD
    .dw 0x007C007A
    .dw 0x008A008C
    .dw 0x00650089
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(122,124), (137,101), (134,106)]
    .dw 0x207799DD
    .dw 0x007C007A
    .dw 0x00650089
    .dw 0x006A0086
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(122,124), (134,106), (131,111)]
    .dw 0x207799DD
    .dw 0x007C007A
    .dw 0x006A0086
    .dw 0x006F0083
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(122,124), (131,111), (128,115)]
    .dw 0x207799DD
    .dw 0x007C007A
    .dw 0x006F0083
    .dw 0x00730080
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(122,124), (128,115), (125,119)]
    .dw 0x207799DD
    .dw 0x007C007A
    .dw 0x00730080
    .dw 0x0077007D
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(122,124), (122,132), (124,134)]
    .dw 0x207799DD
    .dw 0x007C007A
    .dw 0x0084007A
    .dw 0x0086007C
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(123,146), (114,143), (114,140)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x008F0072
    .dw 0x008C0072
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(123,146), (114,140), (115,139)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x008C0072
    .dw 0x008B0073
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(123,146), (115,139), (119,140)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x008B0073
    .dw 0x008C0077
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(123,146), (119,140), (125,142)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x008C0077
    .dw 0x008E007D
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(123,146), (125,142), (134,146)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x008E007D
    .dw 0x00920086
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(123,146), (134,146), (142,150)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00920086
    .dw 0x0096008E
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(123,146), (142,150), (149,155)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x0096008E
    .dw 0x009B0095
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(123,146), (149,155), (152,160)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x009B0095
    .dw 0x00A00098
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(123,146), (152,160), (149,164)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00A00098
    .dw 0x00A40095
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(123,146), (149,164), (143,169)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00A40095
    .dw 0x00A9008F
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(123,146), (143,169), (136,172)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00A9008F
    .dw 0x00AC0088
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(123,146), (136,172), (129,173)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00AC0088
    .dw 0x00AD0081
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(123,146), (129,173), (122,172)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00AD0081
    .dw 0x00AC007A
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(123,146), (122,172), (118,168)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00AC007A
    .dw 0x00A80076
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(123,146), (118,168), (116,164)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00A80076
    .dw 0x00A40074
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(123,146), (116,164), (117,159)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00A40074
    .dw 0x009F0075
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(123,146), (117,159), (118,155)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x009F0075
    .dw 0x009B0076
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(123,146), (118,155), (118,152)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x009B0076
    .dw 0x00980076
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(123,146), (118,152), (116,147)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00980076
    .dw 0x00930074
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(123,146), (116,147), (114,143)]
    .dw 0x200000FF
    .dw 0x0092007B
    .dw 0x00930074
    .dw 0x008F0072
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 6 (rec6, 99 polys) ----
Frame6_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(139,117), (119,116), (119,106)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00740077
    .dw 0x006A0077
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(139,117), (119,106), (118,95)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x006A0077
    .dw 0x005F0076
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(139,117), (118,95), (119,87)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x005F0076
    .dw 0x00570077
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(139,117), (119,87), (121,78)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00570077
    .dw 0x004E0079
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(139,117), (121,78), (125,72)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x004E0079
    .dw 0x0048007D
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(139,117), (125,72), (132,68)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x0048007D
    .dw 0x00440084
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(139,117), (132,68), (140,66)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00440084
    .dw 0x0042008C
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(139,117), (140,66), (151,67)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x0042008C
    .dw 0x00430097
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(139,117), (151,67), (165,68)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00430097
    .dw 0x004400A5
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(139,117), (165,68), (178,72)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x004400A5
    .dw 0x004800B2
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(139,117), (178,72), (191,78)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x004800B2
    .dw 0x004E00BF
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(139,117), (191,78), (199,86)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x004E00BF
    .dw 0x005600C7
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(139,117), (199,86), (204,96)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x005600C7
    .dw 0x006000CC
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(139,117), (204,96), (207,106)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x006000CC
    .dw 0x006A00CF
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(139,117), (207,106), (208,118)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x006A00CF
    .dw 0x007600D0
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(139,117), (208,118), (207,129)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x007600D0
    .dw 0x008100CF
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(139,117), (207,129), (204,140)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x008100CF
    .dw 0x008C00CC
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(139,117), (204,140), (200,151)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x008C00CC
    .dw 0x009700C8
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(139,117), (200,151), (194,163)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x009700C8
    .dw 0x00A300C2
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(139,117), (194,163), (186,172)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00A300C2
    .dw 0x00AC00BA
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(139,117), (186,172), (178,178)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00AC00BA
    .dw 0x00B200B2
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(139,117), (178,178), (168,183)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00B200B2
    .dw 0x00B700A8
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(139,117), (168,183), (160,186)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00B700A8
    .dw 0x00BA00A0
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(139,117), (160,186), (153,188)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00BA00A0
    .dw 0x00BC0099
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(139,117), (153,188), (144,189)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00BC0099
    .dw 0x00BD0090
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(139,117), (144,189), (135,188)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00BD0090
    .dw 0x00BC0087
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(139,117), (135,188), (129,185)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00BC0087
    .dw 0x00B90081
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(139,117), (129,185), (125,181)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00B90081
    .dw 0x00B5007D
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(139,117), (125,181), (123,176)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00B5007D
    .dw 0x00B0007B
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(139,117), (123,176), (122,171)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00B0007B
    .dw 0x00AB007A
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(139,117), (122,171), (120,164)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00AB007A
    .dw 0x00A40078
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(139,117), (120,164), (119,157)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00A40078
    .dw 0x009D0077
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(139,117), (119,157), (118,148)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x009D0077
    .dw 0x00940076
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(139,117), (118,148), (117,136)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00940076
    .dw 0x00880075
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(139,117), (117,136), (118,126)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x00880075
    .dw 0x007E0076
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(139,117), (118,126), (119,116)]
    .dw 0x2099CCFF
    .dw 0x0075008B
    .dw 0x007E0076
    .dw 0x00740077
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(129,106), (122,105), (122,104)]
    .dw 0x20FFFFFF
    .dw 0x006A0081
    .dw 0x0069007A
    .dw 0x0068007A
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(129,106), (122,104), (138,107)]
    .dw 0x20FFFFFF
    .dw 0x006A0081
    .dw 0x0068007A
    .dw 0x006B008A
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(129,106), (137,107), (135,108)]
    .dw 0x20FFFFFF
    .dw 0x006A0081
    .dw 0x006B0089
    .dw 0x006C0087
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(129,106), (135,108), (132,108)]
    .dw 0x20FFFFFF
    .dw 0x006A0081
    .dw 0x006C0087
    .dw 0x006C0084
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(129,106), (132,108), (128,108)]
    .dw 0x20FFFFFF
    .dw 0x006A0081
    .dw 0x006C0084
    .dw 0x006C0080
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(129,106), (128,108), (125,107)]
    .dw 0x20FFFFFF
    .dw 0x006A0081
    .dw 0x006C0080
    .dw 0x006B007D
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(129,106), (125,107), (123,106)]
    .dw 0x20FFFFFF
    .dw 0x006A0081
    .dw 0x006B007D
    .dw 0x006A007B
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(129,106), (123,106), (122,105)]
    .dw 0x20FFFFFF
    .dw 0x006A0081
    .dw 0x006A007B
    .dw 0x0069007A
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(169,112), (160,111), (181,112)]
    .dw 0x20FFFFFF
    .dw 0x007000A9
    .dw 0x006F00A0
    .dw 0x007000B5
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(169,112), (181,112), (179,113)]
    .dw 0x20FFFFFF
    .dw 0x007000A9
    .dw 0x007000B5
    .dw 0x007100B3
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(169,112), (179,113), (177,113)]
    .dw 0x20FFFFFF
    .dw 0x007000A9
    .dw 0x007100B3
    .dw 0x007100B1
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(169,112), (177,113), (174,114)]
    .dw 0x20FFFFFF
    .dw 0x007000A9
    .dw 0x007100B1
    .dw 0x007200AE
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(169,112), (174,114), (170,114)]
    .dw 0x20FFFFFF
    .dw 0x007000A9
    .dw 0x007200AE
    .dw 0x007200AA
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(169,112), (170,114), (166,113)]
    .dw 0x20FFFFFF
    .dw 0x007000A9
    .dw 0x007200AA
    .dw 0x007100A6
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(169,112), (166,113), (163,112)]
    .dw 0x20FFFFFF
    .dw 0x007000A9
    .dw 0x007100A6
    .dw 0x007000A3
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(169,112), (163,112), (159,111)]
    .dw 0x20FFFFFF
    .dw 0x007000A9
    .dw 0x007000A3
    .dw 0x006F009F
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(124,87), (119,85), (122,83)]
    .dw 0x20403020
    .dw 0x0057007C
    .dw 0x00550077
    .dw 0x0053007A
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(124,87), (122,83), (128,83)]
    .dw 0x20403020
    .dw 0x0057007C
    .dw 0x0053007A
    .dw 0x00530080
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(124,87), (128,83), (136,86)]
    .dw 0x20403020
    .dw 0x0057007C
    .dw 0x00530080
    .dw 0x00560088
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(124,87), (136,86), (128,87)]
    .dw 0x20403020
    .dw 0x0057007C
    .dw 0x00560088
    .dw 0x00570080
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(124,87), (128,87), (137,92)]
    .dw 0x20403020
    .dw 0x0057007C
    .dw 0x00570080
    .dw 0x005C0089
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(124,87), (137,92), (118,92)]
    .dw 0x20403020
    .dw 0x0057007C
    .dw 0x005C0089
    .dw 0x005C0076
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(124,87), (118,92), (117,89)]
    .dw 0x20403020
    .dw 0x0057007C
    .dw 0x005C0076
    .dw 0x00590075
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(124,87), (117,89), (119,88)]
    .dw 0x20403020
    .dw 0x0057007C
    .dw 0x00590075
    .dw 0x00580077
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(124,87), (123,87), (119,85)]
    .dw 0x20403020
    .dw 0x0057007C
    .dw 0x0057007B
    .dw 0x00550077
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(177,91), (170,90), (159,87)]
    .dw 0x20403020
    .dw 0x005B00B1
    .dw 0x005A00AA
    .dw 0x0057009F
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(177,91), (159,87), (171,86)]
    .dw 0x20403020
    .dw 0x005B00B1
    .dw 0x0057009F
    .dw 0x005600AB
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(177,91), (171,86), (182,87)]
    .dw 0x20403020
    .dw 0x005B00B1
    .dw 0x005600AB
    .dw 0x005700B6
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(177,91), (182,87), (190,91)]
    .dw 0x20403020
    .dw 0x005B00B1
    .dw 0x005700B6
    .dw 0x005B00BE
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(177,91), (179,91), (186,94)]
    .dw 0x20403020
    .dw 0x005B00B1
    .dw 0x005B00B3
    .dw 0x005E00BA
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(177,91), (186,94), (194,97)]
    .dw 0x20403020
    .dw 0x005B00B1
    .dw 0x005E00BA
    .dw 0x006100C2
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(177,91), (194,97), (191,99)]
    .dw 0x20403020
    .dw 0x005B00B1
    .dw 0x006100C2
    .dw 0x006300BF
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(177,91), (191,99), (157,94)]
    .dw 0x20403020
    .dw 0x005B00B1
    .dw 0x006300BF
    .dw 0x005E009D
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(177,91), (157,94), (170,90)]
    .dw 0x20403020
    .dw 0x005B00B1
    .dw 0x005E009D
    .dw 0x005A00AA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(135,127), (134,132), (137,137)]
    .dw 0x207799DD
    .dw 0x007F0087
    .dw 0x00840086
    .dw 0x00890089
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(135,127), (137,137), (127,133)]
    .dw 0x207799DD
    .dw 0x007F0087
    .dw 0x00890089
    .dw 0x0085007F
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(135,127), (127,133), (153,138)]
    .dw 0x207799DD
    .dw 0x007F0087
    .dw 0x0085007F
    .dw 0x008A0099
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(135,127), (153,138), (145,102)]
    .dw 0x207799DD
    .dw 0x007F0087
    .dw 0x008A0099
    .dw 0x00660091
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(135,127), (145,102), (143,108)]
    .dw 0x207799DD
    .dw 0x007F0087
    .dw 0x00660091
    .dw 0x006C008F
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(135,127), (143,108), (141,113)]
    .dw 0x207799DD
    .dw 0x007F0087
    .dw 0x006C008F
    .dw 0x0071008D
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(135,127), (141,113), (139,117)]
    .dw 0x207799DD
    .dw 0x007F0087
    .dw 0x0071008D
    .dw 0x0075008B
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(135,127), (139,117), (137,121)]
    .dw 0x207799DD
    .dw 0x007F0087
    .dw 0x0075008B
    .dw 0x00790089
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(135,127), (135,135), (136,136)]
    .dw 0x207799DD
    .dw 0x007F0087
    .dw 0x00870087
    .dw 0x00880088
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(133,148), (122,145), (122,143)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x0091007A
    .dw 0x008F007A
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(133,148), (122,143), (125,142)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x008F007A
    .dw 0x008E007D
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(133,148), (125,142), (129,144)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x008E007D
    .dw 0x00900081
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(133,148), (129,144), (137,144)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x00900081
    .dw 0x00900089
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(133,148), (137,144), (147,148)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x00900089
    .dw 0x00940093
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(133,148), (147,148), (154,152)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x00940093
    .dw 0x0098009A
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(133,148), (154,152), (161,156)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x0098009A
    .dw 0x009C00A1
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(133,148), (161,156), (165,160)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x009C00A1
    .dw 0x00A000A5
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(133,148), (165,160), (162,165)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x00A000A5
    .dw 0x00A500A2
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(133,148), (162,165), (157,170)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x00A500A2
    .dw 0x00AA009D
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(133,148), (157,170), (150,174)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x00AA009D
    .dw 0x00AE0096
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(133,148), (150,174), (142,176)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x00AE0096
    .dw 0x00B0008E
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(133,148), (142,176), (134,175)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x00B0008E
    .dw 0x00AF0086
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(133,148), (134,175), (128,172)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x00AF0086
    .dw 0x00AC0080
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(133,148), (128,172), (126,167)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x00AC0080
    .dw 0x00A7007E
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(133,148), (126,167), (125,161)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x00A7007E
    .dw 0x00A1007D
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(133,148), (125,161), (125,157)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x00A1007D
    .dw 0x009D007D
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(133,148), (125,157), (125,153)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x009D007D
    .dw 0x0099007D
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(133,148), (125,153), (123,149)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x0099007D
    .dw 0x0095007B
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(133,148), (123,149), (122,145)]
    .dw 0x200000FF
    .dw 0x00940085
    .dw 0x0095007B
    .dw 0x0091007A
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 7 (rec7, 100 polys) ----
Frame7_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(148,118), (120,108), (120,97)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x006C0078
    .dw 0x00610078
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(148,118), (120,97), (121,88)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00610078
    .dw 0x00580079
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(148,118), (121,88), (124,80)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00580079
    .dw 0x0050007C
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(148,118), (124,80), (128,73)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x0050007C
    .dw 0x00490080
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(148,118), (128,73), (136,69)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00490080
    .dw 0x00450088
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(148,118), (136,69), (145,67)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00450088
    .dw 0x00430091
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(148,118), (145,67), (157,67)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00430091
    .dw 0x0043009D
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(148,118), (157,67), (171,69)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x0043009D
    .dw 0x004500AB
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(148,118), (171,69), (183,72)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x004500AB
    .dw 0x004800B7
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(148,118), (183,72), (195,77)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x004800B7
    .dw 0x004D00C3
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(148,118), (195,77), (203,85)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x004D00C3
    .dw 0x005500CB
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(148,118), (203,85), (208,95)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x005500CB
    .dw 0x005F00D0
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(148,118), (208,95), (211,104)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x005F00D0
    .dw 0x006800D3
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(148,118), (211,104), (212,116)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x006800D3
    .dw 0x007400D4
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(148,118), (212,116), (212,127)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x007400D4
    .dw 0x007F00D4
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(148,118), (212,127), (210,138)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x007F00D4
    .dw 0x008A00D2
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(148,118), (210,138), (207,150)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x008A00D2
    .dw 0x009600CF
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(148,118), (207,150), (201,162)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x009600CF
    .dw 0x00A200C9
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(148,118), (201,162), (194,171)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00A200C9
    .dw 0x00AB00C2
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(148,118), (194,171), (187,178)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00AB00C2
    .dw 0x00B200BB
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(148,118), (187,178), (178,184)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00B200BB
    .dw 0x00B800B2
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(148,118), (178,184), (171,188)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00B800B2
    .dw 0x00BC00AB
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(148,118), (171,188), (164,191)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00BC00AB
    .dw 0x00BF00A4
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(148,118), (164,191), (156,192)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00BF00A4
    .dw 0x00C0009C
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(148,118), (156,192), (146,192)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00C0009C
    .dw 0x00C00092
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(148,118), (146,192), (139,189)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00C00092
    .dw 0x00BD008B
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(148,118), (139,189), (134,185)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00BD008B
    .dw 0x00B90086
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(148,118), (134,185), (131,180)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00B90086
    .dw 0x00B40083
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(148,118), (131,180), (128,175)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00B40083
    .dw 0x00AF0080
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(148,118), (128,175), (125,168)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00AF0080
    .dw 0x00A8007D
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(148,118), (125,168), (123,160)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00A8007D
    .dw 0x00A0007B
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(148,118), (123,160), (121,151)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00A0007B
    .dw 0x00970079
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(148,118), (121,151), (119,139)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00970079
    .dw 0x008B0077
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(148,118), (119,139), (119,128)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x008B0077
    .dw 0x00800077
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(148,118), (119,128), (120,118)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00800077
    .dw 0x00760078
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(148,118), (120,118), (120,108)]
    .dw 0x2099CCFF
    .dw 0x00760094
    .dw 0x00760078
    .dw 0x006C0078
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(134,108), (128,107), (127,106)]
    .dw 0x20FFFFFF
    .dw 0x006C0086
    .dw 0x006B0080
    .dw 0x006A007F
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(134,108), (127,106), (144,109)]
    .dw 0x20FFFFFF
    .dw 0x006C0086
    .dw 0x006A007F
    .dw 0x006D0090
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(134,108), (143,109), (141,109)]
    .dw 0x20FFFFFF
    .dw 0x006C0086
    .dw 0x006D008F
    .dw 0x006D008D
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(134,108), (141,109), (137,109)]
    .dw 0x20FFFFFF
    .dw 0x006C0086
    .dw 0x006D008D
    .dw 0x006D0089
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(134,108), (137,109), (134,109)]
    .dw 0x20FFFFFF
    .dw 0x006C0086
    .dw 0x006D0089
    .dw 0x006D0086
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(134,108), (134,109), (131,109)]
    .dw 0x20FFFFFF
    .dw 0x006C0086
    .dw 0x006D0086
    .dw 0x006D0083
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(134,108), (131,109), (129,108)]
    .dw 0x20FFFFFF
    .dw 0x006C0086
    .dw 0x006D0083
    .dw 0x006C0081
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(134,108), (129,108), (128,107)]
    .dw 0x20FFFFFF
    .dw 0x006C0086
    .dw 0x006C0081
    .dw 0x006B0080
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(177,113), (168,112), (166,111)]
    .dw 0x20FFFFFF
    .dw 0x007100B1
    .dw 0x007000A8
    .dw 0x006F00A6
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(177,113), (166,111), (189,112)]
    .dw 0x20FFFFFF
    .dw 0x007100B1
    .dw 0x006F00A6
    .dw 0x007000BD
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(177,113), (189,112), (187,113)]
    .dw 0x20FFFFFF
    .dw 0x007100B1
    .dw 0x007000BD
    .dw 0x007100BB
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(177,113), (187,113), (185,114)]
    .dw 0x20FFFFFF
    .dw 0x007100B1
    .dw 0x007100BB
    .dw 0x007200B9
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(177,113), (185,114), (182,114)]
    .dw 0x20FFFFFF
    .dw 0x007100B1
    .dw 0x007200B9
    .dw 0x007200B6
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(177,113), (182,114), (178,114)]
    .dw 0x20FFFFFF
    .dw 0x007100B1
    .dw 0x007200B6
    .dw 0x007200B2
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(177,113), (178,114), (174,114)]
    .dw 0x20FFFFFF
    .dw 0x007100B1
    .dw 0x007200B2
    .dw 0x007200AE
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(177,113), (174,114), (170,113)]
    .dw 0x20FFFFFF
    .dw 0x007100B1
    .dw 0x007200AE
    .dw 0x007100AA
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(177,113), (170,113), (168,112)]
    .dw 0x20FFFFFF
    .dw 0x007100B1
    .dw 0x007100AA
    .dw 0x007000A8
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(130,88), (123,86), (127,84)]
    .dw 0x20403020
    .dw 0x00580082
    .dw 0x0056007B
    .dw 0x0054007F
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(130,88), (127,84), (134,85)]
    .dw 0x20403020
    .dw 0x00580082
    .dw 0x0054007F
    .dw 0x00550086
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(130,88), (134,85), (143,87)]
    .dw 0x20403020
    .dw 0x00580082
    .dw 0x00550086
    .dw 0x0057008F
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(130,88), (143,87), (134,89)]
    .dw 0x20403020
    .dw 0x00580082
    .dw 0x0057008F
    .dw 0x00590086
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(130,88), (134,89), (144,93)]
    .dw 0x20403020
    .dw 0x00580082
    .dw 0x00590086
    .dw 0x005D0090
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(130,88), (144,93), (122,93)]
    .dw 0x20403020
    .dw 0x00580082
    .dw 0x005D0090
    .dw 0x005D007A
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(130,88), (122,93), (121,91)]
    .dw 0x20403020
    .dw 0x00580082
    .dw 0x005D007A
    .dw 0x005B0079
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(130,88), (124,90), (128,88)]
    .dw 0x20403020
    .dw 0x00580082
    .dw 0x005A007C
    .dw 0x00580080
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(130,88), (128,88), (123,86)]
    .dw 0x20403020
    .dw 0x00580082
    .dw 0x00580080
    .dw 0x0056007B
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(185,91), (166,87), (179,87)]
    .dw 0x20403020
    .dw 0x005B00B9
    .dw 0x005700A6
    .dw 0x005700B3
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(185,91), (179,87), (189,87)]
    .dw 0x20403020
    .dw 0x005B00B9
    .dw 0x005700B3
    .dw 0x005700BD
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(185,91), (189,87), (197,91)]
    .dw 0x20403020
    .dw 0x005B00B9
    .dw 0x005700BD
    .dw 0x005B00C5
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(185,91), (187,91), (194,94)]
    .dw 0x20403020
    .dw 0x005B00B9
    .dw 0x005B00BB
    .dw 0x005E00C2
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(185,91), (194,94), (201,97)]
    .dw 0x20403020
    .dw 0x005B00B9
    .dw 0x005E00C2
    .dw 0x006100C9
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(185,91), (201,97), (198,98)]
    .dw 0x20403020
    .dw 0x005B00B9
    .dw 0x006100C9
    .dw 0x006200C6
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(185,91), (198,98), (165,94)]
    .dw 0x20403020
    .dw 0x005B00B9
    .dw 0x006200C6
    .dw 0x005E00A5
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(185,91), (165,94), (178,91)]
    .dw 0x20403020
    .dw 0x005B00B9
    .dw 0x005E00A5
    .dw 0x005B00B2
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(185,91), (178,91), (166,87)]
    .dw 0x20403020
    .dw 0x005B00B9
    .dw 0x005B00B2
    .dw 0x005700A6
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(145,129), (145,134), (147,139)]
    .dw 0x207799DD
    .dw 0x00810091
    .dw 0x00860091
    .dw 0x008B0093
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(145,129), (147,139), (136,135)]
    .dw 0x207799DD
    .dw 0x00810091
    .dw 0x008B0093
    .dw 0x00870088
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(145,129), (136,135), (163,139)]
    .dw 0x207799DD
    .dw 0x00810091
    .dw 0x00870088
    .dw 0x008B00A3
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(145,129), (163,139), (153,103)]
    .dw 0x207799DD
    .dw 0x00810091
    .dw 0x008B00A3
    .dw 0x00670099
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(145,129), (153,103), (151,109)]
    .dw 0x207799DD
    .dw 0x00810091
    .dw 0x00670099
    .dw 0x006D0097
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(145,129), (151,109), (150,114)]
    .dw 0x207799DD
    .dw 0x00810091
    .dw 0x006D0097
    .dw 0x00720096
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(145,129), (150,114), (148,119)]
    .dw 0x207799DD
    .dw 0x00810091
    .dw 0x00720096
    .dw 0x00770094
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(145,129), (148,119), (146,123)]
    .dw 0x207799DD
    .dw 0x00810091
    .dw 0x00770094
    .dw 0x007B0092
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(145,129), (145,137), (146,138)]
    .dw 0x207799DD
    .dw 0x00810091
    .dw 0x00890091
    .dw 0x008A0092
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(145,150), (132,148), (133,146)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x00940084
    .dw 0x00920085
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(145,150), (133,146), (137,145)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x00920085
    .dw 0x00910089
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(145,150), (137,145), (143,147)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x00910089
    .dw 0x0093008F
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(145,150), (143,147), (151,147)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x0093008F
    .dw 0x00930097
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(145,150), (151,147), (160,150)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x00930097
    .dw 0x009600A0
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(145,150), (160,150), (166,153)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x009600A0
    .dw 0x009900A6
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(145,150), (166,153), (171,156)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x009900A6
    .dw 0x009C00AB
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(145,150), (171,156), (174,161)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x009C00AB
    .dw 0x00A100AE
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(145,150), (174,161), (172,165)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x00A100AE
    .dw 0x00A500AC
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(145,150), (172,165), (168,170)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x00A500AC
    .dw 0x00AA00A8
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(145,150), (168,170), (162,175)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x00AA00A8
    .dw 0x00AF00A2
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(145,150), (162,175), (154,177)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x00AF00A2
    .dw 0x00B1009A
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(145,150), (154,177), (146,177)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x00B1009A
    .dw 0x00B10092
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(145,150), (146,177), (140,174)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x00B10092
    .dw 0x00AE008C
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(145,150), (140,174), (136,169)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x00AE008C
    .dw 0x00A90088
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(145,150), (136,169), (134,164)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x00A90088
    .dw 0x00A40086
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(145,150), (134,164), (133,159)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x00A40086
    .dw 0x009F0085
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(145,150), (133,159), (132,155)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x009F0085
    .dw 0x009B0084
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(145,150), (132,155), (131,151)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x009B0084
    .dw 0x00970083
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(145,150), (131,151), (132,148)]
    .dw 0x200000FF
    .dw 0x00960091
    .dw 0x00970083
    .dw 0x00940084
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 8 (rec8, 98 polys) ----
Frame8_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(159,120), (119,110), (120,99)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x006E0077
    .dw 0x00630078
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(159,120), (120,99), (122,90)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00630078
    .dw 0x005A007A
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(159,120), (122,90), (125,81)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x005A007A
    .dw 0x0051007D
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(159,120), (125,81), (131,74)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x0051007D
    .dw 0x004A0083
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(159,120), (131,74), (140,70)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x004A0083
    .dw 0x0046008C
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(159,120), (140,70), (150,69)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x0046008C
    .dw 0x00450096
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(159,120), (150,69), (163,69)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00450096
    .dw 0x004500A3
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(159,120), (163,69), (177,70)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x004500A3
    .dw 0x004600B1
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(159,120), (177,70), (189,72)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x004600B1
    .dw 0x004800BD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(159,120), (189,72), (200,78)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x004800BD
    .dw 0x004E00C8
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(159,120), (200,78), (206,85)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x004E00C8
    .dw 0x005500CE
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(159,120), (206,85), (210,94)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x005500CE
    .dw 0x005E00D2
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(159,120), (210,94), (212,104)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x005E00D2
    .dw 0x006800D4
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(159,120), (212,104), (213,115)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x006800D4
    .dw 0x007300D5
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(159,120), (213,115), (212,126)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x007300D5
    .dw 0x007E00D4
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(159,120), (212,126), (211,136)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x007E00D4
    .dw 0x008800D3
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(159,120), (211,136), (208,148)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x008800D3
    .dw 0x009400D0
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(159,120), (208,148), (204,160)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x009400D0
    .dw 0x00A000CC
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(159,120), (204,160), (198,169)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00A000CC
    .dw 0x00A900C6
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(159,120), (198,169), (192,176)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00A900C6
    .dw 0x00B000C0
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(159,120), (192,176), (186,183)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00B000C0
    .dw 0x00B700BA
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(159,120), (186,183), (180,187)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00B700BA
    .dw 0x00BB00B4
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(159,120), (180,187), (174,191)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00BB00B4
    .dw 0x00BF00AE
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(159,120), (174,191), (166,194)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00BF00AE
    .dw 0x00C200A6
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(159,120), (166,194), (157,194)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00C200A6
    .dw 0x00C2009D
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(159,120), (157,194), (148,192)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00C2009D
    .dw 0x00C00094
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(159,120), (148,192), (142,188)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00C00094
    .dw 0x00BC008E
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(159,120), (142,188), (138,183)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00BC008E
    .dw 0x00B7008A
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(159,120), (138,183), (134,178)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00B7008A
    .dw 0x00B20086
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(159,120), (134,178), (129,171)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00B20086
    .dw 0x00AB0081
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(159,120), (129,171), (126,164)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00AB0081
    .dw 0x00A4007E
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(159,120), (126,164), (122,154)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00A4007E
    .dw 0x009A007A
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(159,120), (122,154), (120,142)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x009A007A
    .dw 0x008E0078
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(159,120), (120,142), (119,131)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x008E0078
    .dw 0x00830077
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(159,120), (119,131), (119,120)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00830077
    .dw 0x00780077
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(159,120), (119,120), (119,110)]
    .dw 0x2099CCFF
    .dw 0x0078009F
    .dw 0x00780077
    .dw 0x006E0077
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(140,110), (131,108), (150,111)]
    .dw 0x20FFFFFF
    .dw 0x006E008C
    .dw 0x006C0083
    .dw 0x006F0096
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(140,110), (149,111), (147,111)]
    .dw 0x20FFFFFF
    .dw 0x006E008C
    .dw 0x006F0095
    .dw 0x006F0093
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(140,110), (147,111), (143,112)]
    .dw 0x20FFFFFF
    .dw 0x006E008C
    .dw 0x006F0093
    .dw 0x0070008F
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(140,110), (143,112), (140,112)]
    .dw 0x20FFFFFF
    .dw 0x006E008C
    .dw 0x0070008F
    .dw 0x0070008C
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(140,110), (140,112), (136,111)]
    .dw 0x20FFFFFF
    .dw 0x006E008C
    .dw 0x0070008C
    .dw 0x006F0088
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(140,110), (136,111), (132,110)]
    .dw 0x20FFFFFF
    .dw 0x006E008C
    .dw 0x006F0088
    .dw 0x006E0084
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(140,110), (134,110), (131,108)]
    .dw 0x20FFFFFF
    .dw 0x006E008C
    .dw 0x006E0086
    .dw 0x006C0083
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (174,112), (195,112)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007000AE
    .dw 0x007000C3
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (195,112), (193,113)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007000C3
    .dw 0x007100C1
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (193,113), (192,114)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007100C1
    .dw 0x007200C0
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (192,114), (189,114)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007200C0
    .dw 0x007200BD
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (189,114), (185,115)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007200BD
    .dw 0x007300B9
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (185,115), (180,114)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007300B9
    .dw 0x007200B4
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (180,114), (176,113)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007200B4
    .dw 0x007100B0
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (176,113), (173,112)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007100B0
    .dw 0x007000AD
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(135,90), (127,88), (132,86)]
    .dw 0x20403020
    .dw 0x005A0087
    .dw 0x0058007F
    .dw 0x00560084
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(135,90), (132,86), (140,86)]
    .dw 0x20403020
    .dw 0x005A0087
    .dw 0x00560084
    .dw 0x0056008C
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(135,90), (140,86), (150,88)]
    .dw 0x20403020
    .dw 0x005A0087
    .dw 0x0056008C
    .dw 0x00580096
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(135,90), (150,88), (141,90)]
    .dw 0x20403020
    .dw 0x005A0087
    .dw 0x00580096
    .dw 0x005A008D
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(135,90), (141,90), (151,95)]
    .dw 0x20403020
    .dw 0x005A0087
    .dw 0x005A008D
    .dw 0x005F0097
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(135,90), (151,95), (125,95)]
    .dw 0x20403020
    .dw 0x005A0087
    .dw 0x005F0097
    .dw 0x005F007D
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(135,90), (125,95), (128,92)]
    .dw 0x20403020
    .dw 0x005A0087
    .dw 0x005F007D
    .dw 0x005C0080
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(135,90), (124,93), (133,90)]
    .dw 0x20403020
    .dw 0x005A0087
    .dw 0x005D007C
    .dw 0x005A0085
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(135,90), (133,90), (127,88)]
    .dw 0x20403020
    .dw 0x005A0087
    .dw 0x005A0085
    .dw 0x0058007F
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(192,92), (186,91), (175,88)]
    .dw 0x20403020
    .dw 0x005C00C0
    .dw 0x005B00BA
    .dw 0x005800AF
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(192,92), (175,88), (187,87)]
    .dw 0x20403020
    .dw 0x005C00C0
    .dw 0x005800AF
    .dw 0x005700BB
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(192,92), (187,87), (197,88)]
    .dw 0x20403020
    .dw 0x005C00C0
    .dw 0x005700BB
    .dw 0x005800C5
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(192,92), (197,88), (203,91)]
    .dw 0x20403020
    .dw 0x005C00C0
    .dw 0x005800C5
    .dw 0x005B00CB
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(192,92), (203,91), (195,92)]
    .dw 0x20403020
    .dw 0x005C00C0
    .dw 0x005B00CB
    .dw 0x005C00C3
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(192,92), (195,92), (200,94)]
    .dw 0x20403020
    .dw 0x005C00C0
    .dw 0x005C00C3
    .dw 0x005E00C8
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(192,92), (200,94), (205,96)]
    .dw 0x20403020
    .dw 0x005C00C0
    .dw 0x005E00C8
    .dw 0x006000CD
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(192,92), (205,96), (203,98)]
    .dw 0x20403020
    .dw 0x005C00C0
    .dw 0x006000CD
    .dw 0x006200CB
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(192,92), (203,98), (173,95)]
    .dw 0x20403020
    .dw 0x005C00C0
    .dw 0x006200CB
    .dw 0x005F00AD
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(192,92), (173,95), (186,91)]
    .dw 0x20403020
    .dw 0x005C00C0
    .dw 0x005F00AD
    .dw 0x005B00BA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(158,131), (157,136), (158,141)]
    .dw 0x207799DD
    .dw 0x0083009E
    .dw 0x0088009D
    .dw 0x008D009E
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(158,131), (158,141), (145,138)]
    .dw 0x207799DD
    .dw 0x0083009E
    .dw 0x008D009E
    .dw 0x008A0091
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(158,131), (145,138), (173,140)]
    .dw 0x207799DD
    .dw 0x0083009E
    .dw 0x008A0091
    .dw 0x008C00AD
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(158,131), (173,140), (161,105)]
    .dw 0x207799DD
    .dw 0x0083009E
    .dw 0x008C00AD
    .dw 0x006900A1
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(158,131), (161,105), (160,111)]
    .dw 0x207799DD
    .dw 0x0083009E
    .dw 0x006900A1
    .dw 0x006F00A0
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(158,131), (160,111), (160,116)]
    .dw 0x207799DD
    .dw 0x0083009E
    .dw 0x006F00A0
    .dw 0x007400A0
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(158,131), (160,116), (159,120)]
    .dw 0x207799DD
    .dw 0x0083009E
    .dw 0x007400A0
    .dw 0x0078009F
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(158,131), (159,120), (158,125)]
    .dw 0x207799DD
    .dw 0x0083009E
    .dw 0x0078009F
    .dw 0x007D009E
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(160,153), (142,150), (146,149)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x0096008E
    .dw 0x00950092
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(160,153), (146,149), (153,148)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x00950092
    .dw 0x00940099
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(160,153), (153,148), (160,149)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x00940099
    .dw 0x009500A0
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(160,153), (160,149), (167,149)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x009500A0
    .dw 0x009500A7
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(160,153), (167,149), (174,152)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x009500A7
    .dw 0x009800AE
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(160,153), (174,152), (178,154)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x009800AE
    .dw 0x009A00B2
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(160,153), (178,154), (181,157)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x009A00B2
    .dw 0x009D00B5
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(160,153), (181,157), (182,160)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x009D00B5
    .dw 0x00A000B6
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(160,153), (182,160), (180,165)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x00A000B6
    .dw 0x00A500B4
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(160,153), (180,165), (177,169)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x00A500B4
    .dw 0x00A900B1
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(160,153), (177,169), (172,174)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x00A900B1
    .dw 0x00AE00AC
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(160,153), (172,174), (166,177)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x00AE00AC
    .dw 0x00B100A6
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(160,153), (166,177), (158,177)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x00B100A6
    .dw 0x00B1009E
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(160,153), (158,177), (151,175)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x00B1009E
    .dw 0x00AF0097
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(160,153), (151,175), (145,171)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x00AF0097
    .dw 0x00AB0091
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(160,153), (145,171), (141,166)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x00AB0091
    .dw 0x00A6008D
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(160,153), (141,166), (139,161)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x00A6008D
    .dw 0x00A1008B
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(160,153), (139,161), (138,156)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x00A1008B
    .dw 0x009C008A
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(160,153), (138,156), (139,153)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x009C008A
    .dw 0x0099008B
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(160,153), (139,153), (142,150)]
    .dw 0x200000FF
    .dw 0x009900A0
    .dw 0x0099008B
    .dw 0x0096008E
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 9 (rec9, 97 polys) ----
Frame9_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(158,120), (119,111), (119,100)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x006F0077
    .dw 0x00640077
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(158,120), (119,100), (121,91)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00640077
    .dw 0x005B0079
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(158,120), (121,91), (125,82)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x005B0079
    .dw 0x0052007D
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(158,120), (125,82), (130,76)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x0052007D
    .dw 0x004C0082
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(158,120), (130,76), (139,71)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x004C0082
    .dw 0x0047008B
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(158,120), (139,71), (149,70)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x0047008B
    .dw 0x00460095
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(158,120), (149,70), (162,70)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00460095
    .dw 0x004600A2
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(158,120), (162,70), (176,71)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x004600A2
    .dw 0x004700B0
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(158,120), (176,71), (188,73)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x004700B0
    .dw 0x004900BC
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(158,120), (188,73), (199,79)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x004900BC
    .dw 0x004F00C7
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(158,120), (199,79), (206,86)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x004F00C7
    .dw 0x005600CE
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(158,120), (206,86), (210,95)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x005600CE
    .dw 0x005F00D2
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(158,120), (210,95), (212,105)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x005F00D2
    .dw 0x006900D4
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(158,120), (212,105), (213,116)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x006900D4
    .dw 0x007400D5
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(158,120), (213,116), (212,127)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x007400D5
    .dw 0x007F00D4
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(158,120), (212,127), (210,137)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x007F00D4
    .dw 0x008900D2
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(158,120), (210,137), (208,148)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x008900D2
    .dw 0x009400D0
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(158,120), (208,148), (203,160)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x009400D0
    .dw 0x00A000CB
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(158,120), (203,160), (198,170)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00A000CB
    .dw 0x00AA00C6
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(158,120), (198,170), (192,177)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00AA00C6
    .dw 0x00B100C0
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(158,120), (192,177), (185,183)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00B100C0
    .dw 0x00B700B9
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(158,120), (185,183), (180,188)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00B700B9
    .dw 0x00BC00B4
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(158,120), (180,188), (174,192)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00BC00B4
    .dw 0x00C000AE
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(158,120), (174,192), (166,195)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00C000AE
    .dw 0x00C300A6
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(158,120), (166,195), (157,195)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00C300A6
    .dw 0x00C3009D
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(158,120), (157,195), (148,193)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00C3009D
    .dw 0x00C10094
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(158,120), (148,193), (142,189)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00C10094
    .dw 0x00BD008E
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(158,120), (142,189), (138,184)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00BD008E
    .dw 0x00B8008A
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(158,120), (138,184), (134,179)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00B8008A
    .dw 0x00B30086
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(158,120), (134,179), (130,172)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00B30086
    .dw 0x00AC0082
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(158,120), (130,172), (126,164)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00AC0082
    .dw 0x00A4007E
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(158,120), (126,164), (123,154)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00A4007E
    .dw 0x009A007B
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(158,120), (123,154), (120,142)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x009A007B
    .dw 0x008E0078
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(158,120), (120,142), (119,132)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x008E0078
    .dw 0x00840077
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(158,120), (119,132), (119,121)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00840077
    .dw 0x00790077
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(158,120), (119,121), (119,111)]
    .dw 0x2099CCFF
    .dw 0x0078009E
    .dw 0x00790077
    .dw 0x006F0077
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(140,110), (149,111), (147,111)]
    .dw 0x20FFFFFF
    .dw 0x006E008C
    .dw 0x006F0095
    .dw 0x006F0093
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(140,110), (147,111), (143,112)]
    .dw 0x20FFFFFF
    .dw 0x006E008C
    .dw 0x006F0093
    .dw 0x0070008F
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(140,110), (143,112), (140,112)]
    .dw 0x20FFFFFF
    .dw 0x006E008C
    .dw 0x0070008F
    .dw 0x0070008C
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(140,110), (140,112), (136,111)]
    .dw 0x20FFFFFF
    .dw 0x006E008C
    .dw 0x0070008C
    .dw 0x006F0088
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(140,110), (136,111), (132,110)]
    .dw 0x20FFFFFF
    .dw 0x006E008C
    .dw 0x006F0088
    .dw 0x006E0084
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(140,110), (134,110), (131,109)]
    .dw 0x20FFFFFF
    .dw 0x006E008C
    .dw 0x006E0086
    .dw 0x006D0083
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (174,112), (195,112)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007000AE
    .dw 0x007000C3
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (195,112), (193,113)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007000C3
    .dw 0x007100C1
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (193,113), (191,114)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007100C1
    .dw 0x007200BF
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (191,114), (189,114)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007200BF
    .dw 0x007200BD
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (189,114), (185,115)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007200BD
    .dw 0x007300B9
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (185,115), (180,114)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007300B9
    .dw 0x007200B4
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (180,114), (177,113)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007200B4
    .dw 0x007100B1
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(184,113), (177,113), (173,112)]
    .dw 0x20FFFFFF
    .dw 0x007100B8
    .dw 0x007100B1
    .dw 0x007000AD
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(134,90), (126,88), (131,86)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x0058007E
    .dw 0x00560083
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(134,90), (131,86), (139,86)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x00560083
    .dw 0x0056008B
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(134,90), (139,86), (149,88)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x0056008B
    .dw 0x00580095
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(134,90), (149,88), (140,90)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x00580095
    .dw 0x005A008C
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(134,90), (140,90), (151,95)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x005A008C
    .dw 0x005F0097
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(134,90), (151,95), (125,95)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x005F0097
    .dw 0x005F007D
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(134,90), (125,95), (128,92)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x005F007D
    .dw 0x005C0080
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(134,90), (128,92), (124,93)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x005C0080
    .dw 0x005D007C
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(134,90), (124,93), (132,90)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x005D007C
    .dw 0x005A0084
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(134,90), (132,90), (126,88)]
    .dw 0x20403020
    .dw 0x005A0086
    .dw 0x005A0084
    .dw 0x0058007E
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(191,92), (185,91), (174,88)]
    .dw 0x20403020
    .dw 0x005C00BF
    .dw 0x005B00B9
    .dw 0x005800AE
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(191,92), (174,88), (186,87)]
    .dw 0x20403020
    .dw 0x005C00BF
    .dw 0x005800AE
    .dw 0x005700BA
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(191,92), (186,87), (196,88)]
    .dw 0x20403020
    .dw 0x005C00BF
    .dw 0x005700BA
    .dw 0x005800C4
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(191,92), (196,88), (202,91)]
    .dw 0x20403020
    .dw 0x005C00BF
    .dw 0x005800C4
    .dw 0x005B00CA
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(191,92), (202,91), (194,92)]
    .dw 0x20403020
    .dw 0x005C00BF
    .dw 0x005B00CA
    .dw 0x005C00C2
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(191,92), (194,92), (200,94)]
    .dw 0x20403020
    .dw 0x005C00BF
    .dw 0x005C00C2
    .dw 0x005E00C8
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(191,92), (200,94), (205,96)]
    .dw 0x20403020
    .dw 0x005C00BF
    .dw 0x005E00C8
    .dw 0x006000CD
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(191,92), (205,96), (203,98)]
    .dw 0x20403020
    .dw 0x005C00BF
    .dw 0x006000CD
    .dw 0x006200CB
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(191,92), (203,98), (172,95)]
    .dw 0x20403020
    .dw 0x005C00BF
    .dw 0x006200CB
    .dw 0x005F00AC
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(191,92), (172,95), (185,91)]
    .dw 0x20403020
    .dw 0x005C00BF
    .dw 0x005F00AC
    .dw 0x005B00B9
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(157,131), (157,141), (145,138)]
    .dw 0x207799DD
    .dw 0x0083009D
    .dw 0x008D009D
    .dw 0x008A0091
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(157,131), (145,138), (172,140)]
    .dw 0x207799DD
    .dw 0x0083009D
    .dw 0x008A0091
    .dw 0x008C00AC
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(157,131), (172,140), (160,105)]
    .dw 0x207799DD
    .dw 0x0083009D
    .dw 0x008C00AC
    .dw 0x006900A0
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(157,131), (160,105), (159,111)]
    .dw 0x207799DD
    .dw 0x0083009D
    .dw 0x006900A0
    .dw 0x006F009F
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(157,131), (159,111), (159,116)]
    .dw 0x207799DD
    .dw 0x0083009D
    .dw 0x006F009F
    .dw 0x0074009F
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(157,131), (159,116), (158,121)]
    .dw 0x207799DD
    .dw 0x0083009D
    .dw 0x0074009F
    .dw 0x0079009E
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(157,131), (158,121), (157,125)]
    .dw 0x207799DD
    .dw 0x0083009D
    .dw 0x0079009E
    .dw 0x007D009D
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(159,153), (142,151), (146,149)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x0097008E
    .dw 0x00950092
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(159,153), (146,149), (152,148)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x00950092
    .dw 0x00940098
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(159,153), (152,148), (159,149)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x00940098
    .dw 0x0095009F
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(159,153), (159,149), (166,149)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x0095009F
    .dw 0x009500A6
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(159,153), (166,149), (173,151)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x009500A6
    .dw 0x009700AD
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(159,153), (173,151), (177,154)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x009700AD
    .dw 0x009A00B1
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(159,153), (177,154), (180,156)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x009A00B1
    .dw 0x009C00B4
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(159,153), (180,156), (182,160)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x009C00B4
    .dw 0x00A000B6
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(159,153), (182,160), (180,165)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x00A000B6
    .dw 0x00A500B4
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(159,153), (180,165), (177,169)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x00A500B4
    .dw 0x00A900B1
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(159,153), (177,169), (172,174)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x00A900B1
    .dw 0x00AE00AC
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(159,153), (172,174), (165,177)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x00AE00AC
    .dw 0x00B100A5
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(159,153), (165,177), (158,177)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x00B100A5
    .dw 0x00B1009E
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(159,153), (158,177), (150,176)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x00B1009E
    .dw 0x00B00096
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(159,153), (150,176), (145,172)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x00B00096
    .dw 0x00AC0091
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(159,153), (145,172), (141,166)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x00AC0091
    .dw 0x00A6008D
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(159,153), (141,166), (139,161)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x00A6008D
    .dw 0x00A1008B
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(159,153), (139,161), (138,156)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x00A1008B
    .dw 0x009C008A
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(159,153), (138,156), (139,153)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x009C008A
    .dw 0x0099008B
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(159,153), (139,153), (142,151)]
    .dw 0x200000FF
    .dw 0x0099009F
    .dw 0x0099008B
    .dw 0x0097008E
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 10 (rec10, 99 polys) ----
Frame10_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(173,122), (119,115), (120,104)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00730077
    .dw 0x00680078
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(173,122), (120,104), (122,95)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00680078
    .dw 0x005F007A
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(173,122), (122,95), (126,86)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x005F007A
    .dw 0x0056007E
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(173,122), (126,86), (133,78)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x0056007E
    .dw 0x004E0085
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(173,122), (133,78), (144,73)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x004E0085
    .dw 0x00490090
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(173,122), (144,73), (157,71)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00490090
    .dw 0x0047009D
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(173,122), (157,71), (171,70)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x0047009D
    .dw 0x004600AB
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(173,122), (171,70), (184,70)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x004600AB
    .dw 0x004600B8
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(173,122), (184,70), (194,72)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x004600B8
    .dw 0x004800C2
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(173,122), (194,72), (203,77)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x004800C2
    .dw 0x004D00CB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(173,122), (203,77), (208,84)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x004D00CB
    .dw 0x005400D0
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(173,122), (208,84), (210,92)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x005400D0
    .dw 0x005C00D2
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(173,122), (210,92), (212,101)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x005C00D2
    .dw 0x006500D4
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(173,122), (212,101), (212,112)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x006500D4
    .dw 0x007000D4
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(173,122), (212,112), (211,122)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x007000D4
    .dw 0x007A00D3
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(173,122), (211,122), (211,132)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x007A00D3
    .dw 0x008400D3
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(173,122), (211,132), (210,143)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x008400D3
    .dw 0x008F00D2
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(173,122), (210,143), (208,154)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x008F00D2
    .dw 0x009A00D0
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(173,122), (208,154), (205,164)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x009A00D0
    .dw 0x00A400CD
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(173,122), (205,164), (201,171)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00A400CD
    .dw 0x00AB00C9
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(173,122), (201,171), (197,177)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00AB00C9
    .dw 0x00B100C5
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(173,122), (197,177), (193,182)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00B100C5
    .dw 0x00B600C1
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(173,122), (193,182), (188,186)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00B600C1
    .dw 0x00BA00BC
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(173,122), (188,186), (182,189)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00BA00BC
    .dw 0x00BD00B6
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(173,122), (182,189), (174,191)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00BD00B6
    .dw 0x00BF00AE
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(173,122), (174,191), (165,191)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00BF00AE
    .dw 0x00BF00A5
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(173,122), (165,191), (158,188)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00BF00A5
    .dw 0x00BC009E
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(173,122), (158,188), (151,184)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00BC009E
    .dw 0x00B80097
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(173,122), (151,184), (145,180)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00B80097
    .dw 0x00B40091
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(173,122), (145,180), (138,174)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00B40091
    .dw 0x00AE008A
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(173,122), (138,174), (132,168)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00AE008A
    .dw 0x00A80084
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(173,122), (132,168), (127,158)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00A80084
    .dw 0x009E007F
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(173,122), (127,158), (123,147)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x009E007F
    .dw 0x0093007B
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(173,122), (123,147), (120,136)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x0093007B
    .dw 0x00880078
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(173,122), (120,136), (119,125)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x00880078
    .dw 0x007D0077
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(173,122), (119,125), (119,115)]
    .dw 0x2099CCFF
    .dw 0x007A00AD
    .dw 0x007D0077
    .dw 0x00730077
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(148,113), (138,112), (155,113)]
    .dw 0x20FFFFFF
    .dw 0x00710094
    .dw 0x0070008A
    .dw 0x0071009B
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(148,113), (159,113), (152,114)]
    .dw 0x20FFFFFF
    .dw 0x00710094
    .dw 0x0071009F
    .dw 0x00720098
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(148,113), (152,114), (148,115)]
    .dw 0x20FFFFFF
    .dw 0x00710094
    .dw 0x00720098
    .dw 0x00730094
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(148,113), (148,115), (144,114)]
    .dw 0x20FFFFFF
    .dw 0x00710094
    .dw 0x00730094
    .dw 0x00720090
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(148,113), (144,114), (142,114)]
    .dw 0x20FFFFFF
    .dw 0x00710094
    .dw 0x00720090
    .dw 0x0072008E
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(148,113), (142,114), (140,113)]
    .dw 0x20FFFFFF
    .dw 0x00710094
    .dw 0x0072008E
    .dw 0x0071008C
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(148,113), (140,113), (138,112)]
    .dw 0x20FFFFFF
    .dw 0x00710094
    .dw 0x0071008C
    .dw 0x0070008A
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (202,111), (201,112)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x006F00CA
    .dw 0x007000C9
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (201,112), (199,113)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007000C9
    .dw 0x007100C7
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (199,113), (197,114)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007100C7
    .dw 0x007200C5
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (197,114), (193,114)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007200C5
    .dw 0x007200C1
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (193,114), (189,114)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007200C1
    .dw 0x007200BD
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (189,114), (185,113)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007200BD
    .dw 0x007100B9
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (185,113), (183,113)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007100B9
    .dw 0x007100B7
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (183,113), (182,112)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007100B7
    .dw 0x007000B6
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (182,112), (202,111)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007000B6
    .dw 0x006F00CA
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(143,93), (133,92), (140,89)]
    .dw 0x20403020
    .dw 0x005D008F
    .dw 0x005C0085
    .dw 0x0059008C
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(143,93), (140,89), (149,89)]
    .dw 0x20403020
    .dw 0x005D008F
    .dw 0x0059008C
    .dw 0x00590095
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(143,93), (149,89), (160,90)]
    .dw 0x20403020
    .dw 0x005D008F
    .dw 0x00590095
    .dw 0x005A00A0
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(143,93), (160,90), (150,93)]
    .dw 0x20403020
    .dw 0x005D008F
    .dw 0x005A00A0
    .dw 0x005D0096
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(143,93), (150,93), (162,97)]
    .dw 0x20403020
    .dw 0x005D008F
    .dw 0x005D0096
    .dw 0x006100A2
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(143,93), (162,97), (131,99)]
    .dw 0x20403020
    .dw 0x005D008F
    .dw 0x006100A2
    .dw 0x00630083
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(143,93), (131,99), (129,97)]
    .dw 0x20403020
    .dw 0x005D008F
    .dw 0x00630083
    .dw 0x00610081
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(143,93), (136,95), (142,93)]
    .dw 0x20403020
    .dw 0x005D008F
    .dw 0x005F0088
    .dw 0x005D008E
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(199,91), (185,89), (195,87)]
    .dw 0x20403020
    .dw 0x005B00C7
    .dw 0x005900B9
    .dw 0x005700C3
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(199,91), (195,87), (203,87)]
    .dw 0x20403020
    .dw 0x005B00C7
    .dw 0x005700C3
    .dw 0x005700CB
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(199,91), (203,87), (208,90)]
    .dw 0x20403020
    .dw 0x005B00C7
    .dw 0x005700CB
    .dw 0x005A00D0
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(199,91), (208,90), (202,91)]
    .dw 0x20403020
    .dw 0x005B00C7
    .dw 0x005A00D0
    .dw 0x005B00CA
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(199,91), (202,91), (206,93)]
    .dw 0x20403020
    .dw 0x005B00C7
    .dw 0x005B00CA
    .dw 0x005D00CE
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(199,91), (206,93), (209,95)]
    .dw 0x20403020
    .dw 0x005B00C7
    .dw 0x005D00CE
    .dw 0x005F00D1
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(199,91), (209,95), (208,97)]
    .dw 0x20403020
    .dw 0x005B00C7
    .dw 0x005F00D1
    .dw 0x006100D0
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(199,91), (208,97), (183,95)]
    .dw 0x20403020
    .dw 0x005B00C7
    .dw 0x006100D0
    .dw 0x005F00B7
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(199,91), (183,95), (194,91)]
    .dw 0x20403020
    .dw 0x005B00C7
    .dw 0x005F00B7
    .dw 0x005B00C2
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(199,91), (194,91), (185,89)]
    .dw 0x20403020
    .dw 0x005B00C7
    .dw 0x005B00C2
    .dw 0x005900B9
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(175,133), (175,138), (174,142)]
    .dw 0x207799DD
    .dw 0x008500AF
    .dw 0x008A00AF
    .dw 0x008E00AE
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(175,133), (174,142), (159,140)]
    .dw 0x207799DD
    .dw 0x008500AF
    .dw 0x008E00AE
    .dw 0x008C009F
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(175,133), (159,140), (187,139)]
    .dw 0x207799DD
    .dw 0x008500AF
    .dw 0x008C009F
    .dw 0x008B00BB
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(175,133), (187,139), (172,106)]
    .dw 0x207799DD
    .dw 0x008500AF
    .dw 0x008B00BB
    .dw 0x006A00AC
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(175,133), (172,106), (173,112)]
    .dw 0x207799DD
    .dw 0x008500AF
    .dw 0x006A00AC
    .dw 0x007000AD
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(175,133), (173,112), (173,117)]
    .dw 0x207799DD
    .dw 0x008500AF
    .dw 0x007000AD
    .dw 0x007500AD
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(175,133), (173,117), (174,122)]
    .dw 0x207799DD
    .dw 0x008500AF
    .dw 0x007500AD
    .dw 0x007A00AE
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(175,133), (174,122), (175,127)]
    .dw 0x207799DD
    .dw 0x008500AF
    .dw 0x007A00AE
    .dw 0x007F00AF
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(175,133), (175,140), (174,141)]
    .dw 0x207799DD
    .dw 0x008500AF
    .dw 0x008C00AF
    .dw 0x008D00AE
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(174,154), (155,152), (160,150)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x0098009B
    .dw 0x009600A0
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(174,154), (160,150), (167,148)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x009600A0
    .dw 0x009400A7
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(174,154), (167,148), (175,149)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x009400A7
    .dw 0x009500AF
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(174,154), (175,149), (181,148)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x009500AF
    .dw 0x009400B5
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(174,154), (181,148), (187,150)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x009400B5
    .dw 0x009600BB
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(174,154), (187,150), (190,152)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x009600BB
    .dw 0x009800BE
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(174,154), (190,152), (192,154)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x009800BE
    .dw 0x009A00C0
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(174,154), (192,154), (193,158)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x009A00C0
    .dw 0x009E00C1
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(174,154), (193,158), (192,162)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x009E00C1
    .dw 0x00A200C0
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(174,154), (192,162), (190,167)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x00A200C0
    .dw 0x00A700BE
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(174,154), (190,167), (187,172)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x00A700BE
    .dw 0x00AC00BB
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(174,154), (187,172), (181,175)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x00AC00BB
    .dw 0x00AF00B5
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(174,154), (181,175), (174,176)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x00AF00B5
    .dw 0x00B000AE
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(174,154), (174,176), (167,176)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x00B000AE
    .dw 0x00B000A7
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(174,154), (167,176), (160,172)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x00B000A7
    .dw 0x00AC00A0
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(174,154), (160,172), (155,167)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x00AC00A0
    .dw 0x00A7009B
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(174,154), (155,167), (152,162)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x00A7009B
    .dw 0x00A20098
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(174,154), (152,162), (150,157)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x00A20098
    .dw 0x009D0096
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(174,154), (150,157), (151,154)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x009D0096
    .dw 0x009A0097
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(174,154), (151,154), (155,152)]
    .dw 0x200000FF
    .dw 0x009A00AE
    .dw 0x009A0097
    .dw 0x0098009B
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 11 (rec11, 100 polys) ----
Frame11_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(174,123), (120,115), (121,105)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00730078
    .dw 0x00690079
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(174,123), (121,105), (123,95)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00690079
    .dw 0x005F007B
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(174,123), (123,95), (127,87)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x005F007B
    .dw 0x0057007F
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(174,123), (127,87), (134,80)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x0057007F
    .dw 0x00500086
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(174,123), (134,80), (146,74)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00500086
    .dw 0x004A0092
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(174,123), (146,74), (158,72)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x004A0092
    .dw 0x0048009E
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(174,123), (158,72), (172,71)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x0048009E
    .dw 0x004700AC
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(174,123), (172,71), (185,71)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x004700AC
    .dw 0x004700B9
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(174,123), (185,71), (195,73)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x004700B9
    .dw 0x004900C3
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(174,123), (195,73), (204,78)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x004900C3
    .dw 0x004E00CC
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(174,123), (204,78), (208,85)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x004E00CC
    .dw 0x005500D0
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(174,123), (208,85), (211,93)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x005500D0
    .dw 0x005D00D3
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(174,123), (211,93), (212,102)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x005D00D3
    .dw 0x006600D4
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(174,123), (212,102), (212,112)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x006600D4
    .dw 0x007000D4
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(174,123), (212,112), (211,122)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x007000D4
    .dw 0x007A00D3
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(174,123), (211,122), (211,132)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x007A00D3
    .dw 0x008400D3
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(174,123), (211,132), (210,143)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x008400D3
    .dw 0x008F00D2
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(174,123), (210,143), (207,154)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x008F00D2
    .dw 0x009A00CF
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(174,123), (207,154), (204,164)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x009A00CF
    .dw 0x00A400CC
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(174,123), (204,164), (201,171)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00A400CC
    .dw 0x00AB00C9
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(174,123), (201,171), (197,177)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00AB00C9
    .dw 0x00B100C5
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(174,123), (197,177), (193,182)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00B100C5
    .dw 0x00B600C1
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(174,123), (193,182), (189,186)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00B600C1
    .dw 0x00BA00BD
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(174,123), (189,186), (183,190)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00BA00BD
    .dw 0x00BE00B7
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(174,123), (183,190), (175,192)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00BE00B7
    .dw 0x00C000AF
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(174,123), (175,192), (166,191)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00C000AF
    .dw 0x00BF00A6
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(174,123), (166,191), (159,189)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00BF00A6
    .dw 0x00BD009F
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(174,123), (159,189), (152,185)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00BD009F
    .dw 0x00B90098
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(174,123), (152,185), (146,181)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00B90098
    .dw 0x00B50092
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(174,123), (146,181), (138,175)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00B50092
    .dw 0x00AF008A
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(174,123), (138,175), (133,168)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00AF008A
    .dw 0x00A80085
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(174,123), (133,168), (127,158)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00A80085
    .dw 0x009E007F
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(174,123), (127,158), (123,147)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x009E007F
    .dw 0x0093007B
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(174,123), (123,147), (121,136)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x0093007B
    .dw 0x00880079
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(174,123), (121,136), (120,126)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x00880079
    .dw 0x007E0078
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(174,123), (120,126), (120,115)]
    .dw 0x2099CCFF
    .dw 0x007B00AE
    .dw 0x007E0078
    .dw 0x00730078
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(149,114), (139,113), (158,113)]
    .dw 0x20FFFFFF
    .dw 0x00720095
    .dw 0x0071008B
    .dw 0x0071009E
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(149,114), (159,113), (156,114)]
    .dw 0x20FFFFFF
    .dw 0x00720095
    .dw 0x0071009F
    .dw 0x0072009C
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(149,114), (156,114), (153,115)]
    .dw 0x20FFFFFF
    .dw 0x00720095
    .dw 0x0072009C
    .dw 0x00730099
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(149,114), (153,115), (149,115)]
    .dw 0x20FFFFFF
    .dw 0x00720095
    .dw 0x00730099
    .dw 0x00730095
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(149,114), (149,115), (145,115)]
    .dw 0x20FFFFFF
    .dw 0x00720095
    .dw 0x00730095
    .dw 0x00730091
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(149,114), (145,115), (143,115)]
    .dw 0x20FFFFFF
    .dw 0x00720095
    .dw 0x00730091
    .dw 0x0073008F
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(149,114), (143,115), (141,114)]
    .dw 0x20FFFFFF
    .dw 0x00720095
    .dw 0x0073008F
    .dw 0x0072008D
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(149,114), (141,114), (139,113)]
    .dw 0x20FFFFFF
    .dw 0x00720095
    .dw 0x0072008D
    .dw 0x0071008B
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (202,111), (201,112)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x006F00CA
    .dw 0x007000C9
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (201,112), (200,113)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007000C9
    .dw 0x007100C8
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (200,113), (197,114)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007100C8
    .dw 0x007200C5
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (197,114), (194,114)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007200C5
    .dw 0x007200C2
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (194,114), (190,114)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007200C2
    .dw 0x007200BE
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (190,114), (186,113)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007200BE
    .dw 0x007100BA
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (186,113), (183,113)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007100BA
    .dw 0x007100B7
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (183,113), (182,112)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007100B7
    .dw 0x007000B6
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(192,112), (182,112), (202,111)]
    .dw 0x20FFFFFF
    .dw 0x007000C0
    .dw 0x007000B6
    .dw 0x006F00CA
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(143,94), (133,93), (140,90)]
    .dw 0x20403020
    .dw 0x005E008F
    .dw 0x005D0085
    .dw 0x005A008C
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(143,94), (140,90), (149,90)]
    .dw 0x20403020
    .dw 0x005E008F
    .dw 0x005A008C
    .dw 0x005A0095
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(143,94), (149,90), (160,91)]
    .dw 0x20403020
    .dw 0x005E008F
    .dw 0x005A0095
    .dw 0x005B00A0
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(143,94), (160,91), (150,94)]
    .dw 0x20403020
    .dw 0x005E008F
    .dw 0x005B00A0
    .dw 0x005E0096
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(143,94), (150,94), (162,97)]
    .dw 0x20403020
    .dw 0x005E008F
    .dw 0x005E0096
    .dw 0x006100A2
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(143,94), (162,97), (132,100)]
    .dw 0x20403020
    .dw 0x005E008F
    .dw 0x006100A2
    .dw 0x00640084
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(143,94), (132,100), (129,98)]
    .dw 0x20403020
    .dw 0x005E008F
    .dw 0x00640084
    .dw 0x00620081
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(143,94), (136,96), (142,94)]
    .dw 0x20403020
    .dw 0x005E008F
    .dw 0x00600088
    .dw 0x005E008E
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(199,92), (185,89), (196,88)]
    .dw 0x20403020
    .dw 0x005C00C7
    .dw 0x005900B9
    .dw 0x005800C4
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(199,92), (196,88), (203,88)]
    .dw 0x20403020
    .dw 0x005C00C7
    .dw 0x005800C4
    .dw 0x005800CB
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(199,92), (203,88), (208,90)]
    .dw 0x20403020
    .dw 0x005C00C7
    .dw 0x005800CB
    .dw 0x005A00D0
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(199,92), (208,90), (202,92)]
    .dw 0x20403020
    .dw 0x005C00C7
    .dw 0x005A00D0
    .dw 0x005C00CA
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(199,92), (202,92), (206,93)]
    .dw 0x20403020
    .dw 0x005C00C7
    .dw 0x005C00CA
    .dw 0x005D00CE
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(199,92), (206,93), (209,95)]
    .dw 0x20403020
    .dw 0x005C00C7
    .dw 0x005D00CE
    .dw 0x005F00D1
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(199,92), (209,95), (208,97)]
    .dw 0x20403020
    .dw 0x005C00C7
    .dw 0x005F00D1
    .dw 0x006100D0
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(199,92), (208,97), (184,96)]
    .dw 0x20403020
    .dw 0x005C00C7
    .dw 0x006100D0
    .dw 0x006000B8
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(199,92), (184,96), (195,92)]
    .dw 0x20403020
    .dw 0x005C00C7
    .dw 0x006000B8
    .dw 0x005C00C3
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(199,92), (195,92), (185,89)]
    .dw 0x20403020
    .dw 0x005C00C7
    .dw 0x005C00C3
    .dw 0x005900B9
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(176,134), (176,138), (175,143)]
    .dw 0x207799DD
    .dw 0x008600B0
    .dw 0x008A00B0
    .dw 0x008F00AF
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(176,134), (175,143), (160,141)]
    .dw 0x207799DD
    .dw 0x008600B0
    .dw 0x008F00AF
    .dw 0x008D00A0
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(176,134), (160,141), (188,140)]
    .dw 0x207799DD
    .dw 0x008600B0
    .dw 0x008D00A0
    .dw 0x008C00BC
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(176,134), (188,140), (173,107)]
    .dw 0x207799DD
    .dw 0x008600B0
    .dw 0x008C00BC
    .dw 0x006B00AD
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(176,134), (173,107), (174,113)]
    .dw 0x207799DD
    .dw 0x008600B0
    .dw 0x006B00AD
    .dw 0x007100AE
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(176,134), (174,113), (174,118)]
    .dw 0x207799DD
    .dw 0x008600B0
    .dw 0x007100AE
    .dw 0x007600AE
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(176,134), (174,118), (175,123)]
    .dw 0x207799DD
    .dw 0x008600B0
    .dw 0x007600AE
    .dw 0x007B00AF
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(176,134), (175,123), (176,128)]
    .dw 0x207799DD
    .dw 0x008600B0
    .dw 0x007B00AF
    .dw 0x008000B0
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(176,134), (176,141), (175,142)]
    .dw 0x207799DD
    .dw 0x008600B0
    .dw 0x008D00B0
    .dw 0x008E00AF
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(175,154), (156,153), (161,151)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x0099009C
    .dw 0x009700A1
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(175,154), (161,151), (169,149)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x009700A1
    .dw 0x009500A9
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(175,154), (169,149), (176,150)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x009500A9
    .dw 0x009600B0
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(175,154), (176,150), (182,148)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x009600B0
    .dw 0x009400B6
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(175,154), (182,148), (187,150)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x009400B6
    .dw 0x009600BB
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(175,154), (187,150), (190,152)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x009600BB
    .dw 0x009800BE
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(175,154), (190,152), (192,154)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x009800BE
    .dw 0x009A00C0
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(175,154), (192,154), (193,157)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x009A00C0
    .dw 0x009D00C1
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(175,154), (193,157), (192,161)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x009D00C1
    .dw 0x00A100C0
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(175,154), (192,161), (190,166)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x00A100C0
    .dw 0x00A600BE
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(175,154), (190,166), (187,170)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x00A600BE
    .dw 0x00AA00BB
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(175,154), (187,170), (182,174)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x00AA00BB
    .dw 0x00AE00B6
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(175,154), (182,174), (175,175)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x00AE00B6
    .dw 0x00AF00AF
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(175,154), (175,175), (168,174)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x00AF00AF
    .dw 0x00AE00A8
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(175,154), (168,174), (162,171)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x00AE00A8
    .dw 0x00AB00A2
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(175,154), (162,171), (157,167)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x00AB00A2
    .dw 0x00A7009D
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(175,154), (157,167), (153,162)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x00A7009D
    .dw 0x00A20099
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(175,154), (153,162), (150,157)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x00A20099
    .dw 0x009D0096
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(175,154), (150,157), (153,155)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x009D0096
    .dw 0x009B0099
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(175,154), (153,155), (156,153)]
    .dw 0x200000FF
    .dw 0x009A00AF
    .dw 0x009B0099
    .dw 0x0099009C
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 12 (rec12, 101 polys) ----
Frame12_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(171,123), (119,115), (120,104)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00730077
    .dw 0x00680078
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(171,123), (120,104), (122,95)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00680078
    .dw 0x005F007A
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(171,123), (122,95), (127,86)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x005F007A
    .dw 0x0056007F
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(171,123), (127,86), (133,79)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x0056007F
    .dw 0x004F0085
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(171,123), (133,79), (144,74)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x004F0085
    .dw 0x004A0090
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(171,123), (144,74), (156,72)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x004A0090
    .dw 0x0048009C
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(171,123), (156,72), (170,72)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x0048009C
    .dw 0x004800AA
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(171,123), (170,72), (183,72)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x004800AA
    .dw 0x004800B7
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(171,123), (183,72), (194,74)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x004800B7
    .dw 0x004A00C2
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(171,123), (194,74), (203,78)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x004A00C2
    .dw 0x004E00CB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(171,123), (203,78), (208,85)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x004E00CB
    .dw 0x005500D0
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(171,123), (208,85), (210,93)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x005500D0
    .dw 0x005D00D2
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(171,123), (210,93), (212,102)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x005D00D2
    .dw 0x006600D4
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(171,123), (212,102), (212,112)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x006600D4
    .dw 0x007000D4
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(171,123), (212,112), (211,122)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x007000D4
    .dw 0x007A00D3
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(171,123), (211,122), (210,132)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x007A00D3
    .dw 0x008400D2
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(171,123), (210,132), (209,143)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x008400D2
    .dw 0x008F00D1
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(171,123), (209,143), (206,154)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x008F00D1
    .dw 0x009A00CE
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(171,123), (206,154), (202,164)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x009A00CE
    .dw 0x00A400CA
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(171,123), (202,164), (198,170)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00A400CA
    .dw 0x00AA00C6
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(171,123), (198,170), (193,177)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00AA00C6
    .dw 0x00B100C1
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(171,123), (193,177), (189,181)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00B100C1
    .dw 0x00B500BD
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(171,123), (189,181), (184,186)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00B500BD
    .dw 0x00BA00B8
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(171,123), (184,186), (179,189)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00BA00B8
    .dw 0x00BD00B3
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(171,123), (179,189), (170,190)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00BD00B3
    .dw 0x00BE00AA
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(171,123), (170,190), (162,190)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00BE00AA
    .dw 0x00BE00A2
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(171,123), (162,190), (155,187)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00BE00A2
    .dw 0x00BB009B
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(171,123), (155,187), (149,184)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00BB009B
    .dw 0x00B80095
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(171,123), (149,184), (143,179)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00B80095
    .dw 0x00B3008F
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(171,123), (143,179), (137,173)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00B3008F
    .dw 0x00AD0089
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(171,123), (137,173), (131,167)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00AD0089
    .dw 0x00A70083
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(171,123), (131,167), (126,157)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00A70083
    .dw 0x009D007E
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(171,123), (126,157), (123,146)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x009D007E
    .dw 0x0092007B
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(171,123), (123,146), (121,135)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x0092007B
    .dw 0x00870079
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(171,123), (121,135), (120,125)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00870079
    .dw 0x007D0078
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(171,123), (120,125), (119,115)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x007D0078
    .dw 0x00730077
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (137,113), (156,113)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x00710089
    .dw 0x0071009C
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (156,113), (158,113)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x0071009C
    .dw 0x0071009E
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (158,113), (154,114)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x0071009E
    .dw 0x0072009A
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (154,114), (151,115)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x0072009A
    .dw 0x00730097
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (151,115), (147,115)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x00730097
    .dw 0x00730093
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (147,115), (143,115)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x00730093
    .dw 0x0073008F
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (143,115), (141,115)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x0073008F
    .dw 0x0073008D
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (141,115), (139,114)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x0073008D
    .dw 0x0072008B
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (139,114), (137,113)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x0072008B
    .dw 0x00710089
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(191,113), (200,111), (198,113)]
    .dw 0x20FFFFFF
    .dw 0x007100BF
    .dw 0x006F00C8
    .dw 0x007100C6
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(191,113), (199,113), (196,114)]
    .dw 0x20FFFFFF
    .dw 0x007100BF
    .dw 0x007100C7
    .dw 0x007200C4
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(191,113), (196,114), (192,115)]
    .dw 0x20FFFFFF
    .dw 0x007100BF
    .dw 0x007200C4
    .dw 0x007300C0
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(191,113), (192,115), (188,115)]
    .dw 0x20FFFFFF
    .dw 0x007100BF
    .dw 0x007300C0
    .dw 0x007300BC
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(191,113), (188,115), (184,114)]
    .dw 0x20FFFFFF
    .dw 0x007100BF
    .dw 0x007300BC
    .dw 0x007200B8
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(191,113), (184,114), (180,113)]
    .dw 0x20FFFFFF
    .dw 0x007100BF
    .dw 0x007200B8
    .dw 0x007100B4
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(191,113), (182,113), (200,111)]
    .dw 0x20FFFFFF
    .dw 0x007100BF
    .dw 0x007100B6
    .dw 0x006F00C8
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(141,94), (131,92), (138,90)]
    .dw 0x20403020
    .dw 0x005E008D
    .dw 0x005C0083
    .dw 0x005A008A
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(141,94), (138,90), (147,89)]
    .dw 0x20403020
    .dw 0x005E008D
    .dw 0x005A008A
    .dw 0x00590093
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(141,94), (147,89), (158,91)]
    .dw 0x20403020
    .dw 0x005E008D
    .dw 0x00590093
    .dw 0x005B009E
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(141,94), (158,91), (148,94)]
    .dw 0x20403020
    .dw 0x005E008D
    .dw 0x005B009E
    .dw 0x005E0094
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(141,94), (148,94), (160,97)]
    .dw 0x20403020
    .dw 0x005E008D
    .dw 0x005E0094
    .dw 0x006100A0
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(141,94), (160,97), (130,100)]
    .dw 0x20403020
    .dw 0x005E008D
    .dw 0x006100A0
    .dw 0x00640082
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(141,94), (130,100), (134,96)]
    .dw 0x20403020
    .dw 0x005E008D
    .dw 0x00640082
    .dw 0x00600086
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(141,94), (134,96), (128,97)]
    .dw 0x20403020
    .dw 0x005E008D
    .dw 0x00600086
    .dw 0x00610080
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(141,94), (128,97), (140,94)]
    .dw 0x20403020
    .dw 0x005E008D
    .dw 0x00610080
    .dw 0x005E008C
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(141,94), (140,94), (131,92)]
    .dw 0x20403020
    .dw 0x005E008D
    .dw 0x005E008C
    .dw 0x005C0083
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(197,92), (183,89), (193,88)]
    .dw 0x20403020
    .dw 0x005C00C5
    .dw 0x005900B7
    .dw 0x005800C1
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(197,92), (193,88), (201,88)]
    .dw 0x20403020
    .dw 0x005C00C5
    .dw 0x005800C1
    .dw 0x005800C9
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(197,92), (201,88), (206,90)]
    .dw 0x20403020
    .dw 0x005C00C5
    .dw 0x005800C9
    .dw 0x005A00CE
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(197,92), (206,90), (200,92)]
    .dw 0x20403020
    .dw 0x005C00C5
    .dw 0x005A00CE
    .dw 0x005C00C8
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(197,92), (200,92), (205,94)]
    .dw 0x20403020
    .dw 0x005C00C5
    .dw 0x005C00C8
    .dw 0x005E00CD
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(197,92), (205,94), (208,95)]
    .dw 0x20403020
    .dw 0x005C00C5
    .dw 0x005E00CD
    .dw 0x005F00D0
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(197,92), (208,95), (207,97)]
    .dw 0x20403020
    .dw 0x005C00C5
    .dw 0x005F00D0
    .dw 0x006100CF
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(197,92), (207,97), (181,96)]
    .dw 0x20403020
    .dw 0x005C00C5
    .dw 0x006100CF
    .dw 0x006000B5
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(197,92), (181,96), (193,92)]
    .dw 0x20403020
    .dw 0x005C00C5
    .dw 0x006000B5
    .dw 0x005C00C1
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(197,92), (193,92), (183,89)]
    .dw 0x20403020
    .dw 0x005C00C5
    .dw 0x005C00C1
    .dw 0x005900B7
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(172,135), (172,140), (171,144)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x008C00AC
    .dw 0x009000AB
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(172,135), (171,144), (156,141)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x009000AB
    .dw 0x008D009C
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(172,135), (156,141), (184,140)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x008D009C
    .dw 0x008C00B8
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(172,135), (184,140), (170,107)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x008C00B8
    .dw 0x006B00AA
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(172,135), (170,107), (171,114)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x006B00AA
    .dw 0x007200AB
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(172,135), (171,114), (171,119)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x007200AB
    .dw 0x007700AB
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(172,135), (171,119), (171,123)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x007700AB
    .dw 0x007B00AB
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(172,135), (171,123), (172,129)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x007B00AB
    .dw 0x008100AC
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(172,135), (172,142), (171,143)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x008E00AC
    .dw 0x008F00AB
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(171,154), (153,152), (157,150)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00980099
    .dw 0x0096009D
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(171,154), (157,150), (164,149)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x0096009D
    .dw 0x009500A4
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(171,154), (164,149), (172,150)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009500A4
    .dw 0x009600AC
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(171,154), (172,150), (178,149)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009600AC
    .dw 0x009500B2
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(171,154), (178,149), (184,150)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009500B2
    .dw 0x009600B8
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(171,154), (184,150), (187,152)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009600B8
    .dw 0x009800BB
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(171,154), (187,152), (190,155)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009800BB
    .dw 0x009B00BE
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(171,154), (190,155), (191,157)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009B00BE
    .dw 0x009D00BF
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(171,154), (191,157), (189,162)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009D00BF
    .dw 0x00A200BD
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(171,154), (189,162), (187,165)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00A200BD
    .dw 0x00A500BB
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(171,154), (187,165), (183,170)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00A500BB
    .dw 0x00AA00B7
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(171,154), (183,170), (178,173)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00AA00B7
    .dw 0x00AD00B2
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(171,154), (178,173), (171,174)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00AD00B2
    .dw 0x00AE00AB
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(171,154), (171,174), (164,173)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00AE00AB
    .dw 0x00AD00A4
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(171,154), (164,173), (158,170)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00AD00A4
    .dw 0x00AA009E
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(171,154), (158,170), (153,166)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00AA009E
    .dw 0x00A60099
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(171,154), (153,166), (150,161)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00A60099
    .dw 0x00A10096
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(171,154), (150,161), (148,157)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00A10096
    .dw 0x009D0094
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(171,154), (148,157), (149,154)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009D0094
    .dw 0x009A0095
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(171,154), (149,154), (153,152)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009A0095
    .dw 0x00980099
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 13 (rec13, 99 polys) ----
Frame13_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(171,123), (119,115), (120,104)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00730077
    .dw 0x00680078
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(171,123), (120,104), (122,95)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00680078
    .dw 0x005F007A
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(171,123), (122,95), (127,86)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x005F007A
    .dw 0x0056007F
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(171,123), (127,86), (133,79)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x0056007F
    .dw 0x004F0085
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(171,123), (133,79), (144,75)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x004F0085
    .dw 0x004B0090
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(171,123), (144,75), (156,72)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x004B0090
    .dw 0x0048009C
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(171,123), (156,72), (170,72)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x0048009C
    .dw 0x004800AA
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(171,123), (170,72), (183,72)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x004800AA
    .dw 0x004800B7
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(171,123), (183,72), (194,74)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x004800B7
    .dw 0x004A00C2
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(171,123), (194,74), (203,78)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x004A00C2
    .dw 0x004E00CB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(171,123), (203,78), (208,85)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x004E00CB
    .dw 0x005500D0
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(171,123), (208,85), (211,93)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x005500D0
    .dw 0x005D00D3
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(171,123), (211,93), (212,102)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x005D00D3
    .dw 0x006600D4
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(171,123), (212,102), (212,112)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x006600D4
    .dw 0x007000D4
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(171,123), (212,112), (211,122)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x007000D4
    .dw 0x007A00D3
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(171,123), (211,122), (211,132)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x007A00D3
    .dw 0x008400D3
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(171,123), (211,132), (209,143)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x008400D3
    .dw 0x008F00D1
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(171,123), (209,143), (206,154)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x008F00D1
    .dw 0x009A00CE
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(171,123), (206,154), (203,163)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x009A00CE
    .dw 0x00A300CB
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(171,123), (203,163), (199,170)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00A300CB
    .dw 0x00AA00C7
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(171,123), (199,170), (194,177)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00AA00C7
    .dw 0x00B100C2
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(171,123), (194,177), (189,181)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00B100C2
    .dw 0x00B500BD
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(171,123), (189,181), (184,185)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00B500BD
    .dw 0x00B900B8
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(171,123), (184,185), (178,189)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00B900B8
    .dw 0x00BD00B2
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(171,123), (178,189), (170,190)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00BD00B2
    .dw 0x00BE00AA
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(171,123), (170,190), (162,189)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00BE00AA
    .dw 0x00BD00A2
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(171,123), (162,189), (155,187)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00BD00A2
    .dw 0x00BB009B
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(171,123), (155,187), (149,183)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00BB009B
    .dw 0x00B70095
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(171,123), (149,183), (143,179)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00B70095
    .dw 0x00B3008F
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(171,123), (143,179), (137,173)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00B3008F
    .dw 0x00AD0089
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(171,123), (137,173), (131,166)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00AD0089
    .dw 0x00A60083
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(171,123), (131,166), (126,157)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00A60083
    .dw 0x009D007E
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(171,123), (126,157), (123,146)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x009D007E
    .dw 0x0092007B
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(171,123), (123,146), (121,135)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x0092007B
    .dw 0x00870079
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(171,123), (121,135), (120,125)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x00870079
    .dw 0x007D0078
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(171,123), (120,125), (119,115)]
    .dw 0x2099CCFF
    .dw 0x007B00AB
    .dw 0x007D0078
    .dw 0x00730077
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (137,113), (156,113)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x00710089
    .dw 0x0071009C
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (157,113), (151,114)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x0071009D
    .dw 0x00720097
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (154,114), (147,115)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x0072009A
    .dw 0x00730093
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (147,115), (143,115)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x00730093
    .dw 0x0073008F
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (143,115), (141,115)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x0073008F
    .dw 0x0073008D
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (141,115), (139,114)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x0073008D
    .dw 0x0072008B
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(147,114), (139,114), (137,113)]
    .dw 0x20FFFFFF
    .dw 0x00720093
    .dw 0x0072008B
    .dw 0x00710089
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(191,113), (201,111), (200,112)]
    .dw 0x20FFFFFF
    .dw 0x007100BF
    .dw 0x006F00C9
    .dw 0x007000C8
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(191,113), (200,112), (198,113)]
    .dw 0x20FFFFFF
    .dw 0x007100BF
    .dw 0x007000C8
    .dw 0x007100C6
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(191,113), (198,113), (196,114)]
    .dw 0x20FFFFFF
    .dw 0x007100BF
    .dw 0x007100C6
    .dw 0x007200C4
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(191,113), (196,114), (192,115)]
    .dw 0x20FFFFFF
    .dw 0x007100BF
    .dw 0x007200C4
    .dw 0x007300C0
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(191,113), (192,115), (188,115)]
    .dw 0x20FFFFFF
    .dw 0x007100BF
    .dw 0x007300C0
    .dw 0x007300BC
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(191,113), (188,115), (184,114)]
    .dw 0x20FFFFFF
    .dw 0x007100BF
    .dw 0x007300BC
    .dw 0x007200B8
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(191,113), (184,114), (180,113)]
    .dw 0x20FFFFFF
    .dw 0x007100BF
    .dw 0x007200B8
    .dw 0x007100B4
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(191,113), (182,113), (201,111)]
    .dw 0x20FFFFFF
    .dw 0x007100BF
    .dw 0x007100B6
    .dw 0x006F00C9
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(140,94), (131,92), (137,90)]
    .dw 0x20403020
    .dw 0x005E008C
    .dw 0x005C0083
    .dw 0x005A0089
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(140,94), (137,90), (147,89)]
    .dw 0x20403020
    .dw 0x005E008C
    .dw 0x005A0089
    .dw 0x00590093
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(140,94), (147,89), (158,91)]
    .dw 0x20403020
    .dw 0x005E008C
    .dw 0x00590093
    .dw 0x005B009E
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(140,94), (158,91), (147,94)]
    .dw 0x20403020
    .dw 0x005E008C
    .dw 0x005B009E
    .dw 0x005E0093
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(140,94), (147,94), (159,97)]
    .dw 0x20403020
    .dw 0x005E008C
    .dw 0x005E0093
    .dw 0x0061009F
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(140,94), (159,97), (130,100)]
    .dw 0x20403020
    .dw 0x005E008C
    .dw 0x0061009F
    .dw 0x00640082
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(140,94), (130,100), (133,96)]
    .dw 0x20403020
    .dw 0x005E008C
    .dw 0x00640082
    .dw 0x00600085
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(140,94), (133,96), (127,97)]
    .dw 0x20403020
    .dw 0x005E008C
    .dw 0x00600085
    .dw 0x0061007F
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(140,94), (127,97), (139,94)]
    .dw 0x20403020
    .dw 0x005E008C
    .dw 0x0061007F
    .dw 0x005E008B
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(140,94), (139,94), (131,92)]
    .dw 0x20403020
    .dw 0x005E008C
    .dw 0x005E008B
    .dw 0x005C0083
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(198,92), (183,89), (194,88)]
    .dw 0x20403020
    .dw 0x005C00C6
    .dw 0x005900B7
    .dw 0x005800C2
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(198,92), (194,88), (202,88)]
    .dw 0x20403020
    .dw 0x005C00C6
    .dw 0x005800C2
    .dw 0x005800CA
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(198,92), (202,88), (207,90)]
    .dw 0x20403020
    .dw 0x005C00C6
    .dw 0x005800CA
    .dw 0x005A00CF
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(198,92), (207,90), (200,92)]
    .dw 0x20403020
    .dw 0x005C00C6
    .dw 0x005A00CF
    .dw 0x005C00C8
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(198,92), (200,92), (205,94)]
    .dw 0x20403020
    .dw 0x005C00C6
    .dw 0x005C00C8
    .dw 0x005E00CD
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(198,92), (208,95), (207,97)]
    .dw 0x20403020
    .dw 0x005C00C6
    .dw 0x005F00D0
    .dw 0x006100CF
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(198,92), (207,97), (181,96)]
    .dw 0x20403020
    .dw 0x005C00C6
    .dw 0x006100CF
    .dw 0x006000B5
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(198,92), (181,96), (193,92)]
    .dw 0x20403020
    .dw 0x005C00C6
    .dw 0x006000B5
    .dw 0x005C00C1
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(198,92), (193,92), (183,89)]
    .dw 0x20403020
    .dw 0x005C00C6
    .dw 0x005C00C1
    .dw 0x005900B7
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(172,135), (172,139), (171,143)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x008B00AC
    .dw 0x008F00AB
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(172,135), (171,143), (156,141)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x008F00AB
    .dw 0x008D009C
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(172,135), (156,141), (184,140)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x008D009C
    .dw 0x008C00B8
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(172,135), (184,140), (170,107)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x008C00B8
    .dw 0x006B00AA
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(172,135), (170,107), (171,114)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x006B00AA
    .dw 0x007200AB
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(172,135), (171,114), (171,119)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x007200AB
    .dw 0x007700AB
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(172,135), (171,119), (171,123)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x007700AB
    .dw 0x007B00AB
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(172,135), (171,123), (172,128)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x007B00AB
    .dw 0x008000AC
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(172,135), (172,142), (171,143)]
    .dw 0x207799DD
    .dw 0x008700AC
    .dw 0x008E00AC
    .dw 0x008F00AB
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(171,154), (153,153), (157,151)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00990099
    .dw 0x0097009D
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(171,154), (157,151), (164,149)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x0097009D
    .dw 0x009500A4
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(171,154), (164,149), (172,150)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009500A4
    .dw 0x009600AC
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(171,154), (172,150), (178,149)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009600AC
    .dw 0x009500B2
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(171,154), (178,149), (184,150)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009500B2
    .dw 0x009600B8
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(171,154), (184,150), (188,152)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009600B8
    .dw 0x009800BC
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(171,154), (188,152), (190,155)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009800BC
    .dw 0x009B00BE
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(171,154), (190,155), (191,157)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009B00BE
    .dw 0x009D00BF
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(171,154), (191,157), (189,161)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009D00BF
    .dw 0x00A100BD
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(171,154), (189,161), (187,165)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00A100BD
    .dw 0x00A500BB
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(171,154), (187,165), (183,169)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00A500BB
    .dw 0x00A900B7
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(171,154), (183,169), (178,172)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00A900B7
    .dw 0x00AC00B2
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(171,154), (178,172), (171,173)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00AC00B2
    .dw 0x00AD00AB
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(171,154), (171,173), (164,172)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00AD00AB
    .dw 0x00AC00A4
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(171,154), (164,172), (158,170)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00AC00A4
    .dw 0x00AA009E
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(171,154), (158,170), (153,165)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00AA009E
    .dw 0x00A50099
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(171,154), (153,165), (150,161)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00A50099
    .dw 0x00A10096
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(171,154), (150,161), (148,157)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x00A10096
    .dw 0x009D0094
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(171,154), (148,157), (150,155)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009D0094
    .dw 0x009B0096
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(171,154), (150,155), (153,153)]
    .dw 0x200000FF
    .dw 0x009A00AB
    .dw 0x009B0096
    .dw 0x00990099
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 14 (rec14, 97 polys) ----
Frame14_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(157,123), (117,120), (118,110)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00780075
    .dw 0x006E0076
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(157,123), (118,110), (119,99)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x006E0076
    .dw 0x00630077
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(157,123), (119,99), (121,91)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00630077
    .dw 0x005B0079
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(157,123), (121,91), (124,83)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x005B0079
    .dw 0x0053007C
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(157,123), (124,83), (129,76)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x0053007C
    .dw 0x004C0081
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(157,123), (129,76), (138,72)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x004C0081
    .dw 0x0048008A
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(157,123), (138,72), (149,71)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x0048008A
    .dw 0x00470095
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(157,123), (149,71), (162,71)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00470095
    .dw 0x004700A2
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(157,123), (162,71), (176,72)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x004700A2
    .dw 0x004800B0
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(157,123), (176,72), (187,74)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x004800B0
    .dw 0x004A00BB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(157,123), (187,74), (197,79)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x004A00BB
    .dw 0x004F00C5
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(157,123), (197,79), (203,86)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x004F00C5
    .dw 0x005600CB
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(157,123), (203,86), (207,95)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x005600CB
    .dw 0x005F00CF
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(157,123), (207,95), (208,104)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x005F00CF
    .dw 0x006800D0
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(157,123), (208,104), (208,114)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x006800D0
    .dw 0x007200D0
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(157,123), (208,114), (207,124)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x007200D0
    .dw 0x007C00CF
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(157,123), (207,124), (205,135)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x007C00CF
    .dw 0x008700CD
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(157,123), (205,135), (202,145)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x008700CD
    .dw 0x009100CA
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(157,123), (202,145), (198,156)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x009100CA
    .dw 0x009C00C6
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(157,123), (198,156), (193,165)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x009C00C6
    .dw 0x00A500C1
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(157,123), (193,165), (188,172)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00A500C1
    .dw 0x00AC00BC
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(157,123), (188,172), (181,178)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00AC00BC
    .dw 0x00B200B5
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(157,123), (181,178), (175,182)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00B200B5
    .dw 0x00B600AF
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(157,123), (175,182), (170,185)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00B600AF
    .dw 0x00B900AA
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(157,123), (170,185), (163,188)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00B900AA
    .dw 0x00BC00A3
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(157,123), (163,188), (154,188)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00BC00A3
    .dw 0x00BC009A
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(157,123), (154,188), (147,186)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00BC009A
    .dw 0x00BA0093
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(157,123), (147,186), (141,183)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00BA0093
    .dw 0x00B7008D
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(157,123), (141,183), (136,179)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00B7008D
    .dw 0x00B30088
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(157,123), (136,179), (132,174)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00B30088
    .dw 0x00AE0084
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(157,123), (132,174), (127,168)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00AE0084
    .dw 0x00A8007F
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(157,123), (127,168), (123,161)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00A8007F
    .dw 0x00A1007B
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(157,123), (123,161), (120,152)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00A1007B
    .dw 0x00980078
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(157,123), (120,152), (118,140)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00980078
    .dw 0x008C0076
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(157,123), (118,140), (117,130)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x008C0076
    .dw 0x00820075
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(157,123), (117,130), (117,120)]
    .dw 0x2099CCFF
    .dw 0x007B009D
    .dw 0x00820075
    .dw 0x00780075
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(138,112), (130,111), (148,113)]
    .dw 0x20FFFFFF
    .dw 0x0070008A
    .dw 0x006F0082
    .dw 0x00710094
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(138,112), (147,113), (145,113)]
    .dw 0x20FFFFFF
    .dw 0x0070008A
    .dw 0x00710093
    .dw 0x00710091
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(138,112), (145,113), (142,113)]
    .dw 0x20FFFFFF
    .dw 0x0070008A
    .dw 0x00710091
    .dw 0x0071008E
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(138,112), (142,113), (138,114)]
    .dw 0x20FFFFFF
    .dw 0x0070008A
    .dw 0x0071008E
    .dw 0x0072008A
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(138,112), (138,114), (135,113)]
    .dw 0x20FFFFFF
    .dw 0x0070008A
    .dw 0x0072008A
    .dw 0x00710087
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(138,112), (135,113), (132,113)]
    .dw 0x20FFFFFF
    .dw 0x0070008A
    .dw 0x00710087
    .dw 0x00710084
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(138,112), (132,113), (131,112)]
    .dw 0x20FFFFFF
    .dw 0x0070008A
    .dw 0x00710084
    .dw 0x00700083
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(138,112), (131,112), (130,111)]
    .dw 0x20FFFFFF
    .dw 0x0070008A
    .dw 0x00700083
    .dw 0x006F0082
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (172,113), (193,113)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007100AC
    .dw 0x007100C1
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (193,113), (192,114)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007100C1
    .dw 0x007200C0
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (192,114), (190,115)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007200C0
    .dw 0x007300BE
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (190,115), (187,115)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007300BE
    .dw 0x007300BB
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (187,115), (183,116)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007300BB
    .dw 0x007400B7
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (183,116), (179,115)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007400B7
    .dw 0x007300B3
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (179,115), (173,114)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007300B3
    .dw 0x007200AD
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(182,114), (176,114), (172,113)]
    .dw 0x20FFFFFF
    .dw 0x007200B6
    .dw 0x007200B0
    .dw 0x007100AC
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(135,92), (127,91), (132,88)]
    .dw 0x20403020
    .dw 0x005C0087
    .dw 0x005B007F
    .dw 0x00580084
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(135,92), (132,88), (140,89)]
    .dw 0x20403020
    .dw 0x005C0087
    .dw 0x00580084
    .dw 0x0059008C
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(135,92), (140,89), (150,91)]
    .dw 0x20403020
    .dw 0x005C0087
    .dw 0x0059008C
    .dw 0x005B0096
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(135,92), (150,91), (141,93)]
    .dw 0x20403020
    .dw 0x005C0087
    .dw 0x005B0096
    .dw 0x005D008D
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(135,92), (141,93), (151,97)]
    .dw 0x20403020
    .dw 0x005C0087
    .dw 0x005D008D
    .dw 0x00610097
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(135,92), (151,97), (125,98)]
    .dw 0x20403020
    .dw 0x005C0087
    .dw 0x00610097
    .dw 0x0062007D
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(135,92), (125,98), (128,94)]
    .dw 0x20403020
    .dw 0x005C0087
    .dw 0x0062007D
    .dw 0x005E0080
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(135,92), (128,94), (123,95)]
    .dw 0x20403020
    .dw 0x005C0087
    .dw 0x005E0080
    .dw 0x005F007B
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(135,92), (123,95), (134,92)]
    .dw 0x20403020
    .dw 0x005C0087
    .dw 0x005F007B
    .dw 0x005C0086
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(189,93), (172,91), (184,89)]
    .dw 0x20403020
    .dw 0x005D00BD
    .dw 0x005B00AC
    .dw 0x005900B8
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(189,93), (184,89), (193,90)]
    .dw 0x20403020
    .dw 0x005D00BD
    .dw 0x005900B8
    .dw 0x005A00C1
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(189,93), (193,90), (199,92)]
    .dw 0x20403020
    .dw 0x005D00BD
    .dw 0x005A00C1
    .dw 0x005C00C7
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(189,93), (199,92), (202,97)]
    .dw 0x20403020
    .dw 0x005D00BD
    .dw 0x005C00C7
    .dw 0x006100CA
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(189,93), (202,97), (197,96)]
    .dw 0x20403020
    .dw 0x005D00BD
    .dw 0x006100CA
    .dw 0x006000C5
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(189,93), (197,96), (191,94)]
    .dw 0x20403020
    .dw 0x005D00BD
    .dw 0x006000C5
    .dw 0x005E00BF
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(189,93), (200,99), (170,97)]
    .dw 0x20403020
    .dw 0x005D00BD
    .dw 0x006300C8
    .dw 0x006100AA
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(189,93), (170,97), (183,94)]
    .dw 0x20403020
    .dw 0x005D00BD
    .dw 0x006100AA
    .dw 0x005E00B7
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(189,93), (183,94), (172,91)]
    .dw 0x20403020
    .dw 0x005D00BD
    .dw 0x005E00B7
    .dw 0x005B00AC
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(156,134), (156,143), (143,139)]
    .dw 0x207799DD
    .dw 0x0086009C
    .dw 0x008F009C
    .dw 0x008B008F
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(156,134), (143,139), (171,140)]
    .dw 0x207799DD
    .dw 0x0086009C
    .dw 0x008B008F
    .dw 0x008C00AB
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(156,134), (171,140), (159,107)]
    .dw 0x207799DD
    .dw 0x0086009C
    .dw 0x008C00AB
    .dw 0x006B009F
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(156,134), (159,107), (158,113)]
    .dw 0x207799DD
    .dw 0x0086009C
    .dw 0x006B009F
    .dw 0x0071009E
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(156,134), (158,113), (158,118)]
    .dw 0x207799DD
    .dw 0x0086009C
    .dw 0x0071009E
    .dw 0x0076009E
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(156,134), (158,118), (157,123)]
    .dw 0x207799DD
    .dw 0x0086009C
    .dw 0x0076009E
    .dw 0x007B009D
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(156,134), (157,123), (157,128)]
    .dw 0x207799DD
    .dw 0x0086009C
    .dw 0x007B009D
    .dw 0x0080009D
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(156,154), (138,152), (140,151)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x0098008A
    .dw 0x0097008C
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(156,154), (140,151), (144,150)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x0097008C
    .dw 0x00960090
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(156,154), (144,150), (150,149)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x00960090
    .dw 0x00950096
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(156,154), (150,149), (156,150)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x00950096
    .dw 0x0096009C
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(156,154), (156,150), (163,150)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x0096009C
    .dw 0x009600A3
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(156,154), (163,150), (170,151)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x009600A3
    .dw 0x009700AA
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(156,154), (170,151), (174,153)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x009700AA
    .dw 0x009900AE
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(156,154), (174,153), (177,155)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x009900AE
    .dw 0x009B00B1
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(156,154), (177,155), (179,157)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x009B00B1
    .dw 0x009D00B3
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(156,154), (179,157), (176,160)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x009D00B3
    .dw 0x00A000B0
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(156,154), (176,160), (173,163)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x00A000B0
    .dw 0x00A300AD
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(156,154), (173,163), (168,167)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x00A300AD
    .dw 0x00A700A8
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(156,154), (168,167), (162,169)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x00A700A8
    .dw 0x00A900A2
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(156,154), (162,169), (155,169)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x00A900A2
    .dw 0x00A9009B
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(156,154), (155,169), (149,168)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x00A9009B
    .dw 0x00A80095
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(156,154), (149,168), (144,165)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x00A80095
    .dw 0x00A50090
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(156,154), (144,165), (140,161)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x00A50090
    .dw 0x00A1008C
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(156,154), (140,161), (138,158)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x00A1008C
    .dw 0x009E008A
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(156,154), (138,158), (136,154)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x009E008A
    .dw 0x009A0088
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(156,154), (136,154), (138,152)]
    .dw 0x200000FF
    .dw 0x009A009C
    .dw 0x009A0088
    .dw 0x0098008A
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 15 (rec15, 95 polys) ----
Frame15_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(150,123), (118,118), (119,108)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00760076
    .dw 0x006C0077
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(150,123), (119,108), (119,98)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x006C0077
    .dw 0x00620077
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(150,123), (119,98), (120,90)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00620077
    .dw 0x005A0078
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(150,123), (120,90), (123,82)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x005A0078
    .dw 0x0052007B
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(150,123), (123,82), (128,76)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x0052007B
    .dw 0x004C0080
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(150,123), (128,76), (136,72)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x004C0080
    .dw 0x00480088
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(150,123), (136,72), (146,71)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00480088
    .dw 0x00470092
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(150,123), (146,71), (158,71)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00470092
    .dw 0x0047009E
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(150,123), (158,71), (172,73)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x0047009E
    .dw 0x004900AC
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(150,123), (172,73), (184,75)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x004900AC
    .dw 0x004B00B8
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(150,123), (184,75), (195,80)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x004B00B8
    .dw 0x005000C3
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(150,123), (195,80), (202,87)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x005000C3
    .dw 0x005700CA
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(150,123), (202,87), (206,96)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x005700CA
    .dw 0x006000CE
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(150,123), (206,96), (207,105)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x006000CE
    .dw 0x006900CF
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(150,123), (207,105), (207,116)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x006900CF
    .dw 0x007400CF
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(150,123), (207,116), (206,126)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x007400CF
    .dw 0x007E00CE
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(150,123), (206,126), (203,136)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x007E00CE
    .dw 0x008800CB
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(150,123), (203,136), (200,147)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x008800CB
    .dw 0x009300C8
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(150,123), (200,147), (195,158)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x009300C8
    .dw 0x009E00C3
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(150,123), (195,158), (189,166)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x009E00C3
    .dw 0x00A600BD
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(150,123), (189,166), (183,173)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00A600BD
    .dw 0x00AD00B7
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(150,123), (183,173), (175,179)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00AD00B7
    .dw 0x00B300AF
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(150,123), (175,179), (168,182)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00B300AF
    .dw 0x00B600A8
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(150,123), (168,182), (162,185)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00B600A8
    .dw 0x00B900A2
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(150,123), (162,185), (155,186)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00B900A2
    .dw 0x00BA009B
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(150,123), (155,186), (146,186)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00BA009B
    .dw 0x00BA0092
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(150,123), (146,186), (139,184)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00BA0092
    .dw 0x00B8008B
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(150,123), (139,184), (134,181)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00B8008B
    .dw 0x00B50086
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(150,123), (134,181), (131,177)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00B50086
    .dw 0x00B10083
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(150,123), (131,177), (127,172)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00B10083
    .dw 0x00AC007F
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(150,123), (127,172), (124,166)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00AC007F
    .dw 0x00A6007C
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(150,123), (124,166), (121,159)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00A6007C
    .dw 0x009F0079
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(150,123), (121,159), (119,149)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x009F0079
    .dw 0x00950077
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(150,123), (119,149), (118,138)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00950077
    .dw 0x008A0076
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(150,123), (118,138), (118,128)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x008A0076
    .dw 0x00800076
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(150,123), (118,128), (118,118)]
    .dw 0x2099CCFF
    .dw 0x007B0096
    .dw 0x00800076
    .dw 0x00760076
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(135,111), (127,110), (145,112)]
    .dw 0x20FFFFFF
    .dw 0x006F0087
    .dw 0x006E007F
    .dw 0x00700091
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(135,111), (144,112), (141,112)]
    .dw 0x20FFFFFF
    .dw 0x006F0087
    .dw 0x00700090
    .dw 0x0070008D
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(135,111), (141,112), (138,113)]
    .dw 0x20FFFFFF
    .dw 0x006F0087
    .dw 0x0070008D
    .dw 0x0071008A
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(135,111), (138,113), (135,113)]
    .dw 0x20FFFFFF
    .dw 0x006F0087
    .dw 0x0071008A
    .dw 0x00710087
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(135,111), (135,113), (131,112)]
    .dw 0x20FFFFFF
    .dw 0x006F0087
    .dw 0x00710087
    .dw 0x00700083
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(135,111), (131,112), (128,111)]
    .dw 0x20FFFFFF
    .dw 0x006F0087
    .dw 0x00700083
    .dw 0x006F0080
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(135,111), (129,111), (127,110)]
    .dw 0x20FFFFFF
    .dw 0x006F0087
    .dw 0x006F0081
    .dw 0x006E007F
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(177,115), (169,114), (188,114)]
    .dw 0x20FFFFFF
    .dw 0x007300B1
    .dw 0x007200A9
    .dw 0x007200BC
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(177,115), (188,114), (186,115)]
    .dw 0x20FFFFFF
    .dw 0x007300B1
    .dw 0x007200BC
    .dw 0x007300BA
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(177,115), (186,115), (185,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B1
    .dw 0x007300BA
    .dw 0x007400B9
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(177,115), (185,116), (182,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B1
    .dw 0x007400B9
    .dw 0x007400B6
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(177,115), (182,116), (178,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B1
    .dw 0x007400B6
    .dw 0x007400B2
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(177,115), (178,116), (174,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B1
    .dw 0x007400B2
    .dw 0x007400AE
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(177,115), (174,116), (171,115)]
    .dw 0x20FFFFFF
    .dw 0x007300B1
    .dw 0x007400AE
    .dw 0x007300AB
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(177,115), (171,115), (168,114)]
    .dw 0x20FFFFFF
    .dw 0x007300B1
    .dw 0x007300AB
    .dw 0x007200A8
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(130,91), (124,89), (128,87)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x0059007C
    .dw 0x00570080
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(130,91), (128,87), (135,88)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x00570080
    .dw 0x00580087
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(130,91), (135,88), (144,91)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x00580087
    .dw 0x005B0090
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(130,91), (144,91), (135,92)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x005B0090
    .dw 0x005C0087
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(130,91), (135,92), (145,97)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x005C0087
    .dw 0x00610091
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(130,91), (145,97), (122,96)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x00610091
    .dw 0x0060007A
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(130,91), (122,96), (121,93)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x0060007A
    .dw 0x005D0079
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(130,91), (129,91), (124,89)]
    .dw 0x20403020
    .dw 0x005B0082
    .dw 0x005B0081
    .dw 0x0059007C
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(184,95), (167,92), (178,91)]
    .dw 0x20403020
    .dw 0x005F00B8
    .dw 0x005C00A7
    .dw 0x005B00B2
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(184,95), (178,91), (188,91)]
    .dw 0x20403020
    .dw 0x005F00B8
    .dw 0x005B00B2
    .dw 0x005B00BC
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(184,95), (188,91), (195,94)]
    .dw 0x20403020
    .dw 0x005F00B8
    .dw 0x005B00BC
    .dw 0x005E00C3
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(184,95), (195,94), (186,95)]
    .dw 0x20403020
    .dw 0x005F00B8
    .dw 0x005E00C3
    .dw 0x005F00BA
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(184,95), (186,95), (192,97)]
    .dw 0x20403020
    .dw 0x005F00B8
    .dw 0x005F00BA
    .dw 0x006100C0
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(184,95), (192,97), (199,99)]
    .dw 0x20403020
    .dw 0x005F00B8
    .dw 0x006100C0
    .dw 0x006300C7
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(184,95), (199,99), (196,101)]
    .dw 0x20403020
    .dw 0x005F00B8
    .dw 0x006300C7
    .dw 0x006500C4
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(184,95), (196,101), (165,98)]
    .dw 0x20403020
    .dw 0x005F00B8
    .dw 0x006500C4
    .dw 0x006200A5
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(184,95), (165,98), (177,95)]
    .dw 0x20403020
    .dw 0x005F00B8
    .dw 0x006200A5
    .dw 0x005F00B1
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(184,95), (177,95), (167,92)]
    .dw 0x20403020
    .dw 0x005F00B8
    .dw 0x005F00B1
    .dw 0x005C00A7
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(148,134), (147,139), (149,142)]
    .dw 0x207799DD
    .dw 0x00860094
    .dw 0x008B0093
    .dw 0x008E0095
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(148,134), (149,142), (137,138)]
    .dw 0x207799DD
    .dw 0x00860094
    .dw 0x008E0095
    .dw 0x008A0089
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(148,134), (137,138), (163,141)]
    .dw 0x207799DD
    .dw 0x00860094
    .dw 0x008A0089
    .dw 0x008D00A3
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(148,134), (163,141), (154,107)]
    .dw 0x207799DD
    .dw 0x00860094
    .dw 0x008D00A3
    .dw 0x006B009A
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(148,134), (154,107), (153,113)]
    .dw 0x207799DD
    .dw 0x00860094
    .dw 0x006B009A
    .dw 0x00710099
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(148,134), (153,113), (151,118)]
    .dw 0x207799DD
    .dw 0x00860094
    .dw 0x00710099
    .dw 0x00760097
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(146,156), (132,155), (132,153)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x009B0084
    .dw 0x00990084
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(146,156), (132,153), (132,152)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x00990084
    .dw 0x00980084
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(146,156), (132,152), (133,150)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x00980084
    .dw 0x00960085
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(146,156), (133,150), (136,149)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x00960085
    .dw 0x00950088
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(146,156), (136,149), (140,149)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x00950088
    .dw 0x0095008C
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(146,156), (140,149), (146,151)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x0095008C
    .dw 0x00970092
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(146,156), (146,151), (152,150)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x00970092
    .dw 0x00960098
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(146,156), (152,150), (159,153)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x00960098
    .dw 0x0099009F
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(146,156), (159,153), (164,155)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x0099009F
    .dw 0x009B00A4
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(146,156), (164,155), (168,156)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x009B00A4
    .dw 0x009C00A8
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(146,156), (168,156), (170,158)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x009C00A8
    .dw 0x009E00AA
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(146,156), (170,158), (167,160)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x009E00AA
    .dw 0x00A000A7
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(146,156), (167,160), (163,162)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x00A000A7
    .dw 0x00A200A3
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(146,156), (163,162), (158,164)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x00A200A3
    .dw 0x00A4009E
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(146,156), (158,164), (152,165)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x00A4009E
    .dw 0x00A50098
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(146,156), (152,165), (145,165)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x00A50098
    .dw 0x00A50091
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(146,156), (145,165), (140,163)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x00A50091
    .dw 0x00A3008C
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(146,156), (140,163), (136,161)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x00A3008C
    .dw 0x00A10088
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(146,156), (136,161), (133,158)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x00A10088
    .dw 0x009E0085
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(146,156), (133,158), (132,155)]
    .dw 0x200000FF
    .dw 0x009C0092
    .dw 0x009E0085
    .dw 0x009B0084
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 16 (rec16, 102 polys) ----
Frame16_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(145,123), (118,116), (119,107)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00740076
    .dw 0x006B0077
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(145,123), (119,107), (119,97)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x006B0077
    .dw 0x00610077
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(145,123), (119,97), (120,89)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00610077
    .dw 0x00590078
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(145,123), (120,89), (122,81)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00590078
    .dw 0x0051007A
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(145,123), (122,81), (127,76)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x0051007A
    .dw 0x004C007F
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(145,123), (127,76), (134,72)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x004C007F
    .dw 0x00480086
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(145,123), (134,72), (143,71)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00480086
    .dw 0x0047008F
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(145,123), (143,71), (155,72)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x0047008F
    .dw 0x0048009B
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(145,123), (155,72), (169,73)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x0048009B
    .dw 0x004900A9
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(145,123), (169,73), (181,76)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x004900A9
    .dw 0x004C00B5
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(145,123), (181,76), (192,82)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x004C00B5
    .dw 0x005200C0
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(145,123), (192,82), (200,89)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x005200C0
    .dw 0x005900C8
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(145,123), (200,89), (204,98)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x005900C8
    .dw 0x006200CC
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(145,123), (204,98), (206,107)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x006200CC
    .dw 0x006B00CE
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(145,123), (206,107), (206,117)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x006B00CE
    .dw 0x007500CE
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(145,123), (206,117), (204,127)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x007500CE
    .dw 0x007F00CC
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(145,123), (204,127), (201,137)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x007F00CC
    .dw 0x008900C9
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(145,123), (201,137), (197,148)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x008900C9
    .dw 0x009400C5
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(145,123), (197,148), (192,158)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x009400C5
    .dw 0x009E00C0
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(145,123), (192,158), (186,167)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x009E00C0
    .dw 0x00A700BA
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(145,123), (186,167), (178,173)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00A700BA
    .dw 0x00AD00B2
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(145,123), (178,173), (170,178)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00AD00B2
    .dw 0x00B200AA
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(145,123), (170,178), (163,181)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00B200AA
    .dw 0x00B500A3
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(145,123), (163,181), (156,184)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00B500A3
    .dw 0x00B8009C
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(145,123), (156,184), (149,185)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00B8009C
    .dw 0x00B90095
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(145,123), (149,185), (141,184)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00B90095
    .dw 0x00B8008D
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(145,123), (141,184), (135,182)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00B8008D
    .dw 0x00B60087
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(145,123), (135,182), (130,179)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00B60087
    .dw 0x00B30082
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(145,123), (130,179), (127,174)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00B30082
    .dw 0x00AE007F
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(145,123), (127,174), (125,170)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00AE007F
    .dw 0x00AA007D
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(145,123), (125,170), (122,163)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00AA007D
    .dw 0x00A3007A
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(145,123), (122,163), (120,156)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00A3007A
    .dw 0x009C0078
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(145,123), (120,156), (119,147)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x009C0078
    .dw 0x00930077
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(145,123), (119,147), (118,136)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00930077
    .dw 0x00880076
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(145,123), (118,136), (118,126)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x00880076
    .dw 0x007E0076
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(145,123), (118,126), (118,116)]
    .dw 0x2099CCFF
    .dw 0x007B0091
    .dw 0x007E0076
    .dw 0x00740076
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(132,111), (125,110), (125,109)]
    .dw 0x20FFFFFF
    .dw 0x006F0084
    .dw 0x006E007D
    .dw 0x006D007D
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(132,111), (125,109), (142,111)]
    .dw 0x20FFFFFF
    .dw 0x006F0084
    .dw 0x006D007D
    .dw 0x006F008E
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(132,111), (142,111), (141,112)]
    .dw 0x20FFFFFF
    .dw 0x006F0084
    .dw 0x006F008E
    .dw 0x0070008D
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(132,111), (141,112), (138,112)]
    .dw 0x20FFFFFF
    .dw 0x006F0084
    .dw 0x0070008D
    .dw 0x0070008A
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(132,111), (138,112), (135,112)]
    .dw 0x20FFFFFF
    .dw 0x006F0084
    .dw 0x0070008A
    .dw 0x00700087
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(132,111), (135,112), (132,113)]
    .dw 0x20FFFFFF
    .dw 0x006F0084
    .dw 0x00700087
    .dw 0x00710084
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(132,111), (132,113), (128,112)]
    .dw 0x20FFFFFF
    .dw 0x006F0084
    .dw 0x00710084
    .dw 0x00700080
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(132,111), (128,112), (127,111)]
    .dw 0x20FFFFFF
    .dw 0x006F0084
    .dw 0x00700080
    .dw 0x006F007F
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(132,111), (127,111), (125,110)]
    .dw 0x20FFFFFF
    .dw 0x006F0084
    .dw 0x006F007F
    .dw 0x006E007D
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (164,114), (184,116)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007200A4
    .dw 0x007400B8
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (184,116), (182,116)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007400B8
    .dw 0x007400B6
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (182,116), (180,117)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007400B6
    .dw 0x007500B4
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (180,117), (177,117)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007500B4
    .dw 0x007500B1
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (177,117), (174,117)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007500B1
    .dw 0x007500AE
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (174,117), (170,116)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007500AE
    .dw 0x007400AA
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (170,116), (165,115)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007400AA
    .dw 0x007300A5
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (167,115), (164,114)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007300A7
    .dw 0x007200A4
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(128,91), (122,89), (126,87)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x0059007A
    .dw 0x0057007E
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(128,91), (126,87), (132,88)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x0057007E
    .dw 0x00580084
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(128,91), (132,88), (141,91)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x00580084
    .dw 0x005B008D
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(128,91), (141,91), (133,92)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x005B008D
    .dw 0x005C0085
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(128,91), (133,92), (142,97)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x005C0085
    .dw 0x0061008E
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(128,91), (142,97), (120,96)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x0061008E
    .dw 0x00600078
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(128,91), (120,96), (120,93)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x00600078
    .dw 0x005D0078
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(128,91), (120,93), (122,92)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x005D0078
    .dw 0x005C007A
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(128,91), (122,92), (126,91)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x005C007A
    .dw 0x005B007E
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(128,91), (126,91), (122,89)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x005B007E
    .dw 0x0059007A
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(180,95), (163,92), (174,91)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x005C00A3
    .dw 0x005B00AE
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(180,95), (174,91), (184,92)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x005B00AE
    .dw 0x005C00B8
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(180,95), (184,92), (191,95)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x005C00B8
    .dw 0x005F00BF
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(180,95), (191,95), (195,100)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x005F00BF
    .dw 0x006400C3
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(180,95), (195,100), (188,98)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x006400C3
    .dw 0x006200BC
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(180,95), (188,98), (182,96)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x006200BC
    .dw 0x006000B6
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(180,95), (182,96), (192,102)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x006000B6
    .dw 0x006600C0
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(180,95), (192,102), (161,98)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x006600C0
    .dw 0x006200A1
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(180,95), (161,98), (173,95)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x006200A1
    .dw 0x005F00AD
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(180,95), (173,95), (163,92)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x005F00AD
    .dw 0x005C00A3
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(142,134), (142,138), (144,142)]
    .dw 0x207799DD
    .dw 0x0086008E
    .dw 0x008A008E
    .dw 0x008E0090
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(142,134), (144,142), (133,138)]
    .dw 0x207799DD
    .dw 0x0086008E
    .dw 0x008E0090
    .dw 0x008A0085
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(142,134), (133,138), (158,141)]
    .dw 0x207799DD
    .dw 0x0086008E
    .dw 0x008A0085
    .dw 0x008D009E
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(142,134), (158,141), (150,107)]
    .dw 0x207799DD
    .dw 0x0086008E
    .dw 0x008D009E
    .dw 0x006B0096
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(142,134), (150,107), (148,113)]
    .dw 0x207799DD
    .dw 0x0086008E
    .dw 0x006B0096
    .dw 0x00710094
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(142,134), (148,113), (147,118)]
    .dw 0x207799DD
    .dw 0x0086008E
    .dw 0x00710094
    .dw 0x00760093
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(142,134), (147,118), (145,123)]
    .dw 0x207799DD
    .dw 0x0086008E
    .dw 0x00760093
    .dw 0x007B0091
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(142,134), (145,123), (144,128)]
    .dw 0x207799DD
    .dw 0x0086008E
    .dw 0x007B0091
    .dw 0x00800090
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(142,134), (142,140), (143,141)]
    .dw 0x207799DD
    .dw 0x0086008E
    .dw 0x008C008E
    .dw 0x008D008F
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(140,156), (128,154), (127,151)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x009A0080
    .dw 0x0097007F
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(140,156), (127,151), (128,150)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x0097007F
    .dw 0x00960080
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(140,156), (128,150), (129,149)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x00960080
    .dw 0x00950081
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(140,156), (129,149), (131,148)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x00950081
    .dw 0x00940083
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(140,156), (131,148), (135,148)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x00940083
    .dw 0x00940087
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(140,156), (135,148), (140,150)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x00940087
    .dw 0x0096008C
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(140,156), (140,150), (146,150)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x0096008C
    .dw 0x00960092
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(140,156), (146,150), (153,153)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x00960092
    .dw 0x00990099
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(140,156), (153,153), (158,155)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x00990099
    .dw 0x009B009E
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(140,156), (158,155), (162,156)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x009B009E
    .dw 0x009C00A2
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(140,156), (162,156), (164,158)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x009C00A2
    .dw 0x009E00A4
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(140,156), (164,158), (161,159)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x009E00A4
    .dw 0x009F00A1
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(140,156), (161,159), (158,161)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x009F00A1
    .dw 0x00A1009E
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(140,156), (158,161), (152,163)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x00A1009E
    .dw 0x00A30098
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(140,156), (152,163), (146,165)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x00A30098
    .dw 0x00A50092
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(140,156), (146,165), (139,164)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x00A50092
    .dw 0x00A4008B
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(140,156), (139,164), (134,162)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x00A4008B
    .dw 0x00A20086
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(140,156), (134,162), (131,160)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x00A20086
    .dw 0x00A00083
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(140,156), (131,160), (129,156)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x00A00083
    .dw 0x009C0081
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(140,156), (129,156), (128,154)]
    .dw 0x200000FF
    .dw 0x009C008C
    .dw 0x009C0081
    .dw 0x009A0080
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 17 (rec17, 100 polys) ----
Frame17_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(142,122), (118,115), (118,106)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00730076
    .dw 0x006A0076
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(142,122), (118,106), (118,96)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x006A0076
    .dw 0x00600076
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(142,122), (118,96), (119,88)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00600076
    .dw 0x00580077
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(142,122), (119,88), (121,81)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00580077
    .dw 0x00510079
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(142,122), (121,81), (125,75)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00510079
    .dw 0x004B007D
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(142,122), (125,75), (133,71)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x004B007D
    .dw 0x00470085
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(142,122), (133,71), (142,70)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00470085
    .dw 0x0046008E
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(142,122), (142,70), (154,71)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x0046008E
    .dw 0x0047009A
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(142,122), (154,71), (167,73)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x0047009A
    .dw 0x004900A7
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(142,122), (167,73), (180,76)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x004900A7
    .dw 0x004C00B4
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(142,122), (180,76), (191,82)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x004C00B4
    .dw 0x005200BF
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(142,122), (191,82), (199,90)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x005200BF
    .dw 0x005A00C7
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(142,122), (199,90), (203,99)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x005A00C7
    .dw 0x006300CB
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(142,122), (203,99), (205,108)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x006300CB
    .dw 0x006C00CD
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(142,122), (205,108), (205,118)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x006C00CD
    .dw 0x007600CD
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(142,122), (205,118), (203,128)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x007600CD
    .dw 0x008000CB
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(142,122), (203,128), (200,138)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x008000CB
    .dw 0x008A00C8
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(142,122), (200,138), (197,148)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x008A00C8
    .dw 0x009400C5
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(142,122), (197,148), (191,159)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x009400C5
    .dw 0x009F00BF
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(142,122), (191,159), (184,167)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x009F00BF
    .dw 0x00A700B8
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(142,122), (184,167), (176,173)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00A700B8
    .dw 0x00AD00B0
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(142,122), (176,173), (168,178)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00AD00B0
    .dw 0x00B200A8
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(142,122), (168,178), (161,181)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00B200A8
    .dw 0x00B500A1
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(142,122), (161,181), (154,184)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00B500A1
    .dw 0x00B8009A
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(142,122), (154,184), (146,185)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00B8009A
    .dw 0x00B90092
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(142,122), (146,185), (138,184)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00B90092
    .dw 0x00B8008A
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(142,122), (138,184), (132,181)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00B8008A
    .dw 0x00B50084
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(142,122), (132,181), (128,178)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00B50084
    .dw 0x00B20080
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(142,122), (128,178), (125,173)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00B20080
    .dw 0x00AD007D
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(142,122), (125,173), (123,168)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00AD007D
    .dw 0x00A8007B
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(142,122), (123,168), (120,161)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00A8007B
    .dw 0x00A10078
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(142,122), (120,161), (119,154)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00A10078
    .dw 0x009A0077
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(142,122), (119,154), (118,145)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x009A0077
    .dw 0x00910076
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(142,122), (118,145), (117,135)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00910076
    .dw 0x00870075
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(142,122), (117,135), (117,125)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x00870075
    .dw 0x007D0075
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(142,122), (117,125), (118,115)]
    .dw 0x2099CCFF
    .dw 0x007A008E
    .dw 0x007D0075
    .dw 0x00730076
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (124,109), (123,108)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006D007C
    .dw 0x006C007B
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (123,108), (139,110)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006C007B
    .dw 0x006E008B
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (140,110), (137,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006E008C
    .dw 0x006F0089
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (137,111), (133,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006F0089
    .dw 0x006F0085
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (133,111), (130,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006F0085
    .dw 0x006F0082
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (130,111), (127,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006F0082
    .dw 0x006F007F
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (127,111), (125,110)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006F007F
    .dw 0x006E007D
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (125,110), (124,109)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006E007D
    .dw 0x006D007C
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(171,116), (165,115), (162,114)]
    .dw 0x20FFFFFF
    .dw 0x007400AB
    .dw 0x007300A5
    .dw 0x007200A2
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(171,116), (162,114), (163,114)]
    .dw 0x20FFFFFF
    .dw 0x007400AB
    .dw 0x007200A2
    .dw 0x007200A3
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(171,116), (163,114), (182,116)]
    .dw 0x20FFFFFF
    .dw 0x007400AB
    .dw 0x007200A3
    .dw 0x007400B6
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(171,116), (182,116), (180,117)]
    .dw 0x20FFFFFF
    .dw 0x007400AB
    .dw 0x007400B6
    .dw 0x007500B4
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(171,116), (180,117), (178,117)]
    .dw 0x20FFFFFF
    .dw 0x007400AB
    .dw 0x007500B4
    .dw 0x007500B2
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(171,116), (178,117), (175,118)]
    .dw 0x20FFFFFF
    .dw 0x007400AB
    .dw 0x007500B2
    .dw 0x007600AF
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(171,116), (175,118), (172,117)]
    .dw 0x20FFFFFF
    .dw 0x007400AB
    .dw 0x007600AF
    .dw 0x007500AC
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(171,116), (172,117), (168,116)]
    .dw 0x20FFFFFF
    .dw 0x007400AB
    .dw 0x007500AC
    .dw 0x007400A8
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(171,116), (168,116), (165,115)]
    .dw 0x20FFFFFF
    .dw 0x007400AB
    .dw 0x007400A8
    .dw 0x007300A5
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(126,91), (120,89), (124,87)]
    .dw 0x20403020
    .dw 0x005B007E
    .dw 0x00590078
    .dw 0x0057007C
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(126,91), (124,87), (130,88)]
    .dw 0x20403020
    .dw 0x005B007E
    .dw 0x0057007C
    .dw 0x00580082
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(126,91), (130,88), (139,90)]
    .dw 0x20403020
    .dw 0x005B007E
    .dw 0x00580082
    .dw 0x005A008B
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(126,91), (139,90), (131,92)]
    .dw 0x20403020
    .dw 0x005B007E
    .dw 0x005A008B
    .dw 0x005C0083
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(126,91), (131,92), (140,96)]
    .dw 0x20403020
    .dw 0x005B007E
    .dw 0x005C0083
    .dw 0x0060008C
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(126,91), (140,96), (119,95)]
    .dw 0x20403020
    .dw 0x005B007E
    .dw 0x0060008C
    .dw 0x005F0077
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(126,91), (119,95), (118,93)]
    .dw 0x20403020
    .dw 0x005B007E
    .dw 0x005F0077
    .dw 0x005D0076
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(126,91), (118,93), (121,92)]
    .dw 0x20403020
    .dw 0x005B007E
    .dw 0x005D0076
    .dw 0x005C0079
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(126,91), (125,91), (120,89)]
    .dw 0x20403020
    .dw 0x005B007E
    .dw 0x005B007D
    .dw 0x00590078
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(179,96), (172,95), (161,92)]
    .dw 0x20403020
    .dw 0x006000B3
    .dw 0x005F00AC
    .dw 0x005C00A1
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(179,96), (161,92), (173,91)]
    .dw 0x20403020
    .dw 0x006000B3
    .dw 0x005C00A1
    .dw 0x005B00AD
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(179,96), (173,91), (183,92)]
    .dw 0x20403020
    .dw 0x006000B3
    .dw 0x005B00AD
    .dw 0x005C00B7
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(179,96), (183,92), (190,96)]
    .dw 0x20403020
    .dw 0x006000B3
    .dw 0x005C00B7
    .dw 0x006000BE
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(179,96), (180,96), (194,101)]
    .dw 0x20403020
    .dw 0x006000B3
    .dw 0x006000B4
    .dw 0x006500C2
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(179,96), (194,101), (187,99)]
    .dw 0x20403020
    .dw 0x006000B3
    .dw 0x006500C2
    .dw 0x006300BB
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(179,96), (187,99), (191,103)]
    .dw 0x20403020
    .dw 0x006000B3
    .dw 0x006300BB
    .dw 0x006700BF
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(179,96), (191,103), (159,98)]
    .dw 0x20403020
    .dw 0x006000B3
    .dw 0x006700BF
    .dw 0x0062009F
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(179,96), (159,98), (172,95)]
    .dw 0x20403020
    .dw 0x006000B3
    .dw 0x0062009F
    .dw 0x005F00AC
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(139,133), (139,137), (141,141)]
    .dw 0x207799DD
    .dw 0x0085008B
    .dw 0x0089008B
    .dw 0x008D008D
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(139,133), (141,141), (130,137)]
    .dw 0x207799DD
    .dw 0x0085008B
    .dw 0x008D008D
    .dw 0x00890082
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(139,133), (130,137), (156,141)]
    .dw 0x207799DD
    .dw 0x0085008B
    .dw 0x00890082
    .dw 0x008D009C
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(139,133), (156,141), (148,106)]
    .dw 0x207799DD
    .dw 0x0085008B
    .dw 0x008D009C
    .dw 0x006A0094
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(139,133), (148,106), (146,113)]
    .dw 0x207799DD
    .dw 0x0085008B
    .dw 0x006A0094
    .dw 0x00710092
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(139,133), (146,113), (144,118)]
    .dw 0x207799DD
    .dw 0x0085008B
    .dw 0x00710092
    .dw 0x00760090
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(139,133), (144,118), (143,122)]
    .dw 0x207799DD
    .dw 0x0085008B
    .dw 0x00760090
    .dw 0x007A008F
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(139,133), (143,122), (141,127)]
    .dw 0x207799DD
    .dw 0x0085008B
    .dw 0x007A008F
    .dw 0x007F008D
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(139,133), (139,140), (140,141)]
    .dw 0x207799DD
    .dw 0x0085008B
    .dw 0x008C008B
    .dw 0x008D008C
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(137,154), (126,152), (125,150)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x0098007E
    .dw 0x0096007D
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(137,154), (125,150), (126,149)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x0096007D
    .dw 0x0095007E
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(137,154), (126,149), (127,148)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x0095007E
    .dw 0x0094007F
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(137,154), (127,148), (128,147)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x0094007F
    .dw 0x00930080
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(137,154), (128,147), (132,147)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x00930080
    .dw 0x00930084
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(137,154), (132,147), (136,149)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x00930084
    .dw 0x00950088
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(137,154), (136,149), (142,149)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x00950088
    .dw 0x0095008E
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(137,154), (142,149), (149,152)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x0095008E
    .dw 0x00980095
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(137,154), (149,152), (154,154)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x00980095
    .dw 0x009A009A
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(137,154), (154,154), (159,155)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x009A009A
    .dw 0x009B009F
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(137,154), (159,155), (161,156)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x009B009F
    .dw 0x009C00A1
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(137,154), (161,156), (158,158)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x009C00A1
    .dw 0x009E009E
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(137,154), (158,158), (154,160)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x009E009E
    .dw 0x00A0009A
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(137,154), (154,160), (148,162)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x00A0009A
    .dw 0x00A20094
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(137,154), (148,162), (142,163)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x00A20094
    .dw 0x00A3008E
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(137,154), (142,163), (136,162)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x00A3008E
    .dw 0x00A20088
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(137,154), (136,162), (131,161)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x00A20088
    .dw 0x00A10083
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(137,154), (131,161), (128,158)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x00A10083
    .dw 0x009E0080
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(137,154), (128,158), (126,155)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x009E0080
    .dw 0x009B007E
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(137,154), (126,155), (126,152)]
    .dw 0x200000FF
    .dw 0x009A0089
    .dw 0x009B007E
    .dw 0x0098007E
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 18 (rec18, 101 polys) ----
Frame18_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(142,121), (118,115), (118,106)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00730076
    .dw 0x006A0076
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(142,121), (118,106), (117,96)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x006A0076
    .dw 0x00600075
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(142,121), (117,96), (118,88)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00600075
    .dw 0x00580076
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(142,121), (118,88), (121,81)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00580076
    .dw 0x00510079
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(142,121), (121,81), (125,75)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00510079
    .dw 0x004B007D
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(142,121), (125,75), (132,72)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x004B007D
    .dw 0x00480084
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(142,121), (132,72), (141,71)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00480084
    .dw 0x0047008D
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(142,121), (141,71), (154,72)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x0047008D
    .dw 0x0048009A
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(142,121), (154,72), (167,73)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x0048009A
    .dw 0x004900A7
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(142,121), (167,73), (179,77)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x004900A7
    .dw 0x004D00B3
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(142,121), (179,77), (191,82)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x004D00B3
    .dw 0x005200BF
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(142,121), (191,82), (199,90)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x005200BF
    .dw 0x005A00C7
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(142,121), (199,90), (203,99)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x005A00C7
    .dw 0x006300CB
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(142,121), (203,99), (205,108)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x006300CB
    .dw 0x006C00CD
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(142,121), (205,108), (205,118)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x006C00CD
    .dw 0x007600CD
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(142,121), (205,118), (203,128)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x007600CD
    .dw 0x008000CB
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(142,121), (203,128), (200,138)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x008000CB
    .dw 0x008A00C8
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(142,121), (200,138), (196,148)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x008A00C8
    .dw 0x009400C4
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(142,121), (196,148), (191,159)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x009400C4
    .dw 0x009F00BF
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(142,121), (191,159), (184,167)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x009F00BF
    .dw 0x00A700B8
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(142,121), (184,167), (177,173)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00A700B8
    .dw 0x00AD00B1
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(142,121), (177,173), (168,178)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00AD00B1
    .dw 0x00B200A8
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(142,121), (168,178), (161,181)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00B200A8
    .dw 0x00B500A1
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(142,121), (161,181), (154,184)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00B500A1
    .dw 0x00B8009A
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(142,121), (154,184), (146,185)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00B8009A
    .dw 0x00B90092
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(142,121), (146,185), (138,184)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00B90092
    .dw 0x00B8008A
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(142,121), (138,184), (131,181)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00B8008A
    .dw 0x00B50083
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(142,121), (131,181), (127,177)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00B50083
    .dw 0x00B1007F
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(142,121), (127,177), (125,173)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00B1007F
    .dw 0x00AD007D
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(142,121), (125,173), (123,168)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00AD007D
    .dw 0x00A8007B
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(142,121), (123,168), (120,162)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00A8007B
    .dw 0x00A20078
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(142,121), (120,162), (118,155)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00A20078
    .dw 0x009B0076
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(142,121), (118,155), (118,146)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x009B0076
    .dw 0x00920076
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(142,121), (118,146), (117,135)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00920076
    .dw 0x00870075
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(142,121), (117,135), (117,125)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x00870075
    .dw 0x007D0075
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(142,121), (117,125), (118,115)]
    .dw 0x2099CCFF
    .dw 0x0079008E
    .dw 0x007D0075
    .dw 0x00730076
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (124,109), (123,108)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006D007C
    .dw 0x006C007B
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (123,108), (140,110)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006C007B
    .dw 0x006E008C
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (140,110), (139,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006E008C
    .dw 0x006F008B
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (139,111), (137,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006F008B
    .dw 0x006F0089
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (137,111), (133,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006F0089
    .dw 0x006F0085
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (133,111), (130,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006F0085
    .dw 0x006F0082
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (130,111), (126,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006F0082
    .dw 0x006F007E
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (126,111), (125,110)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006F007E
    .dw 0x006E007D
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(130,110), (125,110), (124,109)]
    .dw 0x20FFFFFF
    .dw 0x006E0082
    .dw 0x006E007D
    .dw 0x006D007C
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (162,114), (182,116)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007200A2
    .dw 0x007400B6
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (182,116), (180,117)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007400B6
    .dw 0x007500B4
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (180,117), (178,117)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007500B4
    .dw 0x007500B2
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (178,117), (175,117)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007500B2
    .dw 0x007500AF
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (175,117), (171,117)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007500AF
    .dw 0x007500AB
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (171,117), (168,116)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007500AB
    .dw 0x007400A8
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (168,116), (164,115)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007400A8
    .dw 0x007300A4
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (164,115), (161,114)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007300A4
    .dw 0x007200A1
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(126,90), (120,88), (124,87)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x00580078
    .dw 0x0057007C
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(126,90), (124,87), (130,87)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x0057007C
    .dw 0x00570082
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(126,90), (130,87), (139,89)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x00570082
    .dw 0x0059008B
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(126,90), (139,89), (130,91)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x0059008B
    .dw 0x005B0082
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(126,90), (130,91), (140,96)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x005B0082
    .dw 0x0060008C
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(126,90), (140,96), (118,95)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x0060008C
    .dw 0x005F0076
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(126,90), (118,95), (124,91)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x005F0076
    .dw 0x005B007C
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(126,90), (124,91), (118,93)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x005B007C
    .dw 0x005D0076
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(126,90), (118,93), (120,92)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x005D0076
    .dw 0x005C0078
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(126,90), (120,92), (120,88)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x005C0078
    .dw 0x00580078
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(178,96), (171,95), (161,92)]
    .dw 0x20403020
    .dw 0x006000B2
    .dw 0x005F00AB
    .dw 0x005C00A1
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(178,96), (161,92), (172,91)]
    .dw 0x20403020
    .dw 0x006000B2
    .dw 0x005C00A1
    .dw 0x005B00AC
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(178,96), (172,91), (182,92)]
    .dw 0x20403020
    .dw 0x006000B2
    .dw 0x005B00AC
    .dw 0x005C00B6
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(178,96), (182,92), (189,96)]
    .dw 0x20403020
    .dw 0x006000B2
    .dw 0x005C00B6
    .dw 0x006000BD
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(178,96), (180,96), (194,101)]
    .dw 0x20403020
    .dw 0x006000B2
    .dw 0x006000B4
    .dw 0x006500C2
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(178,96), (194,101), (186,99)]
    .dw 0x20403020
    .dw 0x006000B2
    .dw 0x006500C2
    .dw 0x006300BA
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(178,96), (186,99), (190,103)]
    .dw 0x20403020
    .dw 0x006000B2
    .dw 0x006300BA
    .dw 0x006700BE
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(178,96), (190,103), (159,98)]
    .dw 0x20403020
    .dw 0x006000B2
    .dw 0x006700BE
    .dw 0x0062009F
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(178,96), (159,98), (171,95)]
    .dw 0x20403020
    .dw 0x006000B2
    .dw 0x0062009F
    .dw 0x005F00AB
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(139,132), (139,137), (141,141)]
    .dw 0x207799DD
    .dw 0x0084008B
    .dw 0x0089008B
    .dw 0x008D008D
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(139,132), (141,141), (130,136)]
    .dw 0x207799DD
    .dw 0x0084008B
    .dw 0x008D008D
    .dw 0x00880082
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(139,132), (130,136), (156,141)]
    .dw 0x207799DD
    .dw 0x0084008B
    .dw 0x00880082
    .dw 0x008D009C
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(139,132), (156,141), (148,106)]
    .dw 0x207799DD
    .dw 0x0084008B
    .dw 0x008D009C
    .dw 0x006A0094
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(139,132), (148,106), (146,112)]
    .dw 0x207799DD
    .dw 0x0084008B
    .dw 0x006A0094
    .dw 0x00700092
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(139,132), (146,112), (144,117)]
    .dw 0x207799DD
    .dw 0x0084008B
    .dw 0x00700092
    .dw 0x00750090
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(139,132), (144,117), (143,122)]
    .dw 0x207799DD
    .dw 0x0084008B
    .dw 0x00750090
    .dw 0x007A008F
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(139,132), (143,122), (141,126)]
    .dw 0x207799DD
    .dw 0x0084008B
    .dw 0x007A008F
    .dw 0x007E008D
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(139,132), (139,139), (140,140)]
    .dw 0x207799DD
    .dw 0x0084008B
    .dw 0x008B008B
    .dw 0x008C008C
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(136,154), (125,152), (125,149)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x0098007D
    .dw 0x0095007D
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(136,154), (125,149), (125,148)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x0095007D
    .dw 0x0094007D
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(136,154), (125,148), (126,148)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x0094007D
    .dw 0x0094007E
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(136,154), (126,148), (128,147)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x0094007E
    .dw 0x00930080
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(136,154), (128,147), (132,147)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x00930080
    .dw 0x00930084
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(136,154), (132,147), (136,149)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x00930084
    .dw 0x00950088
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(136,154), (136,149), (142,149)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x00950088
    .dw 0x0095008E
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(136,154), (142,149), (149,152)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x0095008E
    .dw 0x00980095
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(136,154), (149,152), (154,154)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x00980095
    .dw 0x009A009A
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(136,154), (154,154), (158,155)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x009A009A
    .dw 0x009B009E
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(136,154), (158,155), (160,156)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x009B009E
    .dw 0x009C00A0
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(136,154), (160,156), (157,158)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x009C00A0
    .dw 0x009E009D
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(136,154), (157,158), (154,160)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x009E009D
    .dw 0x00A0009A
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(136,154), (154,160), (148,162)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x00A0009A
    .dw 0x00A20094
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(136,154), (148,162), (142,162)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x00A20094
    .dw 0x00A2008E
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(136,154), (142,162), (136,162)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x00A2008E
    .dw 0x00A20088
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(136,154), (136,162), (131,160)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x00A20088
    .dw 0x00A00083
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(136,154), (131,160), (128,158)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x00A00083
    .dw 0x009E0080
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(136,154), (128,158), (126,154)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x009E0080
    .dw 0x009A007E
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(136,154), (126,154), (125,152)]
    .dw 0x200000FF
    .dw 0x009A0088
    .dw 0x009A007E
    .dw 0x0098007D
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 19 (rec19, 100 polys) ----
Frame19_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(143,122), (118,116), (118,106)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00740076
    .dw 0x006A0076
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(143,122), (118,106), (118,96)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x006A0076
    .dw 0x00600076
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(143,122), (118,96), (119,88)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00600076
    .dw 0x00580077
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(143,122), (119,88), (121,81)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00580077
    .dw 0x00510079
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(143,122), (121,81), (125,75)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00510079
    .dw 0x004B007D
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(143,122), (125,75), (133,72)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x004B007D
    .dw 0x00480085
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(143,122), (133,72), (142,71)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00480085
    .dw 0x0047008E
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(143,122), (142,71), (154,71)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x0047008E
    .dw 0x0047009A
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(143,122), (154,71), (167,73)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x0047009A
    .dw 0x004900A7
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(143,122), (167,73), (179,76)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x004900A7
    .dw 0x004C00B3
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(143,122), (179,76), (191,82)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x004C00B3
    .dw 0x005200BF
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(143,122), (191,82), (199,89)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x005200BF
    .dw 0x005900C7
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(143,122), (199,89), (203,98)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x005900C7
    .dw 0x006200CB
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(143,122), (203,98), (205,107)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x006200CB
    .dw 0x006B00CD
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(143,122), (205,107), (205,117)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x006B00CD
    .dw 0x007500CD
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(143,122), (205,117), (203,127)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x007500CD
    .dw 0x007F00CB
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(143,122), (203,127), (201,137)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x007F00CB
    .dw 0x008900C9
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(143,122), (201,137), (197,148)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x008900C9
    .dw 0x009400C5
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(143,122), (197,148), (192,158)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x009400C5
    .dw 0x009E00C0
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(143,122), (192,158), (185,167)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x009E00C0
    .dw 0x00A700B9
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(143,122), (185,167), (178,173)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00A700B9
    .dw 0x00AD00B2
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(143,122), (178,173), (169,178)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00AD00B2
    .dw 0x00B200A9
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(143,122), (169,178), (162,181)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00B200A9
    .dw 0x00B500A2
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(143,122), (162,181), (155,183)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00B500A2
    .dw 0x00B7009B
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(143,122), (155,183), (148,185)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00B7009B
    .dw 0x00B90094
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(143,122), (148,185), (140,184)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00B90094
    .dw 0x00B8008C
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(143,122), (140,184), (133,181)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00B8008C
    .dw 0x00B50085
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(143,122), (133,181), (129,178)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00B50085
    .dw 0x00B20081
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(143,122), (129,178), (126,173)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00B20081
    .dw 0x00AD007E
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(143,122), (126,173), (124,169)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00AD007E
    .dw 0x00A9007C
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(143,122), (124,169), (121,162)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00A9007C
    .dw 0x00A20079
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(143,122), (121,162), (120,155)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00A20079
    .dw 0x009B0078
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(143,122), (120,155), (119,146)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x009B0078
    .dw 0x00920077
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(143,122), (119,146), (118,135)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00920077
    .dw 0x00870076
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(143,122), (118,135), (118,125)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x00870076
    .dw 0x007D0076
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(143,122), (118,125), (118,116)]
    .dw 0x2099CCFF
    .dw 0x007A008F
    .dw 0x007D0076
    .dw 0x00740076
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(131,110), (124,109), (124,108)]
    .dw 0x20FFFFFF
    .dw 0x006E0083
    .dw 0x006D007C
    .dw 0x006C007C
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(131,110), (124,108), (140,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0083
    .dw 0x006C007C
    .dw 0x006F008C
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(131,110), (139,111), (137,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0083
    .dw 0x006F008B
    .dw 0x006F0089
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(131,110), (137,111), (134,112)]
    .dw 0x20FFFFFF
    .dw 0x006E0083
    .dw 0x006F0089
    .dw 0x00700086
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(131,110), (134,112), (130,112)]
    .dw 0x20FFFFFF
    .dw 0x006E0083
    .dw 0x00700086
    .dw 0x00700082
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(131,110), (130,112), (127,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0083
    .dw 0x00700082
    .dw 0x006F007F
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(131,110), (127,111), (125,110)]
    .dw 0x20FFFFFF
    .dw 0x006E0083
    .dw 0x006F007F
    .dw 0x006E007D
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(131,110), (125,110), (124,109)]
    .dw 0x20FFFFFF
    .dw 0x006E0083
    .dw 0x006E007D
    .dw 0x006D007C
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (163,114), (162,113)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007200A3
    .dw 0x007100A2
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (162,113), (182,115)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007100A2
    .dw 0x007300B6
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (182,115), (180,116)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007300B6
    .dw 0x007400B4
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (180,116), (178,117)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007400B4
    .dw 0x007500B2
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (178,117), (176,117)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007500B2
    .dw 0x007500B0
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (176,117), (172,117)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007500B0
    .dw 0x007500AC
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (172,117), (168,116)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007500AC
    .dw 0x007400A8
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (168,116), (165,115)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007400A8
    .dw 0x007300A5
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(171,115), (165,115), (163,114)]
    .dw 0x20FFFFFF
    .dw 0x007300AB
    .dw 0x007300A5
    .dw 0x007200A3
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(126,90), (120,88), (124,87)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x00580078
    .dw 0x0057007C
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(126,90), (124,87), (131,87)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x0057007C
    .dw 0x00570083
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(126,90), (131,87), (139,89)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x00570083
    .dw 0x0059008B
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(126,90), (139,89), (131,91)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x0059008B
    .dw 0x005B0083
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(126,90), (131,91), (140,96)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x005B0083
    .dw 0x0060008C
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(126,90), (140,96), (125,91)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x0060008C
    .dw 0x005B007D
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(126,90), (125,91), (119,95)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x005B007D
    .dw 0x005F0077
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(126,90), (119,95), (121,92)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x005F0077
    .dw 0x005C0079
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(126,90), (118,93), (120,88)]
    .dw 0x20403020
    .dw 0x005A007E
    .dw 0x005D0076
    .dw 0x00580078
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(178,95), (161,92), (172,91)]
    .dw 0x20403020
    .dw 0x005F00B2
    .dw 0x005C00A1
    .dw 0x005B00AC
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(178,95), (172,91), (182,92)]
    .dw 0x20403020
    .dw 0x005F00B2
    .dw 0x005B00AC
    .dw 0x005C00B6
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(178,95), (182,92), (190,95)]
    .dw 0x20403020
    .dw 0x005F00B2
    .dw 0x005C00B6
    .dw 0x005F00BE
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(178,95), (190,95), (194,100)]
    .dw 0x20403020
    .dw 0x005F00B2
    .dw 0x005F00BE
    .dw 0x006400C2
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(178,95), (194,100), (186,98)]
    .dw 0x20403020
    .dw 0x005F00B2
    .dw 0x006400C2
    .dw 0x006200BA
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(178,95), (186,98), (180,96)]
    .dw 0x20403020
    .dw 0x005F00B2
    .dw 0x006200BA
    .dw 0x006000B4
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(178,95), (191,102), (159,98)]
    .dw 0x20403020
    .dw 0x005F00B2
    .dw 0x006600BF
    .dw 0x0062009F
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(178,95), (159,98), (171,95)]
    .dw 0x20403020
    .dw 0x005F00B2
    .dw 0x0062009F
    .dw 0x005F00AB
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(178,95), (171,95), (161,92)]
    .dw 0x20403020
    .dw 0x005F00B2
    .dw 0x005F00AB
    .dw 0x005C00A1
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(140,133), (140,138), (142,141)]
    .dw 0x207799DD
    .dw 0x0085008C
    .dw 0x008A008C
    .dw 0x008D008E
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(140,133), (142,141), (131,137)]
    .dw 0x207799DD
    .dw 0x0085008C
    .dw 0x008D008E
    .dw 0x00890083
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(140,133), (131,137), (156,141)]
    .dw 0x207799DD
    .dw 0x0085008C
    .dw 0x00890083
    .dw 0x008D009C
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(140,133), (156,141), (148,106)]
    .dw 0x207799DD
    .dw 0x0085008C
    .dw 0x008D009C
    .dw 0x006A0094
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(140,133), (148,106), (146,112)]
    .dw 0x207799DD
    .dw 0x0085008C
    .dw 0x006A0094
    .dw 0x00700092
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(140,133), (146,112), (145,118)]
    .dw 0x207799DD
    .dw 0x0085008C
    .dw 0x00700092
    .dw 0x00760091
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(140,133), (145,118), (143,122)]
    .dw 0x207799DD
    .dw 0x0085008C
    .dw 0x00760091
    .dw 0x007A008F
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(140,133), (143,122), (142,127)]
    .dw 0x207799DD
    .dw 0x0085008C
    .dw 0x007A008F
    .dw 0x007F008E
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(140,133), (140,140), (141,141)]
    .dw 0x207799DD
    .dw 0x0085008C
    .dw 0x008C008C
    .dw 0x008D008D
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(138,154), (127,152), (126,149)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x0098007F
    .dw 0x0095007E
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(138,154), (126,149), (127,148)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x0095007E
    .dw 0x0094007F
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(138,154), (127,148), (128,148)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x0094007F
    .dw 0x00940080
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(138,154), (128,148), (130,147)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x00940080
    .dw 0x00930082
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(138,154), (130,147), (134,147)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x00930082
    .dw 0x00930086
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(138,154), (134,147), (138,149)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x00930086
    .dw 0x0095008A
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(138,154), (138,149), (144,149)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x0095008A
    .dw 0x00950090
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(138,154), (144,149), (151,152)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x00950090
    .dw 0x00980097
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(138,154), (151,152), (155,153)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x00980097
    .dw 0x0099009B
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(138,154), (155,153), (159,155)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x0099009B
    .dw 0x009B009F
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(138,154), (159,155), (162,156)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x009B009F
    .dw 0x009C00A2
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(138,154), (162,156), (159,157)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x009C00A2
    .dw 0x009D009F
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(138,154), (159,157), (155,159)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x009D009F
    .dw 0x009F009B
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(138,154), (155,159), (150,162)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x009F009B
    .dw 0x00A20096
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(138,154), (150,162), (144,163)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x00A20096
    .dw 0x00A30090
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(138,154), (144,163), (137,162)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x00A30090
    .dw 0x00A20089
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(138,154), (137,162), (133,160)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x00A20089
    .dw 0x00A00085
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(138,154), (133,160), (130,158)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x00A00085
    .dw 0x009E0082
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(138,154), (130,158), (128,154)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x009E0082
    .dw 0x009A0080
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(138,154), (128,154), (127,152)]
    .dw 0x200000FF
    .dw 0x009A008A
    .dw 0x009A0080
    .dw 0x0098007F
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 20 (rec20, 100 polys) ----
Frame20_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(146,122), (118,116), (118,107)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00740076
    .dw 0x006B0076
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(146,122), (118,107), (118,97)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x006B0076
    .dw 0x00610076
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(146,122), (118,97), (119,89)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00610076
    .dw 0x00590077
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(146,122), (119,89), (121,81)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00590077
    .dw 0x00510079
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(146,122), (121,81), (126,75)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00510079
    .dw 0x004B007E
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(146,122), (126,75), (133,72)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x004B007E
    .dw 0x00480085
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(146,122), (133,72), (143,71)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00480085
    .dw 0x0047008F
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(146,122), (143,71), (155,71)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x0047008F
    .dw 0x0047009B
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(146,122), (155,71), (169,73)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x0047009B
    .dw 0x004900A9
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(146,122), (169,73), (181,76)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x004900A9
    .dw 0x004C00B5
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(146,122), (181,76), (192,81)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x004C00B5
    .dw 0x005100C0
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(146,122), (192,81), (199,89)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x005100C0
    .dw 0x005900C7
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(146,122), (199,89), (203,97)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x005900C7
    .dw 0x006100CB
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(146,122), (203,97), (205,106)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x006100CB
    .dw 0x006A00CD
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(146,122), (205,106), (205,117)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x006A00CD
    .dw 0x007500CD
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(146,122), (205,117), (203,126)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x007500CD
    .dw 0x007E00CB
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(146,122), (203,126), (201,136)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x007E00CB
    .dw 0x008800C9
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(146,122), (201,136), (198,147)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x008800C9
    .dw 0x009300C6
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(146,122), (198,147), (193,157)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x009300C6
    .dw 0x009D00C1
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(146,122), (193,157), (187,166)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x009D00C1
    .dw 0x00A600BB
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(146,122), (187,166), (180,172)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00A600BB
    .dw 0x00AC00B4
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(146,122), (180,172), (172,177)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00AC00B4
    .dw 0x00B100AC
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(146,122), (172,177), (165,180)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00B100AC
    .dw 0x00B400A5
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(146,122), (165,180), (158,183)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00B400A5
    .dw 0x00B7009E
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(146,122), (158,183), (151,184)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00B7009E
    .dw 0x00B80097
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(146,122), (151,184), (143,183)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00B80097
    .dw 0x00B7008F
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(146,122), (143,183), (136,181)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00B7008F
    .dw 0x00B50088
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(146,122), (136,181), (132,178)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00B50088
    .dw 0x00B20084
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(146,122), (132,178), (128,174)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00B20084
    .dw 0x00AE0080
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(146,122), (128,174), (126,169)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00AE0080
    .dw 0x00A9007E
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(146,122), (126,169), (122,163)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00A9007E
    .dw 0x00A3007A
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(146,122), (122,163), (121,156)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00A3007A
    .dw 0x009C0079
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(146,122), (121,156), (119,147)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x009C0079
    .dw 0x00930077
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(146,122), (119,147), (118,136)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00930077
    .dw 0x00880076
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(146,122), (118,136), (118,126)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x00880076
    .dw 0x007E0076
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(146,122), (118,126), (118,116)]
    .dw 0x2099CCFF
    .dw 0x007A0092
    .dw 0x007E0076
    .dw 0x00740076
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(132,110), (125,109), (124,108)]
    .dw 0x20FFFFFF
    .dw 0x006E0084
    .dw 0x006D007D
    .dw 0x006C007C
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(132,110), (124,108), (141,110)]
    .dw 0x20FFFFFF
    .dw 0x006E0084
    .dw 0x006C007C
    .dw 0x006E008D
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(132,110), (141,110), (140,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0084
    .dw 0x006E008D
    .dw 0x006F008C
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(132,110), (140,111), (138,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0084
    .dw 0x006F008C
    .dw 0x006F008A
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(132,110), (138,111), (135,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0084
    .dw 0x006F008A
    .dw 0x006F0087
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(132,110), (135,111), (132,112)]
    .dw 0x20FFFFFF
    .dw 0x006E0084
    .dw 0x006F0087
    .dw 0x00700084
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(132,110), (132,112), (128,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0084
    .dw 0x00700084
    .dw 0x006F0080
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(132,110), (128,111), (126,110)]
    .dw 0x20FFFFFF
    .dw 0x006E0084
    .dw 0x006F0080
    .dw 0x006E007E
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(132,110), (126,110), (125,109)]
    .dw 0x20FFFFFF
    .dw 0x006E0084
    .dw 0x006E007E
    .dw 0x006D007D
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (165,114), (184,115)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007200A5
    .dw 0x007300B8
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (184,115), (182,116)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007300B8
    .dw 0x007400B6
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (182,116), (180,117)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007400B6
    .dw 0x007500B4
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (180,117), (178,117)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007500B4
    .dw 0x007500B2
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (178,117), (174,117)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007500B2
    .dw 0x007500AE
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (174,117), (170,116)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007500AE
    .dw 0x007400AA
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (170,116), (167,115)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007400AA
    .dw 0x007300A7
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(173,115), (167,115), (164,114)]
    .dw 0x20FFFFFF
    .dw 0x007300AD
    .dw 0x007300A7
    .dw 0x007200A4
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(128,91), (121,88), (125,87)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x00580079
    .dw 0x0057007D
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(128,91), (125,87), (132,88)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x0057007D
    .dw 0x00580084
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(128,91), (132,88), (141,90)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x00580084
    .dw 0x005A008D
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(128,91), (141,90), (132,92)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x005A008D
    .dw 0x005C0084
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(128,91), (132,92), (142,96)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x005C0084
    .dw 0x0060008E
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(128,91), (142,96), (120,95)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x0060008E
    .dw 0x005F0078
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(128,91), (120,95), (122,92)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x005F0078
    .dw 0x005C007A
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(128,91), (122,92), (119,92)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x005C007A
    .dw 0x005C0077
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(128,91), (119,92), (126,91)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x005C0077
    .dw 0x005B007E
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(128,91), (126,91), (121,88)]
    .dw 0x20403020
    .dw 0x005B0080
    .dw 0x005B007E
    .dw 0x00580079
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(180,95), (163,92), (174,91)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x005C00A3
    .dw 0x005B00AE
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(180,95), (174,91), (184,92)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x005B00AE
    .dw 0x005C00B8
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(180,95), (184,92), (191,95)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x005C00B8
    .dw 0x005F00BF
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(180,95), (182,95), (195,100)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x005F00B6
    .dw 0x006400C3
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(180,95), (195,100), (188,98)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x006400C3
    .dw 0x006200BC
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(180,95), (188,98), (192,102)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x006200BC
    .dw 0x006600C0
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(180,95), (192,102), (161,98)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x006600C0
    .dw 0x006200A1
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(180,95), (161,98), (173,95)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x006200A1
    .dw 0x005F00AD
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(180,95), (173,95), (163,92)]
    .dw 0x20403020
    .dw 0x005F00B4
    .dw 0x005F00AD
    .dw 0x005C00A3
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(143,133), (143,138), (144,142)]
    .dw 0x207799DD
    .dw 0x0085008F
    .dw 0x008A008F
    .dw 0x008E0090
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(143,133), (144,142), (134,137)]
    .dw 0x207799DD
    .dw 0x0085008F
    .dw 0x008E0090
    .dw 0x00890086
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(143,133), (134,137), (159,141)]
    .dw 0x207799DD
    .dw 0x0085008F
    .dw 0x00890086
    .dw 0x008D009F
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(143,133), (159,141), (150,106)]
    .dw 0x207799DD
    .dw 0x0085008F
    .dw 0x008D009F
    .dw 0x006A0096
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(143,133), (150,106), (149,113)]
    .dw 0x207799DD
    .dw 0x0085008F
    .dw 0x006A0096
    .dw 0x00710095
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(143,133), (149,113), (147,118)]
    .dw 0x207799DD
    .dw 0x0085008F
    .dw 0x00710095
    .dw 0x00760093
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(143,133), (146,122), (145,127)]
    .dw 0x207799DD
    .dw 0x0085008F
    .dw 0x007A0092
    .dw 0x007F0091
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(143,133), (143,140), (144,141)]
    .dw 0x207799DD
    .dw 0x0085008F
    .dw 0x008C008F
    .dw 0x008D0090
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(142,155), (129,152), (129,150)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x00980081
    .dw 0x00960081
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(142,155), (129,150), (129,149)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x00960081
    .dw 0x00950081
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(142,155), (129,149), (130,148)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x00950081
    .dw 0x00940082
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(142,155), (130,148), (132,148)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x00940082
    .dw 0x00940084
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(142,155), (132,148), (136,148)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x00940084
    .dw 0x00940088
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(142,155), (136,148), (141,150)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x00940088
    .dw 0x0096008D
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(142,155), (141,150), (147,150)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x0096008D
    .dw 0x00960093
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(142,155), (147,150), (154,152)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x00960093
    .dw 0x0098009A
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(142,155), (154,152), (159,154)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x0098009A
    .dw 0x009A009F
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(142,155), (159,154), (163,155)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x009A009F
    .dw 0x009B00A3
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(142,155), (163,155), (166,156)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x009B00A3
    .dw 0x009C00A6
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(142,155), (166,156), (163,158)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x009C00A6
    .dw 0x009E00A3
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(142,155), (163,158), (159,160)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x009E00A3
    .dw 0x00A0009F
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(142,155), (159,160), (154,162)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x00A0009F
    .dw 0x00A2009A
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(142,155), (154,162), (147,163)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x00A2009A
    .dw 0x00A30093
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(142,155), (147,163), (141,163)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x00A30093
    .dw 0x00A3008D
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(142,155), (141,163), (136,161)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x00A3008D
    .dw 0x00A10088
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(142,155), (136,161), (132,159)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x00A10088
    .dw 0x009F0084
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(142,155), (132,159), (130,155)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x009F0084
    .dw 0x009B0082
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(142,155), (130,155), (129,152)]
    .dw 0x200000FF
    .dw 0x009B008E
    .dw 0x009B0082
    .dw 0x00980081
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 21 (rec21, 99 polys) ----
Frame21_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(149,122), (119,116), (119,107)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00740077
    .dw 0x006B0077
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(149,122), (119,107), (119,97)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x006B0077
    .dw 0x00610077
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(149,122), (119,97), (120,89)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00610077
    .dw 0x00590078
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(149,122), (120,89), (123,81)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00590078
    .dw 0x0051007B
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(149,122), (123,81), (127,76)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x0051007B
    .dw 0x004C007F
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(149,122), (127,76), (135,72)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x004C007F
    .dw 0x00480087
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(149,122), (135,72), (145,71)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00480087
    .dw 0x00470091
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(149,122), (145,71), (157,72)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00470091
    .dw 0x0048009D
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(149,122), (157,72), (171,73)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x0048009D
    .dw 0x004900AB
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(149,122), (171,73), (182,76)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x004900AB
    .dw 0x004C00B6
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(149,122), (182,76), (193,81)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x004C00B6
    .dw 0x005100C1
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(149,122), (193,81), (200,88)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x005100C1
    .dw 0x005800C8
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(149,122), (200,88), (204,96)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x005800C8
    .dw 0x006000CC
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(149,122), (204,96), (206,105)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x006000CC
    .dw 0x006900CE
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(149,122), (206,105), (206,115)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x006900CE
    .dw 0x007300CE
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(149,122), (206,115), (204,125)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x007300CE
    .dw 0x007D00CC
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(149,122), (204,125), (203,135)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x007D00CC
    .dw 0x008700CB
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(149,122), (203,135), (200,146)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x008700CB
    .dw 0x009200C8
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(149,122), (200,146), (195,156)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x009200C8
    .dw 0x009C00C3
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(149,122), (195,156), (189,165)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x009C00C3
    .dw 0x00A500BD
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(149,122), (189,165), (183,171)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00A500BD
    .dw 0x00AB00B7
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(149,122), (183,171), (175,177)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00AB00B7
    .dw 0x00B100AF
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(149,122), (175,177), (169,180)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00B100AF
    .dw 0x00B400A9
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(149,122), (169,180), (162,183)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00B400A9
    .dw 0x00B700A2
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(149,122), (162,183), (155,185)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00B700A2
    .dw 0x00B9009B
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(149,122), (155,185), (147,184)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00B9009B
    .dw 0x00B80093
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(149,122), (147,184), (140,182)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00B80093
    .dw 0x00B6008C
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(149,122), (140,182), (135,179)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00B6008C
    .dw 0x00B30087
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(149,122), (135,179), (131,175)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00B30087
    .dw 0x00AF0083
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(149,122), (131,175), (128,170)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00AF0083
    .dw 0x00AA0080
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(149,122), (128,170), (124,163)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00AA0080
    .dw 0x00A3007C
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(149,122), (124,163), (122,156)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00A3007C
    .dw 0x009C007A
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(149,122), (122,156), (120,147)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x009C007A
    .dw 0x00930078
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(149,122), (120,147), (119,136)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00930078
    .dw 0x00880077
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(149,122), (119,136), (118,126)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x00880077
    .dw 0x007E0076
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(149,122), (118,126), (119,116)]
    .dw 0x2099CCFF
    .dw 0x007A0095
    .dw 0x007E0076
    .dw 0x00740077
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(134,110), (126,109), (143,110)]
    .dw 0x20FFFFFF
    .dw 0x006E0086
    .dw 0x006D007E
    .dw 0x006E008F
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(134,110), (143,110), (142,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0086
    .dw 0x006E008F
    .dw 0x006F008E
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(134,110), (142,111), (140,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0086
    .dw 0x006F008E
    .dw 0x006F008C
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(134,110), (140,111), (137,112)]
    .dw 0x20FFFFFF
    .dw 0x006E0086
    .dw 0x006F008C
    .dw 0x00700089
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(134,110), (137,112), (134,112)]
    .dw 0x20FFFFFF
    .dw 0x006E0086
    .dw 0x00700089
    .dw 0x00700086
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(134,110), (134,112), (130,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0086
    .dw 0x00700086
    .dw 0x006F0082
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(134,110), (130,111), (128,111)]
    .dw 0x20FFFFFF
    .dw 0x006E0086
    .dw 0x006F0082
    .dw 0x006F0080
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(134,110), (128,111), (127,110)]
    .dw 0x20FFFFFF
    .dw 0x006E0086
    .dw 0x006F0080
    .dw 0x006E007F
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(134,110), (127,110), (126,109)]
    .dw 0x20FFFFFF
    .dw 0x006E0086
    .dw 0x006E007F
    .dw 0x006D007E
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(176,115), (168,114), (170,114)]
    .dw 0x20FFFFFF
    .dw 0x007300B0
    .dw 0x007200A8
    .dw 0x007200AA
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(176,115), (170,114), (167,113)]
    .dw 0x20FFFFFF
    .dw 0x007300B0
    .dw 0x007200AA
    .dw 0x007100A7
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(176,115), (167,113), (186,115)]
    .dw 0x20FFFFFF
    .dw 0x007300B0
    .dw 0x007100A7
    .dw 0x007300BA
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(176,115), (186,115), (185,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B0
    .dw 0x007300BA
    .dw 0x007400B9
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(176,115), (185,116), (183,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B0
    .dw 0x007400B9
    .dw 0x007400B7
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(176,115), (183,116), (180,117)]
    .dw 0x20FFFFFF
    .dw 0x007300B0
    .dw 0x007400B7
    .dw 0x007500B4
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(176,115), (180,117), (177,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B0
    .dw 0x007500B4
    .dw 0x007400B1
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(176,115), (177,116), (173,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B0
    .dw 0x007400B1
    .dw 0x007400AD
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(176,115), (173,116), (168,114)]
    .dw 0x20FFFFFF
    .dw 0x007300B0
    .dw 0x007400AD
    .dw 0x007200A8
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(129,91), (122,89), (127,87)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x0059007A
    .dw 0x0057007F
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(129,91), (127,87), (134,88)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x0057007F
    .dw 0x00580086
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(129,91), (134,88), (143,90)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x00580086
    .dw 0x005A008F
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(129,91), (143,90), (134,92)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x005A008F
    .dw 0x005C0086
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(129,91), (134,92), (144,97)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x005C0086
    .dw 0x00610090
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(129,91), (144,97), (121,95)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x00610090
    .dw 0x005F0079
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(129,91), (121,95), (120,93)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x005F0079
    .dw 0x005D0078
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(129,91), (120,93), (123,92)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x005D0078
    .dw 0x005C007B
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(129,91), (128,91), (122,89)]
    .dw 0x20403020
    .dw 0x005B0081
    .dw 0x005B0080
    .dw 0x0059007A
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(182,95), (165,92), (177,91)]
    .dw 0x20403020
    .dw 0x005F00B6
    .dw 0x005C00A5
    .dw 0x005B00B1
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(182,95), (177,91), (186,91)]
    .dw 0x20403020
    .dw 0x005F00B6
    .dw 0x005B00B1
    .dw 0x005B00BA
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(182,95), (186,91), (193,94)]
    .dw 0x20403020
    .dw 0x005F00B6
    .dw 0x005B00BA
    .dw 0x005E00C1
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(182,95), (193,94), (184,95)]
    .dw 0x20403020
    .dw 0x005F00B6
    .dw 0x005E00C1
    .dw 0x005F00B8
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(182,95), (184,95), (197,100)]
    .dw 0x20403020
    .dw 0x005F00B6
    .dw 0x005F00B8
    .dw 0x006400C5
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(182,95), (197,100), (190,98)]
    .dw 0x20403020
    .dw 0x005F00B6
    .dw 0x006400C5
    .dw 0x006200BE
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(182,95), (190,98), (194,102)]
    .dw 0x20403020
    .dw 0x005F00B6
    .dw 0x006200BE
    .dw 0x006600C2
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(182,95), (194,102), (164,98)]
    .dw 0x20403020
    .dw 0x005F00B6
    .dw 0x006600C2
    .dw 0x006200A4
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(182,95), (164,98), (176,95)]
    .dw 0x20403020
    .dw 0x005F00B6
    .dw 0x006200A4
    .dw 0x005F00B0
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(182,95), (176,95), (165,92)]
    .dw 0x20403020
    .dw 0x005F00B6
    .dw 0x005F00B0
    .dw 0x005C00A5
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(147,134), (147,138), (148,142)]
    .dw 0x207799DD
    .dw 0x00860093
    .dw 0x008A0093
    .dw 0x008E0094
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(147,134), (148,142), (137,138)]
    .dw 0x207799DD
    .dw 0x00860093
    .dw 0x008E0094
    .dw 0x008A0089
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(147,134), (137,138), (163,141)]
    .dw 0x207799DD
    .dw 0x00860093
    .dw 0x008A0089
    .dw 0x008D00A3
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(147,134), (163,141), (153,106)]
    .dw 0x207799DD
    .dw 0x00860093
    .dw 0x008D00A3
    .dw 0x006A0099
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(147,134), (153,106), (152,113)]
    .dw 0x207799DD
    .dw 0x00860093
    .dw 0x006A0099
    .dw 0x00710098
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(147,134), (152,113), (150,118)]
    .dw 0x207799DD
    .dw 0x00860093
    .dw 0x00710098
    .dw 0x00760096
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(145,155), (132,154), (132,151)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x009A0084
    .dw 0x00970084
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(145,155), (132,151), (132,150)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x00970084
    .dw 0x00960084
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(145,155), (132,150), (134,150)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x00960084
    .dw 0x00960086
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(145,155), (134,150), (136,149)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x00960086
    .dw 0x00950088
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(145,155), (136,149), (140,149)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x00950088
    .dw 0x0095008C
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(145,155), (140,149), (145,150)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x0095008C
    .dw 0x00960091
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(145,155), (145,150), (151,150)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x00960091
    .dw 0x00960097
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(145,155), (151,150), (158,152)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x00960097
    .dw 0x0098009E
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(145,155), (158,152), (162,154)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x0098009E
    .dw 0x009A00A2
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(145,155), (162,154), (166,155)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x009A00A2
    .dw 0x009B00A6
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(145,155), (166,155), (169,156)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x009B00A6
    .dw 0x009C00A9
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(145,155), (169,156), (166,158)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x009C00A9
    .dw 0x009E00A6
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(145,155), (166,158), (162,161)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x009E00A6
    .dw 0x00A100A2
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(145,155), (162,161), (157,163)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x00A100A2
    .dw 0x00A3009D
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(145,155), (157,163), (151,164)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x00A3009D
    .dw 0x00A40097
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(145,155), (151,164), (144,164)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x00A40097
    .dw 0x00A40090
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(145,155), (144,164), (140,163)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x00A40090
    .dw 0x00A3008C
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(145,155), (140,163), (136,160)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x00A3008C
    .dw 0x00A00088
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(145,155), (136,160), (134,157)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x00A00088
    .dw 0x009D0086
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(145,155), (134,157), (132,154)]
    .dw 0x200000FF
    .dw 0x009B0091
    .dw 0x009D0086
    .dw 0x009A0084
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 22 (rec22, 98 polys) ----
Frame22_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(152,123), (119,117), (119,108)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00750077
    .dw 0x006C0077
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(152,123), (119,108), (119,98)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x006C0077
    .dw 0x00620077
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(152,123), (119,98), (121,90)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00620077
    .dw 0x005A0079
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(152,123), (121,90), (123,82)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x005A0079
    .dw 0x0052007B
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(152,123), (123,82), (128,77)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x0052007B
    .dw 0x004D0080
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(152,123), (128,77), (136,73)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x004D0080
    .dw 0x00490088
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(152,123), (136,73), (146,72)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00490088
    .dw 0x00480092
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(152,123), (146,72), (159,72)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00480092
    .dw 0x0048009F
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(152,123), (159,72), (172,74)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x0048009F
    .dw 0x004A00AC
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(152,123), (172,74), (184,76)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x004A00AC
    .dw 0x004C00B8
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(152,123), (184,76), (195,81)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x004C00B8
    .dw 0x005100C3
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(152,123), (195,81), (202,88)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x005100C3
    .dw 0x005800CA
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(152,123), (202,88), (205,96)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x005800CA
    .dw 0x006000CD
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(152,123), (205,96), (207,105)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x006000CD
    .dw 0x006900CF
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(152,123), (207,105), (207,115)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x006900CF
    .dw 0x007300CF
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(152,123), (207,115), (206,125)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x007300CF
    .dw 0x007D00CE
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(152,123), (206,125), (204,135)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x007D00CE
    .dw 0x008700CC
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(152,123), (204,135), (201,145)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x008700CC
    .dw 0x009100C9
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(152,123), (201,145), (196,156)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x009100C9
    .dw 0x009C00C4
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(152,123), (196,156), (191,164)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x009C00C4
    .dw 0x00A400BF
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(152,123), (191,164), (185,171)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00A400BF
    .dw 0x00AB00B9
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(152,123), (185,171), (178,177)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00AB00B9
    .dw 0x00B100B2
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(152,123), (178,177), (171,180)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00B100B2
    .dw 0x00B400AB
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(152,123), (171,180), (165,184)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00B400AB
    .dw 0x00B800A5
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(152,123), (165,184), (158,185)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00B800A5
    .dw 0x00B9009E
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(152,123), (158,185), (150,185)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00B9009E
    .dw 0x00B90096
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(152,123), (150,185), (143,183)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00B90096
    .dw 0x00B7008F
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(152,123), (143,183), (138,180)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00B7008F
    .dw 0x00B4008A
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(152,123), (138,180), (134,176)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00B4008A
    .dw 0x00B00086
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(152,123), (134,176), (130,171)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00B00086
    .dw 0x00AB0082
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(152,123), (130,171), (126,164)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00AB0082
    .dw 0x00A4007E
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(152,123), (126,164), (124,157)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00A4007E
    .dw 0x009D007C
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(152,123), (124,157), (121,148)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x009D007C
    .dw 0x00940079
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(152,123), (121,148), (120,137)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00940079
    .dw 0x00890078
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(152,123), (120,137), (119,127)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x00890078
    .dw 0x007F0077
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(152,123), (119,127), (119,117)]
    .dw 0x2099CCFF
    .dw 0x007B0098
    .dw 0x007F0077
    .dw 0x00750077
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(136,111), (145,112), (143,112)]
    .dw 0x20FFFFFF
    .dw 0x006F0088
    .dw 0x00700091
    .dw 0x0070008F
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(136,111), (143,112), (139,112)]
    .dw 0x20FFFFFF
    .dw 0x006F0088
    .dw 0x0070008F
    .dw 0x0070008B
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(136,111), (139,112), (136,113)]
    .dw 0x20FFFFFF
    .dw 0x006F0088
    .dw 0x0070008B
    .dw 0x00710088
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(136,111), (136,113), (132,112)]
    .dw 0x20FFFFFF
    .dw 0x006F0088
    .dw 0x00710088
    .dw 0x00700084
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(136,111), (132,112), (130,112)]
    .dw 0x20FFFFFF
    .dw 0x006F0088
    .dw 0x00700084
    .dw 0x00700082
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(136,111), (130,112), (129,111)]
    .dw 0x20FFFFFF
    .dw 0x006F0088
    .dw 0x00700082
    .dw 0x006F0081
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(136,111), (129,111), (127,110)]
    .dw 0x20FFFFFF
    .dw 0x006F0088
    .dw 0x006F0081
    .dw 0x006E007F
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(178,115), (170,114), (172,114)]
    .dw 0x20FFFFFF
    .dw 0x007300B2
    .dw 0x007200AA
    .dw 0x007200AC
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(178,115), (172,114), (169,113)]
    .dw 0x20FFFFFF
    .dw 0x007300B2
    .dw 0x007200AC
    .dw 0x007100A9
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(178,115), (169,113), (189,115)]
    .dw 0x20FFFFFF
    .dw 0x007300B2
    .dw 0x007100A9
    .dw 0x007300BD
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(178,115), (189,115), (187,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B2
    .dw 0x007300BD
    .dw 0x007400BB
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(178,115), (187,116), (185,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B2
    .dw 0x007400BB
    .dw 0x007400B9
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(178,115), (185,116), (183,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B2
    .dw 0x007400B9
    .dw 0x007400B7
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(178,115), (183,116), (179,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B2
    .dw 0x007400B7
    .dw 0x007400B3
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(178,115), (179,116), (175,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B2
    .dw 0x007400B3
    .dw 0x007400AF
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(178,115), (175,116), (170,114)]
    .dw 0x20FFFFFF
    .dw 0x007300B2
    .dw 0x007400AF
    .dw 0x007200AA
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(131,92), (123,89), (128,88)]
    .dw 0x20403020
    .dw 0x005C0083
    .dw 0x0059007B
    .dw 0x00580080
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(131,92), (128,88), (135,89)]
    .dw 0x20403020
    .dw 0x005C0083
    .dw 0x00580080
    .dw 0x00590087
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(131,92), (135,89), (145,91)]
    .dw 0x20403020
    .dw 0x005C0083
    .dw 0x00590087
    .dw 0x005B0091
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(131,92), (145,91), (136,93)]
    .dw 0x20403020
    .dw 0x005C0083
    .dw 0x005B0091
    .dw 0x005D0088
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(131,92), (136,93), (146,98)]
    .dw 0x20403020
    .dw 0x005C0083
    .dw 0x005D0088
    .dw 0x00620092
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(131,92), (146,98), (122,96)]
    .dw 0x20403020
    .dw 0x005C0083
    .dw 0x00620092
    .dw 0x0060007A
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(131,92), (122,96), (121,94)]
    .dw 0x20403020
    .dw 0x005C0083
    .dw 0x0060007A
    .dw 0x005E0079
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(131,92), (121,94), (125,93)]
    .dw 0x20403020
    .dw 0x005C0083
    .dw 0x005E0079
    .dw 0x005D007D
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(131,92), (125,93), (129,92)]
    .dw 0x20403020
    .dw 0x005C0083
    .dw 0x005D007D
    .dw 0x005C0081
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(131,92), (129,92), (123,89)]
    .dw 0x20403020
    .dw 0x005C0083
    .dw 0x005C0081
    .dw 0x0059007B
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(184,96), (178,95), (168,92)]
    .dw 0x20403020
    .dw 0x006000B8
    .dw 0x005F00B2
    .dw 0x005C00A8
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(184,96), (168,92), (179,91)]
    .dw 0x20403020
    .dw 0x006000B8
    .dw 0x005C00A8
    .dw 0x005B00B3
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(184,96), (179,91), (188,92)]
    .dw 0x20403020
    .dw 0x006000B8
    .dw 0x005B00B3
    .dw 0x005C00BC
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(184,96), (188,92), (195,95)]
    .dw 0x20403020
    .dw 0x006000B8
    .dw 0x005C00BC
    .dw 0x005F00C3
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(184,96), (195,95), (187,96)]
    .dw 0x20403020
    .dw 0x006000B8
    .dw 0x005F00C3
    .dw 0x006000BB
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(184,96), (187,96), (192,98)]
    .dw 0x20403020
    .dw 0x006000B8
    .dw 0x006000BB
    .dw 0x006200C0
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(184,96), (192,98), (199,100)]
    .dw 0x20403020
    .dw 0x006000B8
    .dw 0x006200C0
    .dw 0x006400C7
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(184,96), (199,100), (196,102)]
    .dw 0x20403020
    .dw 0x006000B8
    .dw 0x006400C7
    .dw 0x006600C4
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(184,96), (196,102), (166,99)]
    .dw 0x20403020
    .dw 0x006000B8
    .dw 0x006600C4
    .dw 0x006300A6
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(184,96), (166,99), (178,95)]
    .dw 0x20403020
    .dw 0x006000B8
    .dw 0x006300A6
    .dw 0x005F00B2
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(150,135), (150,139), (151,143)]
    .dw 0x207799DD
    .dw 0x00870096
    .dw 0x008B0096
    .dw 0x008F0097
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(150,135), (151,143), (140,139)]
    .dw 0x207799DD
    .dw 0x00870096
    .dw 0x008F0097
    .dw 0x008B008C
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(150,135), (140,139), (165,141)]
    .dw 0x207799DD
    .dw 0x00870096
    .dw 0x008B008C
    .dw 0x008D00A5
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(150,135), (165,141), (155,107)]
    .dw 0x207799DD
    .dw 0x00870096
    .dw 0x008D00A5
    .dw 0x006B009B
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(150,135), (155,107), (154,114)]
    .dw 0x207799DD
    .dw 0x00870096
    .dw 0x006B009B
    .dw 0x0072009A
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(150,135), (150,141), (151,142)]
    .dw 0x207799DD
    .dw 0x00870096
    .dw 0x008D0096
    .dw 0x008E0097
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(150,157), (136,155), (134,152)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x009B0088
    .dw 0x00980086
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(150,157), (134,152), (136,152)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x00980086
    .dw 0x00980088
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(150,157), (136,152), (137,151)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x00980088
    .dw 0x00970089
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(150,157), (137,151), (140,150)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x00970089
    .dw 0x0096008C
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(150,157), (140,150), (145,150)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x0096008C
    .dw 0x00960091
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(150,157), (145,150), (150,151)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x00960091
    .dw 0x00970096
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(150,157), (150,151), (156,151)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x00970096
    .dw 0x0097009C
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(150,157), (156,151), (163,153)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x0097009C
    .dw 0x009900A3
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(150,157), (163,153), (167,154)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x009900A3
    .dw 0x009A00A7
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(150,157), (167,154), (170,155)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x009A00A7
    .dw 0x009B00AA
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(150,157), (170,155), (172,157)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x009B00AA
    .dw 0x009D00AC
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(150,157), (172,157), (170,159)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x009D00AC
    .dw 0x009F00AA
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(150,157), (170,159), (166,161)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x009F00AA
    .dw 0x00A100A6
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(150,157), (166,161), (161,164)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x00A100A6
    .dw 0x00A400A1
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(150,157), (161,164), (156,165)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x00A400A1
    .dw 0x00A5009C
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(150,157), (156,165), (149,165)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x00A5009C
    .dw 0x00A50095
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(150,157), (149,165), (144,164)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x00A50095
    .dw 0x00A40090
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(150,157), (144,164), (140,161)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x00A40090
    .dw 0x00A1008C
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(150,157), (140,161), (137,158)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x00A1008C
    .dw 0x009E0089
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(150,157), (137,158), (136,155)]
    .dw 0x200000FF
    .dw 0x009D0096
    .dw 0x009E0089
    .dw 0x009B0088
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 23 (rec23, 98 polys) ----
Frame23_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(156,124), (120,118), (120,109)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00760078
    .dw 0x006D0078
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(156,124), (120,109), (120,99)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x006D0078
    .dw 0x00630078
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(156,124), (120,99), (121,91)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00630078
    .dw 0x005B0079
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(156,124), (121,91), (124,83)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x005B0079
    .dw 0x0053007C
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(156,124), (124,83), (129,78)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x0053007C
    .dw 0x004E0081
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(156,124), (129,78), (138,74)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x004E0081
    .dw 0x004A008A
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(156,124), (138,74), (148,73)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x004A008A
    .dw 0x00490094
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(156,124), (148,73), (161,73)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00490094
    .dw 0x004900A1
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(156,124), (161,73), (175,74)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x004900A1
    .dw 0x004A00AF
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(156,124), (175,74), (186,76)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x004A00AF
    .dw 0x004C00BA
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(156,124), (186,76), (196,81)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x004C00BA
    .dw 0x005100C4
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(156,124), (196,81), (202,88)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x005100C4
    .dw 0x005800CA
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(156,124), (202,88), (206,96)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x005800CA
    .dw 0x006000CE
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(156,124), (206,96), (207,104)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x006000CE
    .dw 0x006800CF
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(156,124), (207,104), (207,114)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x006800CF
    .dw 0x007200CF
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(156,124), (207,114), (206,124)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x007200CF
    .dw 0x007C00CE
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(156,124), (206,124), (204,134)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x007C00CE
    .dw 0x008600CC
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(156,124), (204,134), (202,144)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x008600CC
    .dw 0x009000CA
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(156,124), (202,144), (198,155)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x009000CA
    .dw 0x009B00C6
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(156,124), (198,155), (193,164)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x009B00C6
    .dw 0x00A400C1
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(156,124), (193,164), (187,171)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00A400C1
    .dw 0x00AB00BB
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(156,124), (187,171), (181,176)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00AB00BB
    .dw 0x00B000B5
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(156,124), (181,176), (175,181)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00B000B5
    .dw 0x00B500AF
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(156,124), (175,181), (169,184)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00B500AF
    .dw 0x00B800A9
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(156,124), (169,184), (163,186)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00B800A9
    .dw 0x00BA00A3
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(156,124), (163,186), (155,186)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00BA00A3
    .dw 0x00BA009B
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(156,124), (155,186), (147,185)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00BA009B
    .dw 0x00B90093
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(156,124), (147,185), (142,182)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00B90093
    .dw 0x00B6008E
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(156,124), (142,182), (137,177)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00B6008E
    .dw 0x00B10089
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(156,124), (137,177), (134,172)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00B10089
    .dw 0x00AC0086
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(156,124), (134,172), (129,166)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00AC0086
    .dw 0x00A60081
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(156,124), (129,166), (126,159)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00A60081
    .dw 0x009F007E
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(156,124), (126,159), (123,150)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x009F007E
    .dw 0x0096007B
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(156,124), (123,150), (121,139)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x0096007B
    .dw 0x008B0079
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(156,124), (121,139), (120,128)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x008B0079
    .dw 0x00800078
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(156,124), (120,128), (120,118)]
    .dw 0x2099CCFF
    .dw 0x007C009C
    .dw 0x00800078
    .dw 0x00760078
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(138,112), (147,113), (145,113)]
    .dw 0x20FFFFFF
    .dw 0x0070008A
    .dw 0x00710093
    .dw 0x00710091
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(138,112), (145,113), (141,113)]
    .dw 0x20FFFFFF
    .dw 0x0070008A
    .dw 0x00710091
    .dw 0x0071008D
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(138,112), (141,113), (138,114)]
    .dw 0x20FFFFFF
    .dw 0x0070008A
    .dw 0x0071008D
    .dw 0x0072008A
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(138,112), (138,114), (134,113)]
    .dw 0x20FFFFFF
    .dw 0x0070008A
    .dw 0x0072008A
    .dw 0x00710086
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(138,112), (134,113), (132,113)]
    .dw 0x20FFFFFF
    .dw 0x0070008A
    .dw 0x00710086
    .dw 0x00710084
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(138,112), (132,113), (130,112)]
    .dw 0x20FFFFFF
    .dw 0x0070008A
    .dw 0x00710084
    .dw 0x00700082
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(138,112), (130,112), (129,111)]
    .dw 0x20FFFFFF
    .dw 0x0070008A
    .dw 0x00700082
    .dw 0x006F0081
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(181,115), (172,114), (191,115)]
    .dw 0x20FFFFFF
    .dw 0x007300B5
    .dw 0x007200AC
    .dw 0x007300BF
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(181,115), (191,115), (189,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B5
    .dw 0x007300BF
    .dw 0x007400BD
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(181,115), (189,116), (187,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B5
    .dw 0x007400BD
    .dw 0x007400BB
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(181,115), (187,116), (185,117)]
    .dw 0x20FFFFFF
    .dw 0x007300B5
    .dw 0x007400BB
    .dw 0x007500B9
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(181,115), (185,117), (181,117)]
    .dw 0x20FFFFFF
    .dw 0x007300B5
    .dw 0x007500B9
    .dw 0x007500B5
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(181,115), (181,117), (178,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B5
    .dw 0x007500B5
    .dw 0x007400B2
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(181,115), (178,116), (175,115)]
    .dw 0x20FFFFFF
    .dw 0x007300B5
    .dw 0x007400B2
    .dw 0x007300AF
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(181,115), (175,115), (171,114)]
    .dw 0x20FFFFFF
    .dw 0x007300B5
    .dw 0x007300AF
    .dw 0x007200AB
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(133,93), (125,91), (130,89)]
    .dw 0x20403020
    .dw 0x005D0085
    .dw 0x005B007D
    .dw 0x00590082
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(133,93), (130,89), (138,90)]
    .dw 0x20403020
    .dw 0x005D0085
    .dw 0x00590082
    .dw 0x005A008A
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(133,93), (138,90), (148,92)]
    .dw 0x20403020
    .dw 0x005D0085
    .dw 0x005A008A
    .dw 0x005C0094
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(133,93), (148,92), (138,94)]
    .dw 0x20403020
    .dw 0x005D0085
    .dw 0x005C0094
    .dw 0x005E008A
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(133,93), (138,94), (149,99)]
    .dw 0x20403020
    .dw 0x005D0085
    .dw 0x005E008A
    .dw 0x00630095
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(133,93), (149,99), (124,98)]
    .dw 0x20403020
    .dw 0x005D0085
    .dw 0x00630095
    .dw 0x0062007C
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(133,93), (124,98), (127,95)]
    .dw 0x20403020
    .dw 0x005D0085
    .dw 0x0062007C
    .dw 0x005F007F
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(133,93), (127,95), (123,95)]
    .dw 0x20403020
    .dw 0x005D0085
    .dw 0x005F007F
    .dw 0x005F007B
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(133,93), (123,95), (131,93)]
    .dw 0x20403020
    .dw 0x005D0085
    .dw 0x005F007B
    .dw 0x005D0083
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(133,93), (131,93), (125,91)]
    .dw 0x20403020
    .dw 0x005D0085
    .dw 0x005D0083
    .dw 0x005B007D
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(187,96), (171,93), (182,92)]
    .dw 0x20403020
    .dw 0x006000BB
    .dw 0x005D00AB
    .dw 0x005C00B6
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(187,96), (182,92), (191,93)]
    .dw 0x20403020
    .dw 0x006000BB
    .dw 0x005C00B6
    .dw 0x005D00BF
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(187,96), (191,93), (197,95)]
    .dw 0x20403020
    .dw 0x006000BB
    .dw 0x005D00BF
    .dw 0x005F00C5
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(187,96), (197,95), (189,96)]
    .dw 0x20403020
    .dw 0x006000BB
    .dw 0x005F00C5
    .dw 0x006000BD
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(187,96), (189,96), (194,98)]
    .dw 0x20403020
    .dw 0x006000BB
    .dw 0x006000BD
    .dw 0x006200C2
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(187,96), (194,98), (200,100)]
    .dw 0x20403020
    .dw 0x006000BB
    .dw 0x006200C2
    .dw 0x006400C8
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(187,96), (200,100), (198,102)]
    .dw 0x20403020
    .dw 0x006000BB
    .dw 0x006400C8
    .dw 0x006600C6
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(187,96), (198,102), (169,100)]
    .dw 0x20403020
    .dw 0x006000BB
    .dw 0x006600C6
    .dw 0x006400A9
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(187,96), (169,100), (181,96)]
    .dw 0x20403020
    .dw 0x006000BB
    .dw 0x006400A9
    .dw 0x006000B5
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(187,96), (181,96), (171,93)]
    .dw 0x20403020
    .dw 0x006000BB
    .dw 0x006000B5
    .dw 0x005D00AB
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(155,136), (155,144), (144,140)]
    .dw 0x207799DD
    .dw 0x0088009B
    .dw 0x0090009B
    .dw 0x008C0090
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(155,136), (144,140), (169,142)]
    .dw 0x207799DD
    .dw 0x0088009B
    .dw 0x008C0090
    .dw 0x008E00A9
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(155,136), (169,142), (158,108)]
    .dw 0x207799DD
    .dw 0x0088009B
    .dw 0x008E00A9
    .dw 0x006C009E
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(155,136), (158,108), (158,114)]
    .dw 0x207799DD
    .dw 0x0088009B
    .dw 0x006C009E
    .dw 0x0072009E
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(155,136), (158,114), (157,120)]
    .dw 0x207799DD
    .dw 0x0088009B
    .dw 0x0072009E
    .dw 0x0078009D
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(155,136), (157,120), (156,124)]
    .dw 0x207799DD
    .dw 0x0088009B
    .dw 0x0078009D
    .dw 0x007C009C
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(155,136), (156,124), (156,129)]
    .dw 0x207799DD
    .dw 0x0088009B
    .dw 0x007C009C
    .dw 0x0081009C
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(154,158), (140,157), (138,154)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x009D008C
    .dw 0x009A008A
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(154,158), (138,154), (140,153)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x009A008A
    .dw 0x0099008C
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(154,158), (140,153), (142,153)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x0099008C
    .dw 0x0099008E
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(154,158), (142,153), (144,152)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x0099008E
    .dw 0x00980090
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(154,158), (144,152), (149,151)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00980090
    .dw 0x00970095
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(154,158), (149,151), (154,153)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00970095
    .dw 0x0099009A
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(154,158), (154,153), (160,152)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x0099009A
    .dw 0x009800A0
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(154,158), (160,152), (166,154)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x009800A0
    .dw 0x009A00A6
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(154,158), (166,154), (170,155)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x009A00A6
    .dw 0x009B00AA
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(154,158), (170,155), (173,156)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x009B00AA
    .dw 0x009C00AD
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(154,158), (173,156), (175,158)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x009C00AD
    .dw 0x009E00AF
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(154,158), (175,158), (173,160)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x009E00AF
    .dw 0x00A000AD
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(154,158), (173,160), (170,162)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00A000AD
    .dw 0x00A200AA
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(154,158), (170,162), (165,165)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00A200AA
    .dw 0x00A500A5
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(154,158), (165,165), (160,167)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00A500A5
    .dw 0x00A700A0
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(154,158), (160,167), (154,167)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00A700A0
    .dw 0x00A7009A
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(154,158), (154,167), (148,166)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00A7009A
    .dw 0x00A60094
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(154,158), (148,166), (144,163)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00A60094
    .dw 0x00A30090
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(154,158), (144,163), (141,160)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00A30090
    .dw 0x00A0008D
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(154,158), (141,160), (140,157)]
    .dw 0x200000FF
    .dw 0x009E009A
    .dw 0x00A0008D
    .dw 0x009D008C
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 24 (rec24, 98 polys) ----
Frame24_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(160,125), (119,119), (119,110)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00770077
    .dw 0x006E0077
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(160,125), (119,110), (119,100)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x006E0077
    .dw 0x00640077
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(160,125), (119,100), (121,92)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00640077
    .dw 0x005C0079
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(160,125), (121,92), (124,84)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x005C0079
    .dw 0x0054007C
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(160,125), (124,84), (130,78)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x0054007C
    .dw 0x004E0082
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(160,125), (130,78), (139,75)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x004E0082
    .dw 0x004B008B
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(160,125), (139,75), (150,73)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x004B008B
    .dw 0x00490096
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(160,125), (150,73), (163,73)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00490096
    .dw 0x004900A3
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(160,125), (163,73), (177,74)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x004900A3
    .dw 0x004A00B1
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(160,125), (177,74), (188,77)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x004A00B1
    .dw 0x004D00BC
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(160,125), (188,77), (198,81)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x004D00BC
    .dw 0x005100C6
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(160,125), (198,81), (203,87)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x005100C6
    .dw 0x005700CB
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(160,125), (203,87), (206,95)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x005700CB
    .dw 0x005F00CE
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(160,125), (206,95), (208,104)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x005F00CE
    .dw 0x006800D0
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(160,125), (208,104), (207,114)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x006800D0
    .dw 0x007200CF
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(160,125), (207,114), (206,123)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x007200CF
    .dw 0x007B00CE
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(160,125), (206,123), (205,133)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x007B00CE
    .dw 0x008500CD
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(160,125), (205,133), (203,144)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x008500CD
    .dw 0x009000CB
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(160,125), (203,144), (199,155)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x009000CB
    .dw 0x009B00C7
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(160,125), (199,155), (195,163)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x009B00C7
    .dw 0x00A300C3
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(160,125), (195,163), (190,170)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00A300C3
    .dw 0x00AA00BE
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(160,125), (190,170), (184,177)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00AA00BE
    .dw 0x00B100B8
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(160,125), (184,177), (179,181)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00B100B8
    .dw 0x00B500B3
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(160,125), (179,181), (173,185)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00B500B3
    .dw 0x00B900AD
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(160,125), (173,185), (167,187)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00B900AD
    .dw 0x00BB00A7
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(160,125), (167,187), (159,188)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00BB00A7
    .dw 0x00BC009F
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(160,125), (159,188), (151,186)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00BC009F
    .dw 0x00BA0097
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(160,125), (151,186), (145,183)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00BA0097
    .dw 0x00B70091
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(160,125), (145,183), (141,179)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00B70091
    .dw 0x00B3008D
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(160,125), (141,179), (136,174)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00B3008D
    .dw 0x00AE0088
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(160,125), (136,174), (131,167)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00AE0088
    .dw 0x00A70083
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(160,125), (131,167), (127,160)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00A70083
    .dw 0x00A0007F
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(160,125), (127,160), (123,151)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00A0007F
    .dw 0x0097007B
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(160,125), (123,151), (120,140)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x0097007B
    .dw 0x008C0078
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(160,125), (120,140), (119,129)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x008C0078
    .dw 0x00810077
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(160,125), (119,129), (119,119)]
    .dw 0x2099CCFF
    .dw 0x007D00A0
    .dw 0x00810077
    .dw 0x00770077
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(140,113), (131,112), (148,113)]
    .dw 0x20FFFFFF
    .dw 0x0071008C
    .dw 0x00700083
    .dw 0x00710094
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(140,113), (151,113), (144,114)]
    .dw 0x20FFFFFF
    .dw 0x0071008C
    .dw 0x00710097
    .dw 0x00720090
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(140,113), (144,114), (140,114)]
    .dw 0x20FFFFFF
    .dw 0x0071008C
    .dw 0x00720090
    .dw 0x0072008C
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(140,113), (140,114), (137,114)]
    .dw 0x20FFFFFF
    .dw 0x0071008C
    .dw 0x0072008C
    .dw 0x00720089
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(140,113), (137,114), (134,114)]
    .dw 0x20FFFFFF
    .dw 0x0071008C
    .dw 0x00720089
    .dw 0x00720086
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(140,113), (134,114), (132,113)]
    .dw 0x20FFFFFF
    .dw 0x0071008C
    .dw 0x00720086
    .dw 0x00710084
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(140,113), (132,113), (131,112)]
    .dw 0x20FFFFFF
    .dw 0x0071008C
    .dw 0x00710084
    .dw 0x00700083
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(183,115), (175,114), (194,115)]
    .dw 0x20FFFFFF
    .dw 0x007300B7
    .dw 0x007200AF
    .dw 0x007300C2
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(183,115), (194,115), (192,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B7
    .dw 0x007300C2
    .dw 0x007400C0
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(183,115), (192,116), (190,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B7
    .dw 0x007400C0
    .dw 0x007400BE
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(183,115), (190,116), (188,117)]
    .dw 0x20FFFFFF
    .dw 0x007300B7
    .dw 0x007400BE
    .dw 0x007500BC
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(183,115), (188,117), (184,117)]
    .dw 0x20FFFFFF
    .dw 0x007300B7
    .dw 0x007500BC
    .dw 0x007500B8
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(183,115), (184,117), (181,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B7
    .dw 0x007500B8
    .dw 0x007400B5
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(183,115), (181,116), (177,115)]
    .dw 0x20FFFFFF
    .dw 0x007300B7
    .dw 0x007400B5
    .dw 0x007300B1
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(183,115), (177,115), (174,114)]
    .dw 0x20FFFFFF
    .dw 0x007300B7
    .dw 0x007300B1
    .dw 0x007200AE
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(134,94), (126,92), (131,90)]
    .dw 0x20403020
    .dw 0x005E0086
    .dw 0x005C007E
    .dw 0x005A0083
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(134,94), (131,90), (139,91)]
    .dw 0x20403020
    .dw 0x005E0086
    .dw 0x005A0083
    .dw 0x005B008B
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(134,94), (139,91), (150,93)]
    .dw 0x20403020
    .dw 0x005E0086
    .dw 0x005B008B
    .dw 0x005D0096
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(134,94), (150,93), (140,95)]
    .dw 0x20403020
    .dw 0x005E0086
    .dw 0x005D0096
    .dw 0x005F008C
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(134,94), (140,95), (151,99)]
    .dw 0x20403020
    .dw 0x005E0086
    .dw 0x005F008C
    .dw 0x00630097
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(134,94), (151,99), (125,99)]
    .dw 0x20403020
    .dw 0x005E0086
    .dw 0x00630097
    .dw 0x0063007D
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(134,94), (125,99), (128,96)]
    .dw 0x20403020
    .dw 0x005E0086
    .dw 0x0063007D
    .dw 0x00600080
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(134,94), (128,96), (123,96)]
    .dw 0x20403020
    .dw 0x005E0086
    .dw 0x00600080
    .dw 0x0060007B
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(134,94), (123,96), (133,94)]
    .dw 0x20403020
    .dw 0x005E0086
    .dw 0x0060007B
    .dw 0x005E0085
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(134,94), (133,94), (126,92)]
    .dw 0x20403020
    .dw 0x005E0086
    .dw 0x005E0085
    .dw 0x005C007E
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(190,97), (174,94), (185,93)]
    .dw 0x20403020
    .dw 0x006100BE
    .dw 0x005E00AE
    .dw 0x005D00B9
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(190,97), (185,93), (194,93)]
    .dw 0x20403020
    .dw 0x006100BE
    .dw 0x005D00B9
    .dw 0x005D00C2
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(190,97), (194,93), (200,95)]
    .dw 0x20403020
    .dw 0x006100BE
    .dw 0x005D00C2
    .dw 0x005F00C8
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(190,97), (200,95), (192,97)]
    .dw 0x20403020
    .dw 0x006100BE
    .dw 0x005F00C8
    .dw 0x006100C0
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(190,97), (192,97), (203,100)]
    .dw 0x20403020
    .dw 0x006100BE
    .dw 0x006100C0
    .dw 0x006400CB
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(190,97), (203,100), (198,99)]
    .dw 0x20403020
    .dw 0x006100BE
    .dw 0x006400CB
    .dw 0x006300C6
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(190,97), (198,99), (201,102)]
    .dw 0x20403020
    .dw 0x006100BE
    .dw 0x006300C6
    .dw 0x006600C9
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(190,97), (201,102), (172,100)]
    .dw 0x20403020
    .dw 0x006100BE
    .dw 0x006600C9
    .dw 0x006400AC
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(190,97), (172,100), (184,97)]
    .dw 0x20403020
    .dw 0x006100BE
    .dw 0x006400AC
    .dw 0x006100B8
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(190,97), (184,97), (174,94)]
    .dw 0x20403020
    .dw 0x006100BE
    .dw 0x006100B8
    .dw 0x005E00AE
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(160,137), (160,145), (147,141)]
    .dw 0x207799DD
    .dw 0x008900A0
    .dw 0x009100A0
    .dw 0x008D0093
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(160,137), (147,141), (173,143)]
    .dw 0x207799DD
    .dw 0x008900A0
    .dw 0x008D0093
    .dw 0x008F00AD
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(160,137), (173,143), (162,109)]
    .dw 0x207799DD
    .dw 0x008900A0
    .dw 0x008F00AD
    .dw 0x006D00A2
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(160,137), (162,109), (161,115)]
    .dw 0x207799DD
    .dw 0x008900A0
    .dw 0x006D00A2
    .dw 0x007300A1
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(160,137), (161,115), (161,121)]
    .dw 0x207799DD
    .dw 0x008900A0
    .dw 0x007300A1
    .dw 0x007900A1
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(160,137), (161,121), (161,125)]
    .dw 0x207799DD
    .dw 0x008900A0
    .dw 0x007900A1
    .dw 0x007D00A1
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(160,137), (161,125), (160,130)]
    .dw 0x207799DD
    .dw 0x008900A0
    .dw 0x007D00A1
    .dw 0x008200A0
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(160,159), (143,158), (142,155)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x009E008F
    .dw 0x009B008E
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(160,159), (142,155), (143,154)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x009B008E
    .dw 0x009A008F
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(160,159), (143,154), (146,154)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x009A008F
    .dw 0x009A0092
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(160,159), (146,154), (149,153)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x009A0092
    .dw 0x00990095
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(160,159), (149,153), (154,152)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x00990095
    .dw 0x0098009A
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(160,159), (154,152), (160,154)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x0098009A
    .dw 0x009A00A0
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(160,159), (160,154), (165,153)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x009A00A0
    .dw 0x009900A5
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(160,159), (165,153), (171,155)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x009900A5
    .dw 0x009B00AB
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(160,159), (171,155), (174,156)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x009B00AB
    .dw 0x009C00AE
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(160,159), (174,156), (177,157)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x009C00AE
    .dw 0x009D00B1
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(160,159), (177,157), (178,158)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x009D00B1
    .dw 0x009E00B2
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(160,159), (178,158), (177,160)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x009E00B2
    .dw 0x00A000B1
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(160,159), (177,160), (174,163)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x00A000B1
    .dw 0x00A300AE
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(160,159), (174,163), (170,165)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x00A300AE
    .dw 0x00A500AA
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(160,159), (170,165), (165,167)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x00A500AA
    .dw 0x00A700A5
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(160,159), (165,167), (159,167)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x00A700A5
    .dw 0x00A7009F
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(160,159), (159,167), (154,166)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x00A7009F
    .dw 0x00A6009A
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(160,159), (154,166), (149,164)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x00A6009A
    .dw 0x00A40095
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(160,159), (149,164), (145,160)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x00A40095
    .dw 0x00A00091
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(160,159), (145,160), (143,158)]
    .dw 0x200000FF
    .dw 0x009F00A0
    .dw 0x00A00091
    .dw 0x009E008F
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 25 (rec25, 94 polys) ----
Frame25_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(163,126), (119,121), (119,111)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00790077
    .dw 0x006F0077
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(163,126), (119,111), (119,101)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x006F0077
    .dw 0x00650077
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(163,126), (119,101), (121,93)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00650077
    .dw 0x005D0079
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(163,126), (121,93), (124,85)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x005D0079
    .dw 0x0055007C
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(163,126), (124,85), (130,80)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x0055007C
    .dw 0x00500082
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(163,126), (130,80), (140,76)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00500082
    .dw 0x004C008C
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(163,126), (140,76), (151,74)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x004C008C
    .dw 0x004A0097
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(163,126), (151,74), (165,74)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x004A0097
    .dw 0x004A00A5
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(163,126), (165,74), (178,75)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x004A00A5
    .dw 0x004B00B2
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(163,126), (178,75), (189,77)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x004B00B2
    .dw 0x004D00BD
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(163,126), (189,77), (199,81)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x004D00BD
    .dw 0x005100C7
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(163,126), (199,81), (204,87)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x005100C7
    .dw 0x005700CC
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(163,126), (204,87), (207,95)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x005700CC
    .dw 0x005F00CF
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(163,126), (207,95), (208,103)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x005F00CF
    .dw 0x006700D0
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(163,126), (208,103), (208,113)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x006700D0
    .dw 0x007100D0
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(163,126), (208,113), (207,123)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x007100D0
    .dw 0x007B00CF
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(163,126), (207,123), (206,132)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x007B00CF
    .dw 0x008400CE
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(163,126), (206,132), (203,143)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x008400CE
    .dw 0x008F00CB
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(163,126), (203,143), (200,154)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x008F00CB
    .dw 0x009A00C8
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(163,126), (200,154), (196,163)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x009A00C8
    .dw 0x00A300C4
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(163,126), (196,163), (192,169)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00A300C4
    .dw 0x00A900C0
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(163,126), (192,169), (186,176)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00A900C0
    .dw 0x00B000BA
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(163,126), (186,176), (181,180)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00B000BA
    .dw 0x00B400B5
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(163,126), (181,180), (176,184)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00B400B5
    .dw 0x00B800B0
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(163,126), (176,184), (170,186)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00B800B0
    .dw 0x00BA00AA
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(163,126), (170,186), (162,187)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00BA00AA
    .dw 0x00BB00A2
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(163,126), (162,187), (154,186)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00BB00A2
    .dw 0x00BA009A
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(163,126), (154,186), (148,183)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00BA009A
    .dw 0x00B70094
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(163,126), (148,183), (143,179)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00B70094
    .dw 0x00B3008F
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(163,126), (143,179), (139,175)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00B3008F
    .dw 0x00AF008B
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(163,126), (139,175), (133,168)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00AF008B
    .dw 0x00A80085
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(163,126), (133,168), (128,161)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00A80085
    .dw 0x00A10080
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(163,126), (128,161), (124,152)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00A10080
    .dw 0x0098007C
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(163,126), (124,152), (121,141)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x0098007C
    .dw 0x008D0079
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(163,126), (121,141), (120,131)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x008D0079
    .dw 0x00830078
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(163,126), (120,131), (119,121)]
    .dw 0x2099CCFF
    .dw 0x007E00A3
    .dw 0x00830078
    .dw 0x00790077
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(142,114), (132,113), (149,114)]
    .dw 0x20FFFFFF
    .dw 0x0072008E
    .dw 0x00710084
    .dw 0x00720095
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(142,114), (153,114), (145,115)]
    .dw 0x20FFFFFF
    .dw 0x0072008E
    .dw 0x00720099
    .dw 0x00730091
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(142,114), (145,115), (142,115)]
    .dw 0x20FFFFFF
    .dw 0x0072008E
    .dw 0x00730091
    .dw 0x0073008E
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(142,114), (142,115), (138,115)]
    .dw 0x20FFFFFF
    .dw 0x0072008E
    .dw 0x0073008E
    .dw 0x0073008A
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(142,114), (138,115), (133,114)]
    .dw 0x20FFFFFF
    .dw 0x0072008E
    .dw 0x0073008A
    .dw 0x00720085
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(142,114), (135,114), (132,113)]
    .dw 0x20FFFFFF
    .dw 0x0072008E
    .dw 0x00720087
    .dw 0x00710084
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(185,115), (176,114), (195,115)]
    .dw 0x20FFFFFF
    .dw 0x007300B9
    .dw 0x007200B0
    .dw 0x007300C3
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(185,115), (195,115), (193,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B9
    .dw 0x007300C3
    .dw 0x007400C1
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(185,115), (192,116), (189,117)]
    .dw 0x20FFFFFF
    .dw 0x007300B9
    .dw 0x007400C0
    .dw 0x007500BD
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(185,115), (189,117), (186,117)]
    .dw 0x20FFFFFF
    .dw 0x007300B9
    .dw 0x007500BD
    .dw 0x007500BA
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(185,115), (186,117), (182,116)]
    .dw 0x20FFFFFF
    .dw 0x007300B9
    .dw 0x007500BA
    .dw 0x007400B6
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(185,115), (182,116), (177,115)]
    .dw 0x20FFFFFF
    .dw 0x007300B9
    .dw 0x007400B6
    .dw 0x007300B1
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(185,115), (179,115), (176,114)]
    .dw 0x20FFFFFF
    .dw 0x007300B9
    .dw 0x007300B3
    .dw 0x007200B0
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(135,95), (127,93), (132,92)]
    .dw 0x20403020
    .dw 0x005F0087
    .dw 0x005D007F
    .dw 0x005C0084
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(135,95), (132,92), (140,92)]
    .dw 0x20403020
    .dw 0x005F0087
    .dw 0x005C0084
    .dw 0x005C008C
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(135,95), (140,92), (151,94)]
    .dw 0x20403020
    .dw 0x005F0087
    .dw 0x005C008C
    .dw 0x005E0097
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(135,95), (151,94), (141,96)]
    .dw 0x20403020
    .dw 0x005F0087
    .dw 0x005E0097
    .dw 0x0060008D
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(135,95), (141,96), (153,100)]
    .dw 0x20403020
    .dw 0x005F0087
    .dw 0x0060008D
    .dw 0x00640099
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(135,95), (153,100), (134,96)]
    .dw 0x20403020
    .dw 0x005F0087
    .dw 0x00640099
    .dw 0x00600086
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(135,95), (134,96), (126,100)]
    .dw 0x20403020
    .dw 0x005F0087
    .dw 0x00600086
    .dw 0x0064007E
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(135,95), (126,100), (129,97)]
    .dw 0x20403020
    .dw 0x005F0087
    .dw 0x0064007E
    .dw 0x00610081
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(135,95), (129,97), (124,98)]
    .dw 0x20403020
    .dw 0x005F0087
    .dw 0x00610081
    .dw 0x0062007C
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(135,95), (124,98), (127,93)]
    .dw 0x20403020
    .dw 0x005F0087
    .dw 0x0062007C
    .dw 0x005D007F
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(191,97), (176,95), (187,94)]
    .dw 0x20403020
    .dw 0x006100BF
    .dw 0x005F00B0
    .dw 0x005E00BB
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(191,97), (187,94), (195,94)]
    .dw 0x20403020
    .dw 0x006100BF
    .dw 0x005E00BB
    .dw 0x005E00C3
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(191,97), (195,94), (201,96)]
    .dw 0x20403020
    .dw 0x006100BF
    .dw 0x005E00C3
    .dw 0x006000C9
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(191,97), (201,96), (204,100)]
    .dw 0x20403020
    .dw 0x006100BF
    .dw 0x006000C9
    .dw 0x006400CC
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(191,97), (204,100), (199,99)]
    .dw 0x20403020
    .dw 0x006100BF
    .dw 0x006400CC
    .dw 0x006300C7
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(191,97), (199,99), (194,98)]
    .dw 0x20403020
    .dw 0x006100BF
    .dw 0x006300C7
    .dw 0x006200C2
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(191,97), (194,98), (202,103)]
    .dw 0x20403020
    .dw 0x006100BF
    .dw 0x006200C2
    .dw 0x006700CA
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(191,97), (202,103), (174,101)]
    .dw 0x20403020
    .dw 0x006100BF
    .dw 0x006700CA
    .dw 0x006500AE
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(191,97), (174,101), (186,98)]
    .dw 0x20403020
    .dw 0x006100BF
    .dw 0x006500AE
    .dw 0x006200BA
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(191,97), (186,98), (176,95)]
    .dw 0x20403020
    .dw 0x006100BF
    .dw 0x006200BA
    .dw 0x005F00B0
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(163,138), (163,146), (150,142)]
    .dw 0x207799DD
    .dw 0x008A00A3
    .dw 0x009200A3
    .dw 0x008E0096
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(163,138), (150,142), (176,143)]
    .dw 0x207799DD
    .dw 0x008A00A3
    .dw 0x008E0096
    .dw 0x008F00B0
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(163,138), (176,143), (164,110)]
    .dw 0x207799DD
    .dw 0x008A00A3
    .dw 0x008F00B0
    .dw 0x006E00A4
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(163,138), (164,110), (164,116)]
    .dw 0x207799DD
    .dw 0x008A00A3
    .dw 0x006E00A4
    .dw 0x007400A4
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(163,138), (164,116), (163,122)]
    .dw 0x207799DD
    .dw 0x008A00A3
    .dw 0x007400A4
    .dw 0x007A00A3
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(163,160), (145,158), (144,156)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x009E0091
    .dw 0x009C0090
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(163,160), (144,156), (146,155)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x009C0090
    .dw 0x009B0092
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(163,160), (146,155), (148,154)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x009B0092
    .dw 0x009A0094
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(163,160), (148,154), (152,154)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x009A0094
    .dw 0x009A0098
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(163,160), (152,154), (157,153)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x009A0098
    .dw 0x0099009D
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(163,160), (157,153), (163,155)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x0099009D
    .dw 0x009B00A3
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(163,160), (163,155), (168,154)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x009B00A3
    .dw 0x009A00A8
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(163,160), (168,154), (174,155)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x009A00A8
    .dw 0x009B00AE
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(163,160), (174,155), (177,156)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x009B00AE
    .dw 0x009C00B1
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(163,160), (177,156), (179,157)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x009C00B1
    .dw 0x009D00B3
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(163,160), (179,157), (180,158)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x009D00B3
    .dw 0x009E00B4
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(163,160), (180,158), (179,161)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x009E00B4
    .dw 0x00A100B3
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(163,160), (179,161), (177,163)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x00A100B3
    .dw 0x00A300B1
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(163,160), (177,163), (173,166)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x00A300B1
    .dw 0x00A600AD
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(163,160), (173,166), (168,168)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x00A600AD
    .dw 0x00A800A8
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(163,160), (168,168), (162,168)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x00A800A8
    .dw 0x00A800A2
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(163,160), (162,168), (156,167)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x00A800A2
    .dw 0x00A7009C
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(163,160), (156,167), (152,165)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x00A7009C
    .dw 0x00A50098
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(163,160), (152,165), (148,161)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x00A50098
    .dw 0x00A10094
    ; mouth[19] cmd=0x20 cor=0x0000FF verts=[(163,160), (148,161), (145,158)]
    .dw 0x200000FF
    .dw 0x00A000A3
    .dw 0x00A10094
    .dw 0x009E0091
    .dw 0xFFFFFFFF              ; FIM DO FRAME


ProgramEnd:
.close