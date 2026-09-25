
; ============================================================
; PSX Face Renderer - Gerado automaticamente
; Baseado nas especificações PSXSPX
; ============================================================

.psx
.create "\RelPSX\FaceRenderer.exe", 0x80010000-0x800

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

ProgramStart:
    ; ============================================================
    ; Inicialização da GPU
    ; ============================================================
    lui     t3, 0x1F80              ; IO_BASE = 1F800000h
    
    ; Reset GPU - GP1(00h)
    li      t0, 0x00000000
    sw      t0, 0x1814(t3)
    
    ; Display Enable - GP1(03h)
    li      t0, 0x03000000
    sw      t0, 0x1814(t3)
    
    ; Display Mode 320x240 16bpp NTSC - GP1(08h)
    li      t0, 0x08000001
    sw      t0, 0x1814(t3)
    
    ; H Display Range - GP1(06h)
    li      t0, 0x06C60260
    sw      t0, 0x1814(t3)
    
    ; V Display Range - GP1(07h)
    li      t0, 0x07042018
    sw      t0, 0x1814(t3)
    
    ; Drawing Area Top-Left - GP0(E3h)
    li      t0, 0xE3000000
    sw      t0, 0x1810(t3)
    
    ; Drawing Area Bottom-Right - GP0(E4h)
    li      t0, 0xE403BD3F
    sw      t0, 0x1810(t3)
    
    ; Drawing Offset - GP0(E5h)
    li      t0, 0xE5000000
    sw      t0, 0x1810(t3)
    
    li      sp, 0x801FFF00
    
    ; ============================================================
    ; Limpar tela (fundo preto)
    ; GP0(02h) - Fill Rectangle in VRAM
    ; ============================================================
    li      t0, 0x02000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00000000              ; Top-left (0,0)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00140              ; Height=240, Width=320
    sw      t0, 0x1810(t3)


