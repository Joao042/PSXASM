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

    lui     t3, 0x1F80           ; t3 = 1F800000h (IO base)
    li      sp, 0x801FFF00       ; stack pointer

    ; GP1(00h) - Reset GPU
    li      t0, 0x00000000
    sw      t0, 0x1814(t3)

    ; GP1(03h) - Display Enable (bit0=0 = ON)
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

    ; GP0(E6h) - Mask Bit Setting (off)
    li      t0, 0xE6000000
    sw      t0, 0x1810(t3)


; ==========================================================
; SUB: ClearScreen - fill VRAM com preto
; ==========================================================

ClearScreen:
    li      t0, 0x02000000       ; GP0(02h) Fill Rectangle
    sw      t0, 0x1810(t3)
    li      t0, 0x00000000       ; XY = (0,0)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00140       ; H=240, W=320
    sw      t0, 0x1810(t3)
    jr      ra
    nop

; ==========================================================
; SUB: WaitGPU - espera FIFO GP0 ficar pronto
; ==========================================================

; Le GPUSTAT (1F801814h) ate bit26=1 (Ready to receive Cmd)
WaitGPU:
    lui     t1, 0x0400           ; t1 = mascara bit26
WaitGPU_Lop:
    lw      t2, 0x1814(t3)       ; le GPUSTAT em t2
    nop                          ; <-- load delay: espera
    and     t2, t2, t1           ; t2 = GPUSTAT & bit26
    beqz    t2, WaitGPU_Lop
    nop                          ; <-- branch delay slot
    jr      ra
    nop                          ; <-- branch delay slot

; ==========================================================
; SUB: RenderFrame - a0 = ptr para lista de words
; ==========================================================

RenderFrame:
    addiu   sp, sp, -8
    sw      ra, 0(sp)
    sw      s0, 4(sp)
    move    s0, a0               ; s0 = ptr atual

    ; Limpa tela antes de desenhar
    jal     ClearScreen
    nop

RenderLoop:
    lw      t0, 0(s0)            ; le word do frame
    nop                          ; <-- load delay
    addiu   s0, s0, 4            ; avanca ponteiro
    li      t1, 0xFFFFFFFF
    beq     t0, t1, RenderDone   ; fim do frame?
    nop                          ; <-- branch delay slot

    ; Espera FIFO da GPU ter espaco
    jal     WaitGPU
    nop

    ; Envia word para GP0
    sw      t0, 0x1810(t3)
    j       RenderLoop
    nop                          ; <-- branch delay slot

RenderDone:
    lw      ra, 0(sp)
    lw      s0, 4(sp)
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

    ; Delay entre frames
    li      a0, 0x00100000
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
    .dw Frame26_Data
    .dw Frame27_Data
    .dw Frame28_Data
    .dw Frame29_Data
    .dw Frame30_Data
    .dw Frame31_Data
    .dw Frame32_Data
    .dw 0                       ; terminador NULL

; ---- Frame 0 (rec0, 92 polys) ----
Frame0_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(126,101), (133,67), (142,67)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x00430085
    .dw 0x0043008E
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(126,101), (142,67), (150,69)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x0043008E
    .dw 0x00450096
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(126,101), (150,69), (160,71)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x00450096
    .dw 0x004700A0
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(126,101), (160,71), (169,76)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x004700A0
    .dw 0x004C00A9
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(126,101), (169,76), (176,81)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x004C00A9
    .dw 0x005100B0
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(126,101), (176,81), (181,88)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x005100B0
    .dw 0x005800B5
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(126,101), (181,88), (184,95)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x005800B5
    .dw 0x005F00B8
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(126,101), (184,95), (185,103)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x005F00B8
    .dw 0x006700B9
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(126,101), (185,103), (185,111)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x006700B9
    .dw 0x006F00B9
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(126,101), (185,111), (183,119)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x006F00B9
    .dw 0x007700B7
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(126,101), (183,119), (180,127)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x007700B7
    .dw 0x007F00B4
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(126,101), (180,127), (173,133)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x007F00B4
    .dw 0x008500AD
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(126,101), (173,133), (166,137)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x008500AD
    .dw 0x008900A6
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(126,101), (166,137), (159,141)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x008900A6
    .dw 0x008D009F
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(126,101), (159,141), (153,143)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x008D009F
    .dw 0x008F0099
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(126,101), (153,143), (147,144)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x008F0099
    .dw 0x00900093
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(126,101), (147,144), (142,144)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x00900093
    .dw 0x0090008E
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(126,101), (142,144), (137,143)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x0090008E
    .dw 0x008F0089
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(126,101), (137,143), (134,141)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x008F0089
    .dw 0x008D0086
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(126,101), (134,141), (133,139)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x008D0086
    .dw 0x008B0085
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(126,101), (133,139), (134,136)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x008B0085
    .dw 0x00880086
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(126,101), (134,136), (135,133)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x00880086
    .dw 0x00850087
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(126,101), (135,133), (136,128)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x00850087
    .dw 0x00800088
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(126,101), (136,128), (137,124)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x00800088
    .dw 0x007C0089
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(126,101), (137,124), (138,117)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x007C0089
    .dw 0x0075008A
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(126,101), (138,117), (138,110)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x0075008A
    .dw 0x006E008A
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(126,101), (138,110), (138,103)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x006E008A
    .dw 0x0067008A
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(126,101), (138,103), (137,97)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x0067008A
    .dw 0x00610089
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(126,101), (137,97), (135,90)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x00610089
    .dw 0x005A0087
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(126,101), (135,90), (132,84)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x005A0087
    .dw 0x00540084
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(126,101), (132,84), (128,79)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x00540084
    .dw 0x004F0080
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(126,101), (128,79), (126,74)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x004F0080
    .dw 0x004A007E
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(126,101), (126,74), (125,70)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x004A007E
    .dw 0x0046007D
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(126,101), (125,70), (126,68)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x0046007D
    .dw 0x0044007E
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(126,101), (126,68), (129,67)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x0044007E
    .dw 0x00430081
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(126,101), (129,67), (133,67)]
    .dw 0x2099CCFF
    .dw 0x0065007E
    .dw 0x00430081
    .dw 0x00430085
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(128,91), (126,90), (126,91)]
    .dw 0x20FFFFFF
    .dw 0x005B0080
    .dw 0x005A007E
    .dw 0x005B007E
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(128,91), (128,92), (130,92)]
    .dw 0x20FFFFFF
    .dw 0x005B0080
    .dw 0x005C0080
    .dw 0x005C0082
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(128,91), (130,92), (131,91)]
    .dw 0x20FFFFFF
    .dw 0x005B0080
    .dw 0x005C0082
    .dw 0x005B0083
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(128,91), (132,91), (126,90)]
    .dw 0x20FFFFFF
    .dw 0x005B0080
    .dw 0x005B0084
    .dw 0x005A007E
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(148,95), (143,94), (144,95)]
    .dw 0x20FFFFFF
    .dw 0x005F0094
    .dw 0x005E008F
    .dw 0x005F0090
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(148,95), (146,95), (148,96)]
    .dw 0x20FFFFFF
    .dw 0x005F0094
    .dw 0x005F0092
    .dw 0x00600094
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(148,95), (148,96), (151,96)]
    .dw 0x20FFFFFF
    .dw 0x005F0094
    .dw 0x00600094
    .dw 0x00600097
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(148,95), (151,96), (153,96)]
    .dw 0x20FFFFFF
    .dw 0x005F0094
    .dw 0x00600097
    .dw 0x00600099
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(148,95), (153,96), (155,96)]
    .dw 0x20FFFFFF
    .dw 0x005F0094
    .dw 0x00600099
    .dw 0x0060009B
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(148,95), (155,96), (157,95)]
    .dw 0x20FFFFFF
    .dw 0x005F0094
    .dw 0x0060009B
    .dw 0x005F009D
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(148,95), (157,95), (143,94)]
    .dw 0x20FFFFFF
    .dw 0x005F0094
    .dw 0x005F009D
    .dw 0x005E008F
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(123,81), (122,79), (124,80)]
    .dw 0x20403020
    .dw 0x0051007B
    .dw 0x004F007A
    .dw 0x0050007C
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(123,81), (124,80), (127,81)]
    .dw 0x20403020
    .dw 0x0051007B
    .dw 0x0050007C
    .dw 0x0051007F
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(123,81), (127,81), (128,85)]
    .dw 0x20403020
    .dw 0x0051007B
    .dw 0x0051007F
    .dw 0x00550080
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(123,81), (128,85), (124,83)]
    .dw 0x20403020
    .dw 0x0051007B
    .dw 0x00550080
    .dw 0x0053007C
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(123,81), (124,83), (122,82)]
    .dw 0x20403020
    .dw 0x0051007B
    .dw 0x0053007C
    .dw 0x0052007A
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(123,81), (122,82), (123,84)]
    .dw 0x20403020
    .dw 0x0051007B
    .dw 0x0052007A
    .dw 0x0054007B
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(151,84), (165,87), (160,84)]
    .dw 0x20403020
    .dw 0x00540097
    .dw 0x005700A5
    .dw 0x005400A0
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(151,84), (160,84), (153,82)]
    .dw 0x20403020
    .dw 0x00540097
    .dw 0x005400A0
    .dw 0x00520099
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(151,84), (153,82), (146,81)]
    .dw 0x20403020
    .dw 0x00540097
    .dw 0x00520099
    .dw 0x00510092
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(151,84), (146,81), (139,82)]
    .dw 0x20403020
    .dw 0x00540097
    .dw 0x00510092
    .dw 0x0052008B
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(151,84), (139,82), (138,86)]
    .dw 0x20403020
    .dw 0x00540097
    .dw 0x0052008B
    .dw 0x0056008A
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(151,84), (138,86), (145,84)]
    .dw 0x20403020
    .dw 0x00540097
    .dw 0x0056008A
    .dw 0x00540091
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(151,84), (152,84), (157,86)]
    .dw 0x20403020
    .dw 0x00540097
    .dw 0x00540098
    .dw 0x0056009D
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(151,84), (157,86), (161,88)]
    .dw 0x20403020
    .dw 0x00540097
    .dw 0x0056009D
    .dw 0x005800A1
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(151,84), (161,88), (165,87)]
    .dw 0x20403020
    .dw 0x00540097
    .dw 0x005800A1
    .dw 0x005700A5
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(123,108), (123,111), (129,114)]
    .dw 0x207799DD
    .dw 0x006C007B
    .dw 0x006F007B
    .dw 0x00720081
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(123,108), (129,114), (127,112)]
    .dw 0x207799DD
    .dw 0x006C007B
    .dw 0x00720081
    .dw 0x0070007F
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(123,108), (127,112), (138,114)]
    .dw 0x207799DD
    .dw 0x006C007B
    .dw 0x0070007F
    .dw 0x0072008A
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(123,108), (138,114), (132,91)]
    .dw 0x207799DD
    .dw 0x006C007B
    .dw 0x0072008A
    .dw 0x005B0084
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(123,108), (132,91), (130,95)]
    .dw 0x207799DD
    .dw 0x006C007B
    .dw 0x005B0084
    .dw 0x005F0082
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(123,108), (130,95), (128,98)]
    .dw 0x207799DD
    .dw 0x006C007B
    .dw 0x005F0082
    .dw 0x00620080
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(123,108), (128,98), (127,101)]
    .dw 0x207799DD
    .dw 0x006C007B
    .dw 0x00620080
    .dw 0x0065007F
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(123,108), (127,101), (125,104)]
    .dw 0x207799DD
    .dw 0x006C007B
    .dw 0x0065007F
    .dw 0x0068007D
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(123,108), (125,104), (123,108)]
    .dw 0x207799DD
    .dw 0x006C007B
    .dw 0x0068007D
    .dw 0x006C007B
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(123,108), (123,108), (125,113)]
    .dw 0x207799DD
    .dw 0x006C007B
    .dw 0x006C007B
    .dw 0x0071007D
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(123,108), (125,113), (127,113)]
    .dw 0x207799DD
    .dw 0x006C007B
    .dw 0x0071007D
    .dw 0x0071007F
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(132,123), (129,123), (129,123)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x007B0081
    .dw 0x007B0081
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(132,123), (129,123), (129,124)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x007B0081
    .dw 0x007C0081
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(132,123), (129,124), (129,125)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x007C0081
    .dw 0x007D0081
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(132,123), (129,125), (130,126)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x007D0081
    .dw 0x007E0082
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(132,123), (130,126), (132,127)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x007E0082
    .dw 0x007F0084
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(132,123), (132,127), (134,128)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x007F0084
    .dw 0x00800086
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(132,123), (134,128), (138,127)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x00800086
    .dw 0x007F008A
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(132,123), (138,127), (141,127)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x007F008A
    .dw 0x007F008D
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(132,123), (141,127), (143,126)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x007F008D
    .dw 0x007E008F
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(132,123), (143,126), (145,125)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x007E008F
    .dw 0x007D0091
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(132,123), (145,125), (143,124)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x007D0091
    .dw 0x007C008F
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(132,123), (143,124), (140,123)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x007C008F
    .dw 0x007B008C
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(132,123), (140,123), (137,122)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x007B008C
    .dw 0x007A0089
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(132,123), (137,122), (133,121)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x007A0089
    .dw 0x00790085
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(132,123), (133,121), (130,120)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x00790085
    .dw 0x00780082
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(132,123), (130,120), (128,120)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x00780082
    .dw 0x00780080
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(132,123), (128,120), (128,120)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x00780080
    .dw 0x00780080
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(132,123), (128,120), (128,121)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x00780080
    .dw 0x00790080
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(132,123), (128,121), (129,122)]
    .dw 0x200000FF
    .dw 0x007B0084
    .dw 0x00790080
    .dw 0x007A0081
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 1 (rec1, 93 polys) ----
Frame1_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(145,100), (149,65), (158,65)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x00410095
    .dw 0x0041009E
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(145,100), (158,65), (167,66)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x0041009E
    .dw 0x004200A7
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(145,100), (167,66), (177,69)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x004200A7
    .dw 0x004500B1
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(145,100), (177,69), (183,73)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x004500B1
    .dw 0x004900B7
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(145,100), (183,73), (188,78)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x004900B7
    .dw 0x004E00BC
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(145,100), (188,78), (191,84)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x004E00BC
    .dw 0x005400BF
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(145,100), (191,84), (193,91)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x005400BF
    .dw 0x005B00C1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(145,100), (193,91), (193,98)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x005B00C1
    .dw 0x006200C1
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(145,100), (193,98), (192,105)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x006200C1
    .dw 0x006900C0
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(145,100), (192,105), (190,113)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x006900C0
    .dw 0x007100BE
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(145,100), (190,113), (187,121)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x007100BE
    .dw 0x007900BB
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(145,100), (187,121), (183,128)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x007900BB
    .dw 0x008000B7
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(145,100), (183,128), (177,133)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x008000B7
    .dw 0x008500B1
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(145,100), (177,133), (172,138)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x008500B1
    .dw 0x008A00AC
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(145,100), (172,138), (166,141)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x008A00AC
    .dw 0x008D00A6
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(145,100), (166,141), (161,143)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x008D00A6
    .dw 0x008F00A1
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(145,100), (161,143), (156,145)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x008F00A1
    .dw 0x0091009C
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(145,100), (156,145), (149,144)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x0091009C
    .dw 0x00900095
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(145,100), (149,144), (144,143)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x00900095
    .dw 0x008F0090
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(145,100), (144,143), (141,140)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x008F0090
    .dw 0x008C008D
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(145,100), (141,140), (140,137)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x008C008D
    .dw 0x0089008C
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(145,100), (140,137), (138,133)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x0089008C
    .dw 0x0085008A
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(145,100), (138,133), (137,128)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x0085008A
    .dw 0x00800089
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(145,100), (137,128), (136,122)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x00800089
    .dw 0x007A0088
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(145,100), (136,122), (135,116)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x007A0088
    .dw 0x00740087
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(145,100), (135,116), (134,108)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x00740087
    .dw 0x006C0086
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(145,100), (134,108), (133,101)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x006C0086
    .dw 0x00650085
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(145,100), (133,101), (132,94)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x00650085
    .dw 0x005E0084
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(145,100), (132,94), (131,88)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x005E0084
    .dw 0x00580083
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(145,100), (131,88), (129,81)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x00580083
    .dw 0x00510081
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(145,100), (129,81), (129,76)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x00510081
    .dw 0x004C0081
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(145,100), (129,76), (129,71)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x004C0081
    .dw 0x00470081
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(145,100), (129,71), (131,68)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x00470081
    .dw 0x00440083
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(145,100), (131,68), (135,66)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x00440083
    .dw 0x00420087
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(145,100), (135,66), (141,65)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x00420087
    .dw 0x0041008D
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(145,100), (141,65), (149,65)]
    .dw 0x2099CCFF
    .dw 0x00640091
    .dw 0x0041008D
    .dw 0x00410095
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(137,90), (131,89), (132,90)]
    .dw 0x20FFFFFF
    .dw 0x005A0089
    .dw 0x00590083
    .dw 0x005A0084
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(137,90), (132,90), (133,91)]
    .dw 0x20FFFFFF
    .dw 0x005A0089
    .dw 0x005A0084
    .dw 0x005B0085
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(137,90), (133,91), (135,91)]
    .dw 0x20FFFFFF
    .dw 0x005A0089
    .dw 0x005B0085
    .dw 0x005B0087
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(137,90), (135,91), (137,91)]
    .dw 0x20FFFFFF
    .dw 0x005A0089
    .dw 0x005B0087
    .dw 0x005B0089
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(137,90), (137,91), (139,91)]
    .dw 0x20FFFFFF
    .dw 0x005A0089
    .dw 0x005B0089
    .dw 0x005B008B
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(137,90), (139,91), (141,90)]
    .dw 0x20FFFFFF
    .dw 0x005A0089
    .dw 0x005B008B
    .dw 0x005A008D
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(137,90), (143,90), (131,89)]
    .dw 0x20FFFFFF
    .dw 0x005A0089
    .dw 0x005A008F
    .dw 0x00590083
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(133,81), (128,82), (129,80)]
    .dw 0x20403020
    .dw 0x00510085
    .dw 0x00520080
    .dw 0x00500081
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(133,81), (129,80), (131,79)]
    .dw 0x20403020
    .dw 0x00510085
    .dw 0x00500081
    .dw 0x004F0083
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(133,81), (131,79), (136,80)]
    .dw 0x20403020
    .dw 0x00510085
    .dw 0x004F0083
    .dw 0x00500088
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(133,81), (136,80), (141,81)]
    .dw 0x20403020
    .dw 0x00510085
    .dw 0x00500088
    .dw 0x0051008D
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(133,81), (141,81), (142,85)]
    .dw 0x20403020
    .dw 0x00510085
    .dw 0x0051008D
    .dw 0x0055008E
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(133,81), (142,85), (136,82)]
    .dw 0x20403020
    .dw 0x00510085
    .dw 0x0055008E
    .dw 0x00520088
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(133,81), (136,82), (132,82)]
    .dw 0x20403020
    .dw 0x00510085
    .dw 0x00520088
    .dw 0x00520084
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(133,81), (132,82), (129,82)]
    .dw 0x20403020
    .dw 0x00510085
    .dw 0x00520084
    .dw 0x00520081
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(133,81), (129,82), (128,83)]
    .dw 0x20403020
    .dw 0x00510085
    .dw 0x00520081
    .dw 0x00530080
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(133,81), (128,83), (128,82)]
    .dw 0x20403020
    .dw 0x00510085
    .dw 0x00530080
    .dw 0x00520080
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(167,83), (180,85), (175,83)]
    .dw 0x20403020
    .dw 0x005300A7
    .dw 0x005500B4
    .dw 0x005300AF
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(167,83), (175,83), (169,81)]
    .dw 0x20403020
    .dw 0x005300A7
    .dw 0x005300AF
    .dw 0x005100A9
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(167,83), (169,81), (162,81)]
    .dw 0x20403020
    .dw 0x005300A7
    .dw 0x005100A9
    .dw 0x005100A2
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(167,83), (162,81), (155,82)]
    .dw 0x20403020
    .dw 0x005300A7
    .dw 0x005100A2
    .dw 0x0052009B
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(167,83), (155,82), (154,86)]
    .dw 0x20403020
    .dw 0x005300A7
    .dw 0x0052009B
    .dw 0x0056009A
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(167,83), (154,86), (162,84)]
    .dw 0x20403020
    .dw 0x005300A7
    .dw 0x0056009A
    .dw 0x005400A2
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(167,83), (162,84), (168,84)]
    .dw 0x20403020
    .dw 0x005300A7
    .dw 0x005400A2
    .dw 0x005400A8
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(167,83), (168,84), (173,85)]
    .dw 0x20403020
    .dw 0x005300A7
    .dw 0x005400A8
    .dw 0x005500AD
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(167,83), (173,85), (177,87)]
    .dw 0x20403020
    .dw 0x005300A7
    .dw 0x005500AD
    .dw 0x005700B1
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(167,83), (177,87), (180,85)]
    .dw 0x20403020
    .dw 0x005300A7
    .dw 0x005700B1
    .dw 0x005500B4
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(143,109), (143,112), (146,114)]
    .dw 0x207799DD
    .dw 0x006D008F
    .dw 0x0070008F
    .dw 0x00720092
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(143,109), (146,114), (139,112)]
    .dw 0x207799DD
    .dw 0x006D008F
    .dw 0x00720092
    .dw 0x0070008B
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(143,109), (139,112), (156,113)]
    .dw 0x207799DD
    .dw 0x006D008F
    .dw 0x0070008B
    .dw 0x0071009C
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(143,109), (156,113), (147,89)]
    .dw 0x207799DD
    .dw 0x006D008F
    .dw 0x0071009C
    .dw 0x00590093
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(143,109), (147,89), (147,93)]
    .dw 0x207799DD
    .dw 0x006D008F
    .dw 0x00590093
    .dw 0x005D0093
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(143,109), (147,93), (146,97)]
    .dw 0x207799DD
    .dw 0x006D008F
    .dw 0x005D0093
    .dw 0x00610092
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(143,109), (146,97), (145,101)]
    .dw 0x207799DD
    .dw 0x006D008F
    .dw 0x00610092
    .dw 0x00650091
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(143,109), (145,101), (144,104)]
    .dw 0x207799DD
    .dw 0x006D008F
    .dw 0x00650091
    .dw 0x00680090
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(143,109), (144,104), (143,109)]
    .dw 0x207799DD
    .dw 0x006D008F
    .dw 0x00680090
    .dw 0x006D008F
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(143,109), (143,109), (144,113)]
    .dw 0x207799DD
    .dw 0x006D008F
    .dw 0x006D008F
    .dw 0x00710090
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(143,109), (144,113), (145,114)]
    .dw 0x207799DD
    .dw 0x006D008F
    .dw 0x00710090
    .dw 0x00720091
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(146,124), (140,123), (140,125)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x007B008C
    .dw 0x007D008C
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(146,124), (140,125), (140,127)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x007D008C
    .dw 0x007F008C
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(146,124), (140,127), (141,129)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x007F008C
    .dw 0x0081008D
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(146,124), (141,129), (143,131)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x0081008D
    .dw 0x0083008F
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(146,124), (143,131), (146,131)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x0083008F
    .dw 0x00830092
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(146,124), (146,131), (151,131)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x00830092
    .dw 0x00830097
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(146,124), (151,131), (155,130)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x00830097
    .dw 0x0082009B
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(146,124), (155,130), (158,128)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x0082009B
    .dw 0x0080009E
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(146,124), (158,128), (161,126)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x0080009E
    .dw 0x007E00A1
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(146,124), (161,126), (163,125)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x007E00A1
    .dw 0x007D00A3
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(146,124), (163,125), (161,124)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x007D00A3
    .dw 0x007C00A1
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(146,124), (161,124), (158,123)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x007C00A1
    .dw 0x007B009E
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(146,124), (158,123), (154,122)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x007B009E
    .dw 0x007A009A
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(146,124), (154,122), (149,120)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x007A009A
    .dw 0x00780095
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(146,124), (149,120), (145,121)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x00780095
    .dw 0x00790091
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(146,124), (145,121), (142,120)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x00790091
    .dw 0x0078008E
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(146,124), (142,120), (140,120)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x0078008E
    .dw 0x0078008C
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(146,124), (140,120), (140,121)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x0078008C
    .dw 0x0079008C
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(146,124), (140,121), (140,122)]
    .dw 0x200000FF
    .dw 0x007C0092
    .dw 0x0079008C
    .dw 0x007A008C
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 2 (rec2, 96 polys) ----
Frame2_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(149,102), (152,65), (162,65)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x00410098
    .dw 0x004100A2
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(149,102), (162,65), (171,66)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x004100A2
    .dw 0x004200AB
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(149,102), (171,66), (180,68)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x004200AB
    .dw 0x004400B4
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(149,102), (180,68), (186,72)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x004400B4
    .dw 0x004800BA
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(149,102), (186,72), (191,77)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x004800BA
    .dw 0x004D00BF
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(149,102), (191,77), (193,82)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x004D00BF
    .dw 0x005200C1
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(149,102), (193,82), (195,89)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x005200C1
    .dw 0x005900C3
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(149,102), (195,89), (194,96)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x005900C3
    .dw 0x006000C2
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(149,102), (194,96), (194,103)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x006000C2
    .dw 0x006700C2
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(149,102), (194,103), (192,111)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x006700C2
    .dw 0x006F00C0
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(149,102), (192,111), (189,119)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x006F00C0
    .dw 0x007700BD
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(149,102), (189,119), (185,126)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x007700BD
    .dw 0x007E00B9
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(149,102), (185,126), (180,132)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x007E00B9
    .dw 0x008400B4
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(149,102), (180,132), (175,137)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x008400B4
    .dw 0x008900AF
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(149,102), (175,137), (170,140)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x008900AF
    .dw 0x008C00AA
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(149,102), (170,140), (165,143)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x008C00AA
    .dw 0x008F00A5
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(149,102), (165,143), (160,145)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x008F00A5
    .dw 0x009100A0
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(149,102), (160,145), (153,145)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x009100A0
    .dw 0x00910099
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(149,102), (153,145), (148,143)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x00910099
    .dw 0x008F0094
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(149,102), (148,143), (145,141)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x008F0094
    .dw 0x008D0091
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(149,102), (145,141), (142,137)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x008D0091
    .dw 0x0089008E
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(149,102), (142,137), (141,133)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x0089008E
    .dw 0x0085008D
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(149,102), (141,133), (138,128)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x0085008D
    .dw 0x0080008A
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(149,102), (138,128), (137,122)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x0080008A
    .dw 0x007A0089
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(149,102), (137,122), (135,115)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x007A0089
    .dw 0x00730087
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(149,102), (135,115), (134,108)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x00730087
    .dw 0x006C0086
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(149,102), (134,108), (133,100)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x006C0086
    .dw 0x00640085
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(149,102), (133,100), (132,94)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x00640085
    .dw 0x005E0084
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(149,102), (132,94), (130,87)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x005E0084
    .dw 0x00570082
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(149,102), (130,87), (129,81)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x00570082
    .dw 0x00510081
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(149,102), (129,81), (129,76)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x00510081
    .dw 0x004C0081
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(149,102), (129,76), (130,71)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x004C0081
    .dw 0x00470082
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(149,102), (130,71), (133,68)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x00470082
    .dw 0x00440085
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(149,102), (133,68), (137,66)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x00440085
    .dw 0x00420089
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(149,102), (137,66), (144,65)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x00420089
    .dw 0x00410090
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(149,102), (144,65), (152,65)]
    .dw 0x2099CCFF
    .dw 0x00660095
    .dw 0x00410090
    .dw 0x00410098
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(140,89), (134,88), (135,89)]
    .dw 0x20FFFFFF
    .dw 0x0059008C
    .dw 0x00580086
    .dw 0x00590087
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(140,89), (135,89), (136,90)]
    .dw 0x20FFFFFF
    .dw 0x0059008C
    .dw 0x00590087
    .dw 0x005A0088
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(140,89), (137,90), (140,91)]
    .dw 0x20FFFFFF
    .dw 0x0059008C
    .dw 0x005A0089
    .dw 0x005B008C
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(140,89), (140,91), (142,90)]
    .dw 0x20FFFFFF
    .dw 0x0059008C
    .dw 0x005B008C
    .dw 0x005A008E
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(140,89), (142,90), (145,90)]
    .dw 0x20FFFFFF
    .dw 0x0059008C
    .dw 0x005A008E
    .dw 0x005A0091
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(169,90), (163,91), (165,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00A9
    .dw 0x005B00A3
    .dw 0x005B00A5
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(169,90), (165,91), (167,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00A9
    .dw 0x005B00A5
    .dw 0x005B00A7
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(169,90), (167,91), (169,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00A9
    .dw 0x005B00A7
    .dw 0x005B00A9
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(169,90), (169,91), (172,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00A9
    .dw 0x005B00A9
    .dw 0x005B00AC
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(169,90), (172,91), (174,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00A9
    .dw 0x005B00AC
    .dw 0x005B00AE
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(169,90), (175,91), (177,90)]
    .dw 0x20FFFFFF
    .dw 0x005A00A9
    .dw 0x005B00AF
    .dw 0x005A00B1
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(169,90), (177,90), (163,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00A9
    .dw 0x005A00B1
    .dw 0x005B00A3
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(135,80), (129,81), (130,79)]
    .dw 0x20403020
    .dw 0x00500087
    .dw 0x00510081
    .dw 0x004F0082
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(135,80), (130,79), (133,78)]
    .dw 0x20403020
    .dw 0x00500087
    .dw 0x004F0082
    .dw 0x004E0085
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(135,80), (133,78), (137,79)]
    .dw 0x20403020
    .dw 0x00500087
    .dw 0x004E0085
    .dw 0x004F0089
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(135,80), (137,79), (144,80)]
    .dw 0x20403020
    .dw 0x00500087
    .dw 0x004F0089
    .dw 0x00500090
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(135,80), (144,80), (145,84)]
    .dw 0x20403020
    .dw 0x00500087
    .dw 0x00500090
    .dw 0x00540091
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(135,80), (145,84), (138,81)]
    .dw 0x20403020
    .dw 0x00500087
    .dw 0x00540091
    .dw 0x0051008A
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(135,80), (138,81), (133,81)]
    .dw 0x20403020
    .dw 0x00500087
    .dw 0x0051008A
    .dw 0x00510085
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(135,80), (133,81), (131,81)]
    .dw 0x20403020
    .dw 0x00500087
    .dw 0x00510085
    .dw 0x00510083
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(135,80), (131,81), (130,83)]
    .dw 0x20403020
    .dw 0x00500087
    .dw 0x00510083
    .dw 0x00530082
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(135,80), (130,83), (129,81)]
    .dw 0x20403020
    .dw 0x00500087
    .dw 0x00530082
    .dw 0x00510081
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(172,82), (184,83), (180,81)]
    .dw 0x20403020
    .dw 0x005200AC
    .dw 0x005300B8
    .dw 0x005100B4
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(172,82), (180,81), (174,80)]
    .dw 0x20403020
    .dw 0x005200AC
    .dw 0x005100B4
    .dw 0x005000AE
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(172,82), (174,80), (167,80)]
    .dw 0x20403020
    .dw 0x005200AC
    .dw 0x005000AE
    .dw 0x005000A7
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(172,82), (167,80), (159,81)]
    .dw 0x20403020
    .dw 0x005200AC
    .dw 0x005000A7
    .dw 0x0051009F
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(172,82), (159,81), (158,85)]
    .dw 0x20403020
    .dw 0x005200AC
    .dw 0x0051009F
    .dw 0x0055009E
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(172,82), (158,85), (166,82)]
    .dw 0x20403020
    .dw 0x005200AC
    .dw 0x0055009E
    .dw 0x005200A6
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(172,82), (178,83), (181,85)]
    .dw 0x20403020
    .dw 0x005200AC
    .dw 0x005300B2
    .dw 0x005500B5
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(172,82), (181,85), (184,83)]
    .dw 0x20403020
    .dw 0x005200AC
    .dw 0x005500B5
    .dw 0x005300B8
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(148,111), (148,114), (150,116)]
    .dw 0x207799DD
    .dw 0x006F0094
    .dw 0x00720094
    .dw 0x00740096
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(148,111), (150,116), (143,113)]
    .dw 0x207799DD
    .dw 0x006F0094
    .dw 0x00740096
    .dw 0x0071008F
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(148,111), (143,113), (160,114)]
    .dw 0x207799DD
    .dw 0x006F0094
    .dw 0x0071008F
    .dw 0x007200A0
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(148,111), (160,114), (152,90)]
    .dw 0x207799DD
    .dw 0x006F0094
    .dw 0x007200A0
    .dw 0x005A0098
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(148,111), (152,90), (151,94)]
    .dw 0x207799DD
    .dw 0x006F0094
    .dw 0x005A0098
    .dw 0x005E0097
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(148,111), (151,94), (150,98)]
    .dw 0x207799DD
    .dw 0x006F0094
    .dw 0x005E0097
    .dw 0x00620096
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(148,111), (150,98), (150,102)]
    .dw 0x207799DD
    .dw 0x006F0094
    .dw 0x00620096
    .dw 0x00660096
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(148,111), (150,102), (149,106)]
    .dw 0x207799DD
    .dw 0x006F0094
    .dw 0x00660096
    .dw 0x006A0095
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(148,111), (149,106), (148,111)]
    .dw 0x207799DD
    .dw 0x006F0094
    .dw 0x006A0095
    .dw 0x006F0094
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(148,111), (148,111), (149,115)]
    .dw 0x207799DD
    .dw 0x006F0094
    .dw 0x006F0094
    .dw 0x00730095
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(148,111), (149,115), (150,115)]
    .dw 0x207799DD
    .dw 0x006F0094
    .dw 0x00730095
    .dw 0x00730096
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(150,125), (143,124), (143,126)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x007C008F
    .dw 0x007E008F
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(150,125), (143,126), (144,128)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x007E008F
    .dw 0x00800090
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(150,125), (144,128), (145,130)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x00800090
    .dw 0x00820091
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(150,125), (145,130), (147,132)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x00820091
    .dw 0x00840093
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(150,125), (147,132), (150,132)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x00840093
    .dw 0x00840096
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(150,125), (150,132), (154,132)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x00840096
    .dw 0x0084009A
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(150,125), (154,132), (158,131)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x0084009A
    .dw 0x0083009E
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(150,125), (158,131), (162,129)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x0083009E
    .dw 0x008100A2
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(150,125), (162,129), (164,127)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x008100A2
    .dw 0x007F00A4
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(150,125), (164,127), (166,125)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x007F00A4
    .dw 0x007D00A6
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(150,125), (166,125), (164,124)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x007D00A6
    .dw 0x007C00A4
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(150,125), (164,124), (161,124)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x007C00A4
    .dw 0x007C00A1
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(150,125), (161,124), (158,123)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x007C00A1
    .dw 0x007B009E
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(150,125), (158,123), (153,122)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x007B009E
    .dw 0x007A0099
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(150,125), (153,122), (149,122)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x007A0099
    .dw 0x007A0095
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(150,125), (149,122), (146,121)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x007A0095
    .dw 0x00790092
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(150,125), (146,121), (144,122)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x00790092
    .dw 0x007A0090
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(150,125), (144,122), (143,122)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x007A0090
    .dw 0x007A008F
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(150,125), (143,122), (143,123)]
    .dw 0x200000FF
    .dw 0x007D0096
    .dw 0x007A008F
    .dw 0x007B008F
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 3 (rec3, 98 polys) ----
Frame3_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(153,100), (156,61), (167,61)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x003D009C
    .dw 0x003D00A7
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(153,100), (167,61), (176,63)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x003D00A7
    .dw 0x003F00B0
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(153,100), (176,63), (185,65)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x003F00B0
    .dw 0x004100B9
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(153,100), (185,65), (191,70)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x004100B9
    .dw 0x004600BF
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(153,100), (191,70), (194,75)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x004600BF
    .dw 0x004B00C2
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(153,100), (194,75), (197,81)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x004B00C2
    .dw 0x005100C5
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(153,100), (197,81), (197,88)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x005100C5
    .dw 0x005800C5
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(153,100), (197,88), (197,96)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x005800C5
    .dw 0x006000C5
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(153,100), (197,96), (196,103)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x006000C5
    .dw 0x006700C4
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(153,100), (196,103), (194,111)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x006700C4
    .dw 0x006F00C2
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(153,100), (194,111), (190,119)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x006F00C2
    .dw 0x007700BE
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(153,100), (190,119), (186,126)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x007700BE
    .dw 0x007E00BA
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(153,100), (186,126), (181,132)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x007E00BA
    .dw 0x008400B5
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(153,100), (181,132), (176,137)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x008400B5
    .dw 0x008900B0
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(153,100), (176,137), (172,140)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x008900B0
    .dw 0x008C00AC
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(153,100), (172,140), (167,143)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x008C00AC
    .dw 0x008F00A7
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(153,100), (167,143), (162,145)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x008F00A7
    .dw 0x009100A2
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(153,100), (162,145), (155,145)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x009100A2
    .dw 0x0091009B
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(153,100), (155,145), (150,143)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x0091009B
    .dw 0x008F0096
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(153,100), (150,143), (147,140)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x008F0096
    .dw 0x008C0093
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(153,100), (147,140), (144,137)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x008C0093
    .dw 0x00890090
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(153,100), (144,137), (142,133)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x00890090
    .dw 0x0085008E
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(153,100), (142,133), (140,128)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x0085008E
    .dw 0x0080008C
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(153,100), (140,128), (138,122)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x0080008C
    .dw 0x007A008A
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(153,100), (138,122), (136,115)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x007A008A
    .dw 0x00730088
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(153,100), (136,115), (134,106)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x00730088
    .dw 0x006A0086
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(153,100), (134,106), (133,99)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x006A0086
    .dw 0x00630085
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(153,100), (133,99), (132,92)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x00630085
    .dw 0x005C0084
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(153,100), (132,92), (131,85)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x005C0084
    .dw 0x00550083
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(153,100), (131,85), (130,78)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x00550083
    .dw 0x004E0082
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(153,100), (130,78), (131,73)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x004E0082
    .dw 0x00490083
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(153,100), (131,73), (132,68)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x00490083
    .dw 0x00440084
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(153,100), (132,68), (135,64)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x00440084
    .dw 0x00400087
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(153,100), (135,64), (140,62)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x00400087
    .dw 0x003E008C
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(153,100), (140,62), (147,61)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x003E008C
    .dw 0x003D0093
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(153,100), (147,61), (156,61)]
    .dw 0x2099CCFF
    .dw 0x00640099
    .dw 0x003D0093
    .dw 0x003D009C
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(142,89), (136,87), (137,88)]
    .dw 0x20FFFFFF
    .dw 0x0059008E
    .dw 0x00570088
    .dw 0x00580089
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(142,89), (137,88), (138,89)]
    .dw 0x20FFFFFF
    .dw 0x0059008E
    .dw 0x00580089
    .dw 0x0059008A
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(142,89), (138,89), (139,90)]
    .dw 0x20FFFFFF
    .dw 0x0059008E
    .dw 0x0059008A
    .dw 0x005A008B
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(142,89), (139,90), (142,90)]
    .dw 0x20FFFFFF
    .dw 0x0059008E
    .dw 0x005A008B
    .dw 0x005A008E
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(142,89), (142,90), (145,90)]
    .dw 0x20FFFFFF
    .dw 0x0059008E
    .dw 0x005A008E
    .dw 0x005A0091
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(142,89), (145,90), (147,90)]
    .dw 0x20FFFFFF
    .dw 0x0059008E
    .dw 0x005A0091
    .dw 0x005A0093
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(142,89), (147,90), (149,90)]
    .dw 0x20FFFFFF
    .dw 0x0059008E
    .dw 0x005A0093
    .dw 0x005A0095
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(142,89), (149,90), (150,89)]
    .dw 0x20FFFFFF
    .dw 0x0059008E
    .dw 0x005A0095
    .dw 0x00590096
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(142,89), (150,89), (136,87)]
    .dw 0x20FFFFFF
    .dw 0x0059008E
    .dw 0x00590096
    .dw 0x00570088
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(173,91), (171,91), (174,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00AD
    .dw 0x005B00AB
    .dw 0x005C00AE
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(173,91), (174,92), (176,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00AD
    .dw 0x005C00AE
    .dw 0x005C00B0
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(173,91), (176,92), (178,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00AD
    .dw 0x005C00B0
    .dw 0x005B00B2
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(173,91), (180,91), (181,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00AD
    .dw 0x005B00B4
    .dw 0x005A00B5
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(173,91), (181,90), (167,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00AD
    .dw 0x005A00B5
    .dw 0x005B00A7
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(137,77), (131,78), (133,76)]
    .dw 0x20403020
    .dw 0x004D0089
    .dw 0x004E0083
    .dw 0x004C0085
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(137,77), (133,76), (136,75)]
    .dw 0x20403020
    .dw 0x004D0089
    .dw 0x004C0085
    .dw 0x004B0088
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(137,77), (136,75), (141,75)]
    .dw 0x20403020
    .dw 0x004D0089
    .dw 0x004B0088
    .dw 0x004B008D
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(137,77), (141,75), (147,77)]
    .dw 0x20403020
    .dw 0x004D0089
    .dw 0x004B008D
    .dw 0x004D0093
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(137,77), (147,77), (149,81)]
    .dw 0x20403020
    .dw 0x004D0089
    .dw 0x004D0093
    .dw 0x00510095
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(137,77), (149,81), (141,78)]
    .dw 0x20403020
    .dw 0x004D0089
    .dw 0x00510095
    .dw 0x004E008D
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(137,77), (141,78), (136,78)]
    .dw 0x20403020
    .dw 0x004D0089
    .dw 0x004E008D
    .dw 0x004E0088
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(137,77), (136,78), (133,78)]
    .dw 0x20403020
    .dw 0x004D0089
    .dw 0x004E0088
    .dw 0x004E0085
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(137,77), (133,78), (132,80)]
    .dw 0x20403020
    .dw 0x004D0089
    .dw 0x004E0085
    .dw 0x00500084
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(137,77), (132,80), (131,78)]
    .dw 0x20403020
    .dw 0x004D0089
    .dw 0x00500084
    .dw 0x004E0083
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(176,79), (188,81), (184,78)]
    .dw 0x20403020
    .dw 0x004F00B0
    .dw 0x005100BC
    .dw 0x004E00B8
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(176,79), (184,78), (178,76)]
    .dw 0x20403020
    .dw 0x004F00B0
    .dw 0x004E00B8
    .dw 0x004C00B2
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(176,79), (178,76), (171,77)]
    .dw 0x20403020
    .dw 0x004F00B0
    .dw 0x004C00B2
    .dw 0x004D00AB
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(176,79), (171,77), (163,78)]
    .dw 0x20403020
    .dw 0x004F00B0
    .dw 0x004D00AB
    .dw 0x004E00A3
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(176,79), (163,78), (162,82)]
    .dw 0x20403020
    .dw 0x004F00B0
    .dw 0x004E00A3
    .dw 0x005200A2
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(176,79), (162,82), (170,80)]
    .dw 0x20403020
    .dw 0x004F00B0
    .dw 0x005200A2
    .dw 0x005000AA
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(176,79), (182,80), (185,83)]
    .dw 0x20403020
    .dw 0x004F00B0
    .dw 0x005000B6
    .dw 0x005300B9
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(176,79), (185,83), (188,81)]
    .dw 0x20403020
    .dw 0x004F00B0
    .dw 0x005300B9
    .dw 0x005100BC
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(152,109), (152,113), (153,115)]
    .dw 0x207799DD
    .dw 0x006D0098
    .dw 0x00710098
    .dw 0x00730099
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(152,109), (153,115), (146,112)]
    .dw 0x207799DD
    .dw 0x006D0098
    .dw 0x00730099
    .dw 0x00700092
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(152,109), (146,112), (163,113)]
    .dw 0x207799DD
    .dw 0x006D0098
    .dw 0x00700092
    .dw 0x007100A3
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(152,109), (163,113), (155,87)]
    .dw 0x207799DD
    .dw 0x006D0098
    .dw 0x007100A3
    .dw 0x0057009B
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(152,109), (155,87), (154,92)]
    .dw 0x207799DD
    .dw 0x006D0098
    .dw 0x0057009B
    .dw 0x005C009A
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(152,109), (154,92), (154,97)]
    .dw 0x207799DD
    .dw 0x006D0098
    .dw 0x005C009A
    .dw 0x0061009A
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(152,109), (154,97), (153,100)]
    .dw 0x207799DD
    .dw 0x006D0098
    .dw 0x0061009A
    .dw 0x00640099
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(152,109), (153,100), (152,105)]
    .dw 0x207799DD
    .dw 0x006D0098
    .dw 0x00640099
    .dw 0x00690098
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(152,109), (152,105), (152,109)]
    .dw 0x207799DD
    .dw 0x006D0098
    .dw 0x00690098
    .dw 0x006D0098
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(152,109), (152,109), (152,114)]
    .dw 0x207799DD
    .dw 0x006D0098
    .dw 0x006D0098
    .dw 0x00720098
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(152,109), (152,114), (153,114)]
    .dw 0x207799DD
    .dw 0x006D0098
    .dw 0x00720098
    .dw 0x00720099
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(152,126), (145,125), (145,127)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x007D0091
    .dw 0x007F0091
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(152,126), (145,127), (145,129)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x007F0091
    .dw 0x00810091
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(152,126), (145,129), (147,131)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x00810091
    .dw 0x00830093
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(152,126), (147,131), (149,133)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x00830093
    .dw 0x00850095
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(152,126), (149,133), (152,133)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x00850095
    .dw 0x00850098
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(152,126), (152,133), (156,133)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x00850098
    .dw 0x0085009C
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(152,126), (156,133), (160,132)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x0085009C
    .dw 0x008400A0
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(152,126), (160,132), (164,130)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x008400A0
    .dw 0x008200A4
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(152,126), (164,130), (166,128)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x008200A4
    .dw 0x008000A6
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(152,126), (166,128), (168,126)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x008000A6
    .dw 0x007E00A8
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(152,126), (168,126), (166,125)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x007E00A8
    .dw 0x007D00A6
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(152,126), (166,125), (163,124)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x007D00A6
    .dw 0x007C00A3
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(152,126), (163,124), (160,123)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x007C00A3
    .dw 0x007B00A0
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(152,126), (160,123), (155,123)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x007B00A0
    .dw 0x007B009B
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(152,126), (155,123), (151,123)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x007B009B
    .dw 0x007B0097
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(152,126), (151,123), (148,122)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x007B0097
    .dw 0x007A0094
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(152,126), (148,122), (146,122)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x007A0094
    .dw 0x007A0092
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(152,126), (146,122), (145,123)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x007A0092
    .dw 0x007B0091
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(152,126), (145,123), (145,124)]
    .dw 0x200000FF
    .dw 0x007E0098
    .dw 0x007B0091
    .dw 0x007C0091
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 4 (rec4, 99 polys) ----
Frame4_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(156,101), (159,59), (170,60)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x003B009F
    .dw 0x003C00AA
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(156,101), (170,60), (179,61)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x003C00AA
    .dw 0x003D00B3
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(156,101), (179,61), (187,64)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x003D00B3
    .dw 0x004000BB
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(156,101), (187,64), (193,68)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x004000BB
    .dw 0x004400C1
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(156,101), (193,68), (196,73)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x004400C1
    .dw 0x004900C4
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(156,101), (196,73), (198,79)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x004900C4
    .dw 0x004F00C6
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(156,101), (198,79), (199,87)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x004F00C6
    .dw 0x005700C7
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(156,101), (199,87), (198,94)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x005700C7
    .dw 0x005E00C6
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(156,101), (198,94), (197,102)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x005E00C6
    .dw 0x006600C5
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(156,101), (197,102), (195,110)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x006600C5
    .dw 0x006E00C3
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(156,101), (195,110), (192,118)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x006E00C3
    .dw 0x007600C0
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(156,101), (192,118), (187,126)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x007600C0
    .dw 0x007E00BB
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(156,101), (187,126), (183,132)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x007E00BB
    .dw 0x008400B7
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(156,101), (183,132), (178,137)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x008400B7
    .dw 0x008900B2
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(156,101), (178,137), (174,141)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x008900B2
    .dw 0x008D00AE
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(156,101), (174,141), (169,144)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x008D00AE
    .dw 0x009000A9
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(156,101), (169,144), (164,146)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x009000A9
    .dw 0x009200A4
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(156,101), (164,146), (158,146)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x009200A4
    .dw 0x0092009E
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(156,101), (158,146), (153,144)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x0092009E
    .dw 0x00900099
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(156,101), (153,144), (149,141)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x00900099
    .dw 0x008D0095
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(156,101), (149,141), (146,137)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x008D0095
    .dw 0x00890092
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(156,101), (146,137), (144,133)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x00890092
    .dw 0x00850090
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(156,101), (144,133), (141,128)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x00850090
    .dw 0x0080008D
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(156,101), (141,128), (139,122)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x0080008D
    .dw 0x007A008B
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(156,101), (139,122), (137,114)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x007A008B
    .dw 0x00720089
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(156,101), (137,114), (135,105)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x00720089
    .dw 0x00690087
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(156,101), (135,105), (133,98)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x00690087
    .dw 0x00620085
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(156,101), (133,98), (132,90)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x00620085
    .dw 0x005A0084
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(156,101), (132,90), (131,83)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x005A0084
    .dw 0x00530083
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(156,101), (131,83), (131,76)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x00530083
    .dw 0x004C0083
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(156,101), (131,76), (131,71)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x004C0083
    .dw 0x00470083
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(156,101), (131,71), (133,66)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x00470083
    .dw 0x00420085
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(156,101), (133,66), (136,62)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x00420085
    .dw 0x003E0088
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(156,101), (136,62), (142,60)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x003E0088
    .dw 0x003C008E
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(156,101), (142,60), (149,59)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x003C008E
    .dw 0x003B0095
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(156,101), (149,59), (159,59)]
    .dw 0x2099CCFF
    .dw 0x0065009C
    .dw 0x003B0095
    .dw 0x003B009F
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(144,89), (138,86), (139,88)]
    .dw 0x20FFFFFF
    .dw 0x00590090
    .dw 0x0056008A
    .dw 0x0058008B
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(144,89), (139,88), (140,89)]
    .dw 0x20FFFFFF
    .dw 0x00590090
    .dw 0x0058008B
    .dw 0x0059008C
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(144,89), (140,89), (142,90)]
    .dw 0x20FFFFFF
    .dw 0x00590090
    .dw 0x0059008C
    .dw 0x005A008E
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(144,89), (142,90), (144,90)]
    .dw 0x20FFFFFF
    .dw 0x00590090
    .dw 0x005A008E
    .dw 0x005A0090
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(144,89), (144,90), (147,90)]
    .dw 0x20FFFFFF
    .dw 0x00590090
    .dw 0x005A0090
    .dw 0x005A0093
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(144,89), (147,90), (149,90)]
    .dw 0x20FFFFFF
    .dw 0x00590090
    .dw 0x005A0093
    .dw 0x005A0095
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(144,89), (149,90), (151,90)]
    .dw 0x20FFFFFF
    .dw 0x00590090
    .dw 0x005A0095
    .dw 0x005A0097
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(144,89), (152,90), (138,86)]
    .dw 0x20FFFFFF
    .dw 0x00590090
    .dw 0x005A0098
    .dw 0x0056008A
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(176,91), (171,91), (174,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00B0
    .dw 0x005B00AB
    .dw 0x005C00AE
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(176,91), (174,92), (176,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00B0
    .dw 0x005C00AE
    .dw 0x005C00B0
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(176,91), (176,92), (179,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00B0
    .dw 0x005C00B0
    .dw 0x005C00B3
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(176,91), (179,92), (182,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00B0
    .dw 0x005C00B3
    .dw 0x005C00B6
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(176,91), (182,92), (183,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00B0
    .dw 0x005C00B6
    .dw 0x005B00B7
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(176,91), (183,91), (185,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00B0
    .dw 0x005B00B7
    .dw 0x005A00B9
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(176,91), (185,90), (169,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00B0
    .dw 0x005A00B9
    .dw 0x005B00A9
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(140,76), (133,77), (135,74)]
    .dw 0x20403020
    .dw 0x004C008C
    .dw 0x004D0085
    .dw 0x004A0087
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(140,76), (135,74), (139,73)]
    .dw 0x20403020
    .dw 0x004C008C
    .dw 0x004A0087
    .dw 0x0049008B
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(140,76), (139,73), (144,73)]
    .dw 0x20403020
    .dw 0x004C008C
    .dw 0x0049008B
    .dw 0x00490090
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(140,76), (144,73), (151,75)]
    .dw 0x20403020
    .dw 0x004C008C
    .dw 0x00490090
    .dw 0x004B0097
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(140,76), (151,75), (152,80)]
    .dw 0x20403020
    .dw 0x004C008C
    .dw 0x004B0097
    .dw 0x00500098
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(140,76), (152,80), (144,76)]
    .dw 0x20403020
    .dw 0x004C008C
    .dw 0x00500098
    .dw 0x004C0090
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(140,76), (136,77), (134,79)]
    .dw 0x20403020
    .dw 0x004C008C
    .dw 0x004D0088
    .dw 0x004F0086
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(140,76), (134,79), (133,77)]
    .dw 0x20403020
    .dw 0x004C008C
    .dw 0x004F0086
    .dw 0x004D0085
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(179,77), (191,79), (187,76)]
    .dw 0x20403020
    .dw 0x004D00B3
    .dw 0x004F00BF
    .dw 0x004C00BB
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(179,77), (187,76), (182,74)]
    .dw 0x20403020
    .dw 0x004D00B3
    .dw 0x004C00BB
    .dw 0x004A00B6
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(179,77), (182,74), (175,75)]
    .dw 0x20403020
    .dw 0x004D00B3
    .dw 0x004A00B6
    .dw 0x004B00AF
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(179,77), (175,75), (167,76)]
    .dw 0x20403020
    .dw 0x004D00B3
    .dw 0x004B00AF
    .dw 0x004C00A7
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(179,77), (167,76), (166,81)]
    .dw 0x20403020
    .dw 0x004D00B3
    .dw 0x004C00A7
    .dw 0x005100A6
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(179,77), (166,81), (174,78)]
    .dw 0x20403020
    .dw 0x004D00B3
    .dw 0x005100A6
    .dw 0x004E00AE
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(179,77), (174,78), (181,77)]
    .dw 0x20403020
    .dw 0x004D00B3
    .dw 0x004E00AE
    .dw 0x004D00B5
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(179,77), (181,77), (185,79)]
    .dw 0x20403020
    .dw 0x004D00B3
    .dw 0x004D00B5
    .dw 0x004F00B9
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(179,77), (185,79), (189,81)]
    .dw 0x20403020
    .dw 0x004D00B3
    .dw 0x004F00B9
    .dw 0x005100BD
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(179,77), (189,81), (191,79)]
    .dw 0x20403020
    .dw 0x004D00B3
    .dw 0x005100BD
    .dw 0x004F00BF
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(155,111), (155,114), (156,116)]
    .dw 0x207799DD
    .dw 0x006F009B
    .dw 0x0072009B
    .dw 0x0074009C
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(155,111), (156,116), (149,113)]
    .dw 0x207799DD
    .dw 0x006F009B
    .dw 0x0074009C
    .dw 0x00710095
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(155,111), (149,113), (166,115)]
    .dw 0x207799DD
    .dw 0x006F009B
    .dw 0x00710095
    .dw 0x007300A6
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(155,111), (166,115), (158,87)]
    .dw 0x207799DD
    .dw 0x006F009B
    .dw 0x007300A6
    .dw 0x0057009E
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(155,111), (158,87), (157,93)]
    .dw 0x207799DD
    .dw 0x006F009B
    .dw 0x0057009E
    .dw 0x005D009D
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(155,111), (157,93), (157,97)]
    .dw 0x207799DD
    .dw 0x006F009B
    .dw 0x005D009D
    .dw 0x0061009D
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(155,111), (157,97), (156,102)]
    .dw 0x207799DD
    .dw 0x006F009B
    .dw 0x0061009D
    .dw 0x0066009C
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(155,111), (156,102), (155,106)]
    .dw 0x207799DD
    .dw 0x006F009B
    .dw 0x0066009C
    .dw 0x006A009B
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(155,111), (155,106), (155,111)]
    .dw 0x207799DD
    .dw 0x006F009B
    .dw 0x006A009B
    .dw 0x006F009B
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(155,111), (155,111), (155,116)]
    .dw 0x207799DD
    .dw 0x006F009B
    .dw 0x006F009B
    .dw 0x0074009B
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(155,111), (155,116), (156,116)]
    .dw 0x207799DD
    .dw 0x006F009B
    .dw 0x0074009B
    .dw 0x0074009C
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(156,126), (147,125), (147,128)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x007D0093
    .dw 0x00800093
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(156,126), (147,128), (148,131)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x00800093
    .dw 0x00830094
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(156,126), (148,131), (149,134)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x00830094
    .dw 0x00860095
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(156,126), (149,134), (152,137)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x00860095
    .dw 0x00890098
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(156,126), (152,137), (156,138)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x00890098
    .dw 0x008A009C
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(156,126), (156,138), (160,138)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x008A009C
    .dw 0x008A00A0
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(156,126), (160,138), (164,136)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x008A00A0
    .dw 0x008800A4
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(156,126), (164,136), (168,134)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x008800A4
    .dw 0x008600A8
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(156,126), (168,134), (170,131)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x008600A8
    .dw 0x008300AA
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(156,126), (170,131), (171,128)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x008300AA
    .dw 0x008000AB
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(156,126), (171,128), (170,127)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x008000AB
    .dw 0x007F00AA
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(156,126), (170,127), (167,126)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x007F00AA
    .dw 0x007E00A7
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(156,126), (167,126), (164,125)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x007E00A7
    .dw 0x007D00A4
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(156,126), (164,125), (160,124)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x007D00A4
    .dw 0x007C00A0
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(156,126), (160,124), (156,124)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x007C00A0
    .dw 0x007C009C
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(156,126), (156,124), (152,123)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x007C009C
    .dw 0x007B0098
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(156,126), (152,123), (150,123)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x007B0098
    .dw 0x007B0096
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(156,126), (150,123), (148,123)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x007B0096
    .dw 0x007B0094
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(156,126), (148,123), (147,124)]
    .dw 0x200000FF
    .dw 0x007E009C
    .dw 0x007B0094
    .dw 0x007C0093
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 5 (rec5, 100 polys) ----
Frame5_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(162,103), (165,58), (176,59)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x003A00A5
    .dw 0x003B00B0
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(162,103), (176,59), (185,60)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x003B00B0
    .dw 0x003C00B9
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(162,103), (185,60), (193,62)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x003C00B9
    .dw 0x003E00C1
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(162,103), (193,62), (199,67)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x003E00C1
    .dw 0x004300C7
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(162,103), (199,67), (202,72)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x004300C7
    .dw 0x004800CA
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(162,103), (202,72), (204,78)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x004800CA
    .dw 0x004E00CC
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(162,103), (204,78), (204,86)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x004E00CC
    .dw 0x005600CC
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(162,103), (204,86), (204,93)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x005600CC
    .dw 0x005D00CC
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(162,103), (204,93), (202,102)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x005D00CC
    .dw 0x006600CA
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(162,103), (202,102), (200,110)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x006600CA
    .dw 0x006E00C8
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(162,103), (200,110), (196,120)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x006E00C8
    .dw 0x007800C4
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(162,103), (196,120), (192,128)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x007800C4
    .dw 0x008000C0
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(162,103), (192,128), (188,135)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x008000C0
    .dw 0x008700BC
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(162,103), (188,135), (183,140)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x008700BC
    .dw 0x008C00B7
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(162,103), (183,140), (179,144)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x008C00B7
    .dw 0x009000B3
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(162,103), (179,144), (174,148)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x009000B3
    .dw 0x009400AE
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(162,103), (174,148), (169,151)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x009400AE
    .dw 0x009700A9
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(162,103), (169,151), (163,151)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x009700A9
    .dw 0x009700A3
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(162,103), (163,151), (157,150)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x009700A3
    .dw 0x0096009D
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(162,103), (157,150), (153,146)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x0096009D
    .dw 0x00920099
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(162,103), (153,146), (150,142)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x00920099
    .dw 0x008E0096
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(162,103), (150,142), (147,137)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x008E0096
    .dw 0x00890093
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(162,103), (147,137), (144,131)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x00890093
    .dw 0x00830090
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(162,103), (144,131), (141,125)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x00830090
    .dw 0x007D008D
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(162,103), (141,125), (138,116)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x007D008D
    .dw 0x0074008A
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(162,103), (138,116), (136,107)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x0074008A
    .dw 0x006B0088
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(162,103), (136,107), (135,98)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x006B0088
    .dw 0x00620087
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(162,103), (135,98), (134,90)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x00620087
    .dw 0x005A0086
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(162,103), (134,90), (133,83)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x005A0086
    .dw 0x00530085
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(162,103), (133,83), (133,76)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x00530085
    .dw 0x004C0085
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(162,103), (133,76), (134,70)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x004C0085
    .dw 0x00460086
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(162,103), (134,70), (136,65)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x00460086
    .dw 0x00410088
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(162,103), (136,65), (140,61)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x00410088
    .dw 0x003D008C
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(162,103), (140,61), (147,59)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x003D008C
    .dw 0x003B0093
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(162,103), (147,59), (155,58)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x003B0093
    .dw 0x003A009B
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(162,103), (155,58), (165,58)]
    .dw 0x2099CCFF
    .dw 0x006700A2
    .dw 0x003A009B
    .dw 0x003A00A5
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(149,89), (143,86), (144,88)]
    .dw 0x20FFFFFF
    .dw 0x00590095
    .dw 0x0056008F
    .dw 0x00580090
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(149,89), (144,88), (145,89)]
    .dw 0x20FFFFFF
    .dw 0x00590095
    .dw 0x00580090
    .dw 0x00590091
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(149,89), (145,89), (146,90)]
    .dw 0x20FFFFFF
    .dw 0x00590095
    .dw 0x00590091
    .dw 0x005A0092
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(149,89), (146,90), (149,91)]
    .dw 0x20FFFFFF
    .dw 0x00590095
    .dw 0x005A0092
    .dw 0x005B0095
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(149,89), (149,91), (152,91)]
    .dw 0x20FFFFFF
    .dw 0x00590095
    .dw 0x005B0095
    .dw 0x005B0098
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(149,89), (152,91), (155,90)]
    .dw 0x20FFFFFF
    .dw 0x00590095
    .dw 0x005B0098
    .dw 0x005A009B
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(149,89), (155,90), (157,90)]
    .dw 0x20FFFFFF
    .dw 0x00590095
    .dw 0x005A009B
    .dw 0x005A009D
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(149,89), (157,90), (143,86)]
    .dw 0x20FFFFFF
    .dw 0x00590095
    .dw 0x005A009D
    .dw 0x0056008F
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(182,90), (175,90), (177,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00B6
    .dw 0x005A00AF
    .dw 0x005B00B1
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(182,90), (177,91), (179,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00B6
    .dw 0x005B00B1
    .dw 0x005B00B3
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(182,90), (179,91), (182,92)]
    .dw 0x20FFFFFF
    .dw 0x005A00B6
    .dw 0x005B00B3
    .dw 0x005C00B6
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(182,90), (182,92), (185,92)]
    .dw 0x20FFFFFF
    .dw 0x005A00B6
    .dw 0x005C00B6
    .dw 0x005C00B9
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(182,90), (185,92), (187,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00B6
    .dw 0x005C00B9
    .dw 0x005B00BB
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(182,90), (187,91), (189,90)]
    .dw 0x20FFFFFF
    .dw 0x005A00B6
    .dw 0x005B00BB
    .dw 0x005A00BD
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(182,90), (189,90), (190,89)]
    .dw 0x20FFFFFF
    .dw 0x005A00B6
    .dw 0x005A00BD
    .dw 0x005900BE
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(182,90), (190,89), (175,90)]
    .dw 0x20FFFFFF
    .dw 0x005A00B6
    .dw 0x005900BE
    .dw 0x005A00AF
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(146,74), (137,75), (140,72)]
    .dw 0x20403020
    .dw 0x004A0092
    .dw 0x004B0089
    .dw 0x0048008C
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(146,74), (140,72), (144,71)]
    .dw 0x20403020
    .dw 0x004A0092
    .dw 0x0048008C
    .dw 0x00470090
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(146,74), (144,71), (150,71)]
    .dw 0x20403020
    .dw 0x004A0092
    .dw 0x00470090
    .dw 0x00470096
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(146,74), (150,71), (157,73)]
    .dw 0x20403020
    .dw 0x004A0092
    .dw 0x00470096
    .dw 0x0049009D
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(146,74), (157,73), (158,78)]
    .dw 0x20403020
    .dw 0x004A0092
    .dw 0x0049009D
    .dw 0x004E009E
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(146,74), (158,78), (150,74)]
    .dw 0x20403020
    .dw 0x004A0092
    .dw 0x004E009E
    .dw 0x004A0096
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(146,74), (141,75), (139,77)]
    .dw 0x20403020
    .dw 0x004A0092
    .dw 0x004B008D
    .dw 0x004D008B
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(146,74), (139,77), (137,75)]
    .dw 0x20403020
    .dw 0x004A0092
    .dw 0x004D008B
    .dw 0x004B0089
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(186,75), (197,77), (194,74)]
    .dw 0x20403020
    .dw 0x004B00BA
    .dw 0x004D00C5
    .dw 0x004A00C2
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(186,75), (194,74), (189,73)]
    .dw 0x20403020
    .dw 0x004B00BA
    .dw 0x004A00C2
    .dw 0x004900BD
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(186,75), (189,73), (182,73)]
    .dw 0x20403020
    .dw 0x004B00BA
    .dw 0x004900BD
    .dw 0x004900B6
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(186,75), (182,73), (174,74)]
    .dw 0x20403020
    .dw 0x004B00BA
    .dw 0x004900B6
    .dw 0x004A00AE
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(186,75), (174,74), (173,79)]
    .dw 0x20403020
    .dw 0x004B00BA
    .dw 0x004A00AE
    .dw 0x004F00AD
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(186,75), (173,79), (182,76)]
    .dw 0x20403020
    .dw 0x004B00BA
    .dw 0x004F00AD
    .dw 0x004C00B6
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(186,75), (182,76), (188,76)]
    .dw 0x20403020
    .dw 0x004B00BA
    .dw 0x004C00B6
    .dw 0x004C00BC
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(186,75), (188,76), (193,77)]
    .dw 0x20403020
    .dw 0x004B00BA
    .dw 0x004C00BC
    .dw 0x004D00C1
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(186,75), (193,77), (195,80)]
    .dw 0x20403020
    .dw 0x004B00BA
    .dw 0x004D00C1
    .dw 0x005000C3
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(186,75), (195,80), (197,77)]
    .dw 0x20403020
    .dw 0x004B00BA
    .dw 0x005000C3
    .dw 0x004D00C5
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(162,113), (162,117), (162,119)]
    .dw 0x207799DD
    .dw 0x007100A2
    .dw 0x007500A2
    .dw 0x007700A2
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(162,113), (162,119), (154,116)]
    .dw 0x207799DD
    .dw 0x007100A2
    .dw 0x007700A2
    .dw 0x0074009A
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(162,113), (154,116), (171,117)]
    .dw 0x207799DD
    .dw 0x007100A2
    .dw 0x0074009A
    .dw 0x007500AB
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(162,113), (171,117), (164,87)]
    .dw 0x207799DD
    .dw 0x007100A2
    .dw 0x007500AB
    .dw 0x005700A4
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(162,113), (164,87), (164,94)]
    .dw 0x207799DD
    .dw 0x007100A2
    .dw 0x005700A4
    .dw 0x005E00A4
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(162,113), (164,94), (163,99)]
    .dw 0x207799DD
    .dw 0x007100A2
    .dw 0x005E00A4
    .dw 0x006300A3
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(162,113), (163,99), (163,103)]
    .dw 0x207799DD
    .dw 0x007100A2
    .dw 0x006300A3
    .dw 0x006700A3
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(162,113), (163,103), (162,108)]
    .dw 0x207799DD
    .dw 0x007100A2
    .dw 0x006700A3
    .dw 0x006C00A2
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(162,113), (162,108), (162,113)]
    .dw 0x207799DD
    .dw 0x007100A2
    .dw 0x006C00A2
    .dw 0x007100A2
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(162,113), (162,113), (162,118)]
    .dw 0x207799DD
    .dw 0x007100A2
    .dw 0x007100A2
    .dw 0x007600A2
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(162,113), (162,118), (162,118)]
    .dw 0x207799DD
    .dw 0x007100A2
    .dw 0x007600A2
    .dw 0x007600A2
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(162,129), (151,130), (151,134)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x00820097
    .dw 0x00860097
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(162,129), (151,134), (152,138)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x00860097
    .dw 0x008A0098
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(162,129), (152,138), (154,142)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x008A0098
    .dw 0x008E009A
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(162,129), (154,142), (157,145)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x008E009A
    .dw 0x0091009D
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(162,129), (157,145), (161,146)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x0091009D
    .dw 0x009200A1
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(162,129), (161,146), (166,146)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x009200A1
    .dw 0x009200A6
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(162,129), (166,146), (171,143)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x009200A6
    .dw 0x008F00AB
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(162,129), (171,143), (174,140)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x008F00AB
    .dw 0x008C00AE
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(162,129), (174,140), (176,136)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x008C00AE
    .dw 0x008800B0
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(162,129), (176,136), (176,132)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x008800B0
    .dw 0x008400B0
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(162,129), (176,132), (175,130)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x008400B0
    .dw 0x008200AF
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(162,129), (175,130), (173,129)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x008200AF
    .dw 0x008100AD
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(162,129), (173,129), (170,127)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x008100AD
    .dw 0x007F00AA
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(162,129), (170,127), (165,126)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x007F00AA
    .dw 0x007E00A5
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(162,129), (165,126), (161,126)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x007E00A5
    .dw 0x007E00A1
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(162,129), (161,126), (157,125)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x007E00A1
    .dw 0x007D009D
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(162,129), (157,125), (154,126)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x007D009D
    .dw 0x007E009A
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(162,129), (154,126), (153,127)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x007E009A
    .dw 0x007F0099
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(162,129), (153,127), (152,128)]
    .dw 0x200000FF
    .dw 0x008100A2
    .dw 0x007F0099
    .dw 0x00800098
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 6 (rec6, 100 polys) ----
Frame6_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(166,102), (169,58), (180,58)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x003A00A9
    .dw 0x003A00B4
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(166,102), (180,58), (189,60)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x003A00B4
    .dw 0x003C00BD
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(166,102), (189,60), (197,63)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x003C00BD
    .dw 0x003F00C5
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(166,102), (197,63), (201,67)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x003F00C5
    .dw 0x004300C9
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(166,102), (201,67), (204,73)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x004300C9
    .dw 0x004900CC
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(166,102), (204,73), (206,79)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x004900CC
    .dw 0x004F00CE
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(166,102), (206,79), (206,87)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x004F00CE
    .dw 0x005700CE
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(166,102), (206,87), (205,95)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x005700CE
    .dw 0x005F00CD
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(166,102), (205,95), (204,103)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x005F00CD
    .dw 0x006700CC
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(166,102), (204,103), (201,112)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x006700CC
    .dw 0x007000C9
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(166,102), (201,112), (197,121)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x007000C9
    .dw 0x007900C5
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(166,102), (197,121), (193,129)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x007900C5
    .dw 0x008100C1
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(166,102), (193,129), (189,136)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x008100C1
    .dw 0x008800BD
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(166,102), (189,136), (184,142)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x008800BD
    .dw 0x008E00B8
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(166,102), (184,142), (180,146)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x008E00B8
    .dw 0x009200B4
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(166,102), (180,146), (176,150)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x009200B4
    .dw 0x009600B0
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(166,102), (176,150), (171,152)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x009600B0
    .dw 0x009800AB
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(166,102), (171,152), (164,153)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x009800AB
    .dw 0x009900A4
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(166,102), (164,153), (158,151)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x009900A4
    .dw 0x0097009E
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(166,102), (158,151), (154,148)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x0097009E
    .dw 0x0094009A
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(166,102), (154,148), (151,144)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x0094009A
    .dw 0x00900097
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(166,102), (151,144), (148,139)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x00900097
    .dw 0x008B0094
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(166,102), (148,139), (145,133)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x008B0094
    .dw 0x00850091
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(166,102), (145,133), (142,126)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x00850091
    .dw 0x007E008E
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(166,102), (142,126), (139,117)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x007E008E
    .dw 0x0075008B
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(166,102), (139,117), (137,108)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x0075008B
    .dw 0x006C0089
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(166,102), (137,108), (136,99)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x006C0089
    .dw 0x00630088
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(166,102), (136,99), (135,91)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x00630088
    .dw 0x005B0087
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(166,102), (135,91), (135,83)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x005B0087
    .dw 0x00530087
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(166,102), (135,83), (135,76)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x00530087
    .dw 0x004C0087
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(166,102), (135,76), (137,70)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x004C0087
    .dw 0x00460089
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(166,102), (137,70), (140,64)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x00460089
    .dw 0x0040008C
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(166,102), (140,64), (144,60)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x0040008C
    .dw 0x003C0090
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(166,102), (144,60), (151,58)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x003C0090
    .dw 0x003A0097
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(166,102), (151,58), (159,57)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x003A0097
    .dw 0x0039009F
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(166,102), (159,57), (169,58)]
    .dw 0x2099CCFF
    .dw 0x006600A6
    .dw 0x0039009F
    .dw 0x003A00A9
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(152,89), (146,86), (146,88)]
    .dw 0x20FFFFFF
    .dw 0x00590098
    .dw 0x00560092
    .dw 0x00580092
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(152,89), (146,88), (147,89)]
    .dw 0x20FFFFFF
    .dw 0x00590098
    .dw 0x00580092
    .dw 0x00590093
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(152,89), (147,89), (149,90)]
    .dw 0x20FFFFFF
    .dw 0x00590098
    .dw 0x00590093
    .dw 0x005A0095
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(152,89), (149,90), (152,91)]
    .dw 0x20FFFFFF
    .dw 0x00590098
    .dw 0x005A0095
    .dw 0x005B0098
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(152,89), (152,91), (155,91)]
    .dw 0x20FFFFFF
    .dw 0x00590098
    .dw 0x005B0098
    .dw 0x005B009B
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(152,89), (155,91), (158,90)]
    .dw 0x20FFFFFF
    .dw 0x00590098
    .dw 0x005B009B
    .dw 0x005A009E
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(152,89), (158,90), (160,90)]
    .dw 0x20FFFFFF
    .dw 0x00590098
    .dw 0x005A009E
    .dw 0x005A00A0
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(152,89), (161,90), (146,86)]
    .dw 0x20FFFFFF
    .dw 0x00590098
    .dw 0x005A00A1
    .dw 0x00560092
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(184,91), (177,90), (178,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00B8
    .dw 0x005A00B1
    .dw 0x005B00B2
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(184,91), (179,91), (182,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00B8
    .dw 0x005B00B3
    .dw 0x005C00B6
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(184,91), (182,92), (185,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00B8
    .dw 0x005C00B6
    .dw 0x005C00B9
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(184,91), (185,92), (188,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00B8
    .dw 0x005C00B9
    .dw 0x005C00BC
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(184,91), (188,92), (190,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00B8
    .dw 0x005C00BC
    .dw 0x005C00BE
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(184,91), (190,92), (192,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00B8
    .dw 0x005C00BE
    .dw 0x005B00C0
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(184,91), (192,91), (193,89)]
    .dw 0x20FFFFFF
    .dw 0x005B00B8
    .dw 0x005B00C0
    .dw 0x005900C1
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(184,91), (193,89), (177,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00B8
    .dw 0x005900C1
    .dw 0x005A00B1
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(148,73), (140,75), (142,71)]
    .dw 0x20403020
    .dw 0x00490094
    .dw 0x004B008C
    .dw 0x0047008E
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(148,73), (142,71), (146,70)]
    .dw 0x20403020
    .dw 0x00490094
    .dw 0x0047008E
    .dw 0x00460092
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(148,73), (146,70), (152,71)]
    .dw 0x20403020
    .dw 0x00490094
    .dw 0x00460092
    .dw 0x00470098
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(148,73), (152,71), (160,73)]
    .dw 0x20403020
    .dw 0x00490094
    .dw 0x00470098
    .dw 0x004900A0
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(148,73), (160,73), (161,78)]
    .dw 0x20403020
    .dw 0x00490094
    .dw 0x004900A0
    .dw 0x004E00A1
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(148,73), (161,78), (153,74)]
    .dw 0x20403020
    .dw 0x00490094
    .dw 0x004E00A1
    .dw 0x004A0099
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(148,73), (143,74), (141,77)]
    .dw 0x20403020
    .dw 0x00490094
    .dw 0x004A008F
    .dw 0x004D008D
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(148,73), (141,77), (140,75)]
    .dw 0x20403020
    .dw 0x00490094
    .dw 0x004D008D
    .dw 0x004B008C
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(190,75), (200,77), (198,74)]
    .dw 0x20403020
    .dw 0x004B00BE
    .dw 0x004D00C8
    .dw 0x004A00C6
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(190,75), (198,74), (193,72)]
    .dw 0x20403020
    .dw 0x004B00BE
    .dw 0x004A00C6
    .dw 0x004800C1
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(190,75), (193,72), (187,73)]
    .dw 0x20403020
    .dw 0x004B00BE
    .dw 0x004800C1
    .dw 0x004900BB
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(190,75), (187,73), (178,74)]
    .dw 0x20403020
    .dw 0x004B00BE
    .dw 0x004900BB
    .dw 0x004A00B2
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(190,75), (178,74), (176,79)]
    .dw 0x20403020
    .dw 0x004B00BE
    .dw 0x004A00B2
    .dw 0x004F00B0
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(190,75), (176,79), (186,76)]
    .dw 0x20403020
    .dw 0x004B00BE
    .dw 0x004F00B0
    .dw 0x004C00BA
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(190,75), (186,76), (192,76)]
    .dw 0x20403020
    .dw 0x004B00BE
    .dw 0x004C00BA
    .dw 0x004C00C0
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(190,75), (192,76), (196,77)]
    .dw 0x20403020
    .dw 0x004B00BE
    .dw 0x004C00C0
    .dw 0x004D00C4
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(190,75), (196,77), (198,80)]
    .dw 0x20403020
    .dw 0x004B00BE
    .dw 0x004D00C4
    .dw 0x005000C6
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(190,75), (198,80), (200,77)]
    .dw 0x20403020
    .dw 0x004B00BE
    .dw 0x005000C6
    .dw 0x004D00C8
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(165,113), (165,116), (165,119)]
    .dw 0x207799DD
    .dw 0x007100A5
    .dw 0x007400A5
    .dw 0x007700A5
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(165,113), (165,119), (157,116)]
    .dw 0x207799DD
    .dw 0x007100A5
    .dw 0x007700A5
    .dw 0x0074009D
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(165,113), (157,116), (174,117)]
    .dw 0x207799DD
    .dw 0x007100A5
    .dw 0x0074009D
    .dw 0x007500AE
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(165,113), (174,117), (168,87)]
    .dw 0x207799DD
    .dw 0x007100A5
    .dw 0x007500AE
    .dw 0x005700A8
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(165,113), (168,87), (167,93)]
    .dw 0x207799DD
    .dw 0x007100A5
    .dw 0x005700A8
    .dw 0x005D00A7
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(165,113), (167,93), (167,98)]
    .dw 0x207799DD
    .dw 0x007100A5
    .dw 0x005D00A7
    .dw 0x006200A7
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(165,113), (167,98), (166,103)]
    .dw 0x207799DD
    .dw 0x007100A5
    .dw 0x006200A7
    .dw 0x006700A6
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(165,113), (166,103), (166,107)]
    .dw 0x207799DD
    .dw 0x007100A5
    .dw 0x006700A6
    .dw 0x006B00A6
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(165,113), (166,107), (165,113)]
    .dw 0x207799DD
    .dw 0x007100A5
    .dw 0x006B00A6
    .dw 0x007100A5
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(165,113), (165,113), (165,118)]
    .dw 0x207799DD
    .dw 0x007100A5
    .dw 0x007100A5
    .dw 0x007600A5
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(165,113), (165,118), (165,118)]
    .dw 0x207799DD
    .dw 0x007100A5
    .dw 0x007600A5
    .dw 0x007600A5
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(165,129), (153,131), (154,135)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x00830099
    .dw 0x0087009A
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(165,129), (154,135), (155,138)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x0087009A
    .dw 0x008A009B
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(165,129), (155,138), (157,142)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x008A009B
    .dw 0x008E009D
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(165,129), (157,142), (160,144)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x008E009D
    .dw 0x009000A0
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(165,129), (160,144), (164,146)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x009000A0
    .dw 0x009200A4
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(165,129), (164,146), (169,145)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x009200A4
    .dw 0x009100A9
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(165,129), (169,145), (172,143)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x009100A9
    .dw 0x008F00AC
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(165,129), (172,143), (175,140)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x008F00AC
    .dw 0x008C00AF
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(165,129), (175,140), (177,137)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x008C00AF
    .dw 0x008900B1
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(165,129), (177,137), (178,133)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x008900B1
    .dw 0x008500B2
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(165,129), (178,133), (177,131)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x008500B2
    .dw 0x008300B1
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(165,129), (177,131), (175,129)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x008300B1
    .dw 0x008100AF
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(165,129), (175,129), (173,128)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x008100AF
    .dw 0x008000AD
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(165,129), (173,128), (169,126)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x008000AD
    .dw 0x007E00A9
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(165,129), (169,126), (165,127)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x007E00A9
    .dw 0x007F00A5
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(165,129), (165,127), (161,126)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x007F00A5
    .dw 0x007E00A1
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(165,129), (161,126), (158,127)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x007E00A1
    .dw 0x007F009E
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(165,129), (158,127), (156,128)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x007F009E
    .dw 0x0080009C
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(165,129), (156,128), (154,129)]
    .dw 0x200000FF
    .dw 0x008100A5
    .dw 0x0080009C
    .dw 0x0081009A
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 7 (rec7, 101 polys) ----
Frame7_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(170,103), (173,58), (183,59)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x003A00AD
    .dw 0x003B00B7
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(170,103), (183,59), (192,60)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x003B00B7
    .dw 0x003C00C0
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(170,103), (192,60), (199,63)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x003C00C0
    .dw 0x003F00C7
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(170,103), (199,63), (203,67)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x003F00C7
    .dw 0x004300CB
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(170,103), (203,67), (205,73)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x004300CB
    .dw 0x004900CD
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(170,103), (205,73), (206,79)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x004900CD
    .dw 0x004F00CE
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(170,103), (206,79), (205,87)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x004F00CE
    .dw 0x005700CD
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(170,103), (205,87), (204,94)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x005700CD
    .dw 0x005E00CC
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(170,103), (204,94), (202,102)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x005E00CC
    .dw 0x006600CA
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(170,103), (202,102), (200,111)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x006600CA
    .dw 0x006F00C8
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(170,103), (200,111), (196,120)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x006F00C8
    .dw 0x007800C4
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(170,103), (196,120), (192,128)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x007800C4
    .dw 0x008000C0
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(170,103), (192,128), (189,135)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x008000C0
    .dw 0x008700BD
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(170,103), (189,135), (185,141)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x008700BD
    .dw 0x008D00B9
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(170,103), (185,141), (181,145)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x008D00B9
    .dw 0x009100B5
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(170,103), (181,145), (177,150)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x009100B5
    .dw 0x009600B1
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(170,103), (177,150), (173,153)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x009600B1
    .dw 0x009900AD
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(170,103), (173,153), (167,154)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x009900AD
    .dw 0x009A00A7
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(170,103), (167,154), (160,152)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x009A00A7
    .dw 0x009800A0
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(170,103), (160,152), (156,149)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x009800A0
    .dw 0x0095009C
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(170,103), (156,149), (152,144)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x0095009C
    .dw 0x00900098
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(170,103), (152,144), (149,140)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x00900098
    .dw 0x008C0095
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(170,103), (149,140), (146,133)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x008C0095
    .dw 0x00850092
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(170,103), (146,133), (143,126)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x00850092
    .dw 0x007E008F
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(170,103), (143,126), (140,118)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x007E008F
    .dw 0x0076008C
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(170,103), (140,118), (137,108)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x0076008C
    .dw 0x006C0089
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(170,103), (137,108), (136,99)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x006C0089
    .dw 0x00630088
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(170,103), (136,99), (136,91)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x00630088
    .dw 0x005B0088
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(170,103), (136,91), (135,83)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x005B0088
    .dw 0x00530087
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(170,103), (135,83), (136,76)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x00530087
    .dw 0x004C0088
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(170,103), (136,76), (138,70)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x004C0088
    .dw 0x0046008A
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(170,103), (138,70), (141,64)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x0046008A
    .dw 0x0040008D
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(170,103), (141,64), (146,60)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x0040008D
    .dw 0x003C0092
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(170,103), (146,60), (154,58)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x003C0092
    .dw 0x003A009A
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(170,103), (154,58), (163,58)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x003A009A
    .dw 0x003A00A3
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(170,103), (163,58), (173,58)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x003A00A3
    .dw 0x003A00AD
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (147,87), (148,89)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x00570093
    .dw 0x00590094
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (148,89), (149,90)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x00590094
    .dw 0x005A0095
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (149,90), (151,91)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x005A0095
    .dw 0x005B0097
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (151,91), (154,91)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x005B0097
    .dw 0x005B009A
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (154,91), (157,91)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x005B009A
    .dw 0x005B009D
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (157,91), (160,91)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x005B009D
    .dw 0x005B00A0
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (160,91), (162,91)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x005B00A0
    .dw 0x005B00A2
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (162,91), (162,90)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x005B00A2
    .dw 0x005A00A2
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (162,90), (147,87)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x005A00A2
    .dw 0x00570093
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (181,91), (182,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005B00B5
    .dw 0x005C00B6
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (182,92), (185,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005C00B6
    .dw 0x005C00B9
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (185,92), (187,93)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005C00B9
    .dw 0x005D00BB
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (187,93), (190,93)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005D00BB
    .dw 0x005D00BE
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (190,93), (192,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005D00BE
    .dw 0x005C00C0
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (192,92), (194,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005C00C0
    .dw 0x005B00C2
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (194,91), (195,89)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005B00C2
    .dw 0x005900C3
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (195,89), (180,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005900C3
    .dw 0x005B00B4
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(151,73), (142,75), (145,71)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x004B008E
    .dw 0x00470091
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(151,73), (145,71), (149,70)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x00470091
    .dw 0x00460095
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(151,73), (149,70), (156,71)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x00460095
    .dw 0x0047009C
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(151,73), (156,71), (164,73)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x0047009C
    .dw 0x004900A4
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(151,73), (164,73), (165,78)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x004900A4
    .dw 0x004E00A5
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(151,73), (165,78), (156,74)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x004E00A5
    .dw 0x004A009C
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(151,73), (146,74), (143,77)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x004A0092
    .dw 0x004D008F
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(151,73), (143,77), (142,75)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x004D008F
    .dw 0x004B008E
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(193,75), (202,77), (200,74)]
    .dw 0x20403020
    .dw 0x004B00C1
    .dw 0x004D00CA
    .dw 0x004A00C8
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(193,75), (200,74), (196,72)]
    .dw 0x20403020
    .dw 0x004B00C1
    .dw 0x004A00C8
    .dw 0x004800C4
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(193,75), (196,72), (190,73)]
    .dw 0x20403020
    .dw 0x004B00C1
    .dw 0x004800C4
    .dw 0x004900BE
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(193,75), (190,73), (182,74)]
    .dw 0x20403020
    .dw 0x004B00C1
    .dw 0x004900BE
    .dw 0x004A00B6
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(193,75), (182,74), (180,79)]
    .dw 0x20403020
    .dw 0x004B00C1
    .dw 0x004A00B6
    .dw 0x004F00B4
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(193,75), (180,79), (189,76)]
    .dw 0x20403020
    .dw 0x004B00C1
    .dw 0x004F00B4
    .dw 0x004C00BD
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(193,75), (189,76), (195,76)]
    .dw 0x20403020
    .dw 0x004B00C1
    .dw 0x004C00BD
    .dw 0x004C00C3
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(193,75), (195,76), (199,77)]
    .dw 0x20403020
    .dw 0x004B00C1
    .dw 0x004C00C3
    .dw 0x004D00C7
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(193,75), (199,77), (200,80)]
    .dw 0x20403020
    .dw 0x004B00C1
    .dw 0x004D00C7
    .dw 0x005000C8
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(193,75), (200,80), (202,77)]
    .dw 0x20403020
    .dw 0x004B00C1
    .dw 0x005000C8
    .dw 0x004D00CA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(170,114), (170,117), (169,119)]
    .dw 0x207799DD
    .dw 0x007200AA
    .dw 0x007500AA
    .dw 0x007700A9
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(170,114), (169,119), (161,116)]
    .dw 0x207799DD
    .dw 0x007200AA
    .dw 0x007700A9
    .dw 0x007400A1
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(170,114), (161,116), (178,117)]
    .dw 0x207799DD
    .dw 0x007200AA
    .dw 0x007400A1
    .dw 0x007500B2
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(170,114), (178,117), (171,87)]
    .dw 0x207799DD
    .dw 0x007200AA
    .dw 0x007500B2
    .dw 0x005700AB
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(170,114), (171,87), (171,94)]
    .dw 0x207799DD
    .dw 0x007200AA
    .dw 0x005700AB
    .dw 0x005E00AB
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(170,114), (171,94), (171,99)]
    .dw 0x207799DD
    .dw 0x007200AA
    .dw 0x005E00AB
    .dw 0x006300AB
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(170,114), (171,99), (171,103)]
    .dw 0x207799DD
    .dw 0x007200AA
    .dw 0x006300AB
    .dw 0x006700AB
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(170,114), (171,103), (171,108)]
    .dw 0x207799DD
    .dw 0x007200AA
    .dw 0x006700AB
    .dw 0x006C00AB
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(170,114), (171,108), (170,114)]
    .dw 0x207799DD
    .dw 0x007200AA
    .dw 0x006C00AB
    .dw 0x007200AA
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(170,114), (170,114), (170,118)]
    .dw 0x207799DD
    .dw 0x007200AA
    .dw 0x007200AA
    .dw 0x007600AA
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(170,114), (170,118), (170,119)]
    .dw 0x207799DD
    .dw 0x007200AA
    .dw 0x007600AA
    .dw 0x007700AA
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(169,129), (156,132), (157,135)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x0084009C
    .dw 0x0087009D
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(169,129), (157,135), (158,139)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x0087009D
    .dw 0x008B009E
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(169,129), (158,139), (160,143)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008B009E
    .dw 0x008F00A0
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(169,129), (160,143), (163,145)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008F00A0
    .dw 0x009100A3
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(169,129), (163,145), (167,146)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x009100A3
    .dw 0x009200A7
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(169,129), (167,146), (172,146)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x009200A7
    .dw 0x009200AC
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(169,129), (172,146), (175,143)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x009200AC
    .dw 0x008F00AF
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(169,129), (175,143), (177,140)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008F00AF
    .dw 0x008C00B1
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(169,129), (177,140), (179,137)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008C00B1
    .dw 0x008900B3
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(169,129), (179,137), (179,133)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008900B3
    .dw 0x008500B3
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(169,129), (179,133), (179,131)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008500B3
    .dw 0x008300B3
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(169,129), (179,131), (178,130)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008300B3
    .dw 0x008200B2
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(169,129), (178,130), (176,128)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008200B2
    .dw 0x008000B0
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(169,129), (176,128), (173,127)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008000B0
    .dw 0x007F00AD
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(169,129), (173,127), (169,127)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x007F00AD
    .dw 0x007F00A9
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(169,129), (169,127), (165,126)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x007F00A9
    .dw 0x007E00A5
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(169,129), (165,126), (162,127)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x007E00A5
    .dw 0x007F00A2
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(169,129), (162,127), (159,129)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x007F00A2
    .dw 0x0081009F
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(169,129), (159,129), (157,130)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x0081009F
    .dw 0x0082009D
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 8 (rec8, 100 polys) ----
Frame8_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(170,103), (173,58), (183,59)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x003A00AD
    .dw 0x003B00B7
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(170,103), (183,59), (192,60)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x003B00B7
    .dw 0x003C00C0
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(170,103), (192,60), (199,63)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x003C00C0
    .dw 0x003F00C7
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(170,103), (199,63), (203,67)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x003F00C7
    .dw 0x004300CB
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(170,103), (203,67), (205,73)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x004300CB
    .dw 0x004900CD
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(170,103), (205,73), (206,79)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x004900CD
    .dw 0x004F00CE
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(170,103), (206,79), (205,87)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x004F00CE
    .dw 0x005700CD
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(170,103), (205,87), (204,94)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x005700CD
    .dw 0x005E00CC
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(170,103), (204,94), (202,102)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x005E00CC
    .dw 0x006600CA
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(170,103), (202,102), (200,111)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x006600CA
    .dw 0x006F00C8
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(170,103), (200,111), (196,120)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x006F00C8
    .dw 0x007800C4
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(170,103), (196,120), (192,129)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x007800C4
    .dw 0x008100C0
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(170,103), (192,129), (189,135)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x008100C0
    .dw 0x008700BD
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(170,103), (189,135), (185,141)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x008700BD
    .dw 0x008D00B9
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(170,103), (185,141), (181,145)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x008D00B9
    .dw 0x009100B5
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(170,103), (181,145), (177,150)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x009100B5
    .dw 0x009600B1
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(170,103), (177,150), (173,153)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x009600B1
    .dw 0x009900AD
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(170,103), (173,153), (167,154)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x009900AD
    .dw 0x009A00A7
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(170,103), (167,154), (160,152)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x009A00A7
    .dw 0x009800A0
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(170,103), (160,152), (156,149)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x009800A0
    .dw 0x0095009C
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(170,103), (156,149), (152,144)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x0095009C
    .dw 0x00900098
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(170,103), (152,144), (149,140)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x00900098
    .dw 0x008C0095
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(170,103), (149,140), (146,133)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x008C0095
    .dw 0x00850092
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(170,103), (146,133), (143,126)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x00850092
    .dw 0x007E008F
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(170,103), (143,126), (140,118)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x007E008F
    .dw 0x0076008C
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(170,103), (140,118), (138,108)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x0076008C
    .dw 0x006C008A
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(170,103), (138,108), (136,99)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x006C008A
    .dw 0x00630088
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(170,103), (136,99), (136,91)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x00630088
    .dw 0x005B0088
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(170,103), (136,91), (135,83)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x005B0088
    .dw 0x00530087
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(170,103), (135,83), (136,76)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x00530087
    .dw 0x004C0088
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(170,103), (136,76), (138,70)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x004C0088
    .dw 0x0046008A
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(170,103), (138,70), (141,64)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x0046008A
    .dw 0x0040008D
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(170,103), (141,64), (146,60)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x0040008D
    .dw 0x003C0092
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(170,103), (146,60), (154,58)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x003C0092
    .dw 0x003A009A
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(170,103), (154,58), (162,58)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x003A009A
    .dw 0x003A00A2
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(170,103), (162,58), (173,58)]
    .dw 0x2099CCFF
    .dw 0x006700AA
    .dw 0x003A00A2
    .dw 0x003A00AD
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (147,87), (148,89)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x00570093
    .dw 0x00590094
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (148,89), (149,90)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x00590094
    .dw 0x005A0095
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (149,90), (151,91)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x005A0095
    .dw 0x005B0097
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (151,91), (154,91)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x005B0097
    .dw 0x005B009A
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (154,91), (157,91)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x005B009A
    .dw 0x005B009D
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (157,91), (160,91)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x005B009D
    .dw 0x005B00A0
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (160,91), (162,91)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x005B00A0
    .dw 0x005B00A2
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (162,91), (163,90)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x005B00A2
    .dw 0x005A00A3
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(154,90), (163,90), (147,87)]
    .dw 0x20FFFFFF
    .dw 0x005A009A
    .dw 0x005A00A3
    .dw 0x00570093
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (180,91), (182,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005B00B4
    .dw 0x005C00B6
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (182,92), (185,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005C00B6
    .dw 0x005C00B9
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (185,92), (187,93)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005C00B9
    .dw 0x005D00BB
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (187,93), (190,93)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005D00BB
    .dw 0x005D00BE
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (190,93), (192,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005D00BE
    .dw 0x005C00C0
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (192,92), (194,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005C00C0
    .dw 0x005B00C2
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (194,91), (195,89)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005B00C2
    .dw 0x005900C3
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(187,91), (195,89), (180,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00BB
    .dw 0x005900C3
    .dw 0x005B00B4
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(151,73), (142,75), (145,71)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x004B008E
    .dw 0x00470091
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(151,73), (145,71), (149,70)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x00470091
    .dw 0x00460095
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(151,73), (149,70), (156,71)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x00460095
    .dw 0x0047009C
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(151,73), (156,71), (164,73)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x0047009C
    .dw 0x004900A4
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(151,73), (164,73), (165,78)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x004900A4
    .dw 0x004E00A5
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(151,73), (165,78), (156,74)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x004E00A5
    .dw 0x004A009C
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(151,73), (146,74), (143,77)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x004A0092
    .dw 0x004D008F
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(151,73), (143,77), (142,75)]
    .dw 0x20403020
    .dw 0x00490097
    .dw 0x004D008F
    .dw 0x004B008E
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(193,76), (202,78), (200,74)]
    .dw 0x20403020
    .dw 0x004C00C1
    .dw 0x004E00CA
    .dw 0x004A00C8
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(193,76), (200,74), (196,73)]
    .dw 0x20403020
    .dw 0x004C00C1
    .dw 0x004A00C8
    .dw 0x004900C4
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(193,76), (196,73), (190,73)]
    .dw 0x20403020
    .dw 0x004C00C1
    .dw 0x004900C4
    .dw 0x004900BE
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(193,76), (190,73), (182,74)]
    .dw 0x20403020
    .dw 0x004C00C1
    .dw 0x004900BE
    .dw 0x004A00B6
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(193,76), (182,74), (180,79)]
    .dw 0x20403020
    .dw 0x004C00C1
    .dw 0x004A00B6
    .dw 0x004F00B4
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(193,76), (180,79), (189,76)]
    .dw 0x20403020
    .dw 0x004C00C1
    .dw 0x004F00B4
    .dw 0x004C00BD
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(193,76), (195,76), (199,77)]
    .dw 0x20403020
    .dw 0x004C00C1
    .dw 0x004C00C3
    .dw 0x004D00C7
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(193,76), (199,77), (200,80)]
    .dw 0x20403020
    .dw 0x004C00C1
    .dw 0x004D00C7
    .dw 0x005000C8
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(193,76), (200,80), (202,78)]
    .dw 0x20403020
    .dw 0x004C00C1
    .dw 0x005000C8
    .dw 0x004E00CA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(170,113), (170,117), (169,119)]
    .dw 0x207799DD
    .dw 0x007100AA
    .dw 0x007500AA
    .dw 0x007700A9
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(170,113), (169,119), (161,116)]
    .dw 0x207799DD
    .dw 0x007100AA
    .dw 0x007700A9
    .dw 0x007400A1
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(170,113), (161,116), (178,117)]
    .dw 0x207799DD
    .dw 0x007100AA
    .dw 0x007400A1
    .dw 0x007500B2
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(170,113), (178,117), (171,87)]
    .dw 0x207799DD
    .dw 0x007100AA
    .dw 0x007500B2
    .dw 0x005700AB
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(170,113), (171,87), (171,94)]
    .dw 0x207799DD
    .dw 0x007100AA
    .dw 0x005700AB
    .dw 0x005E00AB
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(170,113), (171,94), (171,99)]
    .dw 0x207799DD
    .dw 0x007100AA
    .dw 0x005E00AB
    .dw 0x006300AB
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(170,113), (171,99), (171,103)]
    .dw 0x207799DD
    .dw 0x007100AA
    .dw 0x006300AB
    .dw 0x006700AB
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(170,113), (171,103), (170,108)]
    .dw 0x207799DD
    .dw 0x007100AA
    .dw 0x006700AB
    .dw 0x006C00AA
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(170,113), (170,108), (170,113)]
    .dw 0x207799DD
    .dw 0x007100AA
    .dw 0x006C00AA
    .dw 0x007100AA
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(170,113), (170,113), (170,118)]
    .dw 0x207799DD
    .dw 0x007100AA
    .dw 0x007100AA
    .dw 0x007600AA
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(170,113), (170,118), (170,119)]
    .dw 0x207799DD
    .dw 0x007100AA
    .dw 0x007600AA
    .dw 0x007700AA
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(169,129), (156,132), (156,135)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x0084009C
    .dw 0x0087009C
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(169,129), (156,135), (158,139)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x0087009C
    .dw 0x008B009E
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(169,129), (158,139), (160,143)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008B009E
    .dw 0x008F00A0
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(169,129), (160,143), (163,146)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008F00A0
    .dw 0x009200A3
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(169,129), (163,146), (167,147)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x009200A3
    .dw 0x009300A7
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(169,129), (167,147), (172,146)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x009300A7
    .dw 0x009200AC
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(169,129), (172,146), (175,143)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x009200AC
    .dw 0x008F00AF
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(169,129), (175,143), (177,140)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008F00AF
    .dw 0x008C00B1
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(169,129), (177,140), (179,137)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008C00B1
    .dw 0x008900B3
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(169,129), (179,137), (179,133)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008900B3
    .dw 0x008500B3
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(169,129), (179,133), (179,131)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008500B3
    .dw 0x008300B3
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(169,129), (179,131), (178,130)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008300B3
    .dw 0x008200B2
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(169,129), (178,130), (176,128)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008200B2
    .dw 0x008000B0
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(169,129), (176,128), (173,127)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x008000B0
    .dw 0x007F00AD
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(169,129), (173,127), (169,127)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x007F00AD
    .dw 0x007F00A9
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(169,129), (169,127), (165,126)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x007F00A9
    .dw 0x007E00A5
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(169,129), (165,126), (162,127)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x007E00A5
    .dw 0x007F00A2
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(169,129), (162,127), (159,128)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x007F00A2
    .dw 0x0080009F
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(169,129), (159,128), (157,130)]
    .dw 0x200000FF
    .dw 0x008100A9
    .dw 0x0080009F
    .dw 0x0082009D
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 9 (rec9, 98 polys) ----
Frame9_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(176,102), (178,60), (188,61)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x003C00B2
    .dw 0x003D00BC
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(176,102), (188,61), (196,63)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x003D00BC
    .dw 0x003F00C4
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(176,102), (196,63), (202,66)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x003F00C4
    .dw 0x004200CA
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(176,102), (202,66), (205,70)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x004200CA
    .dw 0x004600CD
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(176,102), (205,70), (206,75)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x004600CD
    .dw 0x004B00CE
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(176,102), (206,75), (206,81)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x004B00CE
    .dw 0x005100CE
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(176,102), (206,81), (205,88)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x005100CE
    .dw 0x005800CD
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(176,102), (205,88), (203,96)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x005800CD
    .dw 0x006000CB
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(176,102), (203,96), (201,103)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x006000CB
    .dw 0x006700C9
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(176,102), (201,103), (199,111)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x006700C9
    .dw 0x006F00C7
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(176,102), (199,111), (196,119)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x006F00C7
    .dw 0x007700C4
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(176,102), (196,119), (193,127)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x007700C4
    .dw 0x007F00C1
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(176,102), (193,127), (191,132)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x007F00C1
    .dw 0x008400BF
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(176,102), (191,132), (187,137)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x008400BF
    .dw 0x008900BB
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(176,102), (187,137), (184,141)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x008900BB
    .dw 0x008D00B8
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(176,102), (184,141), (181,144)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x008D00B8
    .dw 0x009000B5
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(176,102), (181,144), (177,147)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x009000B5
    .dw 0x009300B1
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(176,102), (177,147), (171,148)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x009300B1
    .dw 0x009400AB
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(176,102), (171,148), (165,147)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x009400AB
    .dw 0x009300A5
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(176,102), (165,147), (160,144)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x009300A5
    .dw 0x009000A0
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(176,102), (160,144), (156,141)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x009000A0
    .dw 0x008D009C
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(176,102), (156,141), (152,137)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x008D009C
    .dw 0x00890098
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(176,102), (152,137), (147,131)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x00890098
    .dw 0x00830093
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(176,102), (147,131), (144,125)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x00830093
    .dw 0x007D0090
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(176,102), (144,125), (140,118)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x007D0090
    .dw 0x0076008C
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(176,102), (140,118), (138,109)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x0076008C
    .dw 0x006D008A
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(176,102), (138,109), (137,100)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x006D008A
    .dw 0x00640089
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(176,102), (137,100), (137,92)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x00640089
    .dw 0x005C0089
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(176,102), (137,92), (137,85)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x005C0089
    .dw 0x00550089
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(176,102), (137,85), (138,78)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x00550089
    .dw 0x004E008A
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(176,102), (138,78), (141,72)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x004E008A
    .dw 0x0048008D
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(176,102), (141,72), (144,66)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x0048008D
    .dw 0x00420090
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(176,102), (144,66), (150,62)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x00420090
    .dw 0x003E0096
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(176,102), (150,62), (159,60)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x003E0096
    .dw 0x003C009F
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(176,102), (159,60), (168,60)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x003C009F
    .dw 0x003C00A8
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(176,102), (168,60), (178,60)]
    .dw 0x2099CCFF
    .dw 0x006600B0
    .dw 0x003C00A8
    .dw 0x003C00B2
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(158,91), (151,88), (152,90)]
    .dw 0x20FFFFFF
    .dw 0x005B009E
    .dw 0x00580097
    .dw 0x005A0098
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(158,91), (152,90), (153,91)]
    .dw 0x20FFFFFF
    .dw 0x005B009E
    .dw 0x005A0098
    .dw 0x005B0099
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(158,91), (153,91), (155,92)]
    .dw 0x20FFFFFF
    .dw 0x005B009E
    .dw 0x005B0099
    .dw 0x005C009B
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(158,91), (155,92), (158,92)]
    .dw 0x20FFFFFF
    .dw 0x005B009E
    .dw 0x005C009B
    .dw 0x005C009E
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(158,91), (158,92), (161,92)]
    .dw 0x20FFFFFF
    .dw 0x005B009E
    .dw 0x005C009E
    .dw 0x005C00A1
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(158,91), (161,92), (164,92)]
    .dw 0x20FFFFFF
    .dw 0x005B009E
    .dw 0x005C00A1
    .dw 0x005C00A4
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(158,91), (166,92), (151,88)]
    .dw 0x20FFFFFF
    .dw 0x005B009E
    .dw 0x005C00A6
    .dw 0x00580097
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(191,92), (185,92), (186,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00BF
    .dw 0x005C00B9
    .dw 0x005D00BA
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(191,92), (186,93), (189,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00BF
    .dw 0x005D00BA
    .dw 0x005D00BD
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(191,92), (189,93), (191,94)]
    .dw 0x20FFFFFF
    .dw 0x005C00BF
    .dw 0x005D00BD
    .dw 0x005E00BF
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(191,92), (191,94), (194,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00BF
    .dw 0x005E00BF
    .dw 0x005D00C2
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(191,92), (194,93), (196,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00BF
    .dw 0x005D00C2
    .dw 0x005D00C4
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(191,92), (196,93), (197,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00BF
    .dw 0x005D00C4
    .dw 0x005C00C5
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(191,92), (197,92), (198,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00BF
    .dw 0x005C00C5
    .dw 0x005B00C6
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(191,92), (198,91), (184,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00BF
    .dw 0x005B00C6
    .dw 0x005C00B8
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(156,77), (146,78), (149,75)]
    .dw 0x20403020
    .dw 0x004D009C
    .dw 0x004E0092
    .dw 0x004B0095
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(156,77), (149,75), (154,74)]
    .dw 0x20403020
    .dw 0x004D009C
    .dw 0x004B0095
    .dw 0x004A009A
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(156,77), (154,74), (161,75)]
    .dw 0x20403020
    .dw 0x004D009C
    .dw 0x004A009A
    .dw 0x004B00A1
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(156,77), (161,75), (169,77)]
    .dw 0x20403020
    .dw 0x004D009C
    .dw 0x004B00A1
    .dw 0x004D00A9
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(156,77), (169,77), (169,82)]
    .dw 0x20403020
    .dw 0x004D009C
    .dw 0x004D00A9
    .dw 0x005200A9
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(156,77), (169,82), (161,78)]
    .dw 0x20403020
    .dw 0x004D009C
    .dw 0x005200A9
    .dw 0x004E00A1
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(156,77), (151,78), (148,80)]
    .dw 0x20403020
    .dw 0x004D009C
    .dw 0x004E0097
    .dw 0x00500094
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(156,77), (148,80), (146,78)]
    .dw 0x20403020
    .dw 0x004D009C
    .dw 0x00500094
    .dw 0x004E0092
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(197,78), (205,80), (203,77)]
    .dw 0x20403020
    .dw 0x004E00C5
    .dw 0x005000CD
    .dw 0x004D00CB
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(197,78), (203,77), (200,76)]
    .dw 0x20403020
    .dw 0x004E00C5
    .dw 0x004D00CB
    .dw 0x004C00C8
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(197,78), (200,76), (194,76)]
    .dw 0x20403020
    .dw 0x004E00C5
    .dw 0x004C00C8
    .dw 0x004C00C2
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(197,78), (194,76), (187,77)]
    .dw 0x20403020
    .dw 0x004E00C5
    .dw 0x004C00C2
    .dw 0x004D00BB
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(197,78), (187,77), (185,82)]
    .dw 0x20403020
    .dw 0x004E00C5
    .dw 0x004D00BB
    .dw 0x005200B9
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(197,78), (185,82), (193,79)]
    .dw 0x20403020
    .dw 0x004E00C5
    .dw 0x005200B9
    .dw 0x004F00C1
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(197,78), (193,79), (199,79)]
    .dw 0x20403020
    .dw 0x004E00C5
    .dw 0x004F00C1
    .dw 0x004F00C7
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(197,78), (202,80), (203,82)]
    .dw 0x20403020
    .dw 0x004E00C5
    .dw 0x005000CA
    .dw 0x005200CB
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(197,78), (203,82), (205,80)]
    .dw 0x20403020
    .dw 0x004E00C5
    .dw 0x005200CB
    .dw 0x005000CD
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(176,112), (176,116), (175,118)]
    .dw 0x207799DD
    .dw 0x007000B0
    .dw 0x007400B0
    .dw 0x007600AF
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(176,112), (175,118), (166,115)]
    .dw 0x207799DD
    .dw 0x007000B0
    .dw 0x007600AF
    .dw 0x007300A6
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(176,112), (166,115), (183,116)]
    .dw 0x207799DD
    .dw 0x007000B0
    .dw 0x007300A6
    .dw 0x007400B7
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(176,112), (183,116), (177,88)]
    .dw 0x207799DD
    .dw 0x007000B0
    .dw 0x007400B7
    .dw 0x005800B1
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(176,112), (177,88), (177,94)]
    .dw 0x207799DD
    .dw 0x007000B0
    .dw 0x005800B1
    .dw 0x005E00B1
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(176,112), (177,94), (177,99)]
    .dw 0x207799DD
    .dw 0x007000B0
    .dw 0x005E00B1
    .dw 0x006300B1
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(176,112), (177,99), (177,103)]
    .dw 0x207799DD
    .dw 0x007000B0
    .dw 0x006300B1
    .dw 0x006700B1
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(176,112), (177,103), (177,107)]
    .dw 0x207799DD
    .dw 0x007000B0
    .dw 0x006700B1
    .dw 0x006B00B1
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(176,112), (177,107), (176,112)]
    .dw 0x207799DD
    .dw 0x007000B0
    .dw 0x006B00B1
    .dw 0x007000B0
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(176,112), (176,112), (176,117)]
    .dw 0x207799DD
    .dw 0x007000B0
    .dw 0x007000B0
    .dw 0x007500B0
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(176,112), (176,117), (175,118)]
    .dw 0x207799DD
    .dw 0x007000B0
    .dw 0x007500B0
    .dw 0x007600AF
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(174,131), (160,128), (162,130)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x008000A0
    .dw 0x008200A2
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(174,131), (162,130), (164,131)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x008200A2
    .dw 0x008300A4
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(174,131), (164,131), (166,133)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x008300A4
    .dw 0x008500A6
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(174,131), (166,133), (170,134)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x008500A6
    .dw 0x008600AA
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(174,131), (170,134), (173,134)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x008600AA
    .dw 0x008600AD
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(174,131), (173,134), (177,134)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x008600AD
    .dw 0x008600B1
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(174,131), (177,134), (179,133)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x008600B1
    .dw 0x008500B3
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(174,131), (179,133), (181,132)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x008500B3
    .dw 0x008400B5
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(174,131), (181,132), (182,131)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x008400B5
    .dw 0x008300B6
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(174,131), (182,131), (183,129)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x008300B6
    .dw 0x008100B7
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(174,131), (183,129), (183,129)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x008100B7
    .dw 0x008100B7
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(174,131), (183,129), (182,128)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x008100B7
    .dw 0x008000B6
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(174,131), (182,128), (180,128)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x008000B6
    .dw 0x008000B4
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(174,131), (180,128), (178,127)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x008000B4
    .dw 0x007F00B2
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(174,131), (178,127), (175,128)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x007F00B2
    .dw 0x008000AF
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(174,131), (175,128), (171,127)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x008000AF
    .dw 0x007F00AB
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(174,131), (171,127), (167,127)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x007F00AB
    .dw 0x007F00A7
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(174,131), (167,127), (164,127)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x007F00A7
    .dw 0x007F00A4
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(174,131), (164,127), (162,128)]
    .dw 0x200000FF
    .dw 0x008300AE
    .dw 0x007F00A4
    .dw 0x008000A2
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 10 (rec10, 100 polys) ----
Frame10_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(178,102), (180,62), (190,63)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x003E00B4
    .dw 0x003F00BE
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(178,102), (190,63), (197,65)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x003F00BE
    .dw 0x004100C5
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(178,102), (197,65), (203,68)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x004100C5
    .dw 0x004400CB
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(178,102), (203,68), (206,72)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x004400CB
    .dw 0x004800CE
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(178,102), (206,72), (207,77)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x004800CE
    .dw 0x004D00CF
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(178,102), (207,77), (207,82)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x004D00CF
    .dw 0x005200CF
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(178,102), (207,82), (205,89)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x005200CF
    .dw 0x005900CD
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(178,102), (205,89), (203,96)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x005900CD
    .dw 0x006000CB
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(178,102), (203,96), (202,103)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x006000CB
    .dw 0x006700CA
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(178,102), (202,103), (200,110)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x006700CA
    .dw 0x006E00C8
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(178,102), (200,110), (197,118)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x006E00C8
    .dw 0x007600C5
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(178,102), (197,118), (194,125)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x007600C5
    .dw 0x007D00C2
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(178,102), (194,125), (191,130)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x007D00C2
    .dw 0x008200BF
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(178,102), (191,130), (188,135)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x008200BF
    .dw 0x008700BC
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(178,102), (188,135), (185,138)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x008700BC
    .dw 0x008A00B9
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(178,102), (185,138), (182,142)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x008A00B9
    .dw 0x008E00B6
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(178,102), (182,142), (178,144)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x008E00B6
    .dw 0x009000B2
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(178,102), (178,144), (172,145)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x009000B2
    .dw 0x009100AC
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(178,102), (172,145), (166,144)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x009100AC
    .dw 0x009000A6
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(178,102), (166,144), (161,142)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x009000A6
    .dw 0x008E00A1
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(178,102), (161,142), (157,138)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x008E00A1
    .dw 0x008A009D
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(178,102), (157,138), (153,134)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x008A009D
    .dw 0x00860099
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(178,102), (153,134), (149,129)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x00860099
    .dw 0x00810095
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(178,102), (149,129), (145,123)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x00810095
    .dw 0x007B0091
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(178,102), (145,123), (142,116)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x007B0091
    .dw 0x0074008E
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(178,102), (142,116), (140,107)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x0074008E
    .dw 0x006B008C
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(178,102), (140,107), (139,99)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x006B008C
    .dw 0x0063008B
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(178,102), (139,99), (139,92)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x0063008B
    .dw 0x005C008B
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(178,102), (139,92), (139,85)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x005C008B
    .dw 0x0055008B
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(178,102), (139,85), (141,78)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x0055008B
    .dw 0x004E008D
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(178,102), (141,78), (143,72)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x004E008D
    .dw 0x0048008F
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(178,102), (143,72), (147,68)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x0048008F
    .dw 0x00440093
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(178,102), (147,68), (152,64)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x00440093
    .dw 0x00400098
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(178,102), (152,64), (161,62)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x00400098
    .dw 0x003E00A1
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(178,102), (161,62), (170,62)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x003E00A1
    .dw 0x003E00AA
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(178,102), (170,62), (180,62)]
    .dw 0x2099CCFF
    .dw 0x006600B2
    .dw 0x003E00AA
    .dw 0x003E00B4
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(160,91), (153,89), (154,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00A0
    .dw 0x00590099
    .dw 0x005A009A
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(160,91), (154,90), (156,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00A0
    .dw 0x005A009A
    .dw 0x005B009C
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(160,91), (156,91), (157,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A0
    .dw 0x005B009C
    .dw 0x005C009D
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(160,91), (157,92), (160,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A0
    .dw 0x005C009D
    .dw 0x005C00A0
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(160,91), (160,92), (163,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A0
    .dw 0x005C00A0
    .dw 0x005C00A3
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(160,91), (163,92), (165,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A0
    .dw 0x005C00A3
    .dw 0x005C00A5
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(160,91), (165,92), (167,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A0
    .dw 0x005C00A5
    .dw 0x005C00A7
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(160,91), (168,92), (153,89)]
    .dw 0x20FFFFFF
    .dw 0x005B00A0
    .dw 0x005C00A8
    .dw 0x00590099
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(192,92), (186,92), (186,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C0
    .dw 0x005C00BA
    .dw 0x005D00BA
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(192,92), (186,93), (188,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C0
    .dw 0x005D00BA
    .dw 0x005D00BC
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(192,92), (188,93), (190,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C0
    .dw 0x005D00BC
    .dw 0x005D00BE
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(192,92), (190,93), (193,94)]
    .dw 0x20FFFFFF
    .dw 0x005C00C0
    .dw 0x005D00BE
    .dw 0x005E00C1
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(192,92), (193,94), (195,94)]
    .dw 0x20FFFFFF
    .dw 0x005C00C0
    .dw 0x005E00C1
    .dw 0x005E00C3
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(192,92), (195,94), (197,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C0
    .dw 0x005E00C3
    .dw 0x005D00C5
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(192,92), (197,93), (198,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00C0
    .dw 0x005D00C5
    .dw 0x005C00C6
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(192,92), (198,92), (199,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00C0
    .dw 0x005C00C6
    .dw 0x005B00C7
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(192,92), (199,91), (186,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00C0
    .dw 0x005B00C7
    .dw 0x005C00BA
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(158,79), (148,80), (152,77)]
    .dw 0x20403020
    .dw 0x004F009E
    .dw 0x00500094
    .dw 0x004D0098
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(158,79), (152,77), (157,76)]
    .dw 0x20403020
    .dw 0x004F009E
    .dw 0x004D0098
    .dw 0x004C009D
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(158,79), (157,76), (164,77)]
    .dw 0x20403020
    .dw 0x004F009E
    .dw 0x004C009D
    .dw 0x004D00A4
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(158,79), (164,77), (171,79)]
    .dw 0x20403020
    .dw 0x004F009E
    .dw 0x004D00A4
    .dw 0x004F00AB
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(158,79), (171,79), (172,83)]
    .dw 0x20403020
    .dw 0x004F009E
    .dw 0x004F00AB
    .dw 0x005300AC
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(158,79), (172,83), (164,80)]
    .dw 0x20403020
    .dw 0x004F009E
    .dw 0x005300AC
    .dw 0x005000A4
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(158,79), (153,79), (150,81)]
    .dw 0x20403020
    .dw 0x004F009E
    .dw 0x004F0099
    .dw 0x00510096
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(158,79), (150,81), (148,80)]
    .dw 0x20403020
    .dw 0x004F009E
    .dw 0x00510096
    .dw 0x00500094
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(198,80), (206,81), (204,79)]
    .dw 0x20403020
    .dw 0x005000C6
    .dw 0x005100CE
    .dw 0x004F00CC
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(198,80), (204,79), (201,78)]
    .dw 0x20403020
    .dw 0x005000C6
    .dw 0x004F00CC
    .dw 0x004E00C9
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(198,80), (201,78), (195,78)]
    .dw 0x20403020
    .dw 0x005000C6
    .dw 0x004E00C9
    .dw 0x004E00C3
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(198,80), (195,78), (188,79)]
    .dw 0x20403020
    .dw 0x005000C6
    .dw 0x004E00C3
    .dw 0x004F00BC
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(198,80), (188,79), (186,83)]
    .dw 0x20403020
    .dw 0x005000C6
    .dw 0x004F00BC
    .dw 0x005300BA
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(198,80), (194,81), (200,80)]
    .dw 0x20403020
    .dw 0x005000C6
    .dw 0x005100C2
    .dw 0x005000C8
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(198,80), (200,80), (203,81)]
    .dw 0x20403020
    .dw 0x005000C6
    .dw 0x005000C8
    .dw 0x005100CB
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(198,80), (203,81), (204,83)]
    .dw 0x20403020
    .dw 0x005000C6
    .dw 0x005100CB
    .dw 0x005300CC
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(198,80), (204,83), (206,81)]
    .dw 0x20403020
    .dw 0x005000C6
    .dw 0x005300CC
    .dw 0x005100CE
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(178,112), (178,115), (176,116)]
    .dw 0x207799DD
    .dw 0x007000B2
    .dw 0x007300B2
    .dw 0x007400B0
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(178,112), (176,116), (167,113)]
    .dw 0x207799DD
    .dw 0x007000B2
    .dw 0x007400B0
    .dw 0x007100A7
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(178,112), (167,113), (185,114)]
    .dw 0x207799DD
    .dw 0x007000B2
    .dw 0x007100A7
    .dw 0x007200B9
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(178,112), (185,114), (178,89)]
    .dw 0x207799DD
    .dw 0x007000B2
    .dw 0x007200B9
    .dw 0x005900B2
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(178,112), (178,89), (178,94)]
    .dw 0x207799DD
    .dw 0x007000B2
    .dw 0x005900B2
    .dw 0x005E00B2
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(178,112), (178,94), (178,99)]
    .dw 0x207799DD
    .dw 0x007000B2
    .dw 0x005E00B2
    .dw 0x006300B2
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(178,112), (178,99), (178,103)]
    .dw 0x207799DD
    .dw 0x007000B2
    .dw 0x006300B2
    .dw 0x006700B2
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(178,112), (178,103), (178,107)]
    .dw 0x207799DD
    .dw 0x007000B2
    .dw 0x006700B2
    .dw 0x006B00B2
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(178,112), (178,107), (178,112)]
    .dw 0x207799DD
    .dw 0x007000B2
    .dw 0x006B00B2
    .dw 0x007000B2
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(178,112), (178,112), (177,116)]
    .dw 0x207799DD
    .dw 0x007000B2
    .dw 0x007000B2
    .dw 0x007400B1
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(178,112), (177,116), (177,116)]
    .dw 0x207799DD
    .dw 0x007000B2
    .dw 0x007400B1
    .dw 0x007400B1
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(175,127), (162,124), (163,125)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x007C00A2
    .dw 0x007D00A3
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(175,127), (163,125), (165,127)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x007D00A3
    .dw 0x007F00A5
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(175,127), (165,127), (168,129)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x007F00A5
    .dw 0x008100A8
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(175,127), (168,129), (171,131)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x008100A8
    .dw 0x008300AB
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(175,127), (171,131), (175,132)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x008300AB
    .dw 0x008400AF
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(175,127), (175,132), (178,131)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x008400AF
    .dw 0x008300B2
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(175,127), (178,131), (181,130)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x008300B2
    .dw 0x008200B5
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(175,127), (181,130), (183,128)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x008200B5
    .dw 0x008000B7
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(175,127), (183,128), (185,127)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x008000B7
    .dw 0x007F00B9
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(175,127), (185,127), (186,125)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x007F00B9
    .dw 0x007D00BA
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(175,127), (186,125), (185,125)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x007D00BA
    .dw 0x007D00B9
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(175,127), (185,125), (184,125)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x007D00B9
    .dw 0x007D00B8
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(175,127), (184,125), (182,124)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x007D00B8
    .dw 0x007C00B6
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(175,127), (182,124), (179,124)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x007C00B6
    .dw 0x007C00B3
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(175,127), (179,124), (176,125)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x007C00B3
    .dw 0x007D00B0
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(175,127), (176,125), (172,124)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x007D00B0
    .dw 0x007C00AC
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(175,127), (172,124), (168,124)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x007C00AC
    .dw 0x007C00A8
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(175,127), (168,124), (165,124)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x007C00A8
    .dw 0x007C00A5
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(175,127), (165,124), (163,123)]
    .dw 0x200000FF
    .dw 0x007F00AF
    .dw 0x007C00A5
    .dw 0x007B00A3
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 11 (rec11, 97 polys) ----
Frame11_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(180,103), (182,63), (192,64)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x003F00B6
    .dw 0x004000C0
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(180,103), (192,64), (199,66)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x004000C0
    .dw 0x004200C7
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(180,103), (199,66), (205,68)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x004200C7
    .dw 0x004400CD
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(180,103), (205,68), (207,72)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x004400CD
    .dw 0x004800CF
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(180,103), (207,72), (208,77)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x004800CF
    .dw 0x004D00D0
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(180,103), (208,77), (207,82)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x004D00D0
    .dw 0x005200CF
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(180,103), (207,82), (206,89)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x005200CF
    .dw 0x005900CE
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(180,103), (206,89), (204,95)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x005900CE
    .dw 0x005F00CC
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(180,103), (204,95), (203,102)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x005F00CC
    .dw 0x006600CB
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(180,103), (203,102), (201,109)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x006600CB
    .dw 0x006D00C9
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(180,103), (201,109), (198,117)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x006D00C9
    .dw 0x007500C6
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(180,103), (198,117), (196,124)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x007500C6
    .dw 0x007C00C4
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(180,103), (196,124), (193,129)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x007C00C4
    .dw 0x008100C1
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(180,103), (193,129), (190,134)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x008100C1
    .dw 0x008600BE
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(180,103), (190,134), (187,137)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x008600BE
    .dw 0x008900BB
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(180,103), (187,137), (184,141)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x008900BB
    .dw 0x008D00B8
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(180,103), (184,141), (180,143)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x008D00B8
    .dw 0x008F00B4
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(180,103), (180,143), (174,144)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x008F00B4
    .dw 0x009000AE
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(180,103), (174,144), (168,143)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x009000AE
    .dw 0x008F00A8
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(180,103), (168,143), (164,141)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x008F00A8
    .dw 0x008D00A4
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(180,103), (164,141), (159,137)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x008D00A4
    .dw 0x0089009F
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(180,103), (159,137), (155,134)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x0089009F
    .dw 0x0086009B
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(180,103), (155,134), (150,128)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x0086009B
    .dw 0x00800096
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(180,103), (150,128), (146,122)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x00800096
    .dw 0x007A0092
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(180,103), (146,122), (143,115)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x007A0092
    .dw 0x0073008F
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(180,103), (143,115), (141,107)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x0073008F
    .dw 0x006B008D
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(180,103), (141,107), (140,99)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x006B008D
    .dw 0x0063008C
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(180,103), (140,99), (140,92)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x0063008C
    .dw 0x005C008C
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(180,103), (140,92), (140,85)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x005C008C
    .dw 0x0055008C
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(180,103), (140,85), (141,78)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x0055008C
    .dw 0x004E008D
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(180,103), (141,78), (144,73)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x004E008D
    .dw 0x00490090
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(180,103), (144,73), (148,68)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x00490090
    .dw 0x00440094
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(180,103), (148,68), (154,65)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x00440094
    .dw 0x0041009A
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(180,103), (154,65), (162,63)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x0041009A
    .dw 0x003F00A2
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(180,103), (162,63), (172,63)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x003F00A2
    .dw 0x003F00AC
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(180,103), (172,63), (182,63)]
    .dw 0x2099CCFF
    .dw 0x006700B4
    .dw 0x003F00AC
    .dw 0x003F00B6
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(161,91), (155,89), (156,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00A1
    .dw 0x0059009B
    .dw 0x005A009C
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(161,91), (156,90), (157,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00A1
    .dw 0x005A009C
    .dw 0x005B009D
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(161,91), (157,91), (159,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A1
    .dw 0x005B009D
    .dw 0x005C009F
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(161,91), (159,92), (162,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A1
    .dw 0x005C009F
    .dw 0x005C00A2
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(161,91), (162,92), (164,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A1
    .dw 0x005C00A2
    .dw 0x005C00A4
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(161,91), (164,92), (167,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A1
    .dw 0x005C00A4
    .dw 0x005C00A7
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(161,91), (169,92), (155,89)]
    .dw 0x20FFFFFF
    .dw 0x005B00A1
    .dw 0x005C00A9
    .dw 0x0059009B
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(193,93), (188,93), (189,94)]
    .dw 0x20FFFFFF
    .dw 0x005D00C1
    .dw 0x005D00BC
    .dw 0x005E00BD
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(193,93), (189,94), (191,94)]
    .dw 0x20FFFFFF
    .dw 0x005D00C1
    .dw 0x005E00BD
    .dw 0x005E00BF
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(193,93), (191,94), (194,94)]
    .dw 0x20FFFFFF
    .dw 0x005D00C1
    .dw 0x005E00BF
    .dw 0x005E00C2
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(193,93), (194,94), (197,94)]
    .dw 0x20FFFFFF
    .dw 0x005D00C1
    .dw 0x005E00C2
    .dw 0x005E00C5
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(193,93), (197,94), (198,93)]
    .dw 0x20FFFFFF
    .dw 0x005D00C1
    .dw 0x005E00C5
    .dw 0x005D00C6
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(193,93), (199,93), (200,91)]
    .dw 0x20FFFFFF
    .dw 0x005D00C1
    .dw 0x005D00C7
    .dw 0x005B00C8
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(193,93), (200,91), (187,93)]
    .dw 0x20FFFFFF
    .dw 0x005D00C1
    .dw 0x005B00C8
    .dw 0x005D00BB
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(160,79), (149,80), (153,78)]
    .dw 0x20403020
    .dw 0x004F00A0
    .dw 0x00500095
    .dw 0x004E0099
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(160,79), (153,78), (159,77)]
    .dw 0x20403020
    .dw 0x004F00A0
    .dw 0x004E0099
    .dw 0x004D009F
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(160,79), (159,77), (166,78)]
    .dw 0x20403020
    .dw 0x004F00A0
    .dw 0x004D009F
    .dw 0x004E00A6
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(160,79), (166,78), (173,80)]
    .dw 0x20403020
    .dw 0x004F00A0
    .dw 0x004E00A6
    .dw 0x005000AD
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(160,79), (173,80), (174,84)]
    .dw 0x20403020
    .dw 0x004F00A0
    .dw 0x005000AD
    .dw 0x005400AE
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(160,79), (174,84), (166,81)]
    .dw 0x20403020
    .dw 0x004F00A0
    .dw 0x005400AE
    .dw 0x005100A6
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(160,79), (155,80), (151,82)]
    .dw 0x20403020
    .dw 0x004F00A0
    .dw 0x0050009B
    .dw 0x00520097
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(160,79), (151,82), (149,80)]
    .dw 0x20403020
    .dw 0x004F00A0
    .dw 0x00520097
    .dw 0x00500095
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(199,81), (207,83), (206,80)]
    .dw 0x20403020
    .dw 0x005100C7
    .dw 0x005300CF
    .dw 0x005000CE
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(199,81), (206,80), (203,79)]
    .dw 0x20403020
    .dw 0x005100C7
    .dw 0x005000CE
    .dw 0x004F00CB
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(199,81), (203,79), (197,79)]
    .dw 0x20403020
    .dw 0x005100C7
    .dw 0x004F00CB
    .dw 0x004F00C5
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(199,81), (197,79), (190,80)]
    .dw 0x20403020
    .dw 0x005100C7
    .dw 0x004F00C5
    .dw 0x005000BE
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(199,81), (190,80), (188,84)]
    .dw 0x20403020
    .dw 0x005100C7
    .dw 0x005000BE
    .dw 0x005400BC
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(199,81), (188,84), (196,81)]
    .dw 0x20403020
    .dw 0x005100C7
    .dw 0x005400BC
    .dw 0x005100C4
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(199,81), (201,81), (205,82)]
    .dw 0x20403020
    .dw 0x005100C7
    .dw 0x005100C9
    .dw 0x005200CD
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(199,81), (205,82), (206,84)]
    .dw 0x20403020
    .dw 0x005100C7
    .dw 0x005200CD
    .dw 0x005400CE
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(199,81), (206,84), (207,83)]
    .dw 0x20403020
    .dw 0x005100C7
    .dw 0x005400CE
    .dw 0x005300CF
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(181,112), (180,115), (179,117)]
    .dw 0x207799DD
    .dw 0x007000B5
    .dw 0x007300B4
    .dw 0x007500B3
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(181,112), (179,117), (169,114)]
    .dw 0x207799DD
    .dw 0x007000B5
    .dw 0x007500B3
    .dw 0x007200A9
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(181,112), (169,114), (187,114)]
    .dw 0x207799DD
    .dw 0x007000B5
    .dw 0x007200A9
    .dw 0x007200BB
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(181,112), (187,114), (180,90)]
    .dw 0x207799DD
    .dw 0x007000B5
    .dw 0x007200BB
    .dw 0x005A00B4
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(181,112), (180,90), (180,95)]
    .dw 0x207799DD
    .dw 0x007000B5
    .dw 0x005A00B4
    .dw 0x005F00B4
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(181,112), (180,95), (181,99)]
    .dw 0x207799DD
    .dw 0x007000B5
    .dw 0x005F00B4
    .dw 0x006300B5
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(181,112), (181,99), (181,103)]
    .dw 0x207799DD
    .dw 0x007000B5
    .dw 0x006300B5
    .dw 0x006700B5
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(181,112), (181,103), (181,107)]
    .dw 0x207799DD
    .dw 0x007000B5
    .dw 0x006700B5
    .dw 0x006B00B5
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(181,112), (181,107), (181,112)]
    .dw 0x207799DD
    .dw 0x007000B5
    .dw 0x006B00B5
    .dw 0x007000B5
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(181,112), (181,112), (180,116)]
    .dw 0x207799DD
    .dw 0x007000B5
    .dw 0x007000B5
    .dw 0x007400B4
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(181,112), (180,116), (179,117)]
    .dw 0x207799DD
    .dw 0x007000B5
    .dw 0x007400B4
    .dw 0x007500B3
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(177,127), (163,123), (165,125)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x007B00A3
    .dw 0x007D00A5
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(177,127), (165,125), (167,127)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x007D00A5
    .dw 0x007F00A7
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(177,127), (167,127), (169,129)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x007F00A7
    .dw 0x008100A9
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(177,127), (169,129), (173,130)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x008100A9
    .dw 0x008200AD
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(177,127), (173,130), (177,131)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x008200AD
    .dw 0x008300B1
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(177,127), (177,131), (180,131)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x008300B1
    .dw 0x008300B4
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(177,127), (180,131), (183,130)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x008300B4
    .dw 0x008200B7
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(177,127), (183,130), (186,128)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x008200B7
    .dw 0x008000BA
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(177,127), (186,128), (187,126)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x008000BA
    .dw 0x007E00BB
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(177,127), (187,126), (188,125)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x007E00BB
    .dw 0x007D00BC
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(177,127), (188,125), (187,124)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x007D00BC
    .dw 0x007C00BB
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(177,127), (187,124), (186,124)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x007C00BB
    .dw 0x007C00BA
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(177,127), (186,124), (184,124)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x007C00BA
    .dw 0x007C00B8
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(177,127), (184,124), (181,124)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x007C00B8
    .dw 0x007C00B5
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(177,127), (181,124), (178,124)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x007C00B5
    .dw 0x007C00B2
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(177,127), (178,124), (174,123)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x007C00B2
    .dw 0x007B00AE
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(177,127), (174,123), (170,123)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x007B00AE
    .dw 0x007B00AA
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(177,127), (170,123), (167,123)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x007B00AA
    .dw 0x007B00A7
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(177,127), (167,123), (165,123)]
    .dw 0x200000FF
    .dw 0x007F00B1
    .dw 0x007B00A7
    .dw 0x007B00A5
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 12 (rec12, 99 polys) ----
Frame12_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(182,103), (184,64), (193,65)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x004000B8
    .dw 0x004100C1
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(182,103), (193,65), (200,66)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x004100C1
    .dw 0x004200C8
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(182,103), (200,66), (205,69)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x004200C8
    .dw 0x004500CD
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(182,103), (205,69), (208,73)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x004500CD
    .dw 0x004900D0
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(182,103), (208,73), (208,78)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x004900D0
    .dw 0x004E00D0
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(182,103), (208,78), (208,83)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x004E00D0
    .dw 0x005300D0
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(182,103), (208,83), (206,89)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x005300D0
    .dw 0x005900CE
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(182,103), (206,89), (204,96)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x005900CE
    .dw 0x006000CC
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(182,103), (204,96), (203,102)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x006000CC
    .dw 0x006600CB
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(182,103), (203,102), (201,110)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x006600CB
    .dw 0x006E00C9
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(182,103), (201,110), (199,117)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x006E00C9
    .dw 0x007500C7
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(182,103), (199,117), (196,124)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x007500C7
    .dw 0x007C00C4
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(182,103), (196,124), (194,129)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x007C00C4
    .dw 0x008100C2
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(182,103), (194,129), (191,134)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x008100C2
    .dw 0x008600BF
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(182,103), (191,134), (188,137)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x008600BF
    .dw 0x008900BC
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(182,103), (188,137), (185,141)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x008900BC
    .dw 0x008D00B9
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(182,103), (185,141), (181,143)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x008D00B9
    .dw 0x008F00B5
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(182,103), (181,143), (176,144)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x008F00B5
    .dw 0x009000B0
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(182,103), (176,144), (170,143)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x009000B0
    .dw 0x008F00AA
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(182,103), (170,143), (165,141)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x008F00AA
    .dw 0x008D00A5
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(182,103), (165,141), (160,137)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x008D00A5
    .dw 0x008900A0
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(182,103), (160,137), (156,134)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x008900A0
    .dw 0x0086009C
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(182,103), (156,134), (151,128)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x0086009C
    .dw 0x00800097
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(182,103), (151,128), (147,122)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x00800097
    .dw 0x007A0093
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(182,103), (147,122), (144,115)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x007A0093
    .dw 0x00730090
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(182,103), (144,115), (142,107)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x00730090
    .dw 0x006B008E
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(182,103), (142,107), (141,99)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x006B008E
    .dw 0x0063008D
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(182,103), (141,99), (141,92)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x0063008D
    .dw 0x005C008D
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(182,103), (141,92), (141,85)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x005C008D
    .dw 0x0055008D
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(182,103), (141,85), (143,79)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x0055008D
    .dw 0x004F008F
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(182,103), (143,79), (145,73)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x004F008F
    .dw 0x00490091
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(182,103), (145,73), (149,69)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x00490091
    .dw 0x00450095
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(182,103), (149,69), (155,65)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x00450095
    .dw 0x0041009B
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(182,103), (155,65), (164,64)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x0041009B
    .dw 0x004000A4
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(182,103), (164,64), (173,63)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x004000A4
    .dw 0x003F00AD
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(182,103), (173,63), (184,64)]
    .dw 0x2099CCFF
    .dw 0x006700B6
    .dw 0x003F00AD
    .dw 0x004000B8
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(163,91), (156,89), (158,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00A3
    .dw 0x0059009C
    .dw 0x005A009E
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(163,91), (158,90), (159,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00A3
    .dw 0x005A009E
    .dw 0x005B009F
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(163,91), (159,91), (161,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A3
    .dw 0x005B009F
    .dw 0x005C00A1
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(163,91), (161,92), (163,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A3
    .dw 0x005C00A1
    .dw 0x005C00A3
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(163,91), (163,92), (166,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A3
    .dw 0x005C00A3
    .dw 0x005C00A6
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(163,91), (166,92), (168,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A3
    .dw 0x005C00A6
    .dw 0x005C00A8
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(163,91), (168,92), (170,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A3
    .dw 0x005C00A8
    .dw 0x005C00AA
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(163,91), (171,92), (156,89)]
    .dw 0x20FFFFFF
    .dw 0x005B00A3
    .dw 0x005C00AB
    .dw 0x0059009C
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(195,92), (189,92), (190,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C3
    .dw 0x005C00BD
    .dw 0x005D00BE
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(195,92), (191,93), (193,94)]
    .dw 0x20FFFFFF
    .dw 0x005C00C3
    .dw 0x005D00BF
    .dw 0x005E00C1
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(195,92), (193,94), (195,94)]
    .dw 0x20FFFFFF
    .dw 0x005C00C3
    .dw 0x005E00C1
    .dw 0x005E00C3
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(195,92), (195,94), (198,94)]
    .dw 0x20FFFFFF
    .dw 0x005C00C3
    .dw 0x005E00C3
    .dw 0x005E00C6
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(195,92), (198,94), (199,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C3
    .dw 0x005E00C6
    .dw 0x005D00C7
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(195,92), (199,93), (201,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00C3
    .dw 0x005D00C7
    .dw 0x005C00C9
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(195,92), (201,92), (202,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00C3
    .dw 0x005C00C9
    .dw 0x005B00CA
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(195,92), (202,91), (189,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00C3
    .dw 0x005B00CA
    .dw 0x005C00BD
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(162,80), (151,80), (155,78)]
    .dw 0x20403020
    .dw 0x005000A2
    .dw 0x00500097
    .dw 0x004E009B
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(162,80), (155,78), (161,77)]
    .dw 0x20403020
    .dw 0x005000A2
    .dw 0x004E009B
    .dw 0x004D00A1
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(162,80), (161,77), (168,79)]
    .dw 0x20403020
    .dw 0x005000A2
    .dw 0x004D00A1
    .dw 0x004F00A8
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(162,80), (168,79), (175,80)]
    .dw 0x20403020
    .dw 0x005000A2
    .dw 0x004F00A8
    .dw 0x005000AF
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(162,80), (175,80), (175,84)]
    .dw 0x20403020
    .dw 0x005000A2
    .dw 0x005000AF
    .dw 0x005400AF
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(162,80), (175,84), (168,81)]
    .dw 0x20403020
    .dw 0x005000A2
    .dw 0x005400AF
    .dw 0x005100A8
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(162,80), (157,80), (153,82)]
    .dw 0x20403020
    .dw 0x005000A2
    .dw 0x0050009D
    .dw 0x00520099
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(162,80), (153,82), (151,80)]
    .dw 0x20403020
    .dw 0x005000A2
    .dw 0x00520099
    .dw 0x00500097
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(200,81), (208,83), (207,81)]
    .dw 0x20403020
    .dw 0x005100C8
    .dw 0x005300D0
    .dw 0x005100CF
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(200,81), (207,81), (203,79)]
    .dw 0x20403020
    .dw 0x005100C8
    .dw 0x005100CF
    .dw 0x004F00CB
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(200,81), (203,79), (198,80)]
    .dw 0x20403020
    .dw 0x005100C8
    .dw 0x004F00CB
    .dw 0x005000C6
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(200,81), (198,80), (191,80)]
    .dw 0x20403020
    .dw 0x005100C8
    .dw 0x005000C6
    .dw 0x005000BF
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(200,81), (191,80), (189,84)]
    .dw 0x20403020
    .dw 0x005100C8
    .dw 0x005000BF
    .dw 0x005400BD
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(200,81), (189,84), (197,82)]
    .dw 0x20403020
    .dw 0x005100C8
    .dw 0x005400BD
    .dw 0x005200C5
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(200,81), (197,82), (202,82)]
    .dw 0x20403020
    .dw 0x005100C8
    .dw 0x005200C5
    .dw 0x005200CA
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(200,81), (205,83), (207,85)]
    .dw 0x20403020
    .dw 0x005100C8
    .dw 0x005300CD
    .dw 0x005500CF
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(200,81), (207,85), (208,83)]
    .dw 0x20403020
    .dw 0x005100C8
    .dw 0x005500CF
    .dw 0x005300D0
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(183,112), (182,115), (181,116)]
    .dw 0x207799DD
    .dw 0x007000B7
    .dw 0x007300B6
    .dw 0x007400B5
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(183,112), (181,116), (171,113)]
    .dw 0x207799DD
    .dw 0x007000B7
    .dw 0x007400B5
    .dw 0x007100AB
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(183,112), (171,113), (189,114)]
    .dw 0x207799DD
    .dw 0x007000B7
    .dw 0x007100AB
    .dw 0x007200BD
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(183,112), (189,114), (182,90)]
    .dw 0x207799DD
    .dw 0x007000B7
    .dw 0x007200BD
    .dw 0x005A00B6
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(183,112), (182,90), (182,95)]
    .dw 0x207799DD
    .dw 0x007000B7
    .dw 0x005A00B6
    .dw 0x005F00B6
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(183,112), (182,95), (182,99)]
    .dw 0x207799DD
    .dw 0x007000B7
    .dw 0x005F00B6
    .dw 0x006300B6
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(183,112), (182,99), (182,103)]
    .dw 0x207799DD
    .dw 0x007000B7
    .dw 0x006300B6
    .dw 0x006700B6
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(183,112), (182,103), (183,107)]
    .dw 0x207799DD
    .dw 0x007000B7
    .dw 0x006700B6
    .dw 0x006B00B7
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(183,112), (183,107), (183,112)]
    .dw 0x207799DD
    .dw 0x007000B7
    .dw 0x006B00B7
    .dw 0x007000B7
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(183,112), (183,112), (182,116)]
    .dw 0x207799DD
    .dw 0x007000B7
    .dw 0x007000B7
    .dw 0x007400B6
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(183,112), (182,116), (181,116)]
    .dw 0x207799DD
    .dw 0x007000B7
    .dw 0x007400B6
    .dw 0x007400B5
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(179,125), (164,122), (165,124)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x007A00A4
    .dw 0x007C00A5
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(179,125), (165,124), (167,127)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x007C00A5
    .dw 0x007F00A7
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(179,125), (167,127), (170,129)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x007F00A7
    .dw 0x008100AA
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(179,125), (170,129), (174,131)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x008100AA
    .dw 0x008300AE
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(179,125), (174,131), (178,132)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x008300AE
    .dw 0x008400B2
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(179,125), (178,132), (182,131)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x008400B2
    .dw 0x008300B6
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(179,125), (182,131), (185,130)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x008300B6
    .dw 0x008200B9
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(179,125), (185,130), (187,128)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x008200B9
    .dw 0x008000BB
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(179,125), (187,128), (189,126)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x008000BB
    .dw 0x007E00BD
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(179,125), (189,126), (190,124)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x007E00BD
    .dw 0x007C00BE
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(179,125), (190,124), (189,124)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x007C00BE
    .dw 0x007C00BD
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(179,125), (189,124), (188,123)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x007C00BD
    .dw 0x007B00BC
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(179,125), (188,123), (186,123)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x007B00BC
    .dw 0x007B00BA
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(179,125), (186,123), (183,122)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x007B00BA
    .dw 0x007A00B7
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(179,125), (183,122), (180,123)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x007A00B7
    .dw 0x007B00B4
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(179,125), (180,123), (175,122)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x007B00B4
    .dw 0x007A00AF
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(179,125), (175,122), (171,122)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x007A00AF
    .dw 0x007A00AB
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(179,125), (171,122), (168,122)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x007A00AB
    .dw 0x007A00A8
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(179,125), (168,122), (166,122)]
    .dw 0x200000FF
    .dw 0x007D00B3
    .dw 0x007A00A8
    .dw 0x007A00A6
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 13 (rec13, 100 polys) ----
Frame13_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(183,102), (185,64), (194,65)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x004000B9
    .dw 0x004100C2
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(183,102), (194,65), (201,66)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x004100C2
    .dw 0x004200C9
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(183,102), (201,66), (207,69)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x004200C9
    .dw 0x004500CF
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(183,102), (207,69), (209,73)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x004500CF
    .dw 0x004900D1
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(183,102), (209,73), (210,78)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x004900D1
    .dw 0x004E00D2
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(183,102), (210,78), (209,83)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x004E00D2
    .dw 0x005300D1
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(183,102), (209,83), (208,89)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x005300D1
    .dw 0x005900D0
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(183,102), (208,89), (206,96)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x005900D0
    .dw 0x006000CE
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(183,102), (206,96), (204,103)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x006000CE
    .dw 0x006700CC
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(183,102), (204,103), (202,110)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x006700CC
    .dw 0x006E00CA
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(183,102), (202,110), (200,118)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x006E00CA
    .dw 0x007600C8
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(183,102), (200,118), (197,124)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x007600C8
    .dw 0x007C00C5
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(183,102), (197,124), (195,130)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x007C00C5
    .dw 0x008200C3
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(183,102), (195,130), (192,134)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x008200C3
    .dw 0x008600C0
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(183,102), (192,134), (189,138)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x008600C0
    .dw 0x008A00BD
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(183,102), (189,138), (186,141)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x008A00BD
    .dw 0x008D00BA
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(183,102), (186,141), (182,144)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x008D00BA
    .dw 0x009000B6
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(183,102), (182,144), (177,145)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x009000B6
    .dw 0x009100B1
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(183,102), (177,145), (171,144)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x009100B1
    .dw 0x009000AB
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(183,102), (171,144), (166,142)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x009000AB
    .dw 0x008E00A6
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(183,102), (166,142), (161,138)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x008E00A6
    .dw 0x008A00A1
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(183,102), (161,138), (157,135)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x008A00A1
    .dw 0x0087009D
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(183,102), (157,135), (152,129)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x0087009D
    .dw 0x00810098
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(183,102), (152,129), (148,123)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x00810098
    .dw 0x007B0094
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(183,102), (148,123), (144,116)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x007B0094
    .dw 0x00740090
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(183,102), (144,116), (142,108)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x00740090
    .dw 0x006C008E
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(183,102), (142,108), (142,100)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x006C008E
    .dw 0x0064008E
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(183,102), (142,100), (142,93)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x0064008E
    .dw 0x005D008E
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(183,102), (142,93), (142,86)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x005D008E
    .dw 0x0056008E
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(183,102), (142,86), (143,79)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x0056008E
    .dw 0x004F008F
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(183,102), (143,79), (146,73)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x004F008F
    .dw 0x00490092
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(183,102), (146,73), (150,69)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x00490092
    .dw 0x00450096
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(183,102), (150,69), (156,65)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x00450096
    .dw 0x0041009C
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(183,102), (156,65), (165,63)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x0041009C
    .dw 0x003F00A5
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(183,102), (165,63), (174,63)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x003F00A5
    .dw 0x003F00AE
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(183,102), (174,63), (185,64)]
    .dw 0x2099CCFF
    .dw 0x006600B7
    .dw 0x003F00AE
    .dw 0x004000B9
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(164,91), (158,89), (159,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00A4
    .dw 0x0059009E
    .dw 0x005A009F
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(164,91), (159,90), (160,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00A4
    .dw 0x005A009F
    .dw 0x005B00A0
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(164,91), (160,91), (162,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A4
    .dw 0x005B00A0
    .dw 0x005C00A2
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(164,91), (162,92), (165,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A4
    .dw 0x005C00A2
    .dw 0x005C00A5
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(164,91), (165,92), (167,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A4
    .dw 0x005C00A5
    .dw 0x005C00A7
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(164,91), (167,92), (170,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A4
    .dw 0x005C00A7
    .dw 0x005C00AA
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(164,91), (172,92), (158,89)]
    .dw 0x20FFFFFF
    .dw 0x005B00A4
    .dw 0x005C00AC
    .dw 0x0059009E
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(196,92), (190,92), (190,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C4
    .dw 0x005C00BE
    .dw 0x005D00BE
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(196,92), (190,93), (192,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C4
    .dw 0x005D00BE
    .dw 0x005D00C0
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(196,92), (192,93), (194,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C4
    .dw 0x005D00C0
    .dw 0x005D00C2
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(196,92), (194,93), (196,94)]
    .dw 0x20FFFFFF
    .dw 0x005C00C4
    .dw 0x005D00C2
    .dw 0x005E00C4
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(196,92), (196,94), (199,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C4
    .dw 0x005E00C4
    .dw 0x005D00C7
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(196,92), (199,93), (201,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C4
    .dw 0x005D00C7
    .dw 0x005D00C9
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(196,92), (201,93), (202,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00C4
    .dw 0x005D00C9
    .dw 0x005C00CA
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(196,92), (202,92), (203,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00C4
    .dw 0x005C00CA
    .dw 0x005B00CB
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(196,92), (203,91), (190,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00C4
    .dw 0x005B00CB
    .dw 0x005C00BE
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(163,80), (152,80), (156,78)]
    .dw 0x20403020
    .dw 0x005000A3
    .dw 0x00500098
    .dw 0x004E009C
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(163,80), (156,78), (162,77)]
    .dw 0x20403020
    .dw 0x005000A3
    .dw 0x004E009C
    .dw 0x004D00A2
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(163,80), (162,77), (169,78)]
    .dw 0x20403020
    .dw 0x005000A3
    .dw 0x004D00A2
    .dw 0x004E00A9
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(163,80), (169,78), (176,80)]
    .dw 0x20403020
    .dw 0x005000A3
    .dw 0x004E00A9
    .dw 0x005000B0
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(163,80), (176,80), (177,84)]
    .dw 0x20403020
    .dw 0x005000A3
    .dw 0x005000B0
    .dw 0x005400B1
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(163,80), (177,84), (169,81)]
    .dw 0x20403020
    .dw 0x005000A3
    .dw 0x005400B1
    .dw 0x005100A9
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(163,80), (158,80), (154,82)]
    .dw 0x20403020
    .dw 0x005000A3
    .dw 0x0050009E
    .dw 0x0052009A
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(163,80), (154,82), (152,80)]
    .dw 0x20403020
    .dw 0x005000A3
    .dw 0x0052009A
    .dw 0x00500098
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(202,81), (209,83), (208,80)]
    .dw 0x20403020
    .dw 0x005100CA
    .dw 0x005300D1
    .dw 0x005000D0
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(202,81), (208,80), (205,79)]
    .dw 0x20403020
    .dw 0x005100CA
    .dw 0x005000D0
    .dw 0x004F00CD
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(202,81), (205,79), (199,79)]
    .dw 0x20403020
    .dw 0x005100CA
    .dw 0x004F00CD
    .dw 0x004F00C7
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(202,81), (199,79), (192,80)]
    .dw 0x20403020
    .dw 0x005100CA
    .dw 0x004F00C7
    .dw 0x005000C0
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(202,81), (192,80), (191,84)]
    .dw 0x20403020
    .dw 0x005100CA
    .dw 0x005000C0
    .dw 0x005400BF
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(202,81), (191,84), (199,82)]
    .dw 0x20403020
    .dw 0x005100CA
    .dw 0x005400BF
    .dw 0x005200C7
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(202,81), (199,82), (203,82)]
    .dw 0x20403020
    .dw 0x005100CA
    .dw 0x005200C7
    .dw 0x005200CB
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(202,81), (203,82), (207,83)]
    .dw 0x20403020
    .dw 0x005100CA
    .dw 0x005200CB
    .dw 0x005300CF
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(202,81), (207,83), (208,85)]
    .dw 0x20403020
    .dw 0x005100CA
    .dw 0x005300CF
    .dw 0x005500D0
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(202,81), (208,85), (209,83)]
    .dw 0x20403020
    .dw 0x005100CA
    .dw 0x005500D0
    .dw 0x005300D1
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(184,112), (184,115), (182,116)]
    .dw 0x207799DD
    .dw 0x007000B8
    .dw 0x007300B8
    .dw 0x007400B6
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(184,112), (182,116), (172,113)]
    .dw 0x207799DD
    .dw 0x007000B8
    .dw 0x007400B6
    .dw 0x007100AC
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(184,112), (172,113), (190,114)]
    .dw 0x207799DD
    .dw 0x007000B8
    .dw 0x007100AC
    .dw 0x007200BE
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(184,112), (190,114), (183,90)]
    .dw 0x207799DD
    .dw 0x007000B8
    .dw 0x007200BE
    .dw 0x005A00B7
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(184,112), (183,90), (183,94)]
    .dw 0x207799DD
    .dw 0x007000B8
    .dw 0x005A00B7
    .dw 0x005E00B7
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(184,112), (183,94), (183,99)]
    .dw 0x207799DD
    .dw 0x007000B8
    .dw 0x005E00B7
    .dw 0x006300B7
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(184,112), (183,99), (184,103)]
    .dw 0x207799DD
    .dw 0x007000B8
    .dw 0x006300B7
    .dw 0x006700B8
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(184,112), (184,103), (184,107)]
    .dw 0x207799DD
    .dw 0x007000B8
    .dw 0x006700B8
    .dw 0x006B00B8
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(184,112), (184,107), (184,112)]
    .dw 0x207799DD
    .dw 0x007000B8
    .dw 0x006B00B8
    .dw 0x007000B8
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(184,112), (184,112), (183,116)]
    .dw 0x207799DD
    .dw 0x007000B8
    .dw 0x007000B8
    .dw 0x007400B7
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(184,112), (183,116), (182,116)]
    .dw 0x207799DD
    .dw 0x007000B8
    .dw 0x007400B7
    .dw 0x007400B6
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(181,127), (166,124), (167,125)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x007C00A6
    .dw 0x007D00A7
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(181,127), (167,125), (169,128)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x007D00A7
    .dw 0x008000A9
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(181,127), (169,128), (172,130)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x008000A9
    .dw 0x008200AC
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(181,127), (172,130), (176,132)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x008200AC
    .dw 0x008400B0
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(181,127), (176,132), (180,132)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x008400B0
    .dw 0x008400B4
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(181,127), (180,132), (183,132)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x008400B4
    .dw 0x008400B7
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(181,127), (183,132), (186,130)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x008400B7
    .dw 0x008200BA
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(181,127), (186,130), (188,128)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x008200BA
    .dw 0x008000BC
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(181,127), (188,128), (189,127)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x008000BC
    .dw 0x007F00BD
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(181,127), (189,127), (190,125)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x007F00BD
    .dw 0x007D00BE
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(181,127), (190,125), (189,125)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x007D00BE
    .dw 0x007D00BD
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(181,127), (189,125), (189,124)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x007D00BD
    .dw 0x007C00BD
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(181,127), (189,124), (187,124)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x007C00BD
    .dw 0x007C00BB
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(181,127), (187,124), (185,124)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x007C00BB
    .dw 0x007C00B9
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(181,127), (185,124), (182,124)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x007C00B9
    .dw 0x007C00B6
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(181,127), (182,124), (178,123)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x007C00B6
    .dw 0x007B00B2
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(181,127), (178,123), (173,123)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x007B00B2
    .dw 0x007B00AD
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(181,127), (173,123), (170,124)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x007B00AD
    .dw 0x007C00AA
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(181,127), (170,124), (168,124)]
    .dw 0x200000FF
    .dw 0x007F00B5
    .dw 0x007C00AA
    .dw 0x007C00A8
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 14 (rec14, 96 polys) ----
Frame14_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(184,103), (186,63), (195,64)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x003F00BA
    .dw 0x004000C3
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(184,103), (195,64), (202,65)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x004000C3
    .dw 0x004100CA
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(184,103), (202,65), (208,68)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x004100CA
    .dw 0x004400D0
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(184,103), (208,68), (210,72)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x004400D0
    .dw 0x004800D2
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(184,103), (210,72), (211,77)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x004800D2
    .dw 0x004D00D3
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(184,103), (211,77), (210,82)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x004D00D3
    .dw 0x005200D2
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(184,103), (210,82), (209,89)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x005200D2
    .dw 0x005900D1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(184,103), (209,89), (207,95)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x005900D1
    .dw 0x005F00CF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(184,103), (207,95), (205,102)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x005F00CF
    .dw 0x006600CD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(184,103), (205,102), (203,110)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x006600CD
    .dw 0x006E00CB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(184,103), (203,110), (200,118)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x006E00CB
    .dw 0x007600C8
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(184,103), (200,118), (197,125)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x007600C8
    .dw 0x007D00C5
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(184,103), (197,125), (194,131)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x007D00C5
    .dw 0x008300C2
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(184,103), (194,131), (191,136)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x008300C2
    .dw 0x008800BF
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(184,103), (191,136), (189,140)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x008800BF
    .dw 0x008C00BD
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(184,103), (189,140), (186,144)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x008C00BD
    .dw 0x009000BA
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(184,103), (186,144), (182,147)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x009000BA
    .dw 0x009300B6
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(184,103), (182,147), (176,148)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x009300B6
    .dw 0x009400B0
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(184,103), (176,148), (170,147)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x009400B0
    .dw 0x009300AA
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(184,103), (170,147), (165,144)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x009300AA
    .dw 0x009000A5
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(184,103), (165,144), (161,140)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x009000A5
    .dw 0x008C00A1
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(184,103), (161,140), (157,136)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x008C00A1
    .dw 0x0088009D
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(184,103), (157,136), (152,131)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x0088009D
    .dw 0x00830098
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(184,103), (152,131), (148,124)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x00830098
    .dw 0x007C0094
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(184,103), (148,124), (145,116)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x007C0094
    .dw 0x00740091
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(184,103), (145,116), (143,108)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x00740091
    .dw 0x006C008F
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(184,103), (143,108), (142,99)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x006C008F
    .dw 0x0063008E
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(184,103), (142,99), (142,92)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x0063008E
    .dw 0x005C008E
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(184,103), (142,92), (142,85)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x005C008E
    .dw 0x0055008E
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(184,103), (142,85), (144,78)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x0055008E
    .dw 0x004E0090
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(184,103), (144,78), (147,73)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x004E0090
    .dw 0x00490093
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(184,103), (147,73), (151,68)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x00490093
    .dw 0x00440097
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(184,103), (151,68), (157,64)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x00440097
    .dw 0x0040009D
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(184,103), (157,64), (166,63)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x0040009D
    .dw 0x003F00A6
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(184,103), (166,63), (175,62)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x003F00A6
    .dw 0x003E00AF
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(184,103), (175,62), (186,63)]
    .dw 0x2099CCFF
    .dw 0x006700B8
    .dw 0x003E00AF
    .dw 0x003F00BA
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(165,91), (159,89), (160,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00A5
    .dw 0x0059009F
    .dw 0x005A00A0
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(165,91), (160,90), (161,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00A5
    .dw 0x005A00A0
    .dw 0x005B00A1
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(165,91), (161,91), (163,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A5
    .dw 0x005B00A1
    .dw 0x005C00A3
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(165,91), (163,92), (165,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A5
    .dw 0x005C00A3
    .dw 0x005C00A5
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(165,91), (165,92), (168,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A5
    .dw 0x005C00A5
    .dw 0x005C00A8
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(165,91), (168,92), (171,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00A5
    .dw 0x005C00A8
    .dw 0x005C00AB
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(165,91), (173,92), (159,89)]
    .dw 0x20FFFFFF
    .dw 0x005B00A5
    .dw 0x005C00AD
    .dw 0x0059009F
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(197,92), (193,92), (195,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C5
    .dw 0x005C00C1
    .dw 0x005D00C3
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(197,92), (195,93), (197,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C5
    .dw 0x005D00C3
    .dw 0x005D00C5
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(197,92), (197,93), (200,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C5
    .dw 0x005D00C5
    .dw 0x005D00C8
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(197,92), (200,93), (202,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00C5
    .dw 0x005D00C8
    .dw 0x005C00CA
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(197,92), (203,92), (204,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00C5
    .dw 0x005C00CB
    .dw 0x005B00CC
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(197,92), (204,91), (191,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00C5
    .dw 0x005B00CC
    .dw 0x005C00BF
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(164,79), (153,80), (157,77)]
    .dw 0x20403020
    .dw 0x004F00A4
    .dw 0x00500099
    .dw 0x004D009D
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(164,79), (157,77), (163,76)]
    .dw 0x20403020
    .dw 0x004F00A4
    .dw 0x004D009D
    .dw 0x004C00A3
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(164,79), (163,76), (170,77)]
    .dw 0x20403020
    .dw 0x004F00A4
    .dw 0x004C00A3
    .dw 0x004D00AA
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(164,79), (170,77), (177,79)]
    .dw 0x20403020
    .dw 0x004F00A4
    .dw 0x004D00AA
    .dw 0x004F00B1
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(164,79), (177,79), (178,83)]
    .dw 0x20403020
    .dw 0x004F00A4
    .dw 0x004F00B1
    .dw 0x005300B2
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(164,79), (178,83), (170,80)]
    .dw 0x20403020
    .dw 0x004F00A4
    .dw 0x005300B2
    .dw 0x005000AA
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(164,79), (159,79), (155,81)]
    .dw 0x20403020
    .dw 0x004F00A4
    .dw 0x004F009F
    .dw 0x0051009B
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(164,79), (155,81), (153,80)]
    .dw 0x20403020
    .dw 0x004F00A4
    .dw 0x0051009B
    .dw 0x00500099
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(203,80), (210,82), (209,80)]
    .dw 0x20403020
    .dw 0x005000CB
    .dw 0x005200D2
    .dw 0x005000D1
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(203,80), (209,80), (206,78)]
    .dw 0x20403020
    .dw 0x005000CB
    .dw 0x005000D1
    .dw 0x004E00CE
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(203,80), (206,78), (200,78)]
    .dw 0x20403020
    .dw 0x005000CB
    .dw 0x004E00CE
    .dw 0x004E00C8
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(203,80), (200,78), (193,79)]
    .dw 0x20403020
    .dw 0x005000CB
    .dw 0x004E00C8
    .dw 0x004F00C1
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(203,80), (193,79), (192,84)]
    .dw 0x20403020
    .dw 0x005000CB
    .dw 0x004F00C1
    .dw 0x005400C0
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(203,80), (192,84), (199,81)]
    .dw 0x20403020
    .dw 0x005000CB
    .dw 0x005400C0
    .dw 0x005100C7
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(203,80), (199,81), (205,81)]
    .dw 0x20403020
    .dw 0x005000CB
    .dw 0x005100C7
    .dw 0x005100CD
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(203,80), (208,82), (209,84)]
    .dw 0x20403020
    .dw 0x005000CB
    .dw 0x005200D0
    .dw 0x005400D1
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(203,80), (209,84), (210,82)]
    .dw 0x20403020
    .dw 0x005000CB
    .dw 0x005400D1
    .dw 0x005200D2
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(184,113), (184,116), (182,118)]
    .dw 0x207799DD
    .dw 0x007100B8
    .dw 0x007400B8
    .dw 0x007600B6
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(184,113), (182,118), (172,115)]
    .dw 0x207799DD
    .dw 0x007100B8
    .dw 0x007600B6
    .dw 0x007300AC
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(184,113), (172,115), (190,116)]
    .dw 0x207799DD
    .dw 0x007100B8
    .dw 0x007300AC
    .dw 0x007400BE
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(184,113), (190,116), (184,89)]
    .dw 0x207799DD
    .dw 0x007100B8
    .dw 0x007400BE
    .dw 0x005900B8
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(184,113), (184,89), (184,95)]
    .dw 0x207799DD
    .dw 0x007100B8
    .dw 0x005900B8
    .dw 0x005F00B8
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(184,113), (184,95), (184,99)]
    .dw 0x207799DD
    .dw 0x007100B8
    .dw 0x005F00B8
    .dw 0x006300B8
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(184,113), (184,99), (184,104)]
    .dw 0x207799DD
    .dw 0x007100B8
    .dw 0x006300B8
    .dw 0x006800B8
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(184,113), (184,104), (184,108)]
    .dw 0x207799DD
    .dw 0x007100B8
    .dw 0x006800B8
    .dw 0x006C00B8
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(184,113), (184,108), (184,113)]
    .dw 0x207799DD
    .dw 0x007100B8
    .dw 0x006C00B8
    .dw 0x007100B8
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(184,113), (184,113), (183,117)]
    .dw 0x207799DD
    .dw 0x007100B8
    .dw 0x007100B8
    .dw 0x007500B7
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(184,113), (183,117), (183,118)]
    .dw 0x207799DD
    .dw 0x007100B8
    .dw 0x007500B7
    .dw 0x007600B7
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(181,129), (166,126), (167,129)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x007E00A6
    .dw 0x008100A7
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(181,129), (167,129), (169,131)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x008100A7
    .dw 0x008300A9
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(181,129), (169,131), (173,134)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x008300A9
    .dw 0x008600AD
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(181,129), (173,134), (176,135)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x008600AD
    .dw 0x008700B0
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(181,129), (176,135), (180,136)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x008700B0
    .dw 0x008800B4
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(181,129), (180,136), (184,136)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x008800B4
    .dw 0x008800B8
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(181,129), (184,136), (186,134)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x008800B8
    .dw 0x008600BA
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(181,129), (186,134), (188,132)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x008600BA
    .dw 0x008400BC
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(181,129), (188,132), (189,130)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x008400BC
    .dw 0x008200BD
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(181,129), (189,130), (189,128)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x008200BD
    .dw 0x008000BD
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(181,129), (189,128), (189,127)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x008000BD
    .dw 0x007F00BD
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(181,129), (189,127), (189,126)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x007F00BD
    .dw 0x007E00BD
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(181,129), (189,126), (187,126)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x007E00BD
    .dw 0x007E00BB
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(181,129), (187,126), (185,125)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x007E00BB
    .dw 0x007D00B9
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(181,129), (185,125), (182,126)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x007D00B9
    .dw 0x007E00B6
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(181,129), (182,126), (178,125)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x007E00B6
    .dw 0x007D00B2
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(181,129), (178,125), (174,125)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x007D00B2
    .dw 0x007D00AE
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(181,129), (174,125), (171,126)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x007D00AE
    .dw 0x007E00AB
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(181,129), (171,126), (168,126)]
    .dw 0x200000FF
    .dw 0x008100B5
    .dw 0x007E00AB
    .dw 0x007E00A8
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 15 (rec15, 95 polys) ----
Frame15_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(186,103), (188,63), (197,64)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x003F00BC
    .dw 0x004000C5
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(186,103), (197,64), (204,65)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x004000C5
    .dw 0x004100CC
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(186,103), (204,65), (209,68)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x004100CC
    .dw 0x004400D1
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(186,103), (209,68), (211,72)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x004400D1
    .dw 0x004800D3
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(186,103), (211,72), (212,77)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x004800D3
    .dw 0x004D00D4
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(186,103), (212,77), (211,82)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x004D00D4
    .dw 0x005200D3
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(186,103), (211,82), (209,88)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x005200D3
    .dw 0x005800D1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(186,103), (209,88), (207,95)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x005800D1
    .dw 0x005F00CF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(186,103), (207,95), (205,102)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x005F00CF
    .dw 0x006600CD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(186,103), (205,102), (203,109)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x006600CD
    .dw 0x006D00CB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(186,103), (203,109), (200,117)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x006D00CB
    .dw 0x007500C8
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(186,103), (200,117), (197,125)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x007500C8
    .dw 0x007D00C5
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(186,103), (197,125), (195,130)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x007D00C5
    .dw 0x008200C3
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(186,103), (195,130), (192,136)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x008200C3
    .dw 0x008800C0
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(186,103), (192,136), (190,140)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x008800C0
    .dw 0x008C00BE
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(186,103), (190,140), (187,144)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x008C00BE
    .dw 0x009000BB
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(186,103), (187,144), (183,147)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x009000BB
    .dw 0x009300B7
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(186,103), (183,147), (178,148)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x009300B7
    .dw 0x009400B2
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(186,103), (178,148), (171,148)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x009400B2
    .dw 0x009400AB
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(186,103), (171,148), (166,145)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x009400AB
    .dw 0x009100A6
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(186,103), (166,145), (161,141)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x009100A6
    .dw 0x008D00A1
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(186,103), (161,141), (157,137)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x008D00A1
    .dw 0x0089009D
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(186,103), (157,137), (153,131)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x0089009D
    .dw 0x00830099
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(186,103), (153,131), (149,124)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x00830099
    .dw 0x007C0095
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(186,103), (149,124), (145,116)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x007C0095
    .dw 0x00740091
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(186,103), (145,116), (143,107)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x00740091
    .dw 0x006B008F
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(186,103), (143,107), (142,99)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x006B008F
    .dw 0x0063008E
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(186,103), (142,99), (142,92)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x0063008E
    .dw 0x005C008E
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(186,103), (142,92), (142,85)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x005C008E
    .dw 0x0055008E
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(186,103), (142,85), (144,78)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x0055008E
    .dw 0x004E0090
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(186,103), (144,78), (147,72)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x004E0090
    .dw 0x00480093
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(186,103), (147,72), (152,68)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x00480093
    .dw 0x00440098
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(186,103), (152,68), (159,64)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x00440098
    .dw 0x0040009F
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(186,103), (159,64), (168,63)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x0040009F
    .dw 0x003F00A8
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(186,103), (168,63), (178,62)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x003F00A8
    .dw 0x003E00B2
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(186,103), (178,62), (188,63)]
    .dw 0x2099CCFF
    .dw 0x006700BA
    .dw 0x003E00B2
    .dw 0x003F00BC
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(167,90), (160,89), (161,90)]
    .dw 0x20FFFFFF
    .dw 0x005A00A7
    .dw 0x005900A0
    .dw 0x005A00A1
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(167,90), (163,90), (165,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00A7
    .dw 0x005A00A3
    .dw 0x005B00A5
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(167,90), (165,91), (167,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00A7
    .dw 0x005B00A5
    .dw 0x005B00A7
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(167,90), (167,91), (170,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00A7
    .dw 0x005B00A7
    .dw 0x005B00AA
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(167,90), (170,91), (173,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00A7
    .dw 0x005B00AA
    .dw 0x005B00AD
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(198,91), (193,91), (196,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00C6
    .dw 0x005B00C1
    .dw 0x005C00C4
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(198,91), (196,92), (198,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00C6
    .dw 0x005C00C4
    .dw 0x005C00C6
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(198,91), (198,92), (201,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00C6
    .dw 0x005C00C6
    .dw 0x005C00C9
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(198,91), (201,92), (203,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00C6
    .dw 0x005C00C9
    .dw 0x005B00CB
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(198,91), (204,91), (204,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00C6
    .dw 0x005B00CC
    .dw 0x005A00CC
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(198,91), (204,90), (192,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00C6
    .dw 0x005A00CC
    .dw 0x005B00C0
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(166,79), (154,80), (159,77)]
    .dw 0x20403020
    .dw 0x004F00A6
    .dw 0x0050009A
    .dw 0x004D009F
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(166,79), (159,77), (165,76)]
    .dw 0x20403020
    .dw 0x004F00A6
    .dw 0x004D009F
    .dw 0x004C00A5
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(166,79), (165,76), (172,77)]
    .dw 0x20403020
    .dw 0x004F00A6
    .dw 0x004C00A5
    .dw 0x004D00AC
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(166,79), (172,77), (180,79)]
    .dw 0x20403020
    .dw 0x004F00A6
    .dw 0x004D00AC
    .dw 0x004F00B4
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(166,79), (180,79), (180,83)]
    .dw 0x20403020
    .dw 0x004F00A6
    .dw 0x004F00B4
    .dw 0x005300B4
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(166,79), (180,83), (172,80)]
    .dw 0x20403020
    .dw 0x004F00A6
    .dw 0x005300B4
    .dw 0x005000AC
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(166,79), (160,80), (156,82)]
    .dw 0x20403020
    .dw 0x004F00A6
    .dw 0x005000A0
    .dw 0x0052009C
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(166,79), (156,82), (154,80)]
    .dw 0x20403020
    .dw 0x004F00A6
    .dw 0x0052009C
    .dw 0x0050009A
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(204,80), (211,82), (210,79)]
    .dw 0x20403020
    .dw 0x005000CC
    .dw 0x005200D3
    .dw 0x004F00D2
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(204,80), (210,79), (207,78)]
    .dw 0x20403020
    .dw 0x005000CC
    .dw 0x004F00D2
    .dw 0x004E00CF
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(204,80), (207,78), (202,78)]
    .dw 0x20403020
    .dw 0x005000CC
    .dw 0x004E00CF
    .dw 0x004E00CA
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(204,80), (202,78), (195,79)]
    .dw 0x20403020
    .dw 0x005000CC
    .dw 0x004E00CA
    .dw 0x004F00C3
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(204,80), (195,79), (193,83)]
    .dw 0x20403020
    .dw 0x005000CC
    .dw 0x004F00C3
    .dw 0x005300C1
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(204,80), (193,83), (201,81)]
    .dw 0x20403020
    .dw 0x005000CC
    .dw 0x005300C1
    .dw 0x005100C9
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(204,80), (201,81), (206,80)]
    .dw 0x20403020
    .dw 0x005000CC
    .dw 0x005100C9
    .dw 0x005000CE
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(204,80), (206,80), (209,81)]
    .dw 0x20403020
    .dw 0x005000CC
    .dw 0x005000CE
    .dw 0x005100D1
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(204,80), (209,81), (210,83)]
    .dw 0x20403020
    .dw 0x005000CC
    .dw 0x005100D1
    .dw 0x005300D2
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(204,80), (210,83), (211,82)]
    .dw 0x20403020
    .dw 0x005000CC
    .dw 0x005300D2
    .dw 0x005200D3
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(187,113), (186,116), (184,117)]
    .dw 0x207799DD
    .dw 0x007100BB
    .dw 0x007400BA
    .dw 0x007500B8
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(187,113), (184,117), (174,115)]
    .dw 0x207799DD
    .dw 0x007100BB
    .dw 0x007500B8
    .dw 0x007300AE
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(187,113), (174,115), (192,115)]
    .dw 0x207799DD
    .dw 0x007100BB
    .dw 0x007300AE
    .dw 0x007300C0
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(187,113), (192,115), (186,89)]
    .dw 0x207799DD
    .dw 0x007100BB
    .dw 0x007300C0
    .dw 0x005900BA
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(187,113), (186,89), (186,95)]
    .dw 0x207799DD
    .dw 0x007100BB
    .dw 0x005900BA
    .dw 0x005F00BA
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(187,113), (186,95), (187,99)]
    .dw 0x207799DD
    .dw 0x007100BB
    .dw 0x005F00BA
    .dw 0x006300BB
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(187,113), (187,99), (187,103)]
    .dw 0x207799DD
    .dw 0x007100BB
    .dw 0x006300BB
    .dw 0x006700BB
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(187,113), (187,103), (187,108)]
    .dw 0x207799DD
    .dw 0x007100BB
    .dw 0x006700BB
    .dw 0x006C00BB
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(187,113), (187,108), (187,113)]
    .dw 0x207799DD
    .dw 0x007100BB
    .dw 0x006C00BB
    .dw 0x007100BB
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(187,113), (187,113), (186,117)]
    .dw 0x207799DD
    .dw 0x007100BB
    .dw 0x007100BB
    .dw 0x007500BA
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(187,113), (186,117), (185,117)]
    .dw 0x207799DD
    .dw 0x007100BB
    .dw 0x007500BA
    .dw 0x007500B9
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(182,128), (166,128), (166,132)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x008000A6
    .dw 0x008400A6
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(182,128), (166,132), (168,135)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x008400A6
    .dw 0x008700A8
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(182,128), (168,135), (170,139)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x008700A8
    .dw 0x008B00AA
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(182,128), (170,139), (174,142)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x008B00AA
    .dw 0x008E00AE
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(182,128), (174,142), (179,143)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x008E00AE
    .dw 0x008F00B3
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(182,128), (179,143), (183,142)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x008F00B3
    .dw 0x008E00B7
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(182,128), (183,142), (186,139)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x008E00B7
    .dw 0x008B00BA
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(182,128), (186,139), (188,135)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x008B00BA
    .dw 0x008700BC
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(182,128), (188,135), (189,132)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x008700BC
    .dw 0x008400BD
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(182,128), (189,132), (190,129)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x008400BD
    .dw 0x008100BE
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(182,128), (190,129), (191,127)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x008100BE
    .dw 0x007F00BF
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(182,128), (191,127), (190,126)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x007F00BF
    .dw 0x007E00BE
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(182,128), (190,126), (189,125)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x007E00BE
    .dw 0x007D00BD
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(182,128), (189,125), (187,125)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x007D00BD
    .dw 0x007D00BB
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(182,128), (187,125), (183,125)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x007D00BB
    .dw 0x007D00B7
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(182,128), (183,125), (179,125)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x007D00B7
    .dw 0x007D00B3
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(182,128), (179,125), (174,125)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x007D00B3
    .dw 0x007D00AE
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(182,128), (174,125), (171,126)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x007D00AE
    .dw 0x007E00AB
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(182,128), (171,126), (168,127)]
    .dw 0x200000FF
    .dw 0x008000B6
    .dw 0x007E00AB
    .dw 0x007F00A8
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 16 (rec16, 93 polys) ----
Frame16_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(189,103), (191,65), (200,66)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004100BF
    .dw 0x004200C8
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(189,103), (200,66), (206,67)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004200C8
    .dw 0x004300CE
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(189,103), (206,67), (211,70)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004300CE
    .dw 0x004600D3
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(189,103), (211,70), (212,73)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004600D3
    .dw 0x004900D4
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(189,103), (212,73), (212,78)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004900D4
    .dw 0x004E00D4
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(189,103), (212,78), (211,84)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004E00D4
    .dw 0x005400D3
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(189,103), (211,84), (209,90)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x005400D3
    .dw 0x005A00D1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(189,103), (209,90), (207,96)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x005A00D1
    .dw 0x006000CF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(189,103), (207,96), (205,103)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x006000CF
    .dw 0x006700CD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(189,103), (205,103), (203,110)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x006700CD
    .dw 0x006E00CB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(189,103), (203,110), (200,118)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x006E00CB
    .dw 0x007600C8
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(189,103), (200,118), (197,125)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x007600C8
    .dw 0x007D00C5
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(189,103), (197,125), (195,131)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x007D00C5
    .dw 0x008300C3
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(189,103), (195,131), (193,136)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x008300C3
    .dw 0x008800C1
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(189,103), (193,136), (191,141)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x008800C1
    .dw 0x008D00BF
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(189,103), (191,141), (188,145)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x008D00BF
    .dw 0x009100BC
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(189,103), (188,145), (185,148)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x009100BC
    .dw 0x009400B9
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(189,103), (185,148), (179,149)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x009400B9
    .dw 0x009500B3
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(189,103), (179,149), (173,149)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x009500B3
    .dw 0x009500AD
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(189,103), (173,149), (168,146)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x009500AD
    .dw 0x009200A8
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(189,103), (168,146), (163,142)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x009200A8
    .dw 0x008E00A3
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(189,103), (163,142), (159,138)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x008E00A3
    .dw 0x008A009F
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(189,103), (159,138), (154,132)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x008A009F
    .dw 0x0084009A
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(189,103), (154,132), (150,126)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x0084009A
    .dw 0x007E0096
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(189,103), (150,126), (146,118)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x007E0096
    .dw 0x00760092
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(189,103), (146,118), (144,109)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x00760092
    .dw 0x006D0090
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(189,103), (144,109), (143,101)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x006D0090
    .dw 0x0065008F
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(189,103), (143,101), (143,93)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x0065008F
    .dw 0x005D008F
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(189,103), (143,93), (144,87)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x005D008F
    .dw 0x00570090
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(189,103), (144,87), (146,80)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x00570090
    .dw 0x00500092
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(189,103), (146,80), (150,74)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x00500092
    .dw 0x004A0096
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(189,103), (150,74), (155,69)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004A0096
    .dw 0x0045009B
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(189,103), (155,69), (162,66)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x0045009B
    .dw 0x004200A2
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(189,103), (162,66), (171,64)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004200A2
    .dw 0x004000AB
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(189,103), (171,64), (181,64)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004000AB
    .dw 0x004000B5
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(189,103), (181,64), (191,65)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004000B5
    .dw 0x004100BF
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(170,91), (162,91), (164,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00AA
    .dw 0x005B00A2
    .dw 0x005C00A4
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(170,91), (165,92), (168,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00AA
    .dw 0x005C00A5
    .dw 0x005C00A8
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(170,91), (168,92), (171,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00AA
    .dw 0x005C00A8
    .dw 0x005C00AB
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(170,91), (171,92), (173,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00AA
    .dw 0x005C00AB
    .dw 0x005C00AD
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(170,91), (173,92), (176,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00AA
    .dw 0x005C00AD
    .dw 0x005C00B0
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(170,91), (178,92), (162,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00AA
    .dw 0x005C00B2
    .dw 0x005B00A2
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(201,92), (199,92), (201,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C9
    .dw 0x005C00C7
    .dw 0x005D00C9
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(201,92), (201,93), (204,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C9
    .dw 0x005D00C9
    .dw 0x005D00CC
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(201,92), (204,93), (206,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C9
    .dw 0x005D00CC
    .dw 0x005D00CE
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(201,92), (206,93), (207,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00C9
    .dw 0x005D00CE
    .dw 0x005C00CF
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(169,81), (157,82), (161,79)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x0052009D
    .dw 0x004F00A1
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(169,81), (161,79), (167,78)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x004F00A1
    .dw 0x004E00A7
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(169,81), (167,78), (175,79)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x004E00A7
    .dw 0x004F00AF
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(169,81), (175,79), (183,80)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x004F00AF
    .dw 0x005000B7
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(169,81), (183,80), (183,85)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x005000B7
    .dw 0x005500B7
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(169,81), (183,85), (175,82)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x005500B7
    .dw 0x005200AF
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(169,81), (163,82), (159,84)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x005200A3
    .dw 0x0054009F
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(169,81), (159,84), (157,82)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x0054009F
    .dw 0x0052009D
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(206,81), (213,82), (212,80)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x005200D5
    .dw 0x005000D4
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(206,81), (212,80), (209,78)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x005000D4
    .dw 0x004E00D1
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(206,81), (209,78), (204,79)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x004E00D1
    .dw 0x004F00CC
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(206,81), (204,79), (197,80)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x004F00CC
    .dw 0x005000C5
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(206,81), (197,80), (196,84)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x005000C5
    .dw 0x005400C4
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(206,81), (196,84), (203,81)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x005400C4
    .dw 0x005100CB
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(206,81), (208,81), (211,82)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x005100D0
    .dw 0x005200D3
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(206,81), (211,82), (212,84)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x005200D3
    .dw 0x005400D4
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(206,81), (212,84), (213,82)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x005400D4
    .dw 0x005200D5
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(190,113), (190,116), (187,117)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x007400BE
    .dw 0x007500BB
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(190,113), (187,117), (177,115)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x007500BB
    .dw 0x007300B1
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(190,113), (177,115), (194,116)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x007300B1
    .dw 0x007400C2
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(190,113), (194,116), (189,90)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x007400C2
    .dw 0x005A00BD
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(190,113), (189,90), (189,96)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x005A00BD
    .dw 0x006000BD
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(190,113), (189,96), (190,100)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x006000BD
    .dw 0x006400BE
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(190,113), (190,100), (190,104)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x006400BE
    .dw 0x006800BE
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(190,113), (190,104), (190,108)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x006800BE
    .dw 0x006C00BE
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(190,113), (190,108), (190,113)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x006C00BE
    .dw 0x007100BE
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(190,113), (190,113), (189,117)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x007100BE
    .dw 0x007500BD
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(190,113), (189,117), (188,117)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x007500BD
    .dw 0x007500BC
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(184,127), (167,129), (168,133)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x008100A7
    .dw 0x008500A8
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(184,127), (168,133), (169,137)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x008500A8
    .dw 0x008900A9
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(184,127), (169,137), (172,141)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x008900A9
    .dw 0x008D00AC
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(184,127), (172,141), (176,144)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x008D00AC
    .dw 0x009000B0
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(184,127), (176,144), (181,145)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x009000B0
    .dw 0x009100B5
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(184,127), (181,145), (185,144)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x009100B5
    .dw 0x009000B9
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(184,127), (185,144), (188,141)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x009000B9
    .dw 0x008D00BC
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(184,127), (188,141), (190,136)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x008D00BC
    .dw 0x008800BE
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(184,127), (190,136), (191,133)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x008800BE
    .dw 0x008500BF
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(184,127), (191,133), (191,129)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x008500BF
    .dw 0x008100BF
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(184,127), (191,129), (192,127)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x008100BF
    .dw 0x007F00C0
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(184,127), (192,127), (192,126)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x007F00C0
    .dw 0x007E00C0
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(184,127), (192,126), (191,125)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x007E00C0
    .dw 0x007D00BF
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(184,127), (191,125), (188,124)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x007D00BF
    .dw 0x007C00BC
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(184,127), (188,124), (185,125)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x007C00BC
    .dw 0x007D00B9
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(184,127), (185,125), (181,124)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x007D00B9
    .dw 0x007C00B5
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(184,127), (181,124), (176,125)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x007C00B5
    .dw 0x007D00B0
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(184,127), (176,125), (172,126)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x007D00B0
    .dw 0x007E00AC
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(184,127), (172,126), (169,127)]
    .dw 0x200000FF
    .dw 0x007F00B8
    .dw 0x007E00AC
    .dw 0x007F00A9
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 17 (rec17, 91 polys) ----
Frame17_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(189,103), (191,65), (200,66)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004100BF
    .dw 0x004200C8
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(189,103), (200,66), (206,67)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004200C8
    .dw 0x004300CE
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(189,103), (206,67), (211,70)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004300CE
    .dw 0x004600D3
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(189,103), (211,70), (212,74)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004600D3
    .dw 0x004A00D4
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(189,103), (212,74), (212,79)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004A00D4
    .dw 0x004F00D4
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(189,103), (212,79), (211,84)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004F00D4
    .dw 0x005400D3
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(189,103), (211,84), (209,91)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x005400D3
    .dw 0x005B00D1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(189,103), (209,91), (207,97)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x005B00D1
    .dw 0x006100CF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(189,103), (207,97), (205,104)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x006100CF
    .dw 0x006800CD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(189,103), (205,104), (203,111)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x006800CD
    .dw 0x006F00CB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(189,103), (203,111), (200,119)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x006F00CB
    .dw 0x007700C8
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(189,103), (200,119), (197,126)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x007700C8
    .dw 0x007E00C5
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(189,103), (197,126), (195,132)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x007E00C5
    .dw 0x008400C3
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(189,103), (195,132), (193,137)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x008400C3
    .dw 0x008900C1
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(189,103), (193,137), (190,141)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x008900C1
    .dw 0x008D00BE
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(189,103), (190,141), (188,145)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x008D00BE
    .dw 0x009100BC
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(189,103), (188,145), (184,149)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x009100BC
    .dw 0x009500B8
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(189,103), (184,149), (179,150)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x009500B8
    .dw 0x009600B3
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(189,103), (179,150), (172,149)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x009600B3
    .dw 0x009500AC
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(189,103), (172,149), (167,146)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x009500AC
    .dw 0x009200A7
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(189,103), (167,146), (163,142)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x009200A7
    .dw 0x008E00A3
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(189,103), (163,142), (159,138)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x008E00A3
    .dw 0x008A009F
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(189,103), (159,138), (154,132)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x008A009F
    .dw 0x0084009A
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(189,103), (154,132), (150,126)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x0084009A
    .dw 0x007E0096
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(189,103), (150,126), (146,118)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x007E0096
    .dw 0x00760092
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(189,103), (146,118), (144,109)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x00760092
    .dw 0x006D0090
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(189,103), (144,109), (144,101)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x006D0090
    .dw 0x00650090
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(189,103), (144,101), (144,94)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x00650090
    .dw 0x005E0090
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(189,103), (144,94), (144,87)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x005E0090
    .dw 0x00570090
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(189,103), (144,87), (147,80)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x00570090
    .dw 0x00500093
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(189,103), (147,80), (150,74)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x00500093
    .dw 0x004A0096
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(189,103), (150,74), (155,69)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004A0096
    .dw 0x0045009B
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(189,103), (155,69), (162,66)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x0045009B
    .dw 0x004200A2
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(189,103), (162,66), (172,64)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004200A2
    .dw 0x004000AC
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(189,103), (172,64), (181,64)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004000AC
    .dw 0x004000B5
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(189,103), (181,64), (191,65)]
    .dw 0x2099CCFF
    .dw 0x006700BD
    .dw 0x004000B5
    .dw 0x004100BF
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(170,92), (162,91), (164,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00AA
    .dw 0x005B00A2
    .dw 0x005C00A4
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(170,92), (167,92), (170,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00AA
    .dw 0x005C00A7
    .dw 0x005D00AA
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(170,92), (170,93), (173,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00AA
    .dw 0x005D00AA
    .dw 0x005C00AD
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(170,92), (178,92), (162,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00AA
    .dw 0x005C00B2
    .dw 0x005B00A2
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(201,92), (199,92), (201,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C9
    .dw 0x005C00C7
    .dw 0x005D00C9
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(201,92), (201,93), (204,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C9
    .dw 0x005D00C9
    .dw 0x005D00CC
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(201,92), (204,93), (206,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00C9
    .dw 0x005D00CC
    .dw 0x005D00CE
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(201,92), (206,93), (207,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00C9
    .dw 0x005D00CE
    .dw 0x005C00CF
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(169,81), (157,81), (162,79)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x0051009D
    .dw 0x004F00A2
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(169,81), (162,79), (168,78)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x004F00A2
    .dw 0x004E00A8
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(169,81), (168,78), (175,79)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x004E00A8
    .dw 0x004F00AF
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(169,81), (175,79), (183,80)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x004F00AF
    .dw 0x005000B7
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(169,81), (183,80), (183,85)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x005000B7
    .dw 0x005500B7
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(169,81), (183,85), (175,82)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x005500B7
    .dw 0x005200AF
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(169,81), (163,82), (159,83)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x005200A3
    .dw 0x0053009F
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(169,81), (159,83), (157,81)]
    .dw 0x20403020
    .dw 0x005100A9
    .dw 0x0053009F
    .dw 0x0051009D
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(206,81), (213,82), (212,79)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x005200D5
    .dw 0x004F00D4
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(206,81), (212,79), (209,78)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x004F00D4
    .dw 0x004E00D1
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(206,81), (209,78), (204,79)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x004E00D1
    .dw 0x004F00CC
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(206,81), (204,79), (197,80)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x004F00CC
    .dw 0x005000C5
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(206,81), (197,80), (196,84)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x005000C5
    .dw 0x005400C4
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(206,81), (196,84), (204,81)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x005400C4
    .dw 0x005100CC
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(206,81), (208,81), (211,82)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x005100D0
    .dw 0x005200D3
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(206,81), (211,82), (212,84)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x005200D3
    .dw 0x005400D4
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(206,81), (212,84), (213,82)]
    .dw 0x20403020
    .dw 0x005100CE
    .dw 0x005400D4
    .dw 0x005200D5
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(190,113), (189,116), (186,117)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x007400BD
    .dw 0x007500BA
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(190,113), (186,117), (177,115)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x007500BA
    .dw 0x007300B1
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(190,113), (177,115), (194,116)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x007300B1
    .dw 0x007400C2
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(190,113), (194,116), (189,90)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x007400C2
    .dw 0x005A00BD
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(190,113), (189,90), (189,95)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x005A00BD
    .dw 0x005F00BD
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(190,113), (189,95), (189,100)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x005F00BD
    .dw 0x006400BD
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(190,113), (189,100), (189,104)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x006400BD
    .dw 0x006800BD
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(190,113), (189,104), (190,108)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x006800BD
    .dw 0x006C00BE
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(190,113), (190,108), (190,113)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x006C00BE
    .dw 0x007100BE
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(190,113), (190,113), (188,117)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x007100BE
    .dw 0x007500BC
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(190,113), (188,117), (187,117)]
    .dw 0x207799DD
    .dw 0x007100BE
    .dw 0x007500BC
    .dw 0x007500BB
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(183,127), (168,129), (168,133)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x008100A8
    .dw 0x008500A8
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(183,127), (168,133), (169,136)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x008500A8
    .dw 0x008800A9
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(183,127), (169,136), (172,141)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x008800A9
    .dw 0x008D00AC
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(183,127), (172,141), (176,144)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x008D00AC
    .dw 0x009000B0
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(183,127), (176,144), (180,145)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x009000B0
    .dw 0x009100B4
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(183,127), (180,145), (185,144)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x009100B4
    .dw 0x009000B9
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(183,127), (185,144), (188,141)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x009000B9
    .dw 0x008D00BC
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(183,127), (188,141), (190,137)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x008D00BC
    .dw 0x008900BE
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(183,127), (190,137), (191,133)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x008900BE
    .dw 0x008500BF
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(183,127), (191,133), (191,130)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x008500BF
    .dw 0x008200BF
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(183,127), (191,130), (192,128)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x008200BF
    .dw 0x008000C0
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(183,127), (192,128), (191,126)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x008000C0
    .dw 0x007E00BF
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(183,127), (191,126), (190,125)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x007E00BF
    .dw 0x007D00BE
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(183,127), (190,125), (188,124)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x007D00BE
    .dw 0x007C00BC
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(183,127), (188,124), (184,125)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x007C00BC
    .dw 0x007D00B8
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(183,127), (184,125), (180,124)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x007D00B8
    .dw 0x007C00B4
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(183,127), (180,124), (175,125)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x007C00B4
    .dw 0x007D00AF
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(183,127), (175,125), (172,126)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x007D00AF
    .dw 0x007E00AC
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(183,127), (172,126), (169,127)]
    .dw 0x200000FF
    .dw 0x007F00B7
    .dw 0x007E00AC
    .dw 0x007F00A9
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 18 (rec18, 95 polys) ----
Frame18_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(195,102), (196,65), (204,66)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x004100C4
    .dw 0x004200CC
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(195,102), (204,66), (209,68)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x004200CC
    .dw 0x004400D1
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(195,102), (209,68), (213,70)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x004400D1
    .dw 0x004600D5
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(195,102), (213,70), (214,74)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x004600D5
    .dw 0x004A00D6
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(195,102), (214,74), (213,78)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x004A00D6
    .dw 0x004E00D5
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(195,102), (213,78), (211,83)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x004E00D5
    .dw 0x005300D3
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(195,102), (211,83), (208,90)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x005300D3
    .dw 0x005A00D0
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(195,102), (208,90), (206,96)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x005A00D0
    .dw 0x006000CE
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(195,102), (206,96), (205,102)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x006000CE
    .dw 0x006600CD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(195,102), (205,102), (203,110)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x006600CD
    .dw 0x006E00CB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(195,102), (203,110), (201,117)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x006E00CB
    .dw 0x007500C9
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(195,102), (201,117), (199,124)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x007500C9
    .dw 0x007C00C7
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(195,102), (199,124), (198,129)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x007C00C7
    .dw 0x008100C6
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(195,102), (198,129), (196,134)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x008100C6
    .dw 0x008600C4
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(195,102), (196,134), (194,138)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x008600C4
    .dw 0x008A00C2
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(195,102), (194,138), (192,141)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x008A00C2
    .dw 0x008D00C0
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(195,102), (192,141), (189,144)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x008D00C0
    .dw 0x009000BD
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(195,102), (189,144), (184,145)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x009000BD
    .dw 0x009100B8
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(195,102), (184,145), (177,145)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x009100B8
    .dw 0x009100B1
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(195,102), (177,145), (172,143)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x009100B1
    .dw 0x008F00AC
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(195,102), (172,143), (166,139)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x008F00AC
    .dw 0x008B00A6
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(195,102), (166,139), (161,136)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x008B00A6
    .dw 0x008800A1
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(195,102), (161,136), (155,131)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x008800A1
    .dw 0x0083009B
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(195,102), (155,131), (150,125)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x0083009B
    .dw 0x007D0096
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(195,102), (150,125), (147,117)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x007D0096
    .dw 0x00750093
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(195,102), (147,117), (145,108)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x00750093
    .dw 0x006C0091
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(195,102), (145,108), (145,100)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x006C0091
    .dw 0x00640091
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(195,102), (145,100), (145,92)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x00640091
    .dw 0x005C0091
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(195,102), (145,92), (146,85)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x005C0091
    .dw 0x00550092
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(195,102), (146,85), (149,78)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x00550092
    .dw 0x004E0095
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(195,102), (149,78), (153,73)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x004E0095
    .dw 0x00490099
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(195,102), (153,73), (159,69)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x00490099
    .dw 0x0045009F
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(195,102), (159,69), (167,66)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x0045009F
    .dw 0x004200A7
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(195,102), (167,66), (177,64)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x004200A7
    .dw 0x004000B1
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(195,102), (177,64), (186,64)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x004000B1
    .dw 0x004000BA
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(195,102), (186,64), (196,65)]
    .dw 0x2099CCFF
    .dw 0x006600C3
    .dw 0x004000BA
    .dw 0x004100C4
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(174,91), (168,91), (170,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00AE
    .dw 0x005B00A8
    .dw 0x005C00AA
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(174,91), (170,92), (172,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00AE
    .dw 0x005C00AA
    .dw 0x005C00AC
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(174,91), (172,92), (175,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00AE
    .dw 0x005C00AC
    .dw 0x005C00AF
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(174,91), (175,92), (178,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00AE
    .dw 0x005C00AF
    .dw 0x005C00B2
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(174,91), (178,92), (180,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00AE
    .dw 0x005C00B2
    .dw 0x005C00B4
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(174,91), (182,92), (167,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00AE
    .dw 0x005C00B6
    .dw 0x005B00A7
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(203,91), (201,91), (203,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CB
    .dw 0x005B00C9
    .dw 0x005C00CB
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(203,91), (203,92), (206,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CB
    .dw 0x005C00CB
    .dw 0x005C00CE
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(203,91), (206,92), (207,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00CB
    .dw 0x005C00CE
    .dw 0x005B00CF
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(174,82), (162,82), (167,81)]
    .dw 0x20403020
    .dw 0x005200AE
    .dw 0x005200A2
    .dw 0x005100A7
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(174,82), (167,81), (173,80)]
    .dw 0x20403020
    .dw 0x005200AE
    .dw 0x005100A7
    .dw 0x005000AD
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(174,82), (173,80), (180,81)]
    .dw 0x20403020
    .dw 0x005200AE
    .dw 0x005000AD
    .dw 0x005100B4
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(174,82), (180,81), (187,82)]
    .dw 0x20403020
    .dw 0x005200AE
    .dw 0x005100B4
    .dw 0x005200BB
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(174,82), (187,82), (187,86)]
    .dw 0x20403020
    .dw 0x005200AE
    .dw 0x005200BB
    .dw 0x005600BB
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(174,82), (187,86), (180,83)]
    .dw 0x20403020
    .dw 0x005200AE
    .dw 0x005600BB
    .dw 0x005300B4
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(174,82), (180,83), (173,83)]
    .dw 0x20403020
    .dw 0x005200AE
    .dw 0x005300B4
    .dw 0x005300AD
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(174,82), (173,83), (168,83)]
    .dw 0x20403020
    .dw 0x005200AE
    .dw 0x005300AD
    .dw 0x005300A8
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(174,82), (168,83), (164,84)]
    .dw 0x20403020
    .dw 0x005200AE
    .dw 0x005300A8
    .dw 0x005400A4
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(174,82), (164,84), (162,82)]
    .dw 0x20403020
    .dw 0x005200AE
    .dw 0x005400A4
    .dw 0x005200A2
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(208,83), (214,84), (213,82)]
    .dw 0x20403020
    .dw 0x005300D0
    .dw 0x005400D6
    .dw 0x005200D5
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(208,83), (213,82), (211,81)]
    .dw 0x20403020
    .dw 0x005300D0
    .dw 0x005200D5
    .dw 0x005100D3
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(208,83), (211,81), (206,81)]
    .dw 0x20403020
    .dw 0x005300D0
    .dw 0x005100D3
    .dw 0x005100CE
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(208,83), (206,81), (201,82)]
    .dw 0x20403020
    .dw 0x005300D0
    .dw 0x005100CE
    .dw 0x005200C9
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(208,83), (201,82), (199,85)]
    .dw 0x20403020
    .dw 0x005300D0
    .dw 0x005200C9
    .dw 0x005500C7
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(208,83), (199,85), (206,84)]
    .dw 0x20403020
    .dw 0x005300D0
    .dw 0x005500C7
    .dw 0x005400CE
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(208,83), (206,84), (210,83)]
    .dw 0x20403020
    .dw 0x005300D0
    .dw 0x005400CE
    .dw 0x005300D2
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(208,83), (210,83), (212,84)]
    .dw 0x20403020
    .dw 0x005300D0
    .dw 0x005300D2
    .dw 0x005400D4
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(208,83), (212,84), (213,86)]
    .dw 0x20403020
    .dw 0x005300D0
    .dw 0x005400D4
    .dw 0x005600D5
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(208,83), (213,86), (214,84)]
    .dw 0x20403020
    .dw 0x005300D0
    .dw 0x005600D5
    .dw 0x005400D6
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(197,111), (196,114), (193,115)]
    .dw 0x207799DD
    .dw 0x006F00C5
    .dw 0x007200C4
    .dw 0x007300C1
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(197,111), (193,115), (182,113)]
    .dw 0x207799DD
    .dw 0x006F00C5
    .dw 0x007300C1
    .dw 0x007100B6
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(197,111), (182,113), (199,113)]
    .dw 0x207799DD
    .dw 0x006F00C5
    .dw 0x007100B6
    .dw 0x007100C7
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(197,111), (199,113), (194,90)]
    .dw 0x207799DD
    .dw 0x006F00C5
    .dw 0x007100C7
    .dw 0x005A00C2
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(197,111), (194,90), (194,95)]
    .dw 0x207799DD
    .dw 0x006F00C5
    .dw 0x005A00C2
    .dw 0x005F00C2
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(197,111), (194,95), (195,99)]
    .dw 0x207799DD
    .dw 0x006F00C5
    .dw 0x005F00C2
    .dw 0x006300C3
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(197,111), (195,99), (196,102)]
    .dw 0x207799DD
    .dw 0x006F00C5
    .dw 0x006300C3
    .dw 0x006600C4
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(197,111), (196,102), (196,106)]
    .dw 0x207799DD
    .dw 0x006F00C5
    .dw 0x006600C4
    .dw 0x006A00C4
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(197,111), (196,106), (197,111)]
    .dw 0x207799DD
    .dw 0x006F00C5
    .dw 0x006A00C4
    .dw 0x006F00C5
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(197,111), (197,111), (195,115)]
    .dw 0x207799DD
    .dw 0x006F00C5
    .dw 0x006F00C5
    .dw 0x007300C3
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(197,111), (195,115), (194,115)]
    .dw 0x207799DD
    .dw 0x006F00C5
    .dw 0x007300C3
    .dw 0x007300C2
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(190,126), (175,124), (176,126)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x007C00AF
    .dw 0x007E00B0
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(190,126), (176,126), (178,128)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x007E00B0
    .dw 0x008000B2
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(190,126), (178,128), (182,130)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x008000B2
    .dw 0x008200B6
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(190,126), (182,130), (186,132)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x008200B6
    .dw 0x008400BA
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(190,126), (186,132), (190,133)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x008400BA
    .dw 0x008500BE
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(190,126), (190,133), (192,132)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x008500BE
    .dw 0x008400C0
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(190,126), (192,132), (195,130)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x008400C0
    .dw 0x008200C3
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(190,126), (195,130), (196,128)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x008200C3
    .dw 0x008000C4
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(190,126), (196,128), (196,126)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x008000C4
    .dw 0x007E00C4
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(190,126), (196,126), (197,124)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x007E00C4
    .dw 0x007C00C5
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(190,126), (197,124), (197,124)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x007C00C5
    .dw 0x007C00C5
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(190,126), (197,124), (197,123)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x007C00C5
    .dw 0x007B00C5
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(190,126), (197,123), (196,122)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x007B00C5
    .dw 0x007A00C4
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(190,126), (196,122), (195,122)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x007A00C4
    .dw 0x007A00C3
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(190,126), (195,122), (192,123)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x007A00C3
    .dw 0x007B00C0
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(190,126), (192,123), (188,122)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x007B00C0
    .dw 0x007A00BC
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(190,126), (188,122), (183,122)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x007A00BC
    .dw 0x007A00B7
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(190,126), (183,122), (180,123)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x007A00B7
    .dw 0x007B00B4
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(190,126), (180,123), (177,123)]
    .dw 0x200000FF
    .dw 0x007E00BE
    .dw 0x007B00B4
    .dw 0x007B00B1
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 19 (rec19, 97 polys) ----
Frame19_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(197,102), (198,67), (205,68)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x004300C6
    .dw 0x004400CD
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(197,102), (205,68), (210,70)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x004400CD
    .dw 0x004600D2
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(197,102), (210,70), (214,72)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x004600D2
    .dw 0x004800D6
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(197,102), (214,72), (215,76)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x004800D6
    .dw 0x004C00D7
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(197,102), (215,76), (214,80)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x004C00D7
    .dw 0x005000D6
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(197,102), (214,80), (212,85)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x005000D6
    .dw 0x005500D4
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(197,102), (212,85), (209,91)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x005500D4
    .dw 0x005B00D1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(197,102), (209,91), (207,97)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x005B00D1
    .dw 0x006100CF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(197,102), (207,97), (205,103)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x006100CF
    .dw 0x006700CD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(197,102), (205,103), (204,110)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x006700CD
    .dw 0x006E00CC
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(197,102), (204,110), (202,117)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x006E00CC
    .dw 0x007500CA
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(197,102), (202,117), (200,123)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x007500CA
    .dw 0x007B00C8
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(197,102), (200,123), (199,128)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x007B00C8
    .dw 0x008000C7
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(197,102), (199,128), (197,133)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x008000C7
    .dw 0x008500C5
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(197,102), (197,133), (195,136)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x008500C5
    .dw 0x008800C3
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(197,102), (195,136), (193,139)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x008800C3
    .dw 0x008B00C1
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(197,102), (193,139), (190,141)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x008B00C1
    .dw 0x008D00BE
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(197,102), (190,141), (186,142)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x008D00BE
    .dw 0x008E00BA
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(197,102), (186,142), (180,142)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x008E00BA
    .dw 0x008E00B4
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(197,102), (180,142), (174,140)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x008E00B4
    .dw 0x008C00AE
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(197,102), (174,140), (169,137)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x008C00AE
    .dw 0x008900A9
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(197,102), (169,137), (164,134)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x008900A9
    .dw 0x008600A4
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(197,102), (164,134), (158,130)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x008600A4
    .dw 0x0082009E
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(197,102), (158,130), (153,124)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x0082009E
    .dw 0x007C0099
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(197,102), (153,124), (149,117)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x007C0099
    .dw 0x00750095
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(197,102), (149,117), (148,109)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x00750095
    .dw 0x006D0094
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(197,102), (148,109), (147,101)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x006D0094
    .dw 0x00650093
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(197,102), (147,101), (148,94)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x00650093
    .dw 0x005E0094
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(197,102), (148,94), (149,88)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x005E0094
    .dw 0x00580095
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(197,102), (149,88), (151,81)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x00580095
    .dw 0x00510097
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(197,102), (151,81), (155,76)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x00510097
    .dw 0x004C009B
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(197,102), (155,76), (161,71)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x004C009B
    .dw 0x004700A1
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(197,102), (161,71), (169,68)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x004700A1
    .dw 0x004400A9
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(197,102), (169,68), (179,66)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x004400A9
    .dw 0x004200B3
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(197,102), (179,66), (188,66)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x004200B3
    .dw 0x004200BC
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(197,102), (188,66), (198,67)]
    .dw 0x2099CCFF
    .dw 0x006600C5
    .dw 0x004200BC
    .dw 0x004300C6
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(177,92), (171,92), (173,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B1
    .dw 0x005C00AB
    .dw 0x005D00AD
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(177,92), (173,93), (175,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B1
    .dw 0x005D00AD
    .dw 0x005D00AF
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(177,92), (175,93), (178,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B1
    .dw 0x005D00AF
    .dw 0x005D00B2
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(177,92), (178,93), (180,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B1
    .dw 0x005D00B2
    .dw 0x005D00B4
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(177,92), (180,93), (182,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B1
    .dw 0x005D00B4
    .dw 0x005D00B6
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(177,92), (182,93), (184,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B1
    .dw 0x005D00B6
    .dw 0x005D00B8
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(177,92), (184,93), (170,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B1
    .dw 0x005D00B8
    .dw 0x005C00AA
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(205,92), (201,92), (203,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00CD
    .dw 0x005C00C9
    .dw 0x005D00CB
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(205,92), (203,93), (205,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00CD
    .dw 0x005D00CB
    .dw 0x005D00CD
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(205,92), (205,93), (207,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00CD
    .dw 0x005D00CD
    .dw 0x005D00CF
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(205,92), (207,93), (209,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00CD
    .dw 0x005D00CF
    .dw 0x005D00D1
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(205,92), (210,93), (210,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00CD
    .dw 0x005D00D2
    .dw 0x005C00D2
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(176,83), (164,84), (169,82)]
    .dw 0x20403020
    .dw 0x005300B0
    .dw 0x005400A4
    .dw 0x005200A9
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(176,83), (169,82), (176,81)]
    .dw 0x20403020
    .dw 0x005300B0
    .dw 0x005200A9
    .dw 0x005100B0
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(176,83), (176,81), (183,82)]
    .dw 0x20403020
    .dw 0x005300B0
    .dw 0x005100B0
    .dw 0x005200B7
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(176,83), (183,82), (190,83)]
    .dw 0x20403020
    .dw 0x005300B0
    .dw 0x005200B7
    .dw 0x005300BE
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(176,83), (190,83), (190,87)]
    .dw 0x20403020
    .dw 0x005300B0
    .dw 0x005300BE
    .dw 0x005700BE
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(176,83), (190,87), (183,84)]
    .dw 0x20403020
    .dw 0x005300B0
    .dw 0x005700BE
    .dw 0x005400B7
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(176,83), (183,84), (176,84)]
    .dw 0x20403020
    .dw 0x005300B0
    .dw 0x005400B7
    .dw 0x005400B0
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(176,83), (176,84), (171,84)]
    .dw 0x20403020
    .dw 0x005300B0
    .dw 0x005400B0
    .dw 0x005400AB
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(176,83), (171,84), (167,86)]
    .dw 0x20403020
    .dw 0x005300B0
    .dw 0x005400AB
    .dw 0x005600A7
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(176,83), (167,86), (164,84)]
    .dw 0x20403020
    .dw 0x005300B0
    .dw 0x005600A7
    .dw 0x005400A4
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(209,84), (215,86), (214,83)]
    .dw 0x20403020
    .dw 0x005400D1
    .dw 0x005600D7
    .dw 0x005300D6
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(209,84), (214,83), (212,82)]
    .dw 0x20403020
    .dw 0x005400D1
    .dw 0x005300D6
    .dw 0x005200D4
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(209,84), (212,82), (208,82)]
    .dw 0x20403020
    .dw 0x005400D1
    .dw 0x005200D4
    .dw 0x005200D0
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(209,84), (208,82), (203,82)]
    .dw 0x20403020
    .dw 0x005400D1
    .dw 0x005200D0
    .dw 0x005200CB
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(209,84), (203,82), (201,86)]
    .dw 0x20403020
    .dw 0x005400D1
    .dw 0x005200CB
    .dw 0x005600C9
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(209,84), (201,86), (207,84)]
    .dw 0x20403020
    .dw 0x005400D1
    .dw 0x005600C9
    .dw 0x005400CF
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(209,84), (211,84), (214,85)]
    .dw 0x20403020
    .dw 0x005400D1
    .dw 0x005400D3
    .dw 0x005500D6
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(209,84), (214,85), (214,87)]
    .dw 0x20403020
    .dw 0x005400D1
    .dw 0x005500D6
    .dw 0x005700D6
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(209,84), (214,87), (215,86)]
    .dw 0x20403020
    .dw 0x005400D1
    .dw 0x005700D6
    .dw 0x005600D7
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(199,110), (198,113), (195,114)]
    .dw 0x207799DD
    .dw 0x006E00C7
    .dw 0x007100C6
    .dw 0x007200C3
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(199,110), (195,114), (184,112)]
    .dw 0x207799DD
    .dw 0x006E00C7
    .dw 0x007200C3
    .dw 0x007000B8
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(199,110), (184,112), (201,113)]
    .dw 0x207799DD
    .dw 0x006E00C7
    .dw 0x007000B8
    .dw 0x007100C9
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(199,110), (201,113), (196,91)]
    .dw 0x207799DD
    .dw 0x006E00C7
    .dw 0x007100C9
    .dw 0x005B00C4
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(199,110), (196,91), (196,95)]
    .dw 0x207799DD
    .dw 0x006E00C7
    .dw 0x005B00C4
    .dw 0x005F00C4
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(199,110), (196,95), (197,98)]
    .dw 0x207799DD
    .dw 0x006E00C7
    .dw 0x005F00C4
    .dw 0x006200C5
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(199,110), (197,98), (198,102)]
    .dw 0x207799DD
    .dw 0x006E00C7
    .dw 0x006200C5
    .dw 0x006600C6
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(199,110), (198,102), (198,106)]
    .dw 0x207799DD
    .dw 0x006E00C7
    .dw 0x006600C6
    .dw 0x006A00C6
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(199,110), (198,106), (199,110)]
    .dw 0x207799DD
    .dw 0x006E00C7
    .dw 0x006A00C6
    .dw 0x006E00C7
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(199,110), (199,110), (197,114)]
    .dw 0x207799DD
    .dw 0x006E00C7
    .dw 0x006E00C7
    .dw 0x007200C5
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(199,110), (197,114), (196,114)]
    .dw 0x207799DD
    .dw 0x006E00C7
    .dw 0x007200C5
    .dw 0x007200C4
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(192,125), (176,123), (178,124)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x007B00B0
    .dw 0x007C00B2
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(192,125), (178,124), (180,126)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x007C00B2
    .dw 0x007E00B4
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(192,125), (180,126), (183,128)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x007E00B4
    .dw 0x008000B7
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(192,125), (183,128), (187,130)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x008000B7
    .dw 0x008200BB
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(192,125), (187,130), (191,130)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x008200BB
    .dw 0x008200BF
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(192,125), (191,130), (194,130)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x008200BF
    .dw 0x008200C2
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(192,125), (194,130), (197,128)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x008200C2
    .dw 0x008000C5
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(192,125), (197,128), (198,126)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x008000C5
    .dw 0x007E00C6
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(192,125), (198,126), (199,124)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x007E00C6
    .dw 0x007C00C7
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(192,125), (199,124), (200,123)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x007C00C7
    .dw 0x007B00C8
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(192,125), (200,123), (200,122)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x007B00C8
    .dw 0x007A00C8
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(192,125), (200,122), (199,122)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x007A00C8
    .dw 0x007A00C7
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(192,125), (199,122), (198,121)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x007A00C7
    .dw 0x007900C6
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(192,125), (198,121), (196,121)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x007900C6
    .dw 0x007900C4
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(192,125), (196,121), (193,122)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x007900C4
    .dw 0x007A00C1
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(192,125), (193,122), (189,121)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x007A00C1
    .dw 0x007900BD
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(192,125), (189,121), (184,122)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x007900BD
    .dw 0x007A00B8
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(192,125), (184,122), (181,122)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x007A00B8
    .dw 0x007A00B5
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(192,125), (181,122), (178,122)]
    .dw 0x200000FF
    .dw 0x007D00C0
    .dw 0x007A00B5
    .dw 0x007A00B2
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 20 (rec20, 93 polys) ----
Frame20_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(198,102), (199,68), (206,68)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x004400C7
    .dw 0x004400CE
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(198,102), (206,68), (211,70)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x004400CE
    .dw 0x004600D3
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(198,102), (211,70), (214,72)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x004600D3
    .dw 0x004800D6
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(198,102), (214,72), (215,76)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x004800D6
    .dw 0x004C00D7
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(198,102), (215,76), (214,80)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x004C00D7
    .dw 0x005000D6
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(198,102), (214,80), (212,85)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x005000D6
    .dw 0x005500D4
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(198,102), (212,85), (209,91)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x005500D4
    .dw 0x005B00D1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(198,102), (209,91), (207,97)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x005B00D1
    .dw 0x006100CF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(198,102), (207,97), (206,103)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x006100CF
    .dw 0x006700CE
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(198,102), (206,103), (204,110)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x006700CE
    .dw 0x006E00CC
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(198,102), (204,110), (202,117)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x006E00CC
    .dw 0x007500CA
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(198,102), (202,117), (201,123)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x007500CA
    .dw 0x007B00C9
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(198,102), (201,123), (200,128)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x007B00C9
    .dw 0x008000C8
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(198,102), (200,128), (198,133)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x008000C8
    .dw 0x008500C6
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(198,102), (198,133), (197,136)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x008500C6
    .dw 0x008800C5
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(198,102), (197,136), (195,139)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x008800C5
    .dw 0x008B00C3
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(198,102), (195,139), (192,142)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x008B00C3
    .dw 0x008E00C0
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(198,102), (192,142), (188,143)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x008E00C0
    .dw 0x008F00BC
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(198,102), (188,143), (182,143)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x008F00BC
    .dw 0x008F00B6
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(198,102), (182,143), (176,141)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x008F00B6
    .dw 0x008D00B0
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(198,102), (176,141), (171,138)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x008D00B0
    .dw 0x008A00AB
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(198,102), (171,138), (165,135)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x008A00AB
    .dw 0x008700A5
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(198,102), (165,135), (159,130)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x008700A5
    .dw 0x0082009F
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(198,102), (159,130), (154,125)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x0082009F
    .dw 0x007D009A
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(198,102), (154,125), (150,118)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x007D009A
    .dw 0x00760096
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(198,102), (150,118), (148,109)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x00760096
    .dw 0x006D0094
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(198,102), (148,109), (148,102)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x006D0094
    .dw 0x00660094
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(198,102), (148,102), (149,95)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x00660094
    .dw 0x005F0095
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(198,102), (149,95), (150,88)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x005F0095
    .dw 0x00580096
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(198,102), (150,88), (152,82)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x00580096
    .dw 0x00520098
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(198,102), (152,82), (156,76)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x00520098
    .dw 0x004C009C
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(198,102), (156,76), (162,72)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x004C009C
    .dw 0x004800A2
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(198,102), (162,72), (170,69)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x004800A2
    .dw 0x004500AA
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(198,102), (170,69), (180,67)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x004500AA
    .dw 0x004300B4
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(198,102), (180,67), (189,67)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x004300B4
    .dw 0x004300BD
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(198,102), (189,67), (199,68)]
    .dw 0x2099CCFF
    .dw 0x006600C6
    .dw 0x004300BD
    .dw 0x004400C7
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(178,92), (170,91), (172,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B2
    .dw 0x005B00AA
    .dw 0x005C00AC
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(178,92), (173,92), (176,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B2
    .dw 0x005C00AD
    .dw 0x005D00B0
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(178,92), (176,93), (178,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B2
    .dw 0x005D00B0
    .dw 0x005D00B2
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(178,92), (178,93), (181,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B2
    .dw 0x005D00B2
    .dw 0x005C00B5
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(178,92), (185,92), (170,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00B2
    .dw 0x005C00B9
    .dw 0x005B00AA
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(205,91), (202,91), (204,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CD
    .dw 0x005B00CA
    .dw 0x005C00CC
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(205,91), (204,92), (206,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CD
    .dw 0x005C00CC
    .dw 0x005C00CE
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(205,91), (206,92), (208,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CD
    .dw 0x005C00CE
    .dw 0x005C00D0
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(205,91), (208,92), (210,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CD
    .dw 0x005C00D0
    .dw 0x005C00D2
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(205,91), (210,92), (211,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00CD
    .dw 0x005C00D2
    .dw 0x005B00D3
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(177,83), (165,84), (169,82)]
    .dw 0x20403020
    .dw 0x005300B1
    .dw 0x005400A5
    .dw 0x005200A9
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(177,83), (169,82), (176,81)]
    .dw 0x20403020
    .dw 0x005300B1
    .dw 0x005200A9
    .dw 0x005100B0
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(177,83), (176,81), (183,81)]
    .dw 0x20403020
    .dw 0x005300B1
    .dw 0x005100B0
    .dw 0x005100B7
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(177,83), (183,81), (190,82)]
    .dw 0x20403020
    .dw 0x005300B1
    .dw 0x005100B7
    .dw 0x005200BE
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(177,83), (190,82), (191,86)]
    .dw 0x20403020
    .dw 0x005300B1
    .dw 0x005200BE
    .dw 0x005600BF
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(177,83), (191,86), (183,83)]
    .dw 0x20403020
    .dw 0x005300B1
    .dw 0x005600BF
    .dw 0x005300B7
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(177,83), (171,84), (167,85)]
    .dw 0x20403020
    .dw 0x005300B1
    .dw 0x005400AB
    .dw 0x005500A7
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(177,83), (167,85), (165,84)]
    .dw 0x20403020
    .dw 0x005300B1
    .dw 0x005500A7
    .dw 0x005400A5
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(211,83), (216,84), (216,82)]
    .dw 0x20403020
    .dw 0x005300D3
    .dw 0x005400D8
    .dw 0x005200D8
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(211,83), (216,82), (214,81)]
    .dw 0x20403020
    .dw 0x005300D3
    .dw 0x005200D8
    .dw 0x005100D6
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(211,83), (214,81), (210,81)]
    .dw 0x20403020
    .dw 0x005300D3
    .dw 0x005100D6
    .dw 0x005100D2
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(211,83), (210,81), (204,82)]
    .dw 0x20403020
    .dw 0x005300D3
    .dw 0x005100D2
    .dw 0x005200CC
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(211,83), (204,82), (203,85)]
    .dw 0x20403020
    .dw 0x005300D3
    .dw 0x005200CC
    .dw 0x005500CB
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(211,83), (203,85), (209,83)]
    .dw 0x20403020
    .dw 0x005300D3
    .dw 0x005500CB
    .dw 0x005300D1
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(211,83), (213,83), (215,84)]
    .dw 0x20403020
    .dw 0x005300D3
    .dw 0x005300D5
    .dw 0x005400D7
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(211,83), (215,84), (215,86)]
    .dw 0x20403020
    .dw 0x005300D3
    .dw 0x005400D7
    .dw 0x005600D7
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(211,83), (215,86), (216,84)]
    .dw 0x20403020
    .dw 0x005300D3
    .dw 0x005600D7
    .dw 0x005400D8
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(200,110), (200,113), (196,115)]
    .dw 0x207799DD
    .dw 0x006E00C8
    .dw 0x007100C8
    .dw 0x007300C4
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(200,110), (196,115), (186,112)]
    .dw 0x207799DD
    .dw 0x006E00C8
    .dw 0x007300C4
    .dw 0x007000BA
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(200,110), (186,112), (202,113)]
    .dw 0x207799DD
    .dw 0x006E00C8
    .dw 0x007000BA
    .dw 0x007100CA
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(200,110), (202,113), (197,91)]
    .dw 0x207799DD
    .dw 0x006E00C8
    .dw 0x007100CA
    .dw 0x005B00C5
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(200,110), (197,91), (198,95)]
    .dw 0x207799DD
    .dw 0x006E00C8
    .dw 0x005B00C5
    .dw 0x005F00C6
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(200,110), (198,95), (198,99)]
    .dw 0x207799DD
    .dw 0x006E00C8
    .dw 0x005F00C6
    .dw 0x006300C6
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(200,110), (198,99), (199,102)]
    .dw 0x207799DD
    .dw 0x006E00C8
    .dw 0x006300C6
    .dw 0x006600C7
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(200,110), (199,102), (200,106)]
    .dw 0x207799DD
    .dw 0x006E00C8
    .dw 0x006600C7
    .dw 0x006A00C8
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(200,110), (200,106), (200,110)]
    .dw 0x207799DD
    .dw 0x006E00C8
    .dw 0x006A00C8
    .dw 0x006E00C8
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(200,110), (200,110), (199,114)]
    .dw 0x207799DD
    .dw 0x006E00C8
    .dw 0x006E00C8
    .dw 0x007200C7
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(200,110), (199,114), (198,115)]
    .dw 0x207799DD
    .dw 0x006E00C8
    .dw 0x007200C7
    .dw 0x007300C6
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(193,124), (177,122), (179,124)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x007A00B1
    .dw 0x007C00B3
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(193,124), (179,124), (182,126)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x007C00B3
    .dw 0x007E00B6
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(193,124), (182,126), (185,128)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x007E00B6
    .dw 0x008000B9
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(193,124), (185,128), (189,130)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x008000B9
    .dw 0x008200BD
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(193,124), (189,130), (193,130)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x008200BD
    .dw 0x008200C1
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(193,124), (193,130), (196,130)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x008200C1
    .dw 0x008200C4
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(193,124), (196,130), (198,128)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x008200C4
    .dw 0x008000C6
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(193,124), (198,128), (200,126)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x008000C6
    .dw 0x007E00C8
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(193,124), (200,126), (201,125)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x007E00C8
    .dw 0x007D00C9
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(193,124), (201,125), (201,123)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x007D00C9
    .dw 0x007B00C9
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(193,124), (201,123), (201,122)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x007B00C9
    .dw 0x007A00C9
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(193,124), (201,122), (201,122)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x007A00C9
    .dw 0x007A00C9
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(193,124), (201,122), (200,121)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x007A00C9
    .dw 0x007900C8
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(193,124), (200,121), (198,121)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x007900C8
    .dw 0x007900C6
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(193,124), (198,121), (195,122)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x007900C6
    .dw 0x007A00C3
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(193,124), (195,122), (191,121)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x007A00C3
    .dw 0x007900BF
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(193,124), (191,121), (186,121)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x007900BF
    .dw 0x007900BA
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(193,124), (186,121), (182,122)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x007900BA
    .dw 0x007A00B6
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(193,124), (182,122), (179,122)]
    .dw 0x200000FF
    .dw 0x007C00C1
    .dw 0x007A00B6
    .dw 0x007A00B3
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 21 (rec21, 94 polys) ----
Frame21_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(200,101), (200,67), (207,68)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x004300C8
    .dw 0x004400CF
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(200,101), (207,68), (212,69)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x004400CF
    .dw 0x004500D4
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(200,101), (212,69), (215,72)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x004500D4
    .dw 0x004800D7
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(200,101), (215,72), (216,75)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x004800D7
    .dw 0x004B00D8
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(200,101), (216,75), (215,80)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x004B00D8
    .dw 0x005000D7
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(200,101), (215,80), (213,85)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x005000D7
    .dw 0x005500D5
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(200,101), (213,85), (209,91)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x005500D5
    .dw 0x005B00D1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(200,101), (209,91), (206,97)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x005B00D1
    .dw 0x006100CE
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(200,101), (206,97), (205,103)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x006100CE
    .dw 0x006700CD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(200,101), (205,103), (204,109)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x006700CD
    .dw 0x006D00CC
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(200,101), (204,109), (202,117)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x006D00CC
    .dw 0x007500CA
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(200,101), (202,117), (201,123)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x007500CA
    .dw 0x007B00C9
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(200,101), (201,123), (200,128)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x007B00C9
    .dw 0x008000C8
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(200,101), (200,128), (198,133)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x008000C8
    .dw 0x008500C6
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(200,101), (198,133), (197,136)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x008500C6
    .dw 0x008800C5
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(200,101), (197,136), (196,139)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x008800C5
    .dw 0x008B00C4
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(200,101), (196,139), (193,142)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x008B00C4
    .dw 0x008E00C1
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(200,101), (193,142), (188,143)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x008E00C1
    .dw 0x008F00BC
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(200,101), (188,143), (182,143)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x008F00BC
    .dw 0x008F00B6
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(200,101), (182,143), (176,141)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x008F00B6
    .dw 0x008D00B0
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(200,101), (176,141), (171,138)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x008D00B0
    .dw 0x008A00AB
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(200,101), (171,138), (165,135)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x008A00AB
    .dw 0x008700A5
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(200,101), (165,135), (159,130)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x008700A5
    .dw 0x0082009F
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(200,101), (159,130), (154,124)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x0082009F
    .dw 0x007C009A
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(200,101), (154,124), (150,117)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x007C009A
    .dw 0x00750096
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(200,101), (150,117), (148,109)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x00750096
    .dw 0x006D0094
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(200,101), (148,109), (148,101)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x006D0094
    .dw 0x00650094
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(200,101), (148,101), (148,94)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x00650094
    .dw 0x005E0094
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(200,101), (148,94), (149,87)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x005E0094
    .dw 0x00570095
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(200,101), (149,87), (152,80)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x00570095
    .dw 0x00500098
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(200,101), (152,80), (156,75)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x00500098
    .dw 0x004B009C
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(200,101), (156,75), (162,70)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x004B009C
    .dw 0x004600A2
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(200,101), (162,70), (170,67)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x004600A2
    .dw 0x004300AA
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(200,101), (170,67), (181,66)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x004300AA
    .dw 0x004200B5
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(200,101), (181,66), (190,66)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x004200B5
    .dw 0x004200BE
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(200,101), (190,66), (200,67)]
    .dw 0x2099CCFF
    .dw 0x006500C8
    .dw 0x004200BE
    .dw 0x004300C8
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(178,91), (170,90), (172,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00B2
    .dw 0x005A00AA
    .dw 0x005B00AC
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(178,91), (174,91), (176,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00B2
    .dw 0x005B00AE
    .dw 0x005C00B0
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(178,91), (176,92), (179,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00B2
    .dw 0x005C00B0
    .dw 0x005C00B3
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(178,91), (179,92), (181,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00B2
    .dw 0x005C00B3
    .dw 0x005C00B5
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(178,91), (181,92), (183,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00B2
    .dw 0x005C00B5
    .dw 0x005B00B7
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(178,91), (186,91), (170,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00B2
    .dw 0x005B00BA
    .dw 0x005A00AA
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(206,90), (202,90), (203,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00CE
    .dw 0x005A00CA
    .dw 0x005B00CB
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(206,90), (203,91), (205,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00CE
    .dw 0x005B00CB
    .dw 0x005B00CD
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(206,90), (205,91), (207,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00CE
    .dw 0x005B00CD
    .dw 0x005B00CF
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(206,90), (209,92), (210,91)]
    .dw 0x20FFFFFF
    .dw 0x005A00CE
    .dw 0x005C00D1
    .dw 0x005B00D2
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(206,90), (211,91), (211,90)]
    .dw 0x20FFFFFF
    .dw 0x005A00CE
    .dw 0x005B00D3
    .dw 0x005A00D3
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(177,81), (165,82), (170,80)]
    .dw 0x20403020
    .dw 0x005100B1
    .dw 0x005200A5
    .dw 0x005000AA
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(177,81), (170,80), (176,79)]
    .dw 0x20403020
    .dw 0x005100B1
    .dw 0x005000AA
    .dw 0x004F00B0
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(177,81), (176,79), (184,80)]
    .dw 0x20403020
    .dw 0x005100B1
    .dw 0x004F00B0
    .dw 0x005000B8
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(177,81), (184,80), (191,81)]
    .dw 0x20403020
    .dw 0x005100B1
    .dw 0x005000B8
    .dw 0x005100BF
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(177,81), (191,81), (192,85)]
    .dw 0x20403020
    .dw 0x005100B1
    .dw 0x005100BF
    .dw 0x005500C0
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(177,81), (192,85), (184,82)]
    .dw 0x20403020
    .dw 0x005100B1
    .dw 0x005500C0
    .dw 0x005200B8
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(177,81), (172,82), (167,84)]
    .dw 0x20403020
    .dw 0x005100B1
    .dw 0x005200AC
    .dw 0x005400A7
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(177,81), (167,84), (165,82)]
    .dw 0x20403020
    .dw 0x005100B1
    .dw 0x005400A7
    .dw 0x005200A5
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(213,81), (217,83), (218,81)]
    .dw 0x20403020
    .dw 0x005100D5
    .dw 0x005300D9
    .dw 0x005100DA
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(213,81), (218,81), (216,79)]
    .dw 0x20403020
    .dw 0x005100D5
    .dw 0x005100DA
    .dw 0x004F00D8
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(213,81), (216,79), (213,80)]
    .dw 0x20403020
    .dw 0x005100D5
    .dw 0x004F00D8
    .dw 0x005000D5
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(213,81), (213,80), (208,80)]
    .dw 0x20403020
    .dw 0x005100D5
    .dw 0x005000D5
    .dw 0x005000D0
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(213,81), (208,80), (205,84)]
    .dw 0x20403020
    .dw 0x005100D5
    .dw 0x005000D0
    .dw 0x005400CD
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(213,81), (205,84), (212,82)]
    .dw 0x20403020
    .dw 0x005100D5
    .dw 0x005400CD
    .dw 0x005200D4
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(213,81), (212,82), (215,82)]
    .dw 0x20403020
    .dw 0x005100D5
    .dw 0x005200D4
    .dw 0x005200D7
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(213,81), (217,83), (216,84)]
    .dw 0x20403020
    .dw 0x005100D5
    .dw 0x005300D9
    .dw 0x005400D8
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(213,81), (216,84), (217,83)]
    .dw 0x20403020
    .dw 0x005100D5
    .dw 0x005400D8
    .dw 0x005300D9
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(202,110), (201,113), (197,114)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x007100C9
    .dw 0x007200C5
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(202,110), (197,114), (187,112)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x007200C5
    .dw 0x007000BB
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(202,110), (187,112), (203,113)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x007000BB
    .dw 0x007100CB
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(202,110), (203,113), (198,90)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x007100CB
    .dw 0x005A00C6
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(202,110), (198,90), (199,95)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x005A00C6
    .dw 0x005F00C7
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(202,110), (199,95), (200,98)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x005F00C7
    .dw 0x006200C8
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(202,110), (200,98), (200,102)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x006200C8
    .dw 0x006600C8
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(202,110), (200,102), (201,105)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x006600C8
    .dw 0x006900C9
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(202,110), (201,105), (202,110)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x006900C9
    .dw 0x006E00CA
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(202,110), (202,110), (200,114)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x006E00CA
    .dw 0x007200C8
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(202,110), (200,114), (199,114)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x007200C8
    .dw 0x007200C7
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(194,122), (179,122), (180,124)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x007A00B3
    .dw 0x007C00B4
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(194,122), (180,124), (183,127)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x007C00B4
    .dw 0x007F00B7
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(194,122), (183,127), (186,129)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x007F00B7
    .dw 0x008100BA
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(194,122), (186,129), (190,131)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x008100BA
    .dw 0x008300BE
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(194,122), (190,131), (194,131)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x008300BE
    .dw 0x008300C2
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(194,122), (194,131), (197,131)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x008300C2
    .dw 0x008300C5
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(194,122), (197,131), (199,129)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x008300C5
    .dw 0x008100C7
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(194,122), (199,129), (201,127)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x008100C7
    .dw 0x007F00C9
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(194,122), (201,127), (201,125)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x007F00C9
    .dw 0x007D00C9
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(194,122), (201,125), (202,123)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x007D00C9
    .dw 0x007B00CA
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(194,122), (202,123), (202,122)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x007B00CA
    .dw 0x007A00CA
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(194,122), (202,122), (202,121)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x007A00CA
    .dw 0x007900CA
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(194,122), (202,121), (201,120)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x007900CA
    .dw 0x007800C9
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(194,122), (201,120), (199,119)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x007800C9
    .dw 0x007700C7
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(194,122), (199,119), (196,119)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x007700C7
    .dw 0x007700C4
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(194,122), (196,119), (192,119)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x007700C4
    .dw 0x007700C0
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(194,122), (192,119), (187,120)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x007700C0
    .dw 0x007800BB
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(194,122), (187,120), (184,120)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x007800BB
    .dw 0x007800B8
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(194,122), (184,120), (181,121)]
    .dw 0x200000FF
    .dw 0x007A00C2
    .dw 0x007800B8
    .dw 0x007900B5
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 22 (rec22, 99 polys) ----
Frame22_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(201,102), (201,65), (208,66)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x004100C9
    .dw 0x004200D0
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(201,102), (208,66), (213,68)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x004200D0
    .dw 0x004400D5
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(201,102), (213,68), (216,71)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x004400D5
    .dw 0x004700D8
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(201,102), (216,71), (216,74)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x004700D8
    .dw 0x004A00D8
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(201,102), (216,74), (215,79)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x004A00D8
    .dw 0x004F00D7
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(201,102), (215,79), (213,84)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x004F00D7
    .dw 0x005400D5
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(201,102), (213,84), (209,91)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x005400D5
    .dw 0x005B00D1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(201,102), (209,91), (206,97)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x005B00D1
    .dw 0x006100CE
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(201,102), (206,97), (205,103)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x006100CE
    .dw 0x006700CD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(201,102), (205,103), (203,110)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x006700CD
    .dw 0x006E00CB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(201,102), (203,110), (201,117)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x006E00CB
    .dw 0x007500C9
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(201,102), (201,117), (200,124)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x007500C9
    .dw 0x007C00C8
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(201,102), (200,124), (199,130)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x007C00C8
    .dw 0x008200C7
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(201,102), (199,130), (198,135)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x008200C7
    .dw 0x008700C6
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(201,102), (198,135), (197,138)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x008700C6
    .dw 0x008A00C5
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(201,102), (197,138), (196,142)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x008A00C5
    .dw 0x008E00C4
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(201,102), (196,142), (193,145)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x008E00C4
    .dw 0x009100C1
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(201,102), (193,145), (189,146)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x009100C1
    .dw 0x009200BD
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(201,102), (189,146), (182,146)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x009200BD
    .dw 0x009200B6
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(201,102), (182,146), (176,144)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x009200B6
    .dw 0x009000B0
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(201,102), (176,144), (171,141)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x009000B0
    .dw 0x008D00AB
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(201,102), (171,141), (166,137)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x008D00AB
    .dw 0x008900A6
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(201,102), (166,137), (159,132)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x008900A6
    .dw 0x0084009F
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(201,102), (159,132), (154,126)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x0084009F
    .dw 0x007E009A
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(201,102), (154,126), (150,119)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x007E009A
    .dw 0x00770096
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(201,102), (150,119), (147,110)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x00770096
    .dw 0x006E0093
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(201,102), (147,110), (147,102)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x006E0093
    .dw 0x00660093
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(201,102), (147,102), (148,95)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x00660093
    .dw 0x005F0094
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(201,102), (148,95), (149,88)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x005F0094
    .dw 0x00580095
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(201,102), (149,88), (151,81)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x00580095
    .dw 0x00510097
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(201,102), (151,81), (156,75)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x00510097
    .dw 0x004B009C
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(201,102), (156,75), (162,70)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x004B009C
    .dw 0x004600A2
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(201,102), (162,70), (170,66)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x004600A2
    .dw 0x004200AA
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(201,102), (170,66), (181,65)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x004200AA
    .dw 0x004100B5
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(201,102), (181,65), (191,65)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x004100B5
    .dw 0x004100BF
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(201,102), (191,65), (201,65)]
    .dw 0x2099CCFF
    .dw 0x006600C9
    .dw 0x004100BF
    .dw 0x004100C9
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(179,91), (171,90), (173,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00B3
    .dw 0x005A00AB
    .dw 0x005B00AD
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(179,91), (174,91), (177,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00B3
    .dw 0x005B00AE
    .dw 0x005C00B1
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(179,91), (177,92), (180,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00B3
    .dw 0x005C00B1
    .dw 0x005C00B4
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(179,91), (180,92), (182,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00B3
    .dw 0x005C00B4
    .dw 0x005C00B6
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(179,91), (182,92), (184,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00B3
    .dw 0x005C00B6
    .dw 0x005C00B8
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(179,91), (184,92), (186,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00B3
    .dw 0x005C00B8
    .dw 0x005B00BA
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(179,91), (187,91), (171,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00B3
    .dw 0x005B00BB
    .dw 0x005A00AB
    ; eyeR[0] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (202,90), (202,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005A00CA
    .dw 0x005B00CA
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (203,91), (205,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005B00CB
    .dw 0x005C00CD
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (205,92), (208,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005C00CD
    .dw 0x005C00D0
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (208,92), (210,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005C00D0
    .dw 0x005C00D2
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (210,92), (211,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005C00D2
    .dw 0x005B00D3
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (212,91), (212,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005B00D4
    .dw 0x005A00D4
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (212,90), (202,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005A00D4
    .dw 0x005A00CA
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(178,80), (165,82), (171,79)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x005200A5
    .dw 0x004F00AB
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(178,80), (171,79), (177,78)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x004F00AB
    .dw 0x004E00B1
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(178,80), (177,78), (185,79)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x004E00B1
    .dw 0x004F00B9
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(178,80), (185,79), (192,80)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x004F00B9
    .dw 0x005000C0
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(178,80), (192,80), (193,84)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x005000C0
    .dw 0x005400C1
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(178,80), (193,84), (185,81)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x005400C1
    .dw 0x005100B9
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(178,80), (185,81), (178,81)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x005100B9
    .dw 0x005100B2
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(178,80), (178,81), (173,82)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x005100B2
    .dw 0x005200AD
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(178,80), (173,82), (168,83)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x005200AD
    .dw 0x005300A8
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(178,80), (168,83), (165,82)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x005300A8
    .dw 0x005200A5
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(214,81), (217,83), (218,80)]
    .dw 0x20403020
    .dw 0x005100D6
    .dw 0x005300D9
    .dw 0x005000DA
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(214,81), (218,80), (217,79)]
    .dw 0x20403020
    .dw 0x005100D6
    .dw 0x005000DA
    .dw 0x004F00D9
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(214,81), (217,79), (213,79)]
    .dw 0x20403020
    .dw 0x005100D6
    .dw 0x004F00D9
    .dw 0x004F00D5
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(214,81), (213,79), (208,79)]
    .dw 0x20403020
    .dw 0x005100D6
    .dw 0x004F00D5
    .dw 0x004F00D0
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(214,81), (208,79), (206,83)]
    .dw 0x20403020
    .dw 0x005100D6
    .dw 0x004F00D0
    .dw 0x005300CE
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(214,81), (206,83), (212,81)]
    .dw 0x20403020
    .dw 0x005100D6
    .dw 0x005300CE
    .dw 0x005100D4
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(214,81), (216,81), (217,83)]
    .dw 0x20403020
    .dw 0x005100D6
    .dw 0x005100D8
    .dw 0x005300D9
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(214,81), (217,83), (217,84)]
    .dw 0x20403020
    .dw 0x005100D6
    .dw 0x005300D9
    .dw 0x005400D9
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(214,81), (217,84), (217,83)]
    .dw 0x20403020
    .dw 0x005100D6
    .dw 0x005400D9
    .dw 0x005300D9
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(203,111), (203,114), (199,116)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x007200CB
    .dw 0x007400C7
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(203,111), (199,116), (188,114)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x007400C7
    .dw 0x007200BC
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(203,111), (188,114), (204,114)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x007200BC
    .dw 0x007200CC
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(203,111), (204,114), (199,90)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x007200CC
    .dw 0x005A00C7
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(203,111), (199,90), (200,95)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x005A00C7
    .dw 0x005F00C8
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(203,111), (200,95), (201,99)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x005F00C8
    .dw 0x006300C9
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(203,111), (201,99), (202,102)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x006300C9
    .dw 0x006600CA
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(203,111), (202,102), (203,106)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x006600CA
    .dw 0x006A00CB
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(203,111), (203,106), (203,111)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x006A00CB
    .dw 0x006F00CB
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(203,111), (203,111), (201,115)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x006F00CB
    .dw 0x007300C9
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(203,111), (201,115), (200,115)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x007300C9
    .dw 0x007300C8
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(196,128), (181,127), (183,128)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007F00B5
    .dw 0x008000B7
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(196,128), (183,128), (185,130)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008000B7
    .dw 0x008200B9
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(196,128), (185,130), (188,132)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008200B9
    .dw 0x008400BC
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(196,128), (188,132), (192,134)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008400BC
    .dw 0x008600C0
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(196,128), (192,134), (196,134)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008600C0
    .dw 0x008600C4
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(196,128), (196,134), (198,133)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008600C4
    .dw 0x008500C6
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(196,128), (198,133), (200,132)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008500C6
    .dw 0x008400C8
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(196,128), (200,132), (201,130)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008400C8
    .dw 0x008200C9
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(196,128), (201,130), (201,128)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008200C9
    .dw 0x008000C9
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(196,128), (201,128), (201,127)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008000C9
    .dw 0x007F00C9
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(196,128), (201,127), (202,126)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007F00C9
    .dw 0x007E00CA
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(196,128), (202,126), (202,125)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007E00CA
    .dw 0x007D00CA
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(196,128), (202,125), (202,124)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007D00CA
    .dw 0x007C00CA
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(196,128), (202,124), (200,123)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007C00CA
    .dw 0x007B00C8
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(196,128), (200,123), (198,124)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007B00C8
    .dw 0x007C00C6
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(196,128), (198,124), (194,123)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007C00C6
    .dw 0x007B00C2
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(196,128), (194,123), (190,124)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007B00C2
    .dw 0x007C00BE
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(196,128), (190,124), (186,125)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007C00BE
    .dw 0x007D00BA
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(196,128), (186,125), (183,126)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007D00BA
    .dw 0x007E00B7
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 23 (rec23, 98 polys) ----
Frame23_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(201,104), (202,65), (209,66)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x004100CA
    .dw 0x004200D1
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(201,104), (209,66), (214,67)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x004200D1
    .dw 0x004300D6
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(201,104), (214,67), (217,69)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x004300D6
    .dw 0x004500D9
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(201,104), (217,69), (217,73)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x004500D9
    .dw 0x004900D9
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(201,104), (217,73), (216,78)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x004900D9
    .dw 0x004E00D8
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(201,104), (216,78), (213,83)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x004E00D8
    .dw 0x005300D5
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(201,104), (213,83), (210,90)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x005300D5
    .dw 0x005A00D2
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(201,104), (210,90), (207,96)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x005A00D2
    .dw 0x006000CF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(201,104), (207,96), (205,103)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x006000CF
    .dw 0x006700CD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(201,104), (205,103), (204,110)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x006700CD
    .dw 0x006E00CC
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(201,104), (204,110), (201,118)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x006E00CC
    .dw 0x007600C9
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(201,104), (201,118), (200,125)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x007600C9
    .dw 0x007D00C8
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(201,104), (200,125), (199,131)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x007D00C8
    .dw 0x008300C7
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(201,104), (199,131), (197,136)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x008300C7
    .dw 0x008800C5
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(201,104), (197,136), (196,140)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x008800C5
    .dw 0x008C00C4
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(201,104), (196,140), (194,144)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x008C00C4
    .dw 0x009000C2
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(201,104), (194,144), (192,147)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x009000C2
    .dw 0x009300C0
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(201,104), (192,147), (187,149)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x009300C0
    .dw 0x009500BB
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(201,104), (187,149), (181,149)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x009500BB
    .dw 0x009500B5
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(201,104), (181,149), (175,146)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x009500B5
    .dw 0x009200AF
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(201,104), (175,146), (170,143)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x009200AF
    .dw 0x008F00AA
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(201,104), (170,143), (164,140)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x008F00AA
    .dw 0x008C00A4
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(201,104), (164,140), (158,134)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x008C00A4
    .dw 0x0086009E
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(201,104), (158,134), (153,128)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x0086009E
    .dw 0x00800099
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(201,104), (153,128), (148,120)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x00800099
    .dw 0x00780094
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(201,104), (148,120), (146,111)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x00780094
    .dw 0x006F0092
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(201,104), (146,111), (145,102)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x006F0092
    .dw 0x00660091
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(201,104), (145,102), (146,94)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x00660091
    .dw 0x005E0092
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(201,104), (146,94), (147,87)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x005E0092
    .dw 0x00570093
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(201,104), (147,87), (151,80)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x00570093
    .dw 0x00500097
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(201,104), (151,80), (155,74)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x00500097
    .dw 0x004A009B
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(201,104), (155,74), (162,69)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x004A009B
    .dw 0x004500A2
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(201,104), (162,69), (171,65)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x004500A2
    .dw 0x004100AB
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(201,104), (171,65), (181,64)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x004100AB
    .dw 0x004000B5
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(201,104), (181,64), (192,64)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x004000B5
    .dw 0x004000C0
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(201,104), (192,64), (202,65)]
    .dw 0x2099CCFF
    .dw 0x006800C9
    .dw 0x004000C0
    .dw 0x004100CA
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(179,92), (171,90), (173,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00B3
    .dw 0x005A00AB
    .dw 0x005B00AD
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(179,92), (173,91), (175,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B3
    .dw 0x005B00AD
    .dw 0x005C00AF
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(179,92), (175,92), (177,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B3
    .dw 0x005C00AF
    .dw 0x005D00B1
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(179,92), (177,93), (180,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B3
    .dw 0x005D00B1
    .dw 0x005D00B4
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(179,92), (180,93), (182,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B3
    .dw 0x005D00B4
    .dw 0x005D00B6
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(179,92), (182,93), (185,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B3
    .dw 0x005D00B6
    .dw 0x005C00B9
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(179,92), (188,92), (171,90)]
    .dw 0x20FFFFFF
    .dw 0x005C00B3
    .dw 0x005C00BC
    .dw 0x005A00AB
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (203,91), (204,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005B00CB
    .dw 0x005C00CC
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (204,92), (206,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005C00CC
    .dw 0x005C00CE
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (206,92), (208,93)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005C00CE
    .dw 0x005D00D0
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (208,93), (210,93)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005D00D0
    .dw 0x005D00D2
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (210,93), (211,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005D00D2
    .dw 0x005C00D3
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (211,92), (212,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005C00D3
    .dw 0x005B00D4
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (212,91), (212,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005B00D4
    .dw 0x005A00D4
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (212,90), (202,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005A00D4
    .dw 0x005B00CA
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(178,80), (165,81), (171,79)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x005100A5
    .dw 0x004F00AB
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(178,80), (171,79), (178,78)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x004F00AB
    .dw 0x004E00B2
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(178,80), (178,78), (185,78)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x004E00B2
    .dw 0x004E00B9
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(178,80), (185,78), (193,79)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x004E00B9
    .dw 0x004F00C1
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(178,80), (193,79), (193,84)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x004F00C1
    .dw 0x005400C1
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(178,80), (193,84), (185,81)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x005400C1
    .dw 0x005100B9
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(178,80), (173,81), (168,83)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x005100AD
    .dw 0x005300A8
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(178,80), (168,83), (165,81)]
    .dw 0x20403020
    .dw 0x005000B2
    .dw 0x005300A8
    .dw 0x005100A5
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(214,80), (218,82), (218,80)]
    .dw 0x20403020
    .dw 0x005000D6
    .dw 0x005200DA
    .dw 0x005000DA
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(214,80), (218,80), (217,78)]
    .dw 0x20403020
    .dw 0x005000D6
    .dw 0x005000DA
    .dw 0x004E00D9
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(214,80), (217,78), (213,78)]
    .dw 0x20403020
    .dw 0x005000D6
    .dw 0x004E00D9
    .dw 0x004E00D5
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(214,80), (213,78), (208,79)]
    .dw 0x20403020
    .dw 0x005000D6
    .dw 0x004E00D5
    .dw 0x004F00D0
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(214,80), (208,79), (206,83)]
    .dw 0x20403020
    .dw 0x005000D6
    .dw 0x004F00D0
    .dw 0x005300CE
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(214,80), (206,83), (212,81)]
    .dw 0x20403020
    .dw 0x005000D6
    .dw 0x005300CE
    .dw 0x005100D4
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(214,80), (212,81), (216,81)]
    .dw 0x20403020
    .dw 0x005000D6
    .dw 0x005100D4
    .dw 0x005100D8
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(214,80), (218,82), (217,84)]
    .dw 0x20403020
    .dw 0x005000D6
    .dw 0x005200DA
    .dw 0x005400D9
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(214,80), (217,84), (218,82)]
    .dw 0x20403020
    .dw 0x005000D6
    .dw 0x005400D9
    .dw 0x005200DA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(204,113), (203,116), (199,118)]
    .dw 0x207799DD
    .dw 0x007100CC
    .dw 0x007400CB
    .dw 0x007600C7
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(204,113), (199,118), (188,116)]
    .dw 0x207799DD
    .dw 0x007100CC
    .dw 0x007600C7
    .dw 0x007400BC
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(204,113), (188,116), (204,116)]
    .dw 0x207799DD
    .dw 0x007100CC
    .dw 0x007400BC
    .dw 0x007400CC
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(204,113), (204,116), (199,91)]
    .dw 0x207799DD
    .dw 0x007100CC
    .dw 0x007400CC
    .dw 0x005B00C7
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(204,113), (199,91), (200,96)]
    .dw 0x207799DD
    .dw 0x007100CC
    .dw 0x005B00C7
    .dw 0x006000C8
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(204,113), (200,96), (201,100)]
    .dw 0x207799DD
    .dw 0x007100CC
    .dw 0x006000C8
    .dw 0x006400C9
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(204,113), (201,100), (202,104)]
    .dw 0x207799DD
    .dw 0x007100CC
    .dw 0x006400C9
    .dw 0x006800CA
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(204,113), (202,104), (203,108)]
    .dw 0x207799DD
    .dw 0x007100CC
    .dw 0x006800CA
    .dw 0x006C00CB
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(204,113), (203,108), (204,113)]
    .dw 0x207799DD
    .dw 0x007100CC
    .dw 0x006C00CB
    .dw 0x007100CC
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(204,113), (204,113), (202,117)]
    .dw 0x207799DD
    .dw 0x007100CC
    .dw 0x007100CC
    .dw 0x007500CA
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(204,113), (202,117), (200,117)]
    .dw 0x207799DD
    .dw 0x007100CC
    .dw 0x007500CA
    .dw 0x007500C8
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(196,127), (179,130), (179,133)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x008200B3
    .dw 0x008500B3
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(196,127), (179,133), (181,136)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x008500B3
    .dw 0x008800B5
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(196,127), (181,136), (184,139)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x008800B5
    .dw 0x008B00B8
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(196,127), (184,139), (188,141)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x008B00B8
    .dw 0x008D00BC
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(196,127), (188,141), (192,141)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x008D00BC
    .dw 0x008D00C0
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(196,127), (192,141), (195,139)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x008D00C0
    .dw 0x008B00C3
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(196,127), (195,139), (197,137)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x008B00C3
    .dw 0x008900C5
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(196,127), (197,137), (197,134)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x008900C5
    .dw 0x008600C5
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(196,127), (197,134), (197,132)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x008600C5
    .dw 0x008400C5
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(196,127), (197,132), (198,130)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x008400C5
    .dw 0x008200C6
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(196,127), (198,130), (200,128)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x008200C6
    .dw 0x008000C8
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(196,127), (200,128), (201,126)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x008000C8
    .dw 0x007E00C9
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(196,127), (201,126), (202,125)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x007E00C9
    .dw 0x007D00CA
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(196,127), (202,125), (201,124)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x007D00CA
    .dw 0x007C00C9
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(196,127), (201,124), (199,124)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x007C00C9
    .dw 0x007C00C7
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(196,127), (199,124), (196,124)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x007C00C7
    .dw 0x007C00C4
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(196,127), (196,124), (190,125)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x007C00C4
    .dw 0x007D00BE
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(196,127), (190,125), (186,127)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x007D00BE
    .dw 0x007F00BA
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(196,127), (186,127), (182,128)]
    .dw 0x200000FF
    .dw 0x007F00C4
    .dw 0x007F00BA
    .dw 0x008000B6
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 24 (rec24, 99 polys) ----
Frame24_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(203,105), (203,64), (210,65)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x004000CB
    .dw 0x004100D2
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(203,105), (210,65), (215,66)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x004100D2
    .dw 0x004200D7
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(203,105), (215,66), (217,69)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x004200D7
    .dw 0x004500D9
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(203,105), (217,69), (217,72)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x004500D9
    .dw 0x004800D9
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(203,105), (217,72), (216,77)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x004800D9
    .dw 0x004D00D8
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(203,105), (216,77), (213,82)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x004D00D8
    .dw 0x005200D5
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(203,105), (213,82), (209,88)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x005200D5
    .dw 0x005800D1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(203,105), (209,88), (206,95)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x005800D1
    .dw 0x005F00CE
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(203,105), (206,95), (205,101)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x005F00CE
    .dw 0x006500CD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(203,105), (205,101), (203,109)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x006500CD
    .dw 0x006D00CB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(203,105), (203,109), (201,117)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x006D00CB
    .dw 0x007500C9
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(203,105), (201,117), (199,125)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x007500C9
    .dw 0x007D00C7
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(203,105), (199,125), (198,131)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x007D00C7
    .dw 0x008300C6
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(203,105), (198,131), (197,137)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x008300C6
    .dw 0x008900C5
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(203,105), (197,137), (196,141)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x008900C5
    .dw 0x008D00C4
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(203,105), (196,141), (195,145)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x008D00C4
    .dw 0x009100C3
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(203,105), (195,145), (192,149)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x009100C3
    .dw 0x009500C0
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(203,105), (192,149), (188,150)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x009500C0
    .dw 0x009600BC
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(203,105), (188,150), (181,150)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x009600BC
    .dw 0x009600B5
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(203,105), (181,150), (175,148)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x009600B5
    .dw 0x009400AF
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(203,105), (175,148), (169,145)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x009400AF
    .dw 0x009100A9
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(203,105), (169,145), (164,141)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x009100A9
    .dw 0x008D00A4
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(203,105), (164,141), (157,136)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x008D00A4
    .dw 0x0088009D
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(203,105), (157,136), (152,129)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x0088009D
    .dw 0x00810098
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(203,105), (152,129), (147,120)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x00810098
    .dw 0x00780093
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(203,105), (147,120), (144,110)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x00780093
    .dw 0x006E0090
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(203,105), (144,110), (144,102)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x006E0090
    .dw 0x00660090
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(203,105), (144,102), (145,94)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x00660090
    .dw 0x005E0091
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(203,105), (145,94), (146,86)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x005E0091
    .dw 0x00560092
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(203,105), (146,86), (150,79)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x00560092
    .dw 0x004F0096
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(203,105), (150,79), (155,73)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x004F0096
    .dw 0x0049009B
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(203,105), (155,73), (162,68)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x0049009B
    .dw 0x004400A2
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(203,105), (162,68), (171,65)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x004400A2
    .dw 0x004100AB
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(203,105), (171,65), (183,64)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x004100AB
    .dw 0x004000B7
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(203,105), (183,64), (193,64)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x004000B7
    .dw 0x004000C1
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(203,105), (193,64), (203,64)]
    .dw 0x2099CCFF
    .dw 0x006900CB
    .dw 0x004000C1
    .dw 0x004000CB
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(180,92), (172,90), (173,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00B4
    .dw 0x005A00AC
    .dw 0x005B00AD
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(180,92), (173,91), (175,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B4
    .dw 0x005B00AD
    .dw 0x005C00AF
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(180,92), (175,92), (177,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B4
    .dw 0x005C00AF
    .dw 0x005D00B1
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(180,92), (177,93), (180,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B4
    .dw 0x005D00B1
    .dw 0x005D00B4
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(180,92), (180,93), (183,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B4
    .dw 0x005D00B4
    .dw 0x005D00B7
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(180,92), (183,93), (185,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B4
    .dw 0x005D00B7
    .dw 0x005D00B9
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(180,92), (185,93), (187,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B4
    .dw 0x005D00B9
    .dw 0x005C00BB
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(180,92), (188,92), (172,90)]
    .dw 0x20FFFFFF
    .dw 0x005C00B4
    .dw 0x005C00BC
    .dw 0x005A00AC
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(208,91), (203,91), (204,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00D0
    .dw 0x005B00CB
    .dw 0x005C00CC
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(208,91), (204,92), (207,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00D0
    .dw 0x005C00CC
    .dw 0x005C00CF
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(208,91), (207,92), (209,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00D0
    .dw 0x005C00CF
    .dw 0x005C00D1
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(208,91), (209,92), (211,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00D0
    .dw 0x005C00D1
    .dw 0x005C00D3
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(208,91), (211,92), (213,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00D0
    .dw 0x005C00D3
    .dw 0x005C00D5
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(208,91), (213,92), (213,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00D0
    .dw 0x005C00D5
    .dw 0x005B00D5
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(208,91), (213,91), (214,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00D0
    .dw 0x005B00D5
    .dw 0x005A00D6
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(208,91), (214,90), (203,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00D0
    .dw 0x005A00D6
    .dw 0x005B00CB
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(179,80), (165,82), (171,79)]
    .dw 0x20403020
    .dw 0x005000B3
    .dw 0x005200A5
    .dw 0x004F00AB
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(179,80), (171,79), (178,78)]
    .dw 0x20403020
    .dw 0x005000B3
    .dw 0x004F00AB
    .dw 0x004E00B2
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(179,80), (178,78), (186,78)]
    .dw 0x20403020
    .dw 0x005000B3
    .dw 0x004E00B2
    .dw 0x004E00BA
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(179,80), (186,78), (195,80)]
    .dw 0x20403020
    .dw 0x005000B3
    .dw 0x004E00BA
    .dw 0x005000C3
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(179,80), (195,80), (195,84)]
    .dw 0x20403020
    .dw 0x005000B3
    .dw 0x005000C3
    .dw 0x005400C3
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(179,80), (195,84), (186,81)]
    .dw 0x20403020
    .dw 0x005000B3
    .dw 0x005400C3
    .dw 0x005100BA
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(179,80), (173,81), (168,83)]
    .dw 0x20403020
    .dw 0x005000B3
    .dw 0x005100AD
    .dw 0x005300A8
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(179,80), (168,83), (165,82)]
    .dw 0x20403020
    .dw 0x005000B3
    .dw 0x005300A8
    .dw 0x005200A5
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(215,80), (218,82), (219,80)]
    .dw 0x20403020
    .dw 0x005000D7
    .dw 0x005200DA
    .dw 0x005000DB
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(215,80), (219,80), (218,78)]
    .dw 0x20403020
    .dw 0x005000D7
    .dw 0x005000DB
    .dw 0x004E00DA
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(215,80), (218,78), (214,78)]
    .dw 0x20403020
    .dw 0x005000D7
    .dw 0x004E00DA
    .dw 0x004E00D6
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(215,80), (214,78), (209,79)]
    .dw 0x20403020
    .dw 0x005000D7
    .dw 0x004E00D6
    .dw 0x004F00D1
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(215,80), (209,79), (207,83)]
    .dw 0x20403020
    .dw 0x005000D7
    .dw 0x004F00D1
    .dw 0x005300CF
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(215,80), (207,83), (213,81)]
    .dw 0x20403020
    .dw 0x005000D7
    .dw 0x005300CF
    .dw 0x005100D5
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(215,80), (213,81), (217,81)]
    .dw 0x20403020
    .dw 0x005000D7
    .dw 0x005100D5
    .dw 0x005100D9
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(215,80), (219,82), (218,84)]
    .dw 0x20403020
    .dw 0x005000D7
    .dw 0x005200DB
    .dw 0x005400DA
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(215,80), (218,84), (218,82)]
    .dw 0x20403020
    .dw 0x005000D7
    .dw 0x005400DA
    .dw 0x005200DA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(206,115), (205,118), (200,119)]
    .dw 0x207799DD
    .dw 0x007300CE
    .dw 0x007600CD
    .dw 0x007700C8
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(206,115), (200,119), (189,118)]
    .dw 0x207799DD
    .dw 0x007300CE
    .dw 0x007700C8
    .dw 0x007600BD
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(206,115), (189,118), (205,117)]
    .dw 0x207799DD
    .dw 0x007300CE
    .dw 0x007600BD
    .dw 0x007500CD
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(206,115), (205,117), (201,91)]
    .dw 0x207799DD
    .dw 0x007300CE
    .dw 0x007500CD
    .dw 0x005B00C9
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(206,115), (201,91), (202,97)]
    .dw 0x207799DD
    .dw 0x007300CE
    .dw 0x005B00C9
    .dw 0x006100CA
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(206,115), (202,97), (203,101)]
    .dw 0x207799DD
    .dw 0x007300CE
    .dw 0x006100CA
    .dw 0x006500CB
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(206,115), (203,101), (204,106)]
    .dw 0x207799DD
    .dw 0x007300CE
    .dw 0x006500CB
    .dw 0x006A00CC
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(206,115), (204,106), (205,110)]
    .dw 0x207799DD
    .dw 0x007300CE
    .dw 0x006A00CC
    .dw 0x006E00CD
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(206,115), (205,110), (206,115)]
    .dw 0x207799DD
    .dw 0x007300CE
    .dw 0x006E00CD
    .dw 0x007300CE
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(206,115), (206,115), (203,119)]
    .dw 0x207799DD
    .dw 0x007300CE
    .dw 0x007300CE
    .dw 0x007700CB
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(206,115), (203,119), (202,119)]
    .dw 0x207799DD
    .dw 0x007300CE
    .dw 0x007700CB
    .dw 0x007700CA
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(196,128), (179,132), (179,135)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008400B3
    .dw 0x008700B3
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(196,128), (179,135), (181,139)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008700B3
    .dw 0x008B00B5
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(196,128), (181,139), (183,143)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008B00B5
    .dw 0x008F00B7
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(196,128), (183,143), (187,145)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008F00B7
    .dw 0x009100BB
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(196,128), (187,145), (191,145)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x009100BB
    .dw 0x009100BF
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(196,128), (191,145), (195,143)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x009100BF
    .dw 0x008F00C3
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(196,128), (195,143), (196,140)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008F00C3
    .dw 0x008C00C4
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(196,128), (196,140), (197,137)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008C00C4
    .dw 0x008900C5
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(196,128), (197,137), (197,134)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008900C5
    .dw 0x008600C5
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(196,128), (197,134), (197,131)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008600C5
    .dw 0x008300C5
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(196,128), (197,131), (200,129)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008300C5
    .dw 0x008100C8
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(196,128), (200,129), (202,127)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008100C8
    .dw 0x007F00CA
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(196,128), (202,127), (202,126)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007F00CA
    .dw 0x007E00CA
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(196,128), (202,126), (202,125)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007E00CA
    .dw 0x007D00CA
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(196,128), (202,125), (199,126)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007D00CA
    .dw 0x007E00C7
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(196,128), (199,126), (196,125)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007E00C7
    .dw 0x007D00C4
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(196,128), (196,125), (190,127)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007D00C4
    .dw 0x007F00BE
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(196,128), (190,127), (186,128)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x007F00BE
    .dw 0x008000BA
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(196,128), (186,128), (182,130)]
    .dw 0x200000FF
    .dw 0x008000C4
    .dw 0x008000BA
    .dw 0x008200B6
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 25 (rec25, 97 polys) ----
Frame25_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(205,105), (205,65), (211,65)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x004100CD
    .dw 0x004100D3
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(205,105), (211,65), (216,66)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x004100D3
    .dw 0x004200D8
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(205,105), (216,66), (218,69)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x004200D8
    .dw 0x004500DA
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(205,105), (218,69), (217,72)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x004500DA
    .dw 0x004800D9
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(205,105), (217,72), (215,77)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x004800D9
    .dw 0x004D00D7
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(205,105), (215,77), (212,82)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x004D00D7
    .dw 0x005200D4
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(205,105), (212,82), (208,88)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x005200D4
    .dw 0x005800D0
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(205,105), (208,88), (206,94)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x005800D0
    .dw 0x005E00CE
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(205,105), (206,94), (204,101)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x005E00CE
    .dw 0x006500CC
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(205,105), (204,101), (203,108)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x006500CC
    .dw 0x006C00CB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(205,105), (203,108), (201,117)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x006C00CB
    .dw 0x007500C9
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(205,105), (201,117), (199,124)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x007500C9
    .dw 0x007C00C7
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(205,105), (199,124), (198,131)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x007C00C7
    .dw 0x008300C6
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(205,105), (198,131), (197,137)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x008300C6
    .dw 0x008900C5
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(205,105), (195,145), (193,149)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x009100C3
    .dw 0x009500C1
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(205,105), (193,149), (189,151)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x009500C1
    .dw 0x009700BD
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(205,105), (189,151), (182,151)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x009700BD
    .dw 0x009700B6
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(205,105), (182,151), (176,149)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x009700B6
    .dw 0x009500B0
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(205,105), (176,149), (170,146)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x009500B0
    .dw 0x009200AA
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(205,105), (170,146), (164,142)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x009200AA
    .dw 0x008E00A4
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(205,105), (164,142), (158,136)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x008E00A4
    .dw 0x0088009E
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(205,105), (158,136), (152,130)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x0088009E
    .dw 0x00820098
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(205,105), (152,130), (147,121)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x00820098
    .dw 0x00790093
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(205,105), (147,121), (144,111)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x00790093
    .dw 0x006F0090
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(205,105), (144,111), (144,102)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x006F0090
    .dw 0x00660090
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(205,105), (144,102), (144,94)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x00660090
    .dw 0x005E0090
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(205,105), (144,94), (146,87)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x005E0090
    .dw 0x00570092
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(205,105), (146,87), (150,79)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x00570092
    .dw 0x004F0096
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(205,105), (150,79), (155,74)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x004F0096
    .dw 0x004A009B
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(205,105), (155,74), (163,69)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x004A009B
    .dw 0x004500A3
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(205,105), (163,69), (172,65)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x004500A3
    .dw 0x004100AC
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(205,105), (172,65), (184,64)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x004100AC
    .dw 0x004000B8
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(205,105), (184,64), (194,64)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x004000B8
    .dw 0x004000C2
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(205,105), (194,64), (205,65)]
    .dw 0x2099CCFF
    .dw 0x006900CD
    .dw 0x004000C2
    .dw 0x004100CD
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (172,91), (174,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005B00AC
    .dw 0x005C00AE
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (174,92), (176,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005C00AE
    .dw 0x005D00B0
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (176,93), (178,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00B0
    .dw 0x005D00B2
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (178,93), (181,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00B2
    .dw 0x005D00B5
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (181,93), (184,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00B5
    .dw 0x005D00B8
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (184,93), (187,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00B8
    .dw 0x005D00BB
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (187,93), (188,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00BB
    .dw 0x005C00BC
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (189,92), (172,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005C00BD
    .dw 0x005B00AC
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(209,91), (205,91), (207,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00D1
    .dw 0x005B00CD
    .dw 0x005C00CF
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(209,91), (207,92), (210,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00D1
    .dw 0x005C00CF
    .dw 0x005C00D2
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(209,91), (210,92), (212,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00D1
    .dw 0x005C00D2
    .dw 0x005C00D4
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(209,91), (212,92), (213,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00D1
    .dw 0x005C00D4
    .dw 0x005B00D5
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(209,91), (213,91), (213,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00D1
    .dw 0x005B00D5
    .dw 0x005A00D5
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(209,91), (214,90), (204,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00D1
    .dw 0x005A00D6
    .dw 0x005B00CC
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(180,80), (166,82), (172,79)]
    .dw 0x20403020
    .dw 0x005000B4
    .dw 0x005200A6
    .dw 0x004F00AC
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(180,80), (172,79), (179,78)]
    .dw 0x20403020
    .dw 0x005000B4
    .dw 0x004F00AC
    .dw 0x004E00B3
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(180,80), (179,78), (187,79)]
    .dw 0x20403020
    .dw 0x005000B4
    .dw 0x004E00B3
    .dw 0x004F00BB
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(180,80), (187,79), (195,80)]
    .dw 0x20403020
    .dw 0x005000B4
    .dw 0x004F00BB
    .dw 0x005000C3
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(180,80), (195,80), (195,84)]
    .dw 0x20403020
    .dw 0x005000B4
    .dw 0x005000C3
    .dw 0x005400C3
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(180,80), (195,84), (187,81)]
    .dw 0x20403020
    .dw 0x005000B4
    .dw 0x005400C3
    .dw 0x005100BB
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(180,80), (187,81), (180,81)]
    .dw 0x20403020
    .dw 0x005000B4
    .dw 0x005100BB
    .dw 0x005100B4
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(180,80), (180,81), (174,81)]
    .dw 0x20403020
    .dw 0x005000B4
    .dw 0x005100B4
    .dw 0x005100AE
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(180,80), (174,81), (169,84)]
    .dw 0x20403020
    .dw 0x005000B4
    .dw 0x005100AE
    .dw 0x005400A9
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(180,80), (169,84), (166,82)]
    .dw 0x20403020
    .dw 0x005000B4
    .dw 0x005400A9
    .dw 0x005200A6
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(215,81), (218,82), (219,80)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005200DA
    .dw 0x005000DB
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(215,81), (219,80), (218,78)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005000DB
    .dw 0x004E00DA
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(215,81), (218,78), (214,79)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x004E00DA
    .dw 0x004F00D6
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(215,81), (214,79), (209,80)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x004F00D6
    .dw 0x005000D1
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(215,81), (209,80), (207,84)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005000D1
    .dw 0x005400CF
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(215,81), (207,84), (213,81)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005400CF
    .dw 0x005100D5
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(215,81), (217,81), (218,82)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005100D9
    .dw 0x005200DA
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(215,81), (218,82), (218,84)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005200DA
    .dw 0x005400DA
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(215,81), (218,84), (218,82)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005400DA
    .dw 0x005200DA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(207,115), (207,118), (201,120)]
    .dw 0x207799DD
    .dw 0x007300CF
    .dw 0x007600CF
    .dw 0x007800C9
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(207,115), (201,120), (191,118)]
    .dw 0x207799DD
    .dw 0x007300CF
    .dw 0x007800C9
    .dw 0x007600BF
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(207,115), (191,118), (206,117)]
    .dw 0x207799DD
    .dw 0x007300CF
    .dw 0x007600BF
    .dw 0x007500CE
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(207,115), (206,117), (202,91)]
    .dw 0x207799DD
    .dw 0x007300CF
    .dw 0x007500CE
    .dw 0x005B00CA
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(207,115), (202,91), (203,97)]
    .dw 0x207799DD
    .dw 0x007300CF
    .dw 0x005B00CA
    .dw 0x006100CB
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(207,115), (203,97), (204,101)]
    .dw 0x207799DD
    .dw 0x007300CF
    .dw 0x006100CB
    .dw 0x006500CC
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(207,115), (204,101), (205,105)]
    .dw 0x207799DD
    .dw 0x007300CF
    .dw 0x006500CC
    .dw 0x006900CD
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(207,115), (205,105), (207,110)]
    .dw 0x207799DD
    .dw 0x007300CF
    .dw 0x006900CD
    .dw 0x006E00CF
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(207,115), (207,110), (207,115)]
    .dw 0x207799DD
    .dw 0x007300CF
    .dw 0x006E00CF
    .dw 0x007300CF
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(207,115), (207,115), (205,119)]
    .dw 0x207799DD
    .dw 0x007300CF
    .dw 0x007300CF
    .dw 0x007700CD
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(207,115), (205,119), (203,119)]
    .dw 0x207799DD
    .dw 0x007300CF
    .dw 0x007700CD
    .dw 0x007700CB
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(197,128), (180,133), (180,136)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x008500B4
    .dw 0x008800B4
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(197,128), (180,136), (182,139)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x008800B4
    .dw 0x008B00B6
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(197,128), (182,139), (185,143)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x008B00B6
    .dw 0x008F00B9
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(197,128), (185,143), (189,145)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x008F00B9
    .dw 0x009100BD
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(197,128), (189,145), (193,145)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x009100BD
    .dw 0x009100C1
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(197,128), (193,145), (197,144)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x009100C1
    .dw 0x009000C5
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(197,128), (197,144), (199,141)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x009000C5
    .dw 0x008D00C7
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(197,128), (199,141), (199,137)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x008D00C7
    .dw 0x008900C7
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(197,128), (199,137), (200,135)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x008900C7
    .dw 0x008700C8
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(197,128), (200,135), (200,132)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x008700C8
    .dw 0x008400C8
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(197,128), (200,132), (202,130)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x008400C8
    .dw 0x008200CA
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(197,128), (202,130), (203,128)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x008200CA
    .dw 0x008000CB
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(197,128), (203,128), (204,126)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x008000CB
    .dw 0x007E00CC
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(197,128), (204,126), (203,126)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x007E00CC
    .dw 0x007E00CB
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(197,128), (203,126), (200,126)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x007E00CB
    .dw 0x007E00C8
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(197,128), (200,126), (196,126)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x007E00C8
    .dw 0x007E00C4
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(197,128), (196,126), (191,127)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x007E00C4
    .dw 0x007F00BF
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(197,128), (191,127), (186,128)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x007F00BF
    .dw 0x008000BA
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(197,128), (186,128), (183,130)]
    .dw 0x200000FF
    .dw 0x008000C5
    .dw 0x008000BA
    .dw 0x008200B7
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 26 (rec26, 99 polys) ----
Frame26_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(206,104), (204,65), (211,66)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004100CC
    .dw 0x004200D3
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(206,104), (211,66), (215,67)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004200D3
    .dw 0x004300D7
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(206,104), (215,67), (217,69)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004300D7
    .dw 0x004500D9
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(206,104), (217,69), (216,72)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004500D9
    .dw 0x004800D8
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(206,104), (216,72), (214,77)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004800D8
    .dw 0x004D00D6
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(206,104), (214,77), (212,82)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004D00D6
    .dw 0x005200D4
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(206,104), (212,82), (208,89)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x005200D4
    .dw 0x005900D0
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(206,104), (208,89), (205,95)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x005900D0
    .dw 0x005F00CD
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(206,104), (205,95), (204,102)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x005F00CD
    .dw 0x006600CC
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(206,104), (204,102), (203,109)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x006600CC
    .dw 0x006D00CB
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(206,104), (203,109), (201,118)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x006D00CB
    .dw 0x007600C9
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(206,104), (201,118), (200,125)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x007600C9
    .dw 0x007D00C8
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(206,104), (200,125), (199,132)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x007D00C8
    .dw 0x008400C7
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(206,104), (199,132), (199,137)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x008400C7
    .dw 0x008900C7
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(206,104), (199,137), (198,142)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x008900C7
    .dw 0x008E00C6
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(206,104), (198,142), (197,146)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x008E00C6
    .dw 0x009200C5
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(206,104), (197,146), (195,149)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x009200C5
    .dw 0x009500C3
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(206,104), (195,149), (191,151)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x009500C3
    .dw 0x009700BF
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(206,104), (191,151), (184,151)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x009700BF
    .dw 0x009700B8
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(206,104), (184,151), (178,149)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x009700B8
    .dw 0x009500B2
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(206,104), (178,149), (171,146)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x009500B2
    .dw 0x009200AB
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(206,104), (171,146), (165,143)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x009200AB
    .dw 0x008F00A5
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(206,104), (165,143), (158,137)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x008F00A5
    .dw 0x0089009E
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(206,104), (158,137), (152,131)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x0089009E
    .dw 0x00830098
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(206,104), (152,131), (146,122)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x00830098
    .dw 0x007A0092
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(206,104), (146,122), (144,112)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x007A0092
    .dw 0x00700090
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(206,104), (144,112), (143,104)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x00700090
    .dw 0x0068008F
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(206,104), (143,104), (144,95)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x0068008F
    .dw 0x005F0090
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(206,104), (144,95), (146,88)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x005F0090
    .dw 0x00580092
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(206,104), (146,88), (150,80)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x00580092
    .dw 0x00500096
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(206,104), (150,80), (155,74)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x00500096
    .dw 0x004A009B
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(206,104), (155,74), (163,69)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004A009B
    .dw 0x004500A3
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(206,104), (163,69), (172,66)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004500A3
    .dw 0x004200AC
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(206,104), (172,66), (184,64)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004200AC
    .dw 0x004000B8
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(206,104), (184,64), (194,64)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004000B8
    .dw 0x004000C2
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(206,104), (194,64), (204,65)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004000C2
    .dw 0x004100CC
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (173,91), (175,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005B00AD
    .dw 0x005C00AF
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (175,92), (176,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005C00AF
    .dw 0x005D00B0
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (176,93), (179,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00B0
    .dw 0x005D00B3
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (179,93), (182,94)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00B3
    .dw 0x005E00B6
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (182,94), (184,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005E00B6
    .dw 0x005D00B8
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (184,93), (187,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00B8
    .dw 0x005D00BB
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (187,93), (189,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00BB
    .dw 0x005D00BD
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (189,93), (190,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00BD
    .dw 0x005C00BE
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (190,92), (173,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005C00BE
    .dw 0x005B00AD
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(208,91), (204,91), (205,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00D0
    .dw 0x005B00CC
    .dw 0x005C00CD
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(208,91), (205,92), (207,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00D0
    .dw 0x005C00CD
    .dw 0x005C00CF
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(208,91), (207,92), (209,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00D0
    .dw 0x005C00CF
    .dw 0x005C00D1
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(208,91), (209,92), (211,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00D0
    .dw 0x005C00D1
    .dw 0x005C00D3
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(208,91), (211,92), (213,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00D0
    .dw 0x005C00D3
    .dw 0x005B00D5
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(208,91), (213,91), (213,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00D0
    .dw 0x005B00D5
    .dw 0x005A00D5
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(208,91), (213,90), (204,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00D0
    .dw 0x005A00D5
    .dw 0x005B00CC
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(180,81), (166,82), (172,80)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005200A6
    .dw 0x005000AC
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(180,81), (172,80), (179,78)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005000AC
    .dw 0x004E00B3
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(180,81), (179,78), (187,79)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x004E00B3
    .dw 0x004F00BB
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(180,81), (187,79), (196,80)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x004F00BB
    .dw 0x005000C4
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(180,81), (196,80), (196,84)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005000C4
    .dw 0x005400C4
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(180,81), (196,84), (187,81)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005400C4
    .dw 0x005100BB
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(180,81), (174,82), (169,84)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005200AE
    .dw 0x005400A9
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(180,81), (169,84), (166,82)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005400A9
    .dw 0x005200A6
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(215,81), (218,83), (219,80)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005300DA
    .dw 0x005000DB
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(215,81), (219,80), (218,78)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005000DB
    .dw 0x004E00DA
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(215,81), (218,78), (215,79)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x004E00DA
    .dw 0x004F00D7
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(215,81), (215,79), (210,80)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x004F00D7
    .dw 0x005000D2
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(215,81), (210,80), (208,84)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005000D2
    .dw 0x005400D0
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(215,81), (208,84), (214,81)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005400D0
    .dw 0x005100D6
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(215,81), (217,81), (218,82)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005100D9
    .dw 0x005200DA
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(215,81), (218,82), (218,84)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005200DA
    .dw 0x005400DA
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(215,81), (218,84), (218,83)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005400DA
    .dw 0x005300DA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(209,114), (208,117), (203,119)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x007500D0
    .dw 0x007700CB
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(209,114), (203,119), (192,118)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x007700CB
    .dw 0x007600C0
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(209,114), (192,118), (208,117)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x007600C0
    .dw 0x007500D0
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(209,114), (208,117), (203,91)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x007500D0
    .dw 0x005B00CB
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(209,114), (203,91), (204,96)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x005B00CB
    .dw 0x006000CC
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(209,114), (204,96), (205,101)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x006000CC
    .dw 0x006500CD
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(209,114), (205,101), (206,105)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x006500CD
    .dw 0x006900CE
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(209,114), (206,105), (208,109)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x006900CE
    .dw 0x006D00D0
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(209,114), (208,109), (209,114)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x006D00D0
    .dw 0x007200D1
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(209,114), (209,114), (206,118)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x007200D1
    .dw 0x007600CE
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(209,114), (206,118), (205,119)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x007600CE
    .dw 0x007700CD
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(199,128), (182,132), (183,135)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008400B6
    .dw 0x008700B7
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(199,128), (183,135), (185,138)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008700B7
    .dw 0x008A00B9
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(199,128), (185,138), (188,141)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008A00B9
    .dw 0x008D00BC
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(199,128), (188,141), (193,143)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008D00BC
    .dw 0x008F00C1
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(199,128), (193,143), (197,143)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008F00C1
    .dw 0x008F00C5
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(199,128), (197,143), (200,142)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008F00C5
    .dw 0x008E00C8
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(199,128), (200,142), (202,139)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008E00C8
    .dw 0x008B00CA
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(199,128), (202,139), (202,136)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008B00CA
    .dw 0x008800CA
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(199,128), (202,136), (202,133)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008800CA
    .dw 0x008500CA
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(199,128), (202,133), (202,131)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008500CA
    .dw 0x008300CA
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(199,128), (202,131), (204,129)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008300CA
    .dw 0x008100CC
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(199,128), (204,129), (205,128)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008100CC
    .dw 0x008000CD
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(199,128), (205,128), (205,126)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008000CD
    .dw 0x007E00CD
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(199,128), (205,126), (204,125)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x007E00CD
    .dw 0x007D00CC
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(199,128), (204,125), (202,125)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x007D00CC
    .dw 0x007D00CA
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(199,128), (202,125), (198,125)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x007D00CA
    .dw 0x007D00C6
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(199,128), (198,125), (193,127)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x007D00C6
    .dw 0x007F00C1
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(199,128), (193,127), (189,128)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x007F00C1
    .dw 0x008000BD
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(199,128), (189,128), (185,130)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008000BD
    .dw 0x008200B9
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 27 (rec27, 97 polys) ----
Frame27_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(206,104), (204,65), (211,65)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004100CC
    .dw 0x004100D3
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(206,104), (211,65), (215,67)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004100D3
    .dw 0x004300D7
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(206,104), (215,67), (217,69)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004300D7
    .dw 0x004500D9
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(206,104), (217,69), (216,72)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004500D9
    .dw 0x004800D8
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(206,104), (216,72), (215,77)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004800D8
    .dw 0x004D00D7
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(206,104), (215,77), (212,82)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004D00D7
    .dw 0x005200D4
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(206,104), (212,82), (208,89)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x005200D4
    .dw 0x005900D0
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(206,104), (208,89), (205,95)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x005900D0
    .dw 0x005F00CD
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(206,104), (205,95), (204,102)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x005F00CD
    .dw 0x006600CC
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(206,104), (204,102), (202,109)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x006600CC
    .dw 0x006D00CA
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(206,104), (202,109), (201,118)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x006D00CA
    .dw 0x007600C9
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(206,104), (201,118), (200,125)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x007600C9
    .dw 0x007D00C8
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(206,104), (200,125), (199,132)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x007D00C8
    .dw 0x008400C7
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(206,104), (199,132), (199,137)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x008400C7
    .dw 0x008900C7
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(206,104), (199,137), (198,142)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x008900C7
    .dw 0x008E00C6
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(206,104), (198,142), (197,146)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x008E00C6
    .dw 0x009200C5
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(206,104), (197,146), (195,149)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x009200C5
    .dw 0x009500C3
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(206,104), (195,149), (191,151)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x009500C3
    .dw 0x009700BF
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(206,104), (191,151), (184,151)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x009700BF
    .dw 0x009700B8
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(206,104), (184,151), (178,149)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x009700B8
    .dw 0x009500B2
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(206,104), (178,149), (171,146)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x009500B2
    .dw 0x009200AB
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(206,104), (171,146), (165,143)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x009200AB
    .dw 0x008F00A5
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(206,104), (165,143), (158,138)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x008F00A5
    .dw 0x008A009E
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(206,104), (158,138), (152,131)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x008A009E
    .dw 0x00830098
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(206,104), (152,131), (146,122)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x00830098
    .dw 0x007A0092
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(206,104), (146,122), (144,113)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x007A0092
    .dw 0x00710090
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(206,104), (144,113), (143,104)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x00710090
    .dw 0x0068008F
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(206,104), (143,104), (144,95)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x0068008F
    .dw 0x005F0090
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(206,104), (144,95), (145,88)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x005F0090
    .dw 0x00580091
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(206,104), (145,88), (149,80)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x00580091
    .dw 0x00500095
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(206,104), (149,80), (155,74)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x00500095
    .dw 0x004A009B
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(206,104), (155,74), (163,69)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004A009B
    .dw 0x004500A3
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(206,104), (163,69), (172,66)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004500A3
    .dw 0x004200AC
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(206,104), (172,66), (184,64)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004200AC
    .dw 0x004000B8
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(206,104), (184,64), (194,64)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004000B8
    .dw 0x004000C2
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(206,104), (194,64), (204,65)]
    .dw 0x2099CCFF
    .dw 0x006800CE
    .dw 0x004000C2
    .dw 0x004100CC
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (173,91), (174,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005B00AD
    .dw 0x005C00AE
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (174,92), (176,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005C00AE
    .dw 0x005D00B0
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (176,93), (179,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00B0
    .dw 0x005D00B3
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (179,93), (182,94)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00B3
    .dw 0x005E00B6
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (182,94), (184,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005E00B6
    .dw 0x005D00B8
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (184,93), (187,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00B8
    .dw 0x005D00BB
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (187,93), (189,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00BB
    .dw 0x005D00BD
    ; eyeL[7] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (189,93), (190,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00BD
    .dw 0x005C00BE
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (190,92), (173,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005C00BE
    .dw 0x005B00AD
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(209,91), (205,92), (207,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00D1
    .dw 0x005C00CD
    .dw 0x005C00CF
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(209,91), (207,92), (210,93)]
    .dw 0x20FFFFFF
    .dw 0x005B00D1
    .dw 0x005C00CF
    .dw 0x005D00D2
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(209,91), (210,93), (212,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00D1
    .dw 0x005D00D2
    .dw 0x005C00D4
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(209,91), (213,92), (213,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00D1
    .dw 0x005C00D5
    .dw 0x005B00D5
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(209,91), (213,91), (213,90)]
    .dw 0x20FFFFFF
    .dw 0x005B00D1
    .dw 0x005B00D5
    .dw 0x005A00D5
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(180,81), (166,82), (172,80)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005200A6
    .dw 0x005000AC
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(180,81), (172,80), (179,78)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005000AC
    .dw 0x004E00B3
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(180,81), (179,78), (187,79)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x004E00B3
    .dw 0x004F00BB
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(180,81), (187,79), (196,80)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x004F00BB
    .dw 0x005000C4
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(180,81), (196,80), (196,84)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005000C4
    .dw 0x005400C4
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(180,81), (196,84), (187,81)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005400C4
    .dw 0x005100BB
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(180,81), (174,82), (169,84)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005200AE
    .dw 0x005400A9
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(180,81), (169,84), (166,82)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005400A9
    .dw 0x005200A6
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(215,81), (218,83), (219,80)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005300DA
    .dw 0x005000DB
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(215,81), (219,80), (218,79)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005000DB
    .dw 0x004F00DA
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(215,81), (218,79), (215,79)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x004F00DA
    .dw 0x004F00D7
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(215,81), (215,79), (209,80)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x004F00D7
    .dw 0x005000D1
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(215,81), (209,80), (208,84)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005000D1
    .dw 0x005400D0
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(215,81), (208,84), (214,81)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005400D0
    .dw 0x005100D6
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(215,81), (217,81), (219,82)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005100D9
    .dw 0x005200DB
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(215,81), (219,82), (218,84)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005200DB
    .dw 0x005400DA
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(215,81), (218,84), (218,83)]
    .dw 0x20403020
    .dw 0x005100D7
    .dw 0x005400DA
    .dw 0x005300DA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(209,114), (208,117), (203,119)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x007500D0
    .dw 0x007700CB
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(209,114), (203,119), (192,118)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x007700CB
    .dw 0x007600C0
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(209,114), (192,118), (208,117)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x007600C0
    .dw 0x007500D0
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(209,114), (208,117), (203,91)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x007500D0
    .dw 0x005B00CB
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(209,114), (203,91), (204,96)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x005B00CB
    .dw 0x006000CC
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(209,114), (204,96), (205,101)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x006000CC
    .dw 0x006500CD
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(209,114), (205,101), (206,105)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x006500CD
    .dw 0x006900CE
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(209,114), (206,105), (208,109)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x006900CE
    .dw 0x006D00D0
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(209,114), (208,109), (209,114)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x006D00D0
    .dw 0x007200D1
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(209,114), (209,114), (207,118)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x007200D1
    .dw 0x007600CF
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(209,114), (207,118), (205,119)]
    .dw 0x207799DD
    .dw 0x007200D1
    .dw 0x007600CF
    .dw 0x007700CD
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(199,128), (182,132), (183,135)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008400B6
    .dw 0x008700B7
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(199,128), (183,135), (185,138)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008700B7
    .dw 0x008A00B9
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(199,128), (185,138), (189,141)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008A00B9
    .dw 0x008D00BD
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(199,128), (189,141), (193,143)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008D00BD
    .dw 0x008F00C1
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(199,128), (193,143), (197,143)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008F00C1
    .dw 0x008F00C5
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(199,128), (197,143), (200,142)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008F00C5
    .dw 0x008E00C8
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(199,128), (200,142), (202,139)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008E00C8
    .dw 0x008B00CA
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(199,128), (202,139), (202,136)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008B00CA
    .dw 0x008800CA
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(199,128), (202,136), (202,133)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008800CA
    .dw 0x008500CA
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(199,128), (202,133), (202,131)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008500CA
    .dw 0x008300CA
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(199,128), (202,131), (204,129)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008300CA
    .dw 0x008100CC
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(199,128), (204,129), (205,128)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008100CC
    .dw 0x008000CD
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(199,128), (205,128), (205,126)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008000CD
    .dw 0x007E00CD
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(199,128), (205,126), (204,125)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x007E00CD
    .dw 0x007D00CC
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(199,128), (204,125), (202,126)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x007D00CC
    .dw 0x007E00CA
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(199,128), (202,126), (198,125)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x007E00CA
    .dw 0x007D00C6
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(199,128), (198,125), (193,127)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x007D00C6
    .dw 0x007F00C1
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(199,128), (193,127), (189,128)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x007F00C1
    .dw 0x008000BD
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(199,128), (189,128), (185,130)]
    .dw 0x200000FF
    .dw 0x008000C7
    .dw 0x008000BD
    .dw 0x008200B9
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 28 (rec28, 95 polys) ----
Frame28_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(202,103), (202,67), (209,68)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004300CA
    .dw 0x004400D1
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(202,103), (209,68), (214,69)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004400D1
    .dw 0x004500D6
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(202,103), (214,69), (217,72)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004500D6
    .dw 0x004800D9
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(202,103), (217,72), (217,75)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004800D9
    .dw 0x004B00D9
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(202,103), (217,75), (216,80)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004B00D9
    .dw 0x005000D8
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(202,103), (213,85), (210,91)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x005500D5
    .dw 0x005B00D2
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(202,103), (210,91), (207,97)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x005B00D2
    .dw 0x006100CF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(202,103), (207,97), (206,103)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x006100CF
    .dw 0x006700CE
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(202,103), (206,103), (205,110)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x006700CE
    .dw 0x006E00CD
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(202,103), (205,110), (203,117)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x006E00CD
    .dw 0x007500CB
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(202,103), (203,117), (202,124)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x007500CB
    .dw 0x007C00CA
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(202,103), (202,124), (201,129)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x007C00CA
    .dw 0x008100C9
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(202,103), (201,129), (200,133)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008100C9
    .dw 0x008500C8
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(202,103), (200,133), (199,137)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008500C8
    .dw 0x008900C7
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(202,103), (199,137), (198,140)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008900C7
    .dw 0x008C00C6
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(202,103), (198,140), (195,142)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008C00C6
    .dw 0x008E00C3
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(202,103), (195,142), (191,144)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008E00C3
    .dw 0x009000BF
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(202,103), (191,144), (185,143)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x009000BF
    .dw 0x008F00B9
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(202,103), (185,143), (179,142)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008F00B9
    .dw 0x008E00B3
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(202,103), (179,142), (173,139)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008E00B3
    .dw 0x008B00AD
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(202,103), (173,139), (168,136)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008B00AD
    .dw 0x008800A8
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(202,103), (168,136), (161,131)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008800A8
    .dw 0x008300A1
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(202,103), (161,131), (156,126)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008300A1
    .dw 0x007E009C
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(202,103), (156,126), (152,118)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x007E009C
    .dw 0x00760098
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(202,103), (152,118), (149,110)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x00760098
    .dw 0x006E0095
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(202,103), (149,110), (149,102)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x006E0095
    .dw 0x00660095
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(202,103), (149,102), (150,95)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x00660095
    .dw 0x005F0096
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(202,103), (150,95), (151,88)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x005F0096
    .dw 0x00580097
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(202,103), (151,88), (154,81)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x00580097
    .dw 0x0051009A
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(202,103), (154,81), (158,76)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x0051009A
    .dw 0x004C009E
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(202,103), (158,76), (164,71)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004C009E
    .dw 0x004700A4
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(202,103), (164,71), (172,67)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004700A4
    .dw 0x004300AC
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(202,103), (172,67), (183,66)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004300AC
    .dw 0x004200B7
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(202,103), (183,66), (193,66)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004200B7
    .dw 0x004200C1
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(202,103), (193,66), (202,67)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004200C1
    .dw 0x004300CA
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (173,91), (175,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005B00AD
    .dw 0x005C00AF
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (175,92), (176,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005C00AF
    .dw 0x005D00B0
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (176,93), (178,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00B0
    .dw 0x005D00B2
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (178,93), (181,94)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00B2
    .dw 0x005E00B5
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (181,94), (184,94)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005E00B5
    .dw 0x005E00B8
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (184,94), (186,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005E00B8
    .dw 0x005D00BA
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (186,93), (188,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00BA
    .dw 0x005D00BC
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(208,92), (205,92), (207,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00D0
    .dw 0x005C00CD
    .dw 0x005D00CF
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(208,92), (207,93), (209,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00D0
    .dw 0x005D00CF
    .dw 0x005D00D1
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(208,92), (209,93), (211,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00D0
    .dw 0x005D00D1
    .dw 0x005D00D3
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(208,92), (212,93), (212,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00D0
    .dw 0x005D00D4
    .dw 0x005C00D4
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(208,92), (212,92), (213,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00D0
    .dw 0x005C00D4
    .dw 0x005B00D5
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(208,92), (213,91), (204,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00D0
    .dw 0x005B00D5
    .dw 0x005C00CC
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(180,81), (167,83), (173,80)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005300A7
    .dw 0x005000AD
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(180,81), (173,80), (179,79)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005000AD
    .dw 0x004F00B3
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(180,81), (179,79), (187,80)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x004F00B3
    .dw 0x005000BB
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(180,81), (187,80), (194,81)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005000BB
    .dw 0x005100C2
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(180,81), (194,81), (194,85)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005100C2
    .dw 0x005500C2
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(180,81), (194,85), (187,82)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005500C2
    .dw 0x005200BB
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(180,81), (175,82), (170,84)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005200AF
    .dw 0x005400AA
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(180,81), (170,84), (167,83)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005400AA
    .dw 0x005300A7
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(215,82), (218,84), (219,81)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005400DA
    .dw 0x005100DB
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(215,82), (219,81), (218,80)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005100DB
    .dw 0x005000DA
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(215,82), (218,80), (215,80)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005000DA
    .dw 0x005000D7
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(215,82), (215,80), (209,81)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005000D7
    .dw 0x005100D1
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(215,82), (209,81), (207,85)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005100D1
    .dw 0x005500CF
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(215,82), (207,85), (214,82)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005500CF
    .dw 0x005200D6
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(215,82), (217,82), (218,83)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005200D9
    .dw 0x005300DA
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(215,82), (218,83), (218,85)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005300DA
    .dw 0x005500DA
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(215,82), (218,85), (218,84)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005500DA
    .dw 0x005400DA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(205,111), (204,114), (200,116)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x007200CC
    .dw 0x007400C8
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(205,111), (200,116), (189,114)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x007400C8
    .dw 0x007200BD
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(205,111), (189,114), (206,114)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x007200BD
    .dw 0x007200CE
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(205,111), (206,114), (200,91)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x007200CE
    .dw 0x005B00C8
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(205,111), (200,91), (201,96)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x005B00C8
    .dw 0x006000C9
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(205,111), (201,96), (202,100)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x006000C9
    .dw 0x006400CA
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(205,111), (202,100), (203,103)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x006400CA
    .dw 0x006700CB
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(205,111), (203,103), (204,107)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x006700CB
    .dw 0x006B00CC
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(205,111), (204,107), (205,111)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x006B00CC
    .dw 0x006F00CD
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(205,111), (205,111), (203,116)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x006F00CD
    .dw 0x007400CB
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(205,111), (203,116), (201,116)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x007400CB
    .dw 0x007400C9
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(197,126), (182,124), (183,126)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x007C00B6
    .dw 0x007E00B7
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(197,126), (183,126), (185,128)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x007E00B7
    .dw 0x008000B9
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(197,126), (185,128), (188,130)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x008000B9
    .dw 0x008200BC
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(197,126), (188,130), (192,132)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x008200BC
    .dw 0x008400C0
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(197,126), (192,132), (196,132)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x008400C0
    .dw 0x008400C4
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(197,126), (196,132), (199,132)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x008400C4
    .dw 0x008400C7
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(197,126), (199,132), (201,130)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x008400C7
    .dw 0x008200C9
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(197,126), (201,130), (203,128)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x008200C9
    .dw 0x008000CB
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(197,126), (203,128), (204,126)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x008000CB
    .dw 0x007E00CC
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(197,126), (204,126), (204,124)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x007E00CC
    .dw 0x007C00CC
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(197,126), (204,124), (204,124)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x007C00CC
    .dw 0x007C00CC
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(197,126), (204,124), (204,123)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x007C00CC
    .dw 0x007B00CC
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(197,126), (204,123), (203,123)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x007B00CC
    .dw 0x007B00CB
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(197,126), (203,123), (201,122)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x007B00CB
    .dw 0x007A00C9
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(197,126), (201,122), (198,123)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x007A00C9
    .dw 0x007B00C6
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(197,126), (198,123), (194,122)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x007B00C6
    .dw 0x007A00C2
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(197,126), (194,122), (189,123)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x007A00C2
    .dw 0x007B00BD
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(197,126), (189,123), (186,123)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x007B00BD
    .dw 0x007B00BA
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(197,126), (186,123), (183,124)]
    .dw 0x200000FF
    .dw 0x007E00C5
    .dw 0x007B00BA
    .dw 0x007C00B7
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 29 (rec29, 98 polys) ----
Frame29_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(203,103), (202,67), (209,68)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x004300CA
    .dw 0x004400D1
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(203,103), (209,68), (214,69)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x004400D1
    .dw 0x004500D6
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(203,103), (214,69), (216,72)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x004500D6
    .dw 0x004800D8
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(203,103), (216,72), (217,76)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x004800D8
    .dw 0x004C00D9
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(203,103), (217,76), (215,80)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x004C00D9
    .dw 0x005000D7
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(203,103), (215,80), (213,85)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x005000D7
    .dw 0x005500D5
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(203,103), (213,85), (209,91)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x005500D5
    .dw 0x005B00D1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(203,103), (209,91), (207,97)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x005B00D1
    .dw 0x006100CF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(203,103), (207,97), (206,103)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x006100CF
    .dw 0x006700CE
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(203,103), (206,103), (204,110)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x006700CE
    .dw 0x006E00CC
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(203,103), (204,110), (203,117)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x006E00CC
    .dw 0x007500CB
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(203,103), (203,117), (202,123)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x007500CB
    .dw 0x007B00CA
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(203,103), (202,123), (202,128)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x007B00CA
    .dw 0x008000CA
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(203,103), (202,128), (200,133)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x008000CA
    .dw 0x008500C8
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(203,103), (200,133), (200,137)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x008500C8
    .dw 0x008900C8
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(203,103), (200,137), (199,140)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x008900C8
    .dw 0x008C00C7
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(203,103), (199,140), (196,142)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x008C00C7
    .dw 0x008E00C4
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(203,103), (196,142), (192,144)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x008E00C4
    .dw 0x009000C0
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(203,103), (192,144), (186,143)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x009000C0
    .dw 0x008F00BA
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(203,103), (186,143), (180,142)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x008F00BA
    .dw 0x008E00B4
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(203,103), (180,142), (174,139)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x008E00B4
    .dw 0x008B00AE
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(203,103), (174,139), (169,136)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x008B00AE
    .dw 0x008800A9
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(203,103), (169,136), (162,132)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x008800A9
    .dw 0x008400A2
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(203,103), (162,132), (157,126)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x008400A2
    .dw 0x007E009D
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(203,103), (157,126), (152,119)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x007E009D
    .dw 0x00770098
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(203,103), (152,119), (150,111)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x00770098
    .dw 0x006F0096
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(203,103), (150,111), (149,103)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x006F0096
    .dw 0x00670095
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(203,103), (149,103), (150,96)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x00670095
    .dw 0x00600096
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(203,103), (150,96), (151,89)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x00600096
    .dw 0x00590097
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(203,103), (151,89), (153,82)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x00590097
    .dw 0x00520099
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(203,103), (153,82), (157,77)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x00520099
    .dw 0x004D009D
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(203,103), (157,77), (164,72)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x004D009D
    .dw 0x004800A4
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(203,103), (164,72), (172,68)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x004800A4
    .dw 0x004400AC
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(203,103), (172,68), (182,67)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x004400AC
    .dw 0x004300B6
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(203,103), (182,67), (192,66)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x004300B6
    .dw 0x004200C0
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(203,103), (192,66), (202,67)]
    .dw 0x2099CCFF
    .dw 0x006700CB
    .dw 0x004200C0
    .dw 0x004300CA
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (173,91), (175,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005B00AD
    .dw 0x005C00AF
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (175,92), (176,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005C00AF
    .dw 0x005D00B0
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (176,93), (178,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00B0
    .dw 0x005D00B2
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (178,93), (181,94)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00B2
    .dw 0x005E00B5
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (181,94), (184,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005E00B5
    .dw 0x005D00B8
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (184,93), (186,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00B8
    .dw 0x005D00BA
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(181,92), (186,93), (188,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B5
    .dw 0x005D00BA
    .dw 0x005D00BC
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(208,92), (205,92), (206,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00D0
    .dw 0x005C00CD
    .dw 0x005D00CE
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(208,92), (206,93), (208,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00D0
    .dw 0x005D00CE
    .dw 0x005D00D0
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(208,92), (208,93), (211,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00D0
    .dw 0x005D00D0
    .dw 0x005D00D3
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(208,92), (211,93), (212,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00D0
    .dw 0x005D00D3
    .dw 0x005C00D4
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(208,92), (212,92), (213,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00D0
    .dw 0x005C00D4
    .dw 0x005B00D5
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(208,92), (213,91), (203,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00D0
    .dw 0x005B00D5
    .dw 0x005C00CB
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(180,81), (167,83), (172,80)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005300A7
    .dw 0x005000AC
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(180,81), (172,80), (179,79)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005000AC
    .dw 0x004F00B3
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(180,81), (179,79), (186,80)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x004F00B3
    .dw 0x005000BA
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(180,81), (186,80), (194,81)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005000BA
    .dw 0x005100C2
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(180,81), (194,81), (194,85)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005100C2
    .dw 0x005500C2
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(180,81), (194,85), (186,82)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005500C2
    .dw 0x005200BA
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(180,81), (186,82), (180,82)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005200BA
    .dw 0x005200B4
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(180,81), (180,82), (174,82)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005200B4
    .dw 0x005200AE
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(180,81), (174,82), (170,84)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005200AE
    .dw 0x005400AA
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(180,81), (170,84), (167,83)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005400AA
    .dw 0x005300A7
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(215,82), (218,84), (219,81)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005400DA
    .dw 0x005100DB
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(215,82), (219,81), (218,80)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005100DB
    .dw 0x005000DA
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(215,82), (218,80), (215,80)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005000DA
    .dw 0x005000D7
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(215,82), (215,80), (209,80)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005000D7
    .dw 0x005000D1
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(215,82), (209,80), (207,84)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005000D1
    .dw 0x005400CF
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(215,82), (207,84), (214,82)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005400CF
    .dw 0x005200D6
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(215,82), (217,82), (218,83)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005200D9
    .dw 0x005300DA
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(215,82), (218,83), (218,85)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005300DA
    .dw 0x005500DA
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(215,82), (218,85), (218,84)]
    .dw 0x20403020
    .dw 0x005200D7
    .dw 0x005500DA
    .dw 0x005400DA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(205,111), (205,114), (201,116)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x007200CD
    .dw 0x007400C9
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(205,111), (201,116), (190,114)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x007400C9
    .dw 0x007200BE
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(205,111), (190,114), (206,114)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x007200BE
    .dw 0x007200CE
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(205,111), (206,114), (201,91)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x007200CE
    .dw 0x005B00C9
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(205,111), (201,91), (201,96)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x005B00C9
    .dw 0x006000C9
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(205,111), (201,96), (203,99)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x006000C9
    .dw 0x006300CB
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(205,111), (203,99), (204,103)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x006300CB
    .dw 0x006700CC
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(205,111), (204,103), (205,107)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x006700CC
    .dw 0x006B00CD
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(205,111), (205,107), (205,111)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x006B00CD
    .dw 0x006F00CD
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(205,111), (205,111), (204,115)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x006F00CD
    .dw 0x007300CC
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(205,111), (204,115), (202,115)]
    .dw 0x207799DD
    .dw 0x006F00CD
    .dw 0x007300CC
    .dw 0x007300CA
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(196,124), (181,123), (183,125)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007B00B5
    .dw 0x007D00B7
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(196,124), (183,125), (185,127)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007D00B7
    .dw 0x007F00B9
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(196,124), (185,127), (188,130)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007F00B9
    .dw 0x008200BC
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(196,124), (188,130), (192,131)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x008200BC
    .dw 0x008300C0
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(196,124), (192,131), (196,132)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x008300C0
    .dw 0x008400C4
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(196,124), (196,132), (199,131)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x008400C4
    .dw 0x008300C7
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(196,124), (199,131), (201,130)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x008300C7
    .dw 0x008200C9
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(196,124), (201,130), (203,128)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x008200C9
    .dw 0x008000CB
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(196,124), (203,128), (203,126)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x008000CB
    .dw 0x007E00CB
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(196,124), (203,126), (204,124)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007E00CB
    .dw 0x007C00CC
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(196,124), (204,124), (204,123)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007C00CC
    .dw 0x007B00CC
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(196,124), (204,123), (203,122)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007B00CC
    .dw 0x007A00CB
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(196,124), (203,122), (202,122)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007A00CB
    .dw 0x007A00CA
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(196,124), (202,122), (200,121)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007A00CA
    .dw 0x007900C8
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(196,124), (200,121), (197,122)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007900C8
    .dw 0x007A00C5
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(196,124), (197,122), (194,121)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007A00C5
    .dw 0x007900C2
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(196,124), (194,121), (189,122)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007900C2
    .dw 0x007A00BD
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(196,124), (189,122), (186,122)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007A00BD
    .dw 0x007A00BA
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(196,124), (186,122), (183,122)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007A00BA
    .dw 0x007A00B7
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 30 (rec30, 100 polys) ----
Frame30_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(202,103), (202,67), (209,68)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004300CA
    .dw 0x004400D1
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(202,103), (209,68), (214,70)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004400D1
    .dw 0x004600D6
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(202,103), (214,70), (217,72)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004600D6
    .dw 0x004800D9
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(202,103), (217,72), (217,76)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004800D9
    .dw 0x004C00D9
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(202,103), (217,76), (216,81)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004C00D9
    .dw 0x005100D8
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(202,103), (216,81), (213,85)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x005100D8
    .dw 0x005500D5
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(202,103), (213,85), (210,91)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x005500D5
    .dw 0x005B00D2
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(202,103), (210,91), (207,97)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x005B00D2
    .dw 0x006100CF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(202,103), (207,97), (206,103)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x006100CF
    .dw 0x006700CE
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(202,103), (206,103), (205,110)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x006700CE
    .dw 0x006E00CD
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(202,103), (205,110), (203,117)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x006E00CD
    .dw 0x007500CB
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(202,103), (203,117), (202,123)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x007500CB
    .dw 0x007B00CA
    ; face[12] cmd=0x20 cor=0x99CCFF verts=[(202,103), (202,123), (201,128)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x007B00CA
    .dw 0x008000C9
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(202,103), (201,128), (200,133)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008000C9
    .dw 0x008500C8
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(202,103), (200,133), (199,137)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008500C8
    .dw 0x008900C7
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(202,103), (199,137), (197,140)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008900C7
    .dw 0x008C00C5
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(202,103), (197,140), (195,142)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008C00C5
    .dw 0x008E00C3
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(202,103), (195,142), (190,143)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008E00C3
    .dw 0x008F00BE
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(202,103), (190,143), (184,143)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008F00BE
    .dw 0x008F00B8
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(202,103), (184,143), (178,141)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008F00B8
    .dw 0x008D00B2
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(202,103), (178,141), (173,138)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008D00B2
    .dw 0x008A00AD
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(202,103), (173,138), (167,135)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008A00AD
    .dw 0x008700A7
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(202,103), (167,135), (161,130)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008700A7
    .dw 0x008200A1
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(202,103), (161,130), (155,125)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x008200A1
    .dw 0x007D009B
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(202,103), (155,125), (151,118)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x007D009B
    .dw 0x00760097
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(202,103), (151,118), (149,109)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x00760097
    .dw 0x006D0095
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(202,103), (149,109), (149,102)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x006D0095
    .dw 0x00660095
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(202,103), (149,102), (149,95)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x00660095
    .dw 0x005F0095
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(202,103), (149,95), (150,88)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x005F0095
    .dw 0x00580096
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(202,103), (150,88), (153,81)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x00580096
    .dw 0x00510099
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(202,103), (153,81), (157,76)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x00510099
    .dw 0x004C009D
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(202,103), (157,76), (164,71)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004C009D
    .dw 0x004700A4
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(202,103), (164,71), (172,68)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004700A4
    .dw 0x004400AC
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(202,103), (172,68), (182,66)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004400AC
    .dw 0x004200B6
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(202,103), (182,66), (192,66)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004200B6
    .dw 0x004200C0
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(202,103), (192,66), (202,67)]
    .dw 0x2099CCFF
    .dw 0x006700CA
    .dw 0x004200C0
    .dw 0x004300CA
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(180,92), (173,91), (174,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B4
    .dw 0x005B00AD
    .dw 0x005C00AE
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(180,92), (174,92), (176,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B4
    .dw 0x005C00AE
    .dw 0x005D00B0
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(180,92), (176,93), (178,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B4
    .dw 0x005D00B0
    .dw 0x005D00B2
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(180,92), (178,93), (181,94)]
    .dw 0x20FFFFFF
    .dw 0x005C00B4
    .dw 0x005D00B2
    .dw 0x005E00B5
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(180,92), (181,94), (183,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B4
    .dw 0x005E00B5
    .dw 0x005D00B7
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(180,92), (183,93), (185,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B4
    .dw 0x005D00B7
    .dw 0x005D00B9
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(180,92), (185,93), (187,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B4
    .dw 0x005D00B9
    .dw 0x005D00BB
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(207,92), (204,92), (206,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00CF
    .dw 0x005C00CC
    .dw 0x005D00CE
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(207,92), (206,93), (208,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00CF
    .dw 0x005D00CE
    .dw 0x005D00D0
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(207,92), (208,93), (210,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00CF
    .dw 0x005D00D0
    .dw 0x005D00D2
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(207,92), (210,93), (212,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00CF
    .dw 0x005D00D2
    .dw 0x005D00D4
    ; eyeR[6] cmd=0x20 cor=0xFFFFFF verts=[(207,92), (212,93), (212,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00CF
    .dw 0x005D00D4
    .dw 0x005C00D4
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(207,92), (212,92), (213,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00CF
    .dw 0x005C00D4
    .dw 0x005B00D5
    ; eyeR[8] cmd=0x20 cor=0xFFFFFF verts=[(207,92), (213,91), (203,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00CF
    .dw 0x005B00D5
    .dw 0x005C00CB
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(180,81), (167,83), (172,80)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005300A7
    .dw 0x005000AC
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(180,81), (172,80), (179,79)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005000AC
    .dw 0x004F00B3
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(180,81), (179,79), (186,80)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x004F00B3
    .dw 0x005000BA
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(180,81), (186,80), (194,81)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005000BA
    .dw 0x005100C2
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(180,81), (194,81), (194,85)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005100C2
    .dw 0x005500C2
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(180,81), (194,85), (186,82)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005500C2
    .dw 0x005200BA
    ; browL[6] cmd=0x20 cor=0x403020 verts=[(180,81), (186,82), (180,82)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005200BA
    .dw 0x005200B4
    ; browL[7] cmd=0x20 cor=0x403020 verts=[(180,81), (180,82), (174,82)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005200B4
    .dw 0x005200AE
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(180,81), (174,82), (169,84)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005200AE
    .dw 0x005400A9
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(180,81), (169,84), (167,83)]
    .dw 0x20403020
    .dw 0x005100B4
    .dw 0x005400A9
    .dw 0x005300A7
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(214,82), (218,84), (219,81)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005400DA
    .dw 0x005100DB
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(214,82), (219,81), (217,80)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005100DB
    .dw 0x005000D9
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(214,82), (217,80), (214,80)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005000D9
    .dw 0x005000D6
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(214,82), (214,80), (208,81)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005000D6
    .dw 0x005100D0
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(214,82), (208,81), (206,85)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005100D0
    .dw 0x005500CE
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(214,82), (206,85), (213,83)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005500CE
    .dw 0x005300D5
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(214,82), (213,83), (216,82)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005300D5
    .dw 0x005200D8
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(214,82), (216,82), (218,83)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005200D8
    .dw 0x005300DA
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(214,82), (218,83), (218,85)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005300DA
    .dw 0x005500DA
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(214,82), (218,85), (218,84)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005500DA
    .dw 0x005400DA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(204,111), (204,114), (199,116)]
    .dw 0x207799DD
    .dw 0x006F00CC
    .dw 0x007200CC
    .dw 0x007400C7
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(204,111), (199,116), (189,114)]
    .dw 0x207799DD
    .dw 0x006F00CC
    .dw 0x007400C7
    .dw 0x007200BD
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(204,111), (189,114), (205,114)]
    .dw 0x207799DD
    .dw 0x006F00CC
    .dw 0x007200BD
    .dw 0x007200CD
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(204,111), (205,114), (200,91)]
    .dw 0x207799DD
    .dw 0x006F00CC
    .dw 0x007200CD
    .dw 0x005B00C8
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(204,111), (200,91), (201,96)]
    .dw 0x207799DD
    .dw 0x006F00CC
    .dw 0x005B00C8
    .dw 0x006000C9
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(204,111), (201,96), (202,100)]
    .dw 0x207799DD
    .dw 0x006F00CC
    .dw 0x006000C9
    .dw 0x006400CA
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(204,111), (202,100), (203,103)]
    .dw 0x207799DD
    .dw 0x006F00CC
    .dw 0x006400CA
    .dw 0x006700CB
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(204,111), (203,103), (204,107)]
    .dw 0x207799DD
    .dw 0x006F00CC
    .dw 0x006700CB
    .dw 0x006B00CC
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(204,111), (204,107), (204,111)]
    .dw 0x207799DD
    .dw 0x006F00CC
    .dw 0x006B00CC
    .dw 0x006F00CC
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(204,111), (204,111), (202,115)]
    .dw 0x207799DD
    .dw 0x006F00CC
    .dw 0x006F00CC
    .dw 0x007300CA
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(204,111), (202,115), (201,116)]
    .dw 0x207799DD
    .dw 0x006F00CC
    .dw 0x007300CA
    .dw 0x007400C9
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(196,124), (180,122), (181,124)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007A00B4
    .dw 0x007C00B5
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(196,124), (181,124), (184,126)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007C00B5
    .dw 0x007E00B8
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(196,124), (184,126), (187,129)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007E00B8
    .dw 0x008100BB
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(196,124), (187,129), (191,130)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x008100BB
    .dw 0x008200BF
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(196,124), (191,130), (195,131)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x008200BF
    .dw 0x008300C3
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(196,124), (195,131), (198,130)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x008300C3
    .dw 0x008200C6
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(196,124), (198,130), (201,129)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x008200C6
    .dw 0x008100C9
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(196,124), (201,129), (202,127)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x008100C9
    .dw 0x007F00CA
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(196,124), (202,127), (203,125)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007F00CA
    .dw 0x007D00CB
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(196,124), (203,125), (203,123)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007D00CB
    .dw 0x007B00CB
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(196,124), (203,123), (203,123)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007B00CB
    .dw 0x007B00CB
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(196,124), (203,123), (203,122)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007B00CB
    .dw 0x007A00CB
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(196,124), (203,122), (202,121)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007A00CB
    .dw 0x007900CA
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(196,124), (202,121), (200,121)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007900CA
    .dw 0x007900C8
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(196,124), (200,121), (197,121)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007900C8
    .dw 0x007900C5
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(196,124), (197,121), (193,121)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007900C5
    .dw 0x007900C1
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(196,124), (193,121), (188,121)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007900C1
    .dw 0x007900BC
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(196,124), (188,121), (185,122)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007900BC
    .dw 0x007A00B9
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(196,124), (185,122), (182,122)]
    .dw 0x200000FF
    .dw 0x007C00C4
    .dw 0x007A00B9
    .dw 0x007A00B6
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 31 (rec31, 93 polys) ----
Frame31_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(201,103), (201,67), (208,68)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x004300C9
    .dw 0x004400D0
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(201,103), (208,68), (213,69)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x004400D0
    .dw 0x004500D5
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(201,103), (213,69), (216,72)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x004500D5
    .dw 0x004800D8
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(201,103), (216,72), (217,75)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x004800D8
    .dw 0x004B00D9
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(201,103), (217,75), (215,80)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x004B00D9
    .dw 0x005000D7
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(201,103), (215,80), (213,85)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x005000D7
    .dw 0x005500D5
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(201,103), (213,85), (210,91)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x005500D5
    .dw 0x005B00D2
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(201,103), (210,91), (207,97)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x005B00D2
    .dw 0x006100CF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(201,103), (207,97), (206,103)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x006100CF
    .dw 0x006700CE
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(201,103), (206,103), (204,109)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x006700CE
    .dw 0x006D00CC
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(201,103), (204,109), (203,117)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x006D00CC
    .dw 0x007500CB
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(201,103), (203,117), (201,123)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x007500CB
    .dw 0x007B00C9
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(201,103), (201,128), (199,133)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x008000C9
    .dw 0x008500C7
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(201,103), (199,133), (198,136)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x008500C7
    .dw 0x008800C6
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(201,103), (198,136), (197,139)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x008800C6
    .dw 0x008B00C5
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(201,103), (197,139), (194,142)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x008B00C5
    .dw 0x008E00C2
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(201,103), (194,142), (190,143)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x008E00C2
    .dw 0x008F00BE
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(201,103), (190,143), (184,143)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x008F00BE
    .dw 0x008F00B8
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(201,103), (184,143), (178,141)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x008F00B8
    .dw 0x008D00B2
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(201,103), (178,141), (172,138)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x008D00B2
    .dw 0x008A00AC
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(201,103), (172,138), (167,135)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x008A00AC
    .dw 0x008700A7
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(201,103), (167,135), (160,130)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x008700A7
    .dw 0x008200A0
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(201,103), (160,130), (155,125)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x008200A0
    .dw 0x007D009B
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(201,103), (155,125), (151,118)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x007D009B
    .dw 0x00760097
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(201,103), (151,118), (149,110)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x00760097
    .dw 0x006E0095
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(201,103), (149,110), (148,102)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x006E0095
    .dw 0x00660094
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(201,103), (148,102), (149,95)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x00660094
    .dw 0x005F0095
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(201,103), (149,95), (150,88)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x005F0095
    .dw 0x00580096
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(201,103), (150,88), (152,81)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x00580096
    .dw 0x00510098
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(201,103), (152,81), (156,76)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x00510098
    .dw 0x004C009C
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(201,103), (156,76), (163,71)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x004C009C
    .dw 0x004700A3
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(201,103), (163,71), (171,68)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x004700A3
    .dw 0x004400AB
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(201,103), (171,68), (181,66)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x004400AB
    .dw 0x004200B5
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(201,103), (181,66), (191,66)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x004200B5
    .dw 0x004200BF
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(201,103), (191,66), (201,67)]
    .dw 0x2099CCFF
    .dw 0x006700C9
    .dw 0x004200BF
    .dw 0x004300C9
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(179,92), (172,91), (173,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B3
    .dw 0x005B00AC
    .dw 0x005C00AD
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(179,92), (173,92), (175,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B3
    .dw 0x005C00AD
    .dw 0x005D00AF
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(179,92), (175,93), (177,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B3
    .dw 0x005D00AF
    .dw 0x005D00B1
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(179,92), (177,93), (180,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B3
    .dw 0x005D00B1
    .dw 0x005D00B4
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(179,92), (180,93), (182,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B3
    .dw 0x005D00B4
    .dw 0x005D00B6
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(179,92), (182,93), (185,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B3
    .dw 0x005D00B6
    .dw 0x005D00B9
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (203,91), (205,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005B00CB
    .dw 0x005C00CD
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (205,92), (207,93)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005C00CD
    .dw 0x005D00CF
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (207,93), (210,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005D00CF
    .dw 0x005C00D2
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (212,92), (212,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005C00D4
    .dw 0x005B00D4
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(178,81), (166,83), (171,80)]
    .dw 0x20403020
    .dw 0x005100B2
    .dw 0x005300A6
    .dw 0x005000AB
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(178,81), (171,80), (177,79)]
    .dw 0x20403020
    .dw 0x005100B2
    .dw 0x005000AB
    .dw 0x004F00B1
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(178,81), (177,79), (185,80)]
    .dw 0x20403020
    .dw 0x005100B2
    .dw 0x004F00B1
    .dw 0x005000B9
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(178,81), (185,80), (193,81)]
    .dw 0x20403020
    .dw 0x005100B2
    .dw 0x005000B9
    .dw 0x005100C1
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(178,81), (193,81), (193,85)]
    .dw 0x20403020
    .dw 0x005100B2
    .dw 0x005100C1
    .dw 0x005500C1
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(178,81), (193,85), (185,82)]
    .dw 0x20403020
    .dw 0x005100B2
    .dw 0x005500C1
    .dw 0x005200B9
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(178,81), (173,82), (168,84)]
    .dw 0x20403020
    .dw 0x005100B2
    .dw 0x005200AD
    .dw 0x005400A8
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(178,81), (168,84), (166,83)]
    .dw 0x20403020
    .dw 0x005100B2
    .dw 0x005400A8
    .dw 0x005300A6
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(214,82), (218,83), (218,81)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005300DA
    .dw 0x005100DA
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(214,82), (218,81), (217,80)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005100DA
    .dw 0x005000D9
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(214,82), (217,80), (213,80)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005000D9
    .dw 0x005000D5
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(214,82), (213,80), (208,81)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005000D5
    .dw 0x005100D0
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(214,82), (208,81), (206,85)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005100D0
    .dw 0x005500CE
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(214,82), (206,85), (212,83)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005500CE
    .dw 0x005300D4
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(214,82), (212,83), (216,82)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005300D4
    .dw 0x005200D8
    ; browR[7] cmd=0x20 cor=0x403020 verts=[(214,82), (216,82), (217,83)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005200D8
    .dw 0x005300D9
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(214,82), (217,83), (217,85)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005300D9
    .dw 0x005500D9
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(214,82), (217,85), (218,83)]
    .dw 0x20403020
    .dw 0x005200D6
    .dw 0x005500D9
    .dw 0x005300DA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(203,111), (203,114), (199,116)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x007200CB
    .dw 0x007400C7
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(203,111), (199,116), (188,113)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x007400C7
    .dw 0x007100BC
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(203,111), (188,113), (205,113)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x007100BC
    .dw 0x007100CD
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(203,111), (205,113), (199,91)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x007100CD
    .dw 0x005B00C7
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(203,111), (199,91), (200,96)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x005B00C7
    .dw 0x006000C8
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(203,111), (200,96), (201,99)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x006000C8
    .dw 0x006300C9
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(203,111), (201,99), (202,103)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x006300C9
    .dw 0x006700CA
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(203,111), (202,103), (203,107)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x006700CA
    .dw 0x006B00CB
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(203,111), (203,107), (203,111)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x006B00CB
    .dw 0x006F00CB
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(203,111), (203,111), (201,115)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x006F00CB
    .dw 0x007300C9
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(203,111), (201,115), (200,115)]
    .dw 0x207799DD
    .dw 0x006F00CB
    .dw 0x007300C9
    .dw 0x007300C8
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(195,125), (179,123), (181,125)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x007B00B3
    .dw 0x007D00B5
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(195,125), (181,125), (183,127)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x007D00B5
    .dw 0x007F00B7
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(195,125), (183,127), (187,129)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x007F00B7
    .dw 0x008100BB
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(195,125), (187,129), (191,131)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x008100BB
    .dw 0x008300BF
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(195,125), (191,131), (195,131)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x008300BF
    .dw 0x008300C3
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(195,125), (195,131), (198,131)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x008300C3
    .dw 0x008300C6
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(195,125), (198,131), (200,129)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x008300C6
    .dw 0x008100C8
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(195,125), (200,129), (201,127)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x008100C8
    .dw 0x007F00C9
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(195,125), (201,127), (202,125)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x007F00C9
    .dw 0x007D00CA
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(195,125), (202,125), (202,124)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x007D00CA
    .dw 0x007C00CA
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(195,125), (202,124), (202,123)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x007C00CA
    .dw 0x007B00CA
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(195,125), (202,123), (202,123)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x007B00CA
    .dw 0x007B00CA
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(195,125), (202,123), (201,122)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x007B00CA
    .dw 0x007A00C9
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(195,125), (201,122), (200,121)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x007A00C9
    .dw 0x007900C8
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(195,125), (200,121), (197,122)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x007900C8
    .dw 0x007A00C5
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(195,125), (197,122), (193,121)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x007A00C5
    .dw 0x007900C1
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(195,125), (193,121), (188,122)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x007900C1
    .dw 0x007A00BC
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(195,125), (188,122), (184,122)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x007A00BC
    .dw 0x007A00B8
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(195,125), (184,122), (181,123)]
    .dw 0x200000FF
    .dw 0x007D00C3
    .dw 0x007A00B8
    .dw 0x007B00B5
    .dw 0xFFFFFFFF              ; FIM DO FRAME

; ---- Frame 32 (rec32, 96 polys) ----
Frame32_Data:
    ; face[0] cmd=0x20 cor=0x99CCFF verts=[(200,102), (200,67), (207,67)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x004300C8
    .dw 0x004300CF
    ; face[1] cmd=0x20 cor=0x99CCFF verts=[(200,102), (207,67), (213,69)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x004300CF
    .dw 0x004500D5
    ; face[2] cmd=0x20 cor=0x99CCFF verts=[(200,102), (213,69), (216,72)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x004500D5
    .dw 0x004800D8
    ; face[3] cmd=0x20 cor=0x99CCFF verts=[(200,102), (216,72), (216,75)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x004800D8
    .dw 0x004B00D8
    ; face[4] cmd=0x20 cor=0x99CCFF verts=[(200,102), (216,75), (215,80)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x004B00D8
    .dw 0x005000D7
    ; face[5] cmd=0x20 cor=0x99CCFF verts=[(200,102), (215,80), (213,85)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x005000D7
    .dw 0x005500D5
    ; face[6] cmd=0x20 cor=0x99CCFF verts=[(200,102), (213,85), (209,91)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x005500D5
    .dw 0x005B00D1
    ; face[7] cmd=0x20 cor=0x99CCFF verts=[(200,102), (209,91), (207,97)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x005B00D1
    .dw 0x006100CF
    ; face[8] cmd=0x20 cor=0x99CCFF verts=[(200,102), (207,97), (205,103)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x006100CF
    .dw 0x006700CD
    ; face[9] cmd=0x20 cor=0x99CCFF verts=[(200,102), (205,103), (204,109)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x006700CD
    .dw 0x006D00CC
    ; face[10] cmd=0x20 cor=0x99CCFF verts=[(200,102), (204,109), (202,117)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x006D00CC
    .dw 0x007500CA
    ; face[11] cmd=0x20 cor=0x99CCFF verts=[(200,102), (202,117), (200,123)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x007500CA
    .dw 0x007B00C8
    ; face[13] cmd=0x20 cor=0x99CCFF verts=[(200,102), (200,128), (198,133)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x008000C8
    .dw 0x008500C6
    ; face[14] cmd=0x20 cor=0x99CCFF verts=[(200,102), (198,133), (197,136)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x008500C6
    .dw 0x008800C5
    ; face[15] cmd=0x20 cor=0x99CCFF verts=[(200,102), (197,136), (195,139)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x008800C5
    .dw 0x008B00C3
    ; face[16] cmd=0x20 cor=0x99CCFF verts=[(200,102), (195,139), (193,142)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x008B00C3
    .dw 0x008E00C1
    ; face[17] cmd=0x20 cor=0x99CCFF verts=[(200,102), (193,142), (188,143)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x008E00C1
    .dw 0x008F00BC
    ; face[18] cmd=0x20 cor=0x99CCFF verts=[(200,102), (188,143), (182,143)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x008F00BC
    .dw 0x008F00B6
    ; face[19] cmd=0x20 cor=0x99CCFF verts=[(200,102), (182,143), (176,141)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x008F00B6
    .dw 0x008D00B0
    ; face[20] cmd=0x20 cor=0x99CCFF verts=[(200,102), (176,141), (171,138)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x008D00B0
    .dw 0x008A00AB
    ; face[21] cmd=0x20 cor=0x99CCFF verts=[(200,102), (171,138), (165,135)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x008A00AB
    .dw 0x008700A5
    ; face[22] cmd=0x20 cor=0x99CCFF verts=[(200,102), (165,135), (159,130)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x008700A5
    .dw 0x0082009F
    ; face[23] cmd=0x20 cor=0x99CCFF verts=[(200,102), (159,130), (154,124)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x0082009F
    .dw 0x007C009A
    ; face[24] cmd=0x20 cor=0x99CCFF verts=[(200,102), (154,124), (149,117)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x007C009A
    .dw 0x00750095
    ; face[25] cmd=0x20 cor=0x99CCFF verts=[(200,102), (149,117), (147,109)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x00750095
    .dw 0x006D0093
    ; face[26] cmd=0x20 cor=0x99CCFF verts=[(200,102), (147,109), (147,102)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x006D0093
    .dw 0x00660093
    ; face[27] cmd=0x20 cor=0x99CCFF verts=[(200,102), (147,102), (148,95)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x00660093
    .dw 0x005F0094
    ; face[28] cmd=0x20 cor=0x99CCFF verts=[(200,102), (148,95), (149,88)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x005F0094
    .dw 0x00580095
    ; face[29] cmd=0x20 cor=0x99CCFF verts=[(200,102), (149,88), (151,81)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x00580095
    .dw 0x00510097
    ; face[30] cmd=0x20 cor=0x99CCFF verts=[(200,102), (151,81), (155,75)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x00510097
    .dw 0x004B009B
    ; face[31] cmd=0x20 cor=0x99CCFF verts=[(200,102), (155,75), (162,71)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x004B009B
    .dw 0x004700A2
    ; face[32] cmd=0x20 cor=0x99CCFF verts=[(200,102), (162,71), (170,67)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x004700A2
    .dw 0x004300AA
    ; face[33] cmd=0x20 cor=0x99CCFF verts=[(200,102), (170,67), (180,66)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x004300AA
    .dw 0x004200B4
    ; face[34] cmd=0x20 cor=0x99CCFF verts=[(200,102), (180,66), (190,66)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x004200B4
    .dw 0x004200BE
    ; face[35] cmd=0x20 cor=0x99CCFF verts=[(200,102), (190,66), (200,67)]
    .dw 0x2099CCFF
    .dw 0x006600C8
    .dw 0x004200BE
    .dw 0x004300C8
    ; eyeL[0] cmd=0x20 cor=0xFFFFFF verts=[(178,92), (170,91), (171,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B2
    .dw 0x005B00AA
    .dw 0x005C00AB
    ; eyeL[1] cmd=0x20 cor=0xFFFFFF verts=[(178,92), (171,92), (173,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B2
    .dw 0x005C00AB
    .dw 0x005D00AD
    ; eyeL[2] cmd=0x20 cor=0xFFFFFF verts=[(178,92), (173,93), (175,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B2
    .dw 0x005D00AD
    .dw 0x005D00AF
    ; eyeL[3] cmd=0x20 cor=0xFFFFFF verts=[(178,92), (175,93), (178,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B2
    .dw 0x005D00AF
    .dw 0x005D00B2
    ; eyeL[4] cmd=0x20 cor=0xFFFFFF verts=[(178,92), (178,93), (181,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B2
    .dw 0x005D00B2
    .dw 0x005D00B5
    ; eyeL[5] cmd=0x20 cor=0xFFFFFF verts=[(178,92), (181,93), (183,93)]
    .dw 0x20FFFFFF
    .dw 0x005C00B2
    .dw 0x005D00B5
    .dw 0x005D00B7
    ; eyeL[6] cmd=0x20 cor=0xFFFFFF verts=[(178,92), (183,93), (185,92)]
    .dw 0x20FFFFFF
    .dw 0x005C00B2
    .dw 0x005D00B7
    .dw 0x005C00B9
    ; eyeL[8] cmd=0x20 cor=0xFFFFFF verts=[(178,92), (186,92), (170,91)]
    .dw 0x20FFFFFF
    .dw 0x005C00B2
    .dw 0x005C00BA
    .dw 0x005B00AA
    ; eyeR[1] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (202,91), (203,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005B00CA
    .dw 0x005C00CB
    ; eyeR[2] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (203,92), (205,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005C00CB
    .dw 0x005C00CD
    ; eyeR[3] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (205,92), (207,93)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005C00CD
    .dw 0x005D00CF
    ; eyeR[4] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (207,93), (209,93)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005D00CF
    .dw 0x005D00D1
    ; eyeR[5] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (209,93), (211,92)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005D00D1
    .dw 0x005C00D3
    ; eyeR[7] cmd=0x20 cor=0xFFFFFF verts=[(207,91), (212,92), (212,91)]
    .dw 0x20FFFFFF
    .dw 0x005B00CF
    .dw 0x005C00D4
    .dw 0x005B00D4
    ; browL[0] cmd=0x20 cor=0x403020 verts=[(177,82), (164,83), (169,80)]
    .dw 0x20403020
    .dw 0x005200B1
    .dw 0x005300A4
    .dw 0x005000A9
    ; browL[1] cmd=0x20 cor=0x403020 verts=[(177,82), (169,80), (176,79)]
    .dw 0x20403020
    .dw 0x005200B1
    .dw 0x005000A9
    .dw 0x004F00B0
    ; browL[2] cmd=0x20 cor=0x403020 verts=[(177,82), (176,79), (183,80)]
    .dw 0x20403020
    .dw 0x005200B1
    .dw 0x004F00B0
    .dw 0x005000B7
    ; browL[3] cmd=0x20 cor=0x403020 verts=[(177,82), (183,80), (191,81)]
    .dw 0x20403020
    .dw 0x005200B1
    .dw 0x005000B7
    .dw 0x005100BF
    ; browL[4] cmd=0x20 cor=0x403020 verts=[(177,82), (191,81), (191,86)]
    .dw 0x20403020
    .dw 0x005200B1
    .dw 0x005100BF
    .dw 0x005600BF
    ; browL[5] cmd=0x20 cor=0x403020 verts=[(177,82), (191,86), (183,83)]
    .dw 0x20403020
    .dw 0x005200B1
    .dw 0x005600BF
    .dw 0x005300B7
    ; browL[8] cmd=0x20 cor=0x403020 verts=[(177,82), (171,83), (167,84)]
    .dw 0x20403020
    .dw 0x005200B1
    .dw 0x005300AB
    .dw 0x005400A7
    ; browL[9] cmd=0x20 cor=0x403020 verts=[(177,82), (167,84), (164,83)]
    .dw 0x20403020
    .dw 0x005200B1
    .dw 0x005400A7
    .dw 0x005300A4
    ; browR[0] cmd=0x20 cor=0x403020 verts=[(213,82), (218,83), (218,81)]
    .dw 0x20403020
    .dw 0x005200D5
    .dw 0x005300DA
    .dw 0x005100DA
    ; browR[1] cmd=0x20 cor=0x403020 verts=[(213,82), (218,81), (216,80)]
    .dw 0x20403020
    .dw 0x005200D5
    .dw 0x005100DA
    .dw 0x005000D8
    ; browR[2] cmd=0x20 cor=0x403020 verts=[(213,82), (216,80), (213,80)]
    .dw 0x20403020
    .dw 0x005200D5
    .dw 0x005000D8
    .dw 0x005000D5
    ; browR[3] cmd=0x20 cor=0x403020 verts=[(213,82), (213,80), (207,81)]
    .dw 0x20403020
    .dw 0x005200D5
    .dw 0x005000D5
    .dw 0x005100CF
    ; browR[4] cmd=0x20 cor=0x403020 verts=[(213,82), (207,81), (205,85)]
    .dw 0x20403020
    .dw 0x005200D5
    .dw 0x005100CF
    .dw 0x005500CD
    ; browR[5] cmd=0x20 cor=0x403020 verts=[(213,82), (205,85), (212,83)]
    .dw 0x20403020
    .dw 0x005200D5
    .dw 0x005500CD
    .dw 0x005300D4
    ; browR[6] cmd=0x20 cor=0x403020 verts=[(213,82), (212,83), (215,83)]
    .dw 0x20403020
    .dw 0x005200D5
    .dw 0x005300D4
    .dw 0x005300D7
    ; browR[8] cmd=0x20 cor=0x403020 verts=[(213,82), (217,84), (217,85)]
    .dw 0x20403020
    .dw 0x005200D5
    .dw 0x005400D9
    .dw 0x005500D9
    ; browR[9] cmd=0x20 cor=0x403020 verts=[(213,82), (217,85), (218,83)]
    .dw 0x20403020
    .dw 0x005200D5
    .dw 0x005500D9
    .dw 0x005300DA
    ; nose[0] cmd=0x20 cor=0x7799DD verts=[(202,110), (201,113), (197,115)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x007100C9
    .dw 0x007300C5
    ; nose[1] cmd=0x20 cor=0x7799DD verts=[(202,110), (197,115), (186,113)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x007300C5
    .dw 0x007100BA
    ; nose[2] cmd=0x20 cor=0x7799DD verts=[(202,110), (186,113), (204,113)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x007100BA
    .dw 0x007100CC
    ; nose[3] cmd=0x20 cor=0x7799DD verts=[(202,110), (204,113), (198,91)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x007100CC
    .dw 0x005B00C6
    ; nose[4] cmd=0x20 cor=0x7799DD verts=[(202,110), (198,91), (199,95)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x005B00C6
    .dw 0x005F00C7
    ; nose[5] cmd=0x20 cor=0x7799DD verts=[(202,110), (199,95), (200,99)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x005F00C7
    .dw 0x006300C8
    ; nose[6] cmd=0x20 cor=0x7799DD verts=[(202,110), (200,99), (200,102)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x006300C8
    .dw 0x006600C8
    ; nose[7] cmd=0x20 cor=0x7799DD verts=[(202,110), (200,102), (201,106)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x006600C8
    .dw 0x006A00C9
    ; nose[8] cmd=0x20 cor=0x7799DD verts=[(202,110), (201,106), (202,110)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x006A00C9
    .dw 0x006E00CA
    ; nose[9] cmd=0x20 cor=0x7799DD verts=[(202,110), (202,110), (200,115)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x006E00CA
    .dw 0x007300C8
    ; nose[10] cmd=0x20 cor=0x7799DD verts=[(202,110), (200,115), (199,115)]
    .dw 0x207799DD
    .dw 0x006E00CA
    .dw 0x007300C8
    .dw 0x007300C7
    ; mouth[0] cmd=0x20 cor=0x0000FF verts=[(194,125), (178,123), (180,125)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x007B00B2
    .dw 0x007D00B4
    ; mouth[1] cmd=0x20 cor=0x0000FF verts=[(194,125), (180,125), (182,127)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x007D00B4
    .dw 0x007F00B6
    ; mouth[2] cmd=0x20 cor=0x0000FF verts=[(194,125), (182,127), (185,129)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x007F00B6
    .dw 0x008100B9
    ; mouth[3] cmd=0x20 cor=0x0000FF verts=[(194,125), (185,129), (189,131)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x008100B9
    .dw 0x008300BD
    ; mouth[4] cmd=0x20 cor=0x0000FF verts=[(194,125), (189,131), (194,131)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x008300BD
    .dw 0x008300C2
    ; mouth[5] cmd=0x20 cor=0x0000FF verts=[(194,125), (194,131), (197,130)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x008300C2
    .dw 0x008200C5
    ; mouth[6] cmd=0x20 cor=0x0000FF verts=[(194,125), (197,130), (199,129)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x008200C5
    .dw 0x008100C7
    ; mouth[7] cmd=0x20 cor=0x0000FF verts=[(194,125), (199,129), (201,127)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x008100C7
    .dw 0x007F00C9
    ; mouth[8] cmd=0x20 cor=0x0000FF verts=[(194,125), (201,127), (201,125)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x007F00C9
    .dw 0x007D00C9
    ; mouth[9] cmd=0x20 cor=0x0000FF verts=[(194,125), (201,125), (202,124)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x007D00C9
    .dw 0x007C00CA
    ; mouth[10] cmd=0x20 cor=0x0000FF verts=[(194,125), (202,124), (202,123)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x007C00CA
    .dw 0x007B00CA
    ; mouth[11] cmd=0x20 cor=0x0000FF verts=[(194,125), (202,123), (201,122)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x007B00CA
    .dw 0x007A00C9
    ; mouth[12] cmd=0x20 cor=0x0000FF verts=[(194,125), (201,122), (200,122)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x007A00C9
    .dw 0x007A00C8
    ; mouth[13] cmd=0x20 cor=0x0000FF verts=[(194,125), (200,122), (198,121)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x007A00C8
    .dw 0x007900C6
    ; mouth[14] cmd=0x20 cor=0x0000FF verts=[(194,125), (198,121), (195,122)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x007900C6
    .dw 0x007A00C3
    ; mouth[15] cmd=0x20 cor=0x0000FF verts=[(194,125), (195,122), (191,121)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x007A00C3
    .dw 0x007900BF
    ; mouth[16] cmd=0x20 cor=0x0000FF verts=[(194,125), (191,121), (187,122)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x007900BF
    .dw 0x007A00BB
    ; mouth[17] cmd=0x20 cor=0x0000FF verts=[(194,125), (187,122), (183,123)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x007A00BB
    .dw 0x007B00B7
    ; mouth[18] cmd=0x20 cor=0x0000FF verts=[(194,125), (183,123), (180,123)]
    .dw 0x200000FF
    .dw 0x007D00C2
    .dw 0x007B00B7
    .dw 0x007B00B4
    .dw 0xFFFFFFFF              ; FIM DO FRAME


ProgramEnd:
.close