; ============================================================
; Renderização da Malha Facial
; Total de polígonos: 78
; ============================================================

    ; --- Polígono 0 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x0046009B   ; V1 (155,70)
    sw      t0, 0x1810(t3)
    li      t0, 0x004600A6   ; V2 (166,70)
    sw      t0, 0x1810(t3)

    ; --- Polígono 1 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x004600A6   ; V1 (166,70)
    sw      t0, 0x1810(t3)
    li      t0, 0x004700AF   ; V2 (175,71)
    sw      t0, 0x1810(t3)

    ; --- Polígono 2 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x004700AF   ; V1 (175,71)
    sw      t0, 0x1810(t3)
    li      t0, 0x004900B6   ; V2 (182,73)
    sw      t0, 0x1810(t3)

    ; --- Polígono 3 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x004900B6   ; V1 (182,73)
    sw      t0, 0x1810(t3)
    li      t0, 0x004C00BB   ; V2 (187,76)
    sw      t0, 0x1810(t3)

    ; --- Polígono 4 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x004C00BB   ; V1 (187,76)
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BD   ; V2 (189,80)
    sw      t0, 0x1810(t3)

    ; --- Polígono 5 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BD   ; V1 (189,80)
    sw      t0, 0x1810(t3)
    li      t0, 0x005500BE   ; V2 (190,85)
    sw      t0, 0x1810(t3)

    ; --- Polígono 6 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x005500BE   ; V1 (190,85)
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00BD   ; V2 (189,92)
    sw      t0, 0x1810(t3)

    ; --- Polígono 7 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00BD   ; V1 (189,92)
    sw      t0, 0x1810(t3)
    li      t0, 0x006200BC   ; V2 (188,98)
    sw      t0, 0x1810(t3)

    ; --- Polígono 8 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x006200BC   ; V1 (188,98)
    sw      t0, 0x1810(t3)
    li      t0, 0x006900BB   ; V2 (187,105)
    sw      t0, 0x1810(t3)

    ; --- Polígono 9 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x006900BB   ; V1 (187,105)
    sw      t0, 0x1810(t3)
    li      t0, 0x007100BA   ; V2 (186,113)
    sw      t0, 0x1810(t3)

    ; --- Polígono 10 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x007100BA   ; V1 (186,113)
    sw      t0, 0x1810(t3)
    li      t0, 0x007900B7   ; V2 (183,121)
    sw      t0, 0x1810(t3)

    ; --- Polígono 11 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x007900B7   ; V1 (183,121)
    sw      t0, 0x1810(t3)
    li      t0, 0x008100B4   ; V2 (180,129)
    sw      t0, 0x1810(t3)

    ; --- Polígono 12 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x008100B4   ; V1 (180,129)
    sw      t0, 0x1810(t3)
    li      t0, 0x008700B0   ; V2 (176,135)
    sw      t0, 0x1810(t3)

    ; --- Polígono 13 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x008700B0   ; V1 (176,135)
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00AC   ; V2 (172,141)
    sw      t0, 0x1810(t3)

    ; --- Polígono 14 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00AC   ; V1 (172,141)
    sw      t0, 0x1810(t3)
    li      t0, 0x009100A8   ; V2 (168,145)
    sw      t0, 0x1810(t3)

    ; --- Polígono 15 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x009100A8   ; V1 (168,145)
    sw      t0, 0x1810(t3)
    li      t0, 0x009600A4   ; V2 (164,150)
    sw      t0, 0x1810(t3)

    ; --- Polígono 16 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x009600A4   ; V1 (164,150)
    sw      t0, 0x1810(t3)
    li      t0, 0x0098009F   ; V2 (159,152)
    sw      t0, 0x1810(t3)

    ; --- Polígono 17 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x0098009F   ; V1 (159,152)
    sw      t0, 0x1810(t3)
    li      t0, 0x00990099   ; V2 (153,153)
    sw      t0, 0x1810(t3)

    ; --- Polígono 18 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x00990099   ; V1 (153,153)
    sw      t0, 0x1810(t3)
    li      t0, 0x00980093   ; V2 (147,152)
    sw      t0, 0x1810(t3)

    ; --- Polígono 19 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x00980093   ; V1 (147,152)
    sw      t0, 0x1810(t3)
    li      t0, 0x0095008E   ; V2 (142,149)
    sw      t0, 0x1810(t3)

    ; --- Polígono 20 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x0095008E   ; V1 (142,149)
    sw      t0, 0x1810(t3)
    li      t0, 0x0090008A   ; V2 (138,144)
    sw      t0, 0x1810(t3)

    ; --- Polígono 21 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x0090008A   ; V1 (138,144)
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0087   ; V2 (135,139)
    sw      t0, 0x1810(t3)

    ; --- Polígono 22 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0087   ; V1 (135,139)
    sw      t0, 0x1810(t3)
    li      t0, 0x00850083   ; V2 (131,133)
    sw      t0, 0x1810(t3)

    ; --- Polígono 23 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x00850083   ; V1 (131,133)
    sw      t0, 0x1810(t3)
    li      t0, 0x007F007F   ; V2 (127,127)
    sw      t0, 0x1810(t3)

    ; --- Polígono 24 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x007F007F   ; V1 (127,127)
    sw      t0, 0x1810(t3)
    li      t0, 0x0077007C   ; V2 (124,119)
    sw      t0, 0x1810(t3)

    ; --- Polígono 25 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x0077007C   ; V1 (124,119)
    sw      t0, 0x1810(t3)
    li      t0, 0x006E007A   ; V2 (122,110)
    sw      t0, 0x1810(t3)

    ; --- Polígono 26 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x006E007A   ; V1 (122,110)
    sw      t0, 0x1810(t3)
    li      t0, 0x00670079   ; V2 (121,103)
    sw      t0, 0x1810(t3)

    ; --- Polígono 27 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x00670079   ; V1 (121,103)
    sw      t0, 0x1810(t3)
    li      t0, 0x00600078   ; V2 (120,96)
    sw      t0, 0x1810(t3)

    ; --- Polígono 28 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x00600078   ; V1 (120,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x00590078   ; V2 (120,89)
    sw      t0, 0x1810(t3)

    ; --- Polígono 29 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x00590078   ; V1 (120,89)
    sw      t0, 0x1810(t3)
    li      t0, 0x00530078   ; V2 (120,83)
    sw      t0, 0x1810(t3)

    ; --- Polígono 30 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x00530078   ; V1 (120,83)
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0079   ; V2 (121,78)
    sw      t0, 0x1810(t3)

    ; --- Polígono 31 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0079   ; V1 (121,78)
    sw      t0, 0x1810(t3)
    li      t0, 0x004A007B   ; V2 (123,74)
    sw      t0, 0x1810(t3)

    ; --- Polígono 32 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x004A007B   ; V1 (123,74)
    sw      t0, 0x1810(t3)
    li      t0, 0x00470080   ; V2 (128,71)
    sw      t0, 0x1810(t3)

    ; --- Polígono 33 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x00470080   ; V1 (128,71)
    sw      t0, 0x1810(t3)
    li      t0, 0x00460087   ; V2 (135,70)
    sw      t0, 0x1810(t3)

    ; --- Polígono 34 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x00460087   ; V1 (135,70)
    sw      t0, 0x1810(t3)
    li      t0, 0x00450090   ; V2 (144,69)
    sw      t0, 0x1810(t3)

    ; --- Polígono 35 ---
    li      t0, 0x20FFCC99
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V0 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x00450090   ; V1 (144,69)
    sw      t0, 0x1810(t3)
    li      t0, 0x0046009B   ; V2 (155,70)
    sw      t0, 0x1810(t3)

    ; --- Polígono 36 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600089   ; V0 (137,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0082   ; V1 (130,95)
    sw      t0, 0x1810(t3)
    li      t0, 0x00600083   ; V2 (131,96)
    sw      t0, 0x1810(t3)

    ; --- Polígono 37 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600089   ; V0 (137,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x00610085   ; V1 (133,97)
    sw      t0, 0x1810(t3)
    li      t0, 0x00620086   ; V2 (134,98)
    sw      t0, 0x1810(t3)

    ; --- Polígono 38 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600089   ; V0 (137,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x00620089   ; V1 (137,98)
    sw      t0, 0x1810(t3)
    li      t0, 0x0062008C   ; V2 (140,98)
    sw      t0, 0x1810(t3)

    ; --- Polígono 39 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600089   ; V0 (137,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x0062008E   ; V1 (142,98)
    sw      t0, 0x1810(t3)
    li      t0, 0x00620090   ; V2 (144,98)
    sw      t0, 0x1810(t3)

    ; --- Polígono 40 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600089   ; V0 (137,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x00620090   ; V1 (144,98)
    sw      t0, 0x1810(t3)
    li      t0, 0x0061008F   ; V2 (143,97)
    sw      t0, 0x1810(t3)

    ; --- Polígono 41 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600089   ; V0 (137,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x0060008D   ; V1 (141,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x005F008A   ; V2 (138,95)
    sw      t0, 0x1810(t3)

    ; --- Polígono 42 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600089   ; V0 (137,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0088   ; V1 (136,94)
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0085   ; V2 (133,94)
    sw      t0, 0x1810(t3)

    ; --- Polígono 43 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600089   ; V0 (137,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0083   ; V1 (131,95)
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0082   ; V2 (130,95)
    sw      t0, 0x1810(t3)

    ; --- Polígono 44 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006100AA   ; V0 (170,97)
    sw      t0, 0x1810(t3)
    li      t0, 0x006300A3   ; V1 (163,99)
    sw      t0, 0x1810(t3)
    li      t0, 0x006200A4   ; V2 (164,98)
    sw      t0, 0x1810(t3)

    ; --- Polígono 45 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006100AA   ; V0 (170,97)
    sw      t0, 0x1810(t3)
    li      t0, 0x006200A5   ; V1 (165,98)
    sw      t0, 0x1810(t3)
    li      t0, 0x006200A8   ; V2 (168,98)
    sw      t0, 0x1810(t3)

    ; --- Polígono 46 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006100AA   ; V0 (170,97)
    sw      t0, 0x1810(t3)
    li      t0, 0x006300AB   ; V1 (171,99)
    sw      t0, 0x1810(t3)
    li      t0, 0x006200AE   ; V2 (174,98)
    sw      t0, 0x1810(t3)

    ; --- Polígono 47 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006100AA   ; V0 (170,97)
    sw      t0, 0x1810(t3)
    li      t0, 0x006200B0   ; V1 (176,98)
    sw      t0, 0x1810(t3)
    li      t0, 0x006100B1   ; V2 (177,97)
    sw      t0, 0x1810(t3)

    ; --- Polígono 48 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006100AA   ; V0 (170,97)
    sw      t0, 0x1810(t3)
    li      t0, 0x006000B2   ; V1 (178,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x006000B2   ; V2 (178,96)
    sw      t0, 0x1810(t3)

    ; --- Polígono 49 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006100AA   ; V0 (170,97)
    sw      t0, 0x1810(t3)
    li      t0, 0x006000B1   ; V1 (177,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x006000B0   ; V2 (176,96)
    sw      t0, 0x1810(t3)

    ; --- Polígono 50 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006100AA   ; V0 (170,97)
    sw      t0, 0x1810(t3)
    li      t0, 0x006000AD   ; V1 (173,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x006000AA   ; V2 (170,96)
    sw      t0, 0x1810(t3)

    ; --- Polígono 51 ---
    li      t0, 0x20FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006100AA   ; V0 (170,97)
    sw      t0, 0x1810(t3)
    li      t0, 0x006100A7   ; V1 (167,97)
    sw      t0, 0x1810(t3)
    li      t0, 0x006200A4   ; V2 (164,98)
    sw      t0, 0x1810(t3)

    ; --- Polígono 52 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x0058007E   ; V0 (126,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x0057007C   ; V1 (124,87)
    sw      t0, 0x1810(t3)
    li      t0, 0x0056007F   ; V2 (127,86)
    sw      t0, 0x1810(t3)

    ; --- Polígono 53 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x0058007E   ; V0 (126,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x00560083   ; V1 (131,86)
    sw      t0, 0x1810(t3)
    li      t0, 0x0058008A   ; V2 (138,88)
    sw      t0, 0x1810(t3)

    ; --- Polígono 54 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x0058007E   ; V0 (126,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x005B0092   ; V1 (146,91)
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0093   ; V2 (147,95)
    sw      t0, 0x1810(t3)

    ; --- Polígono 55 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x0058007E   ; V0 (126,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x005B008A   ; V1 (138,91)
    sw      t0, 0x1810(t3)
    li      t0, 0x00590084   ; V2 (132,89)
    sw      t0, 0x1810(t3)

    ; --- Polígono 56 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x0058007E   ; V0 (126,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x00590080   ; V1 (128,89)
    sw      t0, 0x1810(t3)
    li      t0, 0x005A007D   ; V2 (125,90)
    sw      t0, 0x1810(t3)

    ; --- Polígono 57 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x005800B9   ; V0 (185,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x005800BB   ; V1 (187,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x005600B9   ; V2 (185,86)
    sw      t0, 0x1810(t3)

    ; --- Polígono 58 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x005800B9   ; V0 (185,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x005600B4   ; V1 (180,86)
    sw      t0, 0x1810(t3)
    li      t0, 0x005700AD   ; V2 (173,87)
    sw      t0, 0x1810(t3)

    ; --- Polígono 59 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x005800B9   ; V0 (185,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x005900A5   ; V1 (165,89)
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00A3   ; V2 (163,93)
    sw      t0, 0x1810(t3)

    ; --- Polígono 60 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x005800B9   ; V0 (185,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00AC   ; V1 (172,90)
    sw      t0, 0x1810(t3)
    li      t0, 0x005900B3   ; V2 (179,89)
    sw      t0, 0x1810(t3)

    ; --- Polígono 61 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x005800B9   ; V0 (185,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x005900B7   ; V1 (183,89)
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00B9   ; V2 (185,90)
    sw      t0, 0x1810(t3)

    ; --- Polígono 62 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0099   ; V0 (153,122)
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V1 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V2 (153,125)
    sw      t0, 0x1810(t3)

    ; --- Polígono 63 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0099   ; V0 (153,122)
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0099   ; V1 (153,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x0078008E   ; V2 (142,120)
    sw      t0, 0x1810(t3)

    ; --- Polígono 64 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0099   ; V0 (153,122)
    sw      t0, 0x1810(t3)
    li      t0, 0x0078008E   ; V1 (142,120)
    sw      t0, 0x1810(t3)
    li      t0, 0x007900A4   ; V2 (164,121)
    sw      t0, 0x1810(t3)

    ; --- Polígono 65 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0099   ; V0 (153,122)
    sw      t0, 0x1810(t3)
    li      t0, 0x007900A4   ; V1 (164,121)
    sw      t0, 0x1810(t3)
    li      t0, 0x0062009A   ; V2 (154,98)
    sw      t0, 0x1810(t3)

    ; --- Polígono 66 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0099   ; V0 (153,122)
    sw      t0, 0x1810(t3)
    li      t0, 0x0062009A   ; V1 (154,98)
    sw      t0, 0x1810(t3)
    li      t0, 0x0067009A   ; V2 (154,103)
    sw      t0, 0x1810(t3)

    ; --- Polígono 67 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0099   ; V0 (153,122)
    sw      t0, 0x1810(t3)
    li      t0, 0x0067009A   ; V1 (154,103)
    sw      t0, 0x1810(t3)
    li      t0, 0x006C009A   ; V2 (154,108)
    sw      t0, 0x1810(t3)

    ; --- Polígono 68 ---
    li      t0, 0x20202020
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0099   ; V0 (153,122)
    sw      t0, 0x1810(t3)
    li      t0, 0x006C009A   ; V1 (154,108)
    sw      t0, 0x1810(t3)
    li      t0, 0x0070009A   ; V2 (154,112)
    sw      t0, 0x1810(t3)

    ; --- Polígono 69 ---
    li      t0, 0x28FF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009A   ; V0 (154,131)
    sw      t0, 0x1810(t3)
    li      t0, 0x007E0089   ; V1 (137,126)
    sw      t0, 0x1810(t3)
    li      t0, 0x0082008A   ; V2 (138,130)
    sw      t0, 0x1810(t3)
    li      t0, 0x0086008C   ; V3 (140,134)
    sw      t0, 0x1810(t3)

    ; --- Polígono 70 ---
    li      t0, 0x28FF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009A   ; V0 (154,131)
    sw      t0, 0x1810(t3)
    li      t0, 0x0086008C   ; V1 (140,134)
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008F   ; V2 (143,138)
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0094   ; V3 (148,141)
    sw      t0, 0x1810(t3)

    ; --- Polígono 71 ---
    li      t0, 0x28FF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009A   ; V0 (154,131)
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0094   ; V1 (148,141)
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0099   ; V2 (153,141)
    sw      t0, 0x1810(t3)
    li      t0, 0x008D009E   ; V3 (158,141)
    sw      t0, 0x1810(t3)

    ; --- Polígono 72 ---
    li      t0, 0x28FF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009A   ; V0 (154,131)
    sw      t0, 0x1810(t3)
    li      t0, 0x008D009E   ; V1 (158,141)
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00A2   ; V2 (162,139)
    sw      t0, 0x1810(t3)
    li      t0, 0x008700A5   ; V3 (165,135)
    sw      t0, 0x1810(t3)

    ; --- Polígono 73 ---
    li      t0, 0x28FF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009A   ; V0 (154,131)
    sw      t0, 0x1810(t3)
    li      t0, 0x008700A5   ; V1 (165,135)
    sw      t0, 0x1810(t3)
    li      t0, 0x008300A8   ; V2 (168,131)
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00AA   ; V3 (170,127)
    sw      t0, 0x1810(t3)

    ; --- Polígono 74 ---
    li      t0, 0x28FF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009A   ; V0 (154,131)
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00AA   ; V1 (170,127)
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00A8   ; V2 (168,127)
    sw      t0, 0x1810(t3)
    li      t0, 0x008000A6   ; V3 (166,128)
    sw      t0, 0x1810(t3)

    ; --- Polígono 75 ---
    li      t0, 0x28FF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009A   ; V0 (154,131)
    sw      t0, 0x1810(t3)
    li      t0, 0x008000A6   ; V1 (166,128)
    sw      t0, 0x1810(t3)
    li      t0, 0x008000A4   ; V2 (164,128)
    sw      t0, 0x1810(t3)
    li      t0, 0x008000A0   ; V3 (160,128)
    sw      t0, 0x1810(t3)

    ; --- Polígono 76 ---
    li      t0, 0x28FF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009A   ; V0 (154,131)
    sw      t0, 0x1810(t3)
    li      t0, 0x008000A0   ; V1 (160,128)
    sw      t0, 0x1810(t3)
    li      t0, 0x0081009B   ; V2 (155,129)
    sw      t0, 0x1810(t3)
    li      t0, 0x00800096   ; V3 (150,128)
    sw      t0, 0x1810(t3)

    ; --- Polígono 77 ---
    li      t0, 0x28FF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009A   ; V0 (154,131)
    sw      t0, 0x1810(t3)
    li      t0, 0x00800096   ; V1 (150,128)
    sw      t0, 0x1810(t3)
    li      t0, 0x007F0091   ; V2 (145,127)
    sw      t0, 0x1810(t3)
    li      t0, 0x007E008E   ; V3 (142,126)
    sw      t0, 0x1810(t3)


    ; ============================================================
    ; Loop de exibição
    ; ============================================================
DisplayLoop:
    j       DisplayLoop
    nop

ProgramEnd:
