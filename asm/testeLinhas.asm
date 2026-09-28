.psx
.create "D:\Codes\PSXASM\RelPSX", 0x80010000-0x800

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
; Inicializa��o da GPU
; ============================================================
    lui     t3, 0x1F80                  ; IO_BASE

    ; Reset GPU
    li      t0, 0x00000000
    sw      t0, 0x1814(t3)
    ; Display Enable
    li      t0, 0x03000000
    sw      t0, 0x1814(t3)
    ; Display Mode 320x240 16bpp NTSC
    li      t0, 0x08000001
    sw      t0, 0x1814(t3)
    ; H Display Range
    li      t0, 0x06C60260
    sw      t0, 0x1814(t3)
    ; V Display Range
    li      t0, 0x07042018
    sw      t0, 0x1814(t3)

    ; Texpage
    li      t0, 0xE1000400
    sw      t0, 0x1810(t3)
    ; Drawing Area TL
    li      t0, 0xE3000000
    sw      t0, 0x1810(t3)
    ; Drawing Area BR
    li      t0, 0xE403BD3F
    sw      t0, 0x1810(t3)
    ; Drawing Offset
    li      t0, 0xE5000000
    sw      t0, 0x1810(t3)

    li      sp, 0x801FFF00

; ============================================================
; Limpar tela (fundo preto)
; ============================================================
    li      t0, 0x02000000              ; Fill Rectangle, preto
    sw      t0, 0x1810(t3)
    li      t0, 0x00000000              ; Top-left (0,0)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00140              ; Height=240, Width=320
    sw      t0, 0x1810(t3)

; ============================================================
; Desenhar linhas (m�todo: poly-line otimizado)
; ============================================================

    ; --- Linha 0: (211,46) -> (104,115) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002E00D3
    sw      t0, 0x1810(t3)
    li      t0, 0x00730068
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1: 7 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001A00FD              ; V0 (253,26)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B200F7              ; V1 (247,178)
    sw      t0, 0x1810(t3)
    li      t0, 0x001A00FC              ; V2 (252,26)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B200F5              ; V3 (245,178)
    sw      t0, 0x1810(t3)
    li      t0, 0x001A00FA              ; V4 (250,26)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B200F4              ; V5 (244,178)
    sw      t0, 0x1810(t3)
    li      t0, 0x001A00F8              ; V6 (248,26)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 2: (287,24) -> (280,181) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0018011F
    sw      t0, 0x1810(t3)
    li      t0, 0x00B50118
    sw      t0, 0x1810(t3)

    ; --- Linha 3: (283,24) -> (276,181) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0018011B
    sw      t0, 0x1810(t3)
    li      t0, 0x00B50114
    sw      t0, 0x1810(t3)

    ; --- Poly-line 4: 3 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00180117              ; V0 (279,24)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B50110              ; V1 (272,181)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D50115              ; V2 (277,213)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 5: 3 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00170113              ; V0 (275,23)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B4010C              ; V1 (268,180)
    sw      t0, 0x1810(t3)
    li      t0, 0x00730114              ; V2 (276,115)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 6: 3 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0017010F              ; V0 (271,23)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B40108              ; V1 (264,180)
    sw      t0, 0x1810(t3)
    li      t0, 0x00730111              ; V2 (273,115)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 7: (267,23) -> (260,180) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0017010B
    sw      t0, 0x1810(t3)
    li      t0, 0x00B40104
    sw      t0, 0x1810(t3)

    ; --- Poly-line 8: 8 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800E3              ; V0 (227,184)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B60052              ; V1 (82,182)
    sw      t0, 0x1810(t3)
    li      t0, 0x00A0004C              ; V2 (76,160)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B50054              ; V3 (84,181)
    sw      t0, 0x1810(t3)
    li      t0, 0x009F004E              ; V4 (78,159)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B50055              ; V5 (85,181)
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0050              ; V6 (80,159)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B40057              ; V7 (87,180)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 9: (227,180) -> (82,178) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400E3
    sw      t0, 0x1810(t3)
    li      t0, 0x00B20052
    sw      t0, 0x1810(t3)

    ; --- Linha 10: (227,176) -> (82,174) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B000E3
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0052
    sw      t0, 0x1810(t3)

    ; --- Linha 11: (228,173) -> (82,170) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00E4
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0052
    sw      t0, 0x1810(t3)

    ; --- Linha 12: (228,169) -> (82,166) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900E4
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60052
    sw      t0, 0x1810(t3)

    ; --- Poly-line 13: 3 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500E4              ; V0 (228,165)
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20052              ; V1 (82,162)
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200E2              ; V2 (226,162)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 14: 3 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00E2              ; V0 (226,159)
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0051              ; V1 (81,158)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B000C3              ; V2 (195,176)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 15: (226,156) -> (81,155) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00E2
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0051
    sw      t0, 0x1810(t3)

    ; --- Linha 16: (227,154) -> (82,153) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x009A00E3
    sw      t0, 0x1810(t3)
    li      t0, 0x00990052
    sw      t0, 0x1810(t3)

    ; --- Linha 17: (227,151) -> (82,150) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x009700E3
    sw      t0, 0x1810(t3)
    li      t0, 0x00960052
    sw      t0, 0x1810(t3)

    ; --- Linha 18: (227,148) -> (82,147) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x009400E3
    sw      t0, 0x1810(t3)
    li      t0, 0x00930052
    sw      t0, 0x1810(t3)

    ; --- Linha 19: (224,143) -> (80,143) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00E0
    sw      t0, 0x1810(t3)
    li      t0, 0x008F0050
    sw      t0, 0x1810(t3)

    ; --- Linha 20: (224,141) -> (80,141) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00E0
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0050
    sw      t0, 0x1810(t3)

    ; --- Linha 21: (224,138) -> (80,138) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00E0
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0050
    sw      t0, 0x1810(t3)

    ; --- Linha 22: (224,136) -> (80,136) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008800E0
    sw      t0, 0x1810(t3)
    li      t0, 0x00880050
    sw      t0, 0x1810(t3)

    ; --- Linha 23: (224,133) -> (80,133) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008500E0
    sw      t0, 0x1810(t3)
    li      t0, 0x00850050
    sw      t0, 0x1810(t3)

    ; --- Linha 24: (224,131) -> (80,131) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008300E0
    sw      t0, 0x1810(t3)
    li      t0, 0x00830050
    sw      t0, 0x1810(t3)

    ; --- Linha 25: (220,127) -> (79,127) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00DC
    sw      t0, 0x1810(t3)
    li      t0, 0x007F004F
    sw      t0, 0x1810(t3)

    ; --- Linha 26: (220,125) -> (79,126) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00DC
    sw      t0, 0x1810(t3)
    li      t0, 0x007E004F
    sw      t0, 0x1810(t3)

    ; --- Linha 27: (220,124) -> (79,124) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00DC
    sw      t0, 0x1810(t3)
    li      t0, 0x007C004F
    sw      t0, 0x1810(t3)

    ; --- Linha 28: (220,122) -> (79,123) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00DC
    sw      t0, 0x1810(t3)
    li      t0, 0x007B004F
    sw      t0, 0x1810(t3)

    ; --- Linha 29: (220,121) -> (79,121) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007900DC
    sw      t0, 0x1810(t3)
    li      t0, 0x0079004F
    sw      t0, 0x1810(t3)

    ; --- Poly-line 30: 3 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007700DC              ; V0 (220,119)
    sw      t0, 0x1810(t3)
    li      t0, 0x0078004F              ; V1 (79,120)
    sw      t0, 0x1810(t3)
    li      t0, 0x00ED0150              ; V2 (336,237)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 31: 7 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006B005A              ; V0 (90,107)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B80059              ; V1 (89,184)
    sw      t0, 0x1810(t3)
    li      t0, 0x006B0059              ; V2 (89,107)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B80057              ; V3 (87,184)
    sw      t0, 0x1810(t3)
    li      t0, 0x006A0058              ; V4 (88,106)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B70055              ; V5 (85,183)
    sw      t0, 0x1810(t3)
    li      t0, 0x006A0056              ; V6 (86,106)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 32: 8 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A0004E              ; V0 (78,160)
    sw      t0, 0x1810(t3)
    li      t0, 0x0060004E              ; V1 (78,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x00A0004F              ; V2 (79,160)
    sw      t0, 0x1810(t3)
    li      t0, 0x00600050              ; V3 (80,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10050              ; V4 (80,161)
    sw      t0, 0x1810(t3)
    li      t0, 0x00600052              ; V5 (82,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10052              ; V6 (82,161)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B100C3              ; V7 (195,177)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 33: 7 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00890046              ; V0 (70,137)
    sw      t0, 0x1810(t3)
    li      t0, 0x009E004F              ; V1 (79,158)
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0045              ; V2 (69,138)
    sw      t0, 0x1810(t3)
    li      t0, 0x009F004D              ; V3 (77,159)
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0043              ; V4 (67,139)
    sw      t0, 0x1810(t3)
    li      t0, 0x00A0004C              ; V5 (76,160)
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0041              ; V6 (65,140)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 34: 7 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006C0047              ; V0 (71,108)
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0046              ; V1 (70,139)
    sw      t0, 0x1810(t3)
    li      t0, 0x006C0046              ; V2 (70,108)
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0044              ; V3 (68,139)
    sw      t0, 0x1810(t3)
    li      t0, 0x006B0044              ; V4 (68,107)
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0043              ; V5 (67,138)
    sw      t0, 0x1810(t3)
    li      t0, 0x006B0042              ; V6 (66,107)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 35: 7 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0053              ; V0 (83,78)
    sw      t0, 0x1810(t3)
    li      t0, 0x006B0047              ; V1 (71,107)
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0052              ; V2 (82,78)
    sw      t0, 0x1810(t3)
    li      t0, 0x006B0045              ; V3 (69,107)
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0051              ; V4 (81,77)
    sw      t0, 0x1810(t3)
    li      t0, 0x006A0044              ; V5 (68,106)
    sw      t0, 0x1810(t3)
    li      t0, 0x004D004F              ; V6 (79,77)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 36: 6 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005C0070              ; V0 (112,92)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B3006E              ; V1 (110,179)
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006F              ; V2 (111,92)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B3006D              ; V3 (109,179)
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006D              ; V4 (109,92)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B3006B              ; V5 (107,179)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 37: 9 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005000A1              ; V0 (161,80)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C800A6              ; V1 (166,200)
    sw      t0, 0x1810(t3)
    li      t0, 0x005000A0              ; V2 (160,80)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C800A5              ; V3 (165,200)
    sw      t0, 0x1810(t3)
    li      t0, 0x0050009E              ; V4 (158,80)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C800A3              ; V5 (163,200)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C800C9              ; V6 (201,200)
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF0096              ; V7 (150,207)
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF00C5              ; V8 (197,207)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 38: (201,61) -> (210,201) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x00C900D2
    sw      t0, 0x1810(t3)

    ; --- Linha 39: (199,61) -> (208,201) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00C7
    sw      t0, 0x1810(t3)
    li      t0, 0x00C900D0
    sw      t0, 0x1810(t3)

    ; --- Linha 40: (198,61) -> (207,201) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00C6
    sw      t0, 0x1810(t3)
    li      t0, 0x00C900CF
    sw      t0, 0x1810(t3)

    ; --- Linha 41: (196,61) -> (205,201) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x00C900CD
    sw      t0, 0x1810(t3)

    ; --- Linha 42: (194,61) -> (203,201) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x00C900CB
    sw      t0, 0x1810(t3)

    ; --- Poly-line 43: 3 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00DF              ; V0 (223,60)
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF00DB              ; V1 (219,207)
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF00A5              ; V2 (165,207)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 44: (221,60) -> (217,207) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00DD
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF00D9
    sw      t0, 0x1810(t3)

    ; --- Linha 45: (220,60) -> (215,207) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00DC
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF00D7
    sw      t0, 0x1810(t3)

    ; --- Linha 46: (218,60) -> (213,207) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00DA
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF00D5
    sw      t0, 0x1810(t3)

    ; --- Linha 47: (216,60) -> (211,207) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00D8
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF00D3
    sw      t0, 0x1810(t3)

    ; --- Linha 48: (233,57) -> (230,198) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003900E9
    sw      t0, 0x1810(t3)
    li      t0, 0x00C600E6
    sw      t0, 0x1810(t3)

    ; --- Linha 49: (231,57) -> (228,198) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003900E7
    sw      t0, 0x1810(t3)
    li      t0, 0x00C600E4
    sw      t0, 0x1810(t3)

    ; --- Poly-line 50: 7 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003900E6              ; V0 (230,57)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C600E2              ; V1 (226,198)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C600C4              ; V2 (196,198)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C60096              ; V3 (150,198)
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00C7              ; V4 (199,190)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C1009D              ; V5 (157,193)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D90086              ; V6 (134,217)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 51: (228,56) -> (224,197) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003800E4
    sw      t0, 0x1810(t3)
    li      t0, 0x00C500E0
    sw      t0, 0x1810(t3)

    ; --- Linha 52: (226,56) -> (222,197) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003800E2
    sw      t0, 0x1810(t3)
    li      t0, 0x00C500DE
    sw      t0, 0x1810(t3)

    ; --- Linha 53: (174,84) -> (279,76) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005400AE
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0117
    sw      t0, 0x1810(t3)

    ; --- Linha 54: (174,86) -> (279,78) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005600AE
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0117
    sw      t0, 0x1810(t3)

    ; --- Linha 55: (174,88) -> (279,80) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005800AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00500117
    sw      t0, 0x1810(t3)

    ; --- Linha 56: (174,90) -> (279,82) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00520117
    sw      t0, 0x1810(t3)

    ; --- Linha 57: (174,92) -> (279,84) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00540117
    sw      t0, 0x1810(t3)

    ; --- Linha 58: (174,93) -> (281,83) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00530119
    sw      t0, 0x1810(t3)

    ; --- Linha 59: (174,95) -> (281,85) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00550119
    sw      t0, 0x1810(t3)

    ; --- Linha 60: (175,97) -> (282,87) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006100AF
    sw      t0, 0x1810(t3)
    li      t0, 0x0057011A
    sw      t0, 0x1810(t3)

    ; --- Linha 61: (175,99) -> (282,89) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006300AF
    sw      t0, 0x1810(t3)
    li      t0, 0x0059011A
    sw      t0, 0x1810(t3)

    ; --- Linha 62: (175,101) -> (282,91) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006500AF
    sw      t0, 0x1810(t3)
    li      t0, 0x005B011A
    sw      t0, 0x1810(t3)

    ; --- Linha 63: (175,101) -> (280,93) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006500AF
    sw      t0, 0x1810(t3)
    li      t0, 0x005D0118
    sw      t0, 0x1810(t3)

    ; --- Linha 64: (175,103) -> (280,95) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006700AF
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0118
    sw      t0, 0x1810(t3)

    ; --- Poly-line 65: 4 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006900AF              ; V0 (175,105)
    sw      t0, 0x1810(t3)
    li      t0, 0x00610119              ; V1 (281,97)
    sw      t0, 0x1810(t3)
    li      t0, 0x00550110              ; V2 (272,85)
    sw      t0, 0x1810(t3)
    li      t0, 0x00550037              ; V3 (55,85)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 66: (175,106) -> (281,98) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006A00AF
    sw      t0, 0x1810(t3)
    li      t0, 0x00620119
    sw      t0, 0x1810(t3)

    ; --- Linha 67: (175,108) -> (281,100) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006C00AF
    sw      t0, 0x1810(t3)
    li      t0, 0x00640119
    sw      t0, 0x1810(t3)

    ; --- Linha 68: (177,109) -> (278,101) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006D00B1
    sw      t0, 0x1810(t3)
    li      t0, 0x00650116
    sw      t0, 0x1810(t3)

    ; --- Linha 69: (177,111) -> (278,103) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00B1
    sw      t0, 0x1810(t3)
    li      t0, 0x00670116
    sw      t0, 0x1810(t3)

    ; --- Poly-line 70: 3 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007100B1              ; V0 (177,113)
    sw      t0, 0x1810(t3)
    li      t0, 0x00690116              ; V1 (278,105)
    sw      t0, 0x1810(t3)
    li      t0, 0x00A6010E              ; V2 (270,166)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 71: (177,114) -> (278,107) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007200B1
    sw      t0, 0x1810(t3)
    li      t0, 0x006B0116
    sw      t0, 0x1810(t3)

    ; --- Linha 72: (177,116) -> (278,109) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007400B1
    sw      t0, 0x1810(t3)
    li      t0, 0x006D0116
    sw      t0, 0x1810(t3)

    ; --- Linha 73: (186,123) -> (277,110) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00BA
    sw      t0, 0x1810(t3)
    li      t0, 0x006E0115
    sw      t0, 0x1810(t3)

    ; --- Poly-line 74: 3 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00BB              ; V0 (187,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x00700115              ; V1 (277,112)
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB0110              ; V2 (272,235)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 75: 4 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00BB              ; V0 (187,127)
    sw      t0, 0x1810(t3)
    li      t0, 0x00720116              ; V1 (278,114)
    sw      t0, 0x1810(t3)
    li      t0, 0x00250110              ; V2 (272,37)
    sw      t0, 0x1810(t3)
    li      t0, 0x0018010D              ; V3 (269,24)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 76: 4 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008000BB              ; V0 (187,128)
    sw      t0, 0x1810(t3)
    li      t0, 0x00740116              ; V1 (278,116)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B6010D              ; V2 (269,182)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D60112              ; V3 (274,214)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 77: 3 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008200BC              ; V0 (188,130)
    sw      t0, 0x1810(t3)
    li      t0, 0x00760116              ; V1 (278,118)
    sw      t0, 0x1810(t3)
    li      t0, 0x006A00E0              ; V2 (224,106)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 78: 3 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008600C2              ; V0 (194,134)
    sw      t0, 0x1810(t3)
    li      t0, 0x00760115              ; V1 (277,118)
    sw      t0, 0x1810(t3)
    li      t0, 0x006A00F6              ; V2 (246,106)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 79: 3 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008800C3              ; V0 (195,136)
    sw      t0, 0x1810(t3)
    li      t0, 0x00780115              ; V1 (277,120)
    sw      t0, 0x1810(t3)
    li      t0, 0x006D00F5              ; V2 (245,109)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 80: (195,138) -> (278,122) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00C3
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0116
    sw      t0, 0x1810(t3)

    ; --- Linha 81: (195,139) -> (278,123) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00C3
    sw      t0, 0x1810(t3)
    li      t0, 0x007B0116
    sw      t0, 0x1810(t3)

    ; --- Linha 82: (196,141) -> (278,125) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0116
    sw      t0, 0x1810(t3)

    ; --- Poly-line 83: 6 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00C4              ; V0 (196,61)
    sw      t0, 0x1810(t3)
    li      t0, 0x008500D5              ; V1 (213,133)
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00C4              ; V2 (196,61)
    sw      t0, 0x1810(t3)
    li      t0, 0x008600D5              ; V3 (213,134)
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00C3              ; V4 (195,62)
    sw      t0, 0x1810(t3)
    li      t0, 0x008600D4              ; V5 (212,134)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 84: 6 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00C2              ; V0 (194,63)
    sw      t0, 0x1810(t3)
    li      t0, 0x003700D2              ; V1 (210,55)
    sw      t0, 0x1810(t3)
    li      t0, 0x004000C2              ; V2 (194,64)
    sw      t0, 0x1810(t3)
    li      t0, 0x003800D2              ; V3 (210,56)
    sw      t0, 0x1810(t3)
    li      t0, 0x004000C2              ; V4 (194,64)
    sw      t0, 0x1810(t3)
    li      t0, 0x003800D2              ; V5 (210,56)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 85: 11 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003500D6              ; V0 (214,53)
    sw      t0, 0x1810(t3)
    li      t0, 0x003700EC              ; V1 (236,55)
    sw      t0, 0x1810(t3)
    li      t0, 0x003600D6              ; V2 (214,54)
    sw      t0, 0x1810(t3)
    li      t0, 0x003800EC              ; V3 (236,56)
    sw      t0, 0x1810(t3)
    li      t0, 0x003600D5              ; V4 (213,54)
    sw      t0, 0x1810(t3)
    li      t0, 0x003900EB              ; V5 (235,57)
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00F7              ; V6 (247,61)
    sw      t0, 0x1810(t3)
    li      t0, 0x003800ED              ; V7 (237,56)
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00F7              ; V8 (247,60)
    sw      t0, 0x1810(t3)
    li      t0, 0x003800ED              ; V9 (237,56)
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00F7              ; V10 (247,62)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 86: 11 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0046              ; V0 (70,43)
    sw      t0, 0x1810(t3)
    li      t0, 0x00170143              ; V1 (323,23)
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0046              ; V2 (70,43)
    sw      t0, 0x1810(t3)
    li      t0, 0x00180143              ; V3 (323,24)
    sw      t0, 0x1810(t3)
    li      t0, 0x002C0046              ; V4 (70,44)
    sw      t0, 0x1810(t3)
    li      t0, 0x00190143              ; V5 (323,25)
    sw      t0, 0x1810(t3)
    li      t0, 0x002D0046              ; V6 (70,45)
    sw      t0, 0x1810(t3)
    li      t0, 0x001A0143              ; V7 (323,26)
    sw      t0, 0x1810(t3)
    li      t0, 0x002E0046              ; V8 (70,46)
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0143              ; V9 (323,27)
    sw      t0, 0x1810(t3)
    li      t0, 0x00220036              ; V10 (54,34)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 87: (72,66) -> (57,234) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00420048
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA0039
    sw      t0, 0x1810(t3)

    ; --- Linha 88: (67,66) -> (52,234) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00420043
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA0034
    sw      t0, 0x1810(t3)

    ; --- Linha 89: (62,65) -> (47,233) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0041003E
    sw      t0, 0x1810(t3)
    li      t0, 0x00E9002F
    sw      t0, 0x1810(t3)

    ; --- Linha 90: (57,65) -> (42,233) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00410039
    sw      t0, 0x1810(t3)
    li      t0, 0x00E9002A
    sw      t0, 0x1810(t3)

    ; --- Linha 91: (53,65) -> (37,233) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00410035
    sw      t0, 0x1810(t3)
    li      t0, 0x00E90025
    sw      t0, 0x1810(t3)

    ; --- Linha 92: (48,64) -> (32,232) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00400030
    sw      t0, 0x1810(t3)
    li      t0, 0x00E80020
    sw      t0, 0x1810(t3)

    ; --- Linha 93: (43,64) -> (27,232) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0040002B
    sw      t0, 0x1810(t3)
    li      t0, 0x00E8001B
    sw      t0, 0x1810(t3)

    ; --- Linha 94: (38,63) -> (22,231) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0026
    sw      t0, 0x1810(t3)
    li      t0, 0x00E70016
    sw      t0, 0x1810(t3)

    ; --- Linha 95: (33,63) -> (17,231) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0021
    sw      t0, 0x1810(t3)
    li      t0, 0x00E70011
    sw      t0, 0x1810(t3)

    ; --- Linha 96: (49,39) -> (31,134) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00270031
    sw      t0, 0x1810(t3)
    li      t0, 0x0086001F
    sw      t0, 0x1810(t3)

    ; --- Linha 97: (44,38) -> (26,133) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0026002C
    sw      t0, 0x1810(t3)
    li      t0, 0x0085001A
    sw      t0, 0x1810(t3)

    ; --- Linha 98: (39,37) -> (21,132) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00250027
    sw      t0, 0x1810(t3)
    li      t0, 0x00840015
    sw      t0, 0x1810(t3)

    ; --- Linha 99: (34,36) -> (16,131) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00240022
    sw      t0, 0x1810(t3)
    li      t0, 0x00830010
    sw      t0, 0x1810(t3)

    ; --- Linha 100: (29,35) -> (12,130) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0023001D
    sw      t0, 0x1810(t3)
    li      t0, 0x0082000C
    sw      t0, 0x1810(t3)

    ; --- Linha 101: (24,34) -> (7,129) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00220018
    sw      t0, 0x1810(t3)
    li      t0, 0x00810007
    sw      t0, 0x1810(t3)

    ; --- Linha 102: (19,33) -> (2,128) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00210013
    sw      t0, 0x1810(t3)
    li      t0, 0x00800002
    sw      t0, 0x1810(t3)

    ; --- Linha 103: (14,32) -> (-2,127) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0020000E
    sw      t0, 0x1810(t3)
    li      t0, 0x007F03FE
    sw      t0, 0x1810(t3)

    ; --- Linha 104: (9,31) -> (-7,126) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001F0009
    sw      t0, 0x1810(t3)
    li      t0, 0x007E03F9
    sw      t0, 0x1810(t3)

    ; --- Linha 105: (13,20) -> (61,29) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0014000D
    sw      t0, 0x1810(t3)
    li      t0, 0x001D003D
    sw      t0, 0x1810(t3)

    ; --- Linha 106: (12,25) -> (60,34) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0019000C
    sw      t0, 0x1810(t3)
    li      t0, 0x0022003C
    sw      t0, 0x1810(t3)

    ; --- Linha 107: (11,30) -> (59,39) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001E000B
    sw      t0, 0x1810(t3)
    li      t0, 0x0027003B
    sw      t0, 0x1810(t3)

    ; --- Linha 108: (10,35) -> (58,44) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0023000A
    sw      t0, 0x1810(t3)
    li      t0, 0x002C003A
    sw      t0, 0x1810(t3)

    ; --- Linha 109: (10,40) -> (58,49) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0028000A
    sw      t0, 0x1810(t3)
    li      t0, 0x0031003A
    sw      t0, 0x1810(t3)

    ; --- Linha 110: (9,44) -> (57,53) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002C0009
    sw      t0, 0x1810(t3)
    li      t0, 0x00350039
    sw      t0, 0x1810(t3)

    ; --- Linha 111: (8,49) -> (56,58) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00310008
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0038
    sw      t0, 0x1810(t3)

    ; --- Linha 112: (7,54) -> (55,63) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00360007
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0037
    sw      t0, 0x1810(t3)

    ; --- Linha 113: (6,59) -> (54,68) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0006
    sw      t0, 0x1810(t3)
    li      t0, 0x00440036
    sw      t0, 0x1810(t3)

    ; --- Linha 114: (26,22) -> (45,63) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0016001A
    sw      t0, 0x1810(t3)
    li      t0, 0x003F002D
    sw      t0, 0x1810(t3)

    ; --- Linha 115: (21,25) -> (41,66) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00190015
    sw      t0, 0x1810(t3)
    li      t0, 0x00420029
    sw      t0, 0x1810(t3)

    ; --- Linha 116: (17,27) -> (36,68) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0011
    sw      t0, 0x1810(t3)
    li      t0, 0x00440024
    sw      t0, 0x1810(t3)

    ; --- Linha 117: (12,29) -> (32,70) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001D000C
    sw      t0, 0x1810(t3)
    li      t0, 0x00460020
    sw      t0, 0x1810(t3)

    ; --- Linha 118: (8,31) -> (27,72) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001F0008
    sw      t0, 0x1810(t3)
    li      t0, 0x0048001B
    sw      t0, 0x1810(t3)

    ; --- Linha 119: (3,33) -> (22,74) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00210003
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0016
    sw      t0, 0x1810(t3)

    ; --- Linha 120: (-1,35) -> (18,76) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002303FF
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0012
    sw      t0, 0x1810(t3)

    ; --- Linha 121: (-5,37) -> (13,78) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002503FB
    sw      t0, 0x1810(t3)
    li      t0, 0x004E000D
    sw      t0, 0x1810(t3)

    ; --- Linha 122: (-10,40) -> (9,81) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002803F6
    sw      t0, 0x1810(t3)
    li      t0, 0x00510009
    sw      t0, 0x1810(t3)

    ; --- Poly-line 123: 3 v�rtices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0064012A              ; V0 (298,100)
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF0114              ; V1 (276,191)
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0073              ; V2 (115,94)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 124: (260,214) -> (43,233) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00D60104
    sw      t0, 0x1810(t3)
    li      t0, 0x00E9002B
    sw      t0, 0x1810(t3)

    ; --- Linha 125: (52,238) -> (172,54) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE0034
    sw      t0, 0x1810(t3)
    li      t0, 0x003600AC
    sw      t0, 0x1810(t3)

    ; --- Linha 126: (95,70) -> (51,195) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0046005F
    sw      t0, 0x1810(t3)
    li      t0, 0x00C30033
    sw      t0, 0x1810(t3)

    ; --- Linha 127: (101,76) -> (315,108) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0065
    sw      t0, 0x1810(t3)
    li      t0, 0x006C013B
    sw      t0, 0x1810(t3)

    ; --- Poly-line 128: 3 v�rtices ---
    li      t0, 0x58FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0024009E              ; V0 (158,36)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400A4              ; V1 (164,196)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00A5              ; V2 (165,171)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 129: 5 v�rtices ---
    li      t0, 0x58FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00240099              ; V0 (153,36)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C4009F              ; V1 (159,196)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB009F              ; V2 (159,171)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00A5              ; V3 (165,189)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB0090              ; V4 (144,219)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 130: (149,36) -> (155,196) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00240095
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C4009B
    sw      t0, 0x1810(t3)

    ; --- Poly-line 131: 4 v�rtices ---
    li      t0, 0x58FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00240090              ; V0 (144,36)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C40096              ; V1 (150,196)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400C5              ; V2 (197,196)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400E2              ; V3 (226,196)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 132: (104,55) -> (293,241) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00370068
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F10125
    sw      t0, 0x1810(t3)

    ; --- Linha 133: (100,59) -> (289,244) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0064
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F40121
    sw      t0, 0x1810(t3)

    ; --- Poly-line 134: 3 v�rtices ---
    li      t0, 0x58FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0061              ; V0 (97,62)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00F8011E              ; V1 (286,248)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00E9003B              ; V2 (59,233)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 135: 3 v�rtices ---
    li      t0, 0x58FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0042005D              ; V0 (93,66)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00FB011A              ; V1 (282,251)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC0030              ; V2 (48,188)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 136: (189,32) -> (303,236) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002000BD
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC012F
    sw      t0, 0x1810(t3)

    ; --- Linha 137: (185,34) -> (299,238) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002200B9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE012B
    sw      t0, 0x1810(t3)

    ; --- Linha 138: (180,37) -> (294,241) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002500B4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F10126
    sw      t0, 0x1810(t3)

    ; --- Linha 139: (176,39) -> (290,243) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002700B0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F30122
    sw      t0, 0x1810(t3)

    ; --- Linha 140: (283,25) -> (305,238) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0019011B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE0131
    sw      t0, 0x1810(t3)

    ; --- Linha 141: (278,26) -> (300,238) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001A0116
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE012C
    sw      t0, 0x1810(t3)

    ; --- Linha 142: (274,26) -> (295,239) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001A0112
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EF0127
    sw      t0, 0x1810(t3)

    ; --- Poly-line 143: 3 v�rtices ---
    li      t0, 0x58FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001B010D              ; V0 (269,27)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00EF0122              ; V1 (290,239)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x0033013E              ; V2 (318,51)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 144: (231,32) -> (300,226) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002000E7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E2012C
    sw      t0, 0x1810(t3)

    ; --- Linha 145: (226,34) -> (295,228) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002200E2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E40127
    sw      t0, 0x1810(t3)

    ; --- Linha 146: (222,36) -> (291,229) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002400DE
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E50123
    sw      t0, 0x1810(t3)

    ; --- Linha 147: (217,38) -> (286,231) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002600D9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E7011E
    sw      t0, 0x1810(t3)

    ; --- Linha 148: (143,29) -> (288,221) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001D008F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD0120
    sw      t0, 0x1810(t3)

    ; --- Linha 149: (139,32) -> (284,224) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0020008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E0011C
    sw      t0, 0x1810(t3)

    ; --- Poly-line 150: 3 v�rtices ---
    li      t0, 0x58FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00240088              ; V0 (136,36)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00E30119              ; V1 (281,227)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007E0046              ; V2 (70,126)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 151: (132,39) -> (277,230) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00270084
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E60115
    sw      t0, 0x1810(t3)

    ; --- Linha 152: (84,85) -> (283,230) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00550054
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E6011B
    sw      t0, 0x1810(t3)

    ; --- Linha 153: (81,89) -> (280,234) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00590051
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA0118
    sw      t0, 0x1810(t3)

    ; --- Linha 154: (79,94) -> (278,238) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005E004F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE0116
    sw      t0, 0x1810(t3)

    ; --- Linha 155: (76,98) -> (275,242) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0062004C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F20113
    sw      t0, 0x1810(t3)

    ; --- Poly-line 156: 3 v�rtices ---
    li      t0, 0x58FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006C003A              ; V0 (58,108)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB011C              ; V1 (284,235)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00710121              ; V2 (289,113)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 157: (55,113) -> (281,240) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00710037
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00119
    sw      t0, 0x1810(t3)

    ; --- Linha 158: (53,117) -> (279,244) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00750035
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F40117
    sw      t0, 0x1810(t3)

    ; --- Linha 159: (50,122) -> (276,249) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0032
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F90114
    sw      t0, 0x1810(t3)

    ; --- Linha 160: (56,135) -> (284,238) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00870038
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE011C
    sw      t0, 0x1810(t3)

    ; --- Linha 161: (54,139) -> (282,243) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F3011A
    sw      t0, 0x1810(t3)

    ; --- Linha 162: (52,144) -> (280,247) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00900034
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F70118
    sw      t0, 0x1810(t3)

    ; --- Linha 163: (50,148) -> (278,252) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00940032
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC0116
    sw      t0, 0x1810(t3)

    ; --- Poly-line 164: 7 v�rtices ---
    li      t0, 0x58FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A30033              ; V0 (51,163)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB0114              ; V1 (276,235)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x0071011A              ; V2 (282,113)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00250114              ; V3 (276,37)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x00170111              ; V4 (273,23)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 5
    sw      t0, 0x1810(t3)
    li      t0, 0x000F00CE              ; V5 (206,15)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 6
    sw      t0, 0x1810(t3)
    li      t0, 0x001300AD              ; V6 (173,19)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 165: 3 v�rtices ---
    li      t0, 0x58FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A80032              ; V0 (50,168)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00112              ; V1 (274,240)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008C003F              ; V2 (63,140)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 166: (48,172) -> (273,245) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC0030
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F50111
    sw      t0, 0x1810(t3)

    ; --- Linha 167: (47,177) -> (271,250) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B1002F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA010F
    sw      t0, 0x1810(t3)

    ; --- Linha 168: (49,183) -> (283,246) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B70031
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F6011B
    sw      t0, 0x1810(t3)

    ; --- Linha 169: (47,193) -> (281,255) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00C1002F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FF0119
    sw      t0, 0x1810(t3)

    ; --- Linha 170: (46,198) -> (280,260) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00C6002E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x01040118
    sw      t0, 0x1810(t3)

    ; --- Linha 171: (46,202) -> (276,254) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00CA002E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE0114
    sw      t0, 0x1810(t3)

    ; --- Linha 172: (45,207) -> (275,259) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF002D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x01030113
    sw      t0, 0x1810(t3)

    ; --- Linha 173: (44,212) -> (273,263) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00D4002C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x01070111
    sw      t0, 0x1810(t3)

    ; --- Linha 174: (43,217) -> (272,268) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00D9002B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x010C0110
    sw      t0, 0x1810(t3)

    ; --- Poly-line 175: 3 v�rtices ---
    li      t0, 0x58FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00DF003B              ; V0 (59,223)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE011E              ; V1 (286,238)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00DA              ; V2 (218,62)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 176: (59,228) -> (286,243) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00E4003B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F3011E
    sw      t0, 0x1810(t3)

    ; --- Linha 177: (59,238) -> (286,252) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE003B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC011E
    sw      t0, 0x1810(t3)

    ; --- Linha 178: (300,17) -> (305,234) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0011012C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA0131
    sw      t0, 0x1810(t3)

    ; --- Linha 179: (295,17) -> (300,234) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00110127
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA012C
    sw      t0, 0x1810(t3)

    ; --- Poly-line 180: 3 v�rtices ---
    li      t0, 0x58FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00110122              ; V0 (290,17)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA0128              ; V1 (296,234)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00E3              ; V2 (227,59)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 181: (285,17) -> (291,234) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0011011D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA0123
    sw      t0, 0x1810(t3)

    ; --- Linha 182: (311,51) -> (305,236) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00330137
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC0131
    sw      t0, 0x1810(t3)

    ; --- Linha 183: (306,51) -> (300,236) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00330132
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC012C
    sw      t0, 0x1810(t3)

    ; --- Linha 184: (301,51) -> (296,235) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0033012D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB0128
    sw      t0, 0x1810(t3)

    ; --- Linha 185: (296,51) -> (291,235) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00330128
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB0123
    sw      t0, 0x1810(t3)

    ; --- Linha 186: (323,52) -> (296,241) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00340143
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F10128
    sw      t0, 0x1810(t3)

    ; --- Linha 187: (313,50) -> (286,239) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00320139
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EF011E
    sw      t0, 0x1810(t3)

    ; --- Linha 188: (308,49) -> (281,238) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00310134
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE0119
    sw      t0, 0x1810(t3)

    ; --- Linha 189: (38,206) -> (282,231) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00CE0026
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E7011A
    sw      t0, 0x1810(t3)

    ; --- Poly-line 190: 5 v�rtices ---
    li      t0, 0x58FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00D30025              ; V0 (37,211)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC011A              ; V1 (282,236)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00710120              ; V2 (288,113)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x0024011A              ; V3 (282,36)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x00160117              ; V4 (279,22)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 191: (37,215) -> (281,241) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00D70025
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F10119
    sw      t0, 0x1810(t3)

    ; --- Linha 192: (36,220) -> (281,246) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00DC0024
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F60119
    sw      t0, 0x1810(t3)

    ; --- Linha 193: (68,131) -> (279,231) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00830044
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E70117
    sw      t0, 0x1810(t3)

    ; --- Linha 194: (65,135) -> (277,235) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00870041
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB0115
    sw      t0, 0x1810(t3)

    ; --- Linha 195: (170,81) -> (284,220) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005100AA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DC011C
    sw      t0, 0x1810(t3)

    ; --- Linha 196: (166,84) -> (280,223) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005400A6
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DF0118
    sw      t0, 0x1810(t3)

    ; --- Linha 197: (162,87) -> (277,226) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005700A2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E20115
    sw      t0, 0x1810(t3)

    ; --- Linha 198: (158,90) -> (273,229) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005A009E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E50111
    sw      t0, 0x1810(t3)

    ; --- Linha 199: (231,57) -> (300,233) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003900E7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E9012C
    sw      t0, 0x1810(t3)

    ; --- Linha 200: (222,60) -> (291,236) ---
    li      t0, 0x50FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00DE
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC0123
    sw      t0, 0x1810(t3)

    ; --- Linha 201: (145,53) -> (249,234) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00350091
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA00F9
    sw      t0, 0x1810(t3)

    ; --- Linha 202: (141,55) -> (244,236) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0037008D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC00F4
    sw      t0, 0x1810(t3)

    ; --- Linha 203: (136,58) -> (240,239) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0088
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EF00F0
    sw      t0, 0x1810(t3)

    ; --- Linha 204: (132,60) -> (235,241) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0084
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F100EB
    sw      t0, 0x1810(t3)

    ; --- Linha 205: (80,115) -> (338,233) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00730050
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E90152
    sw      t0, 0x1810(t3)

    ; --- Linha 206: (76,124) -> (334,242) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007C004C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F2014E
    sw      t0, 0x1810(t3)

    ; --- Linha 207: (74,128) -> (332,246) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0080004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F6014C
    sw      t0, 0x1810(t3)

    ; --- Poly-line 208: 3 v�rtices ---
    li      t0, 0x5AFFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002C0068              ; V0 (104,44)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00D60125              ; V1 (293,214)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x003000EE              ; V2 (238,48)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 209: (101,48) -> (289,217) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00300065
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D90121
    sw      t0, 0x1810(t3)

    ; --- Linha 210: (97,52) -> (286,221) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00340061
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD011E
    sw      t0, 0x1810(t3)

    ; --- Linha 211: (94,55) -> (283,225) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0037005E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E1011B
    sw      t0, 0x1810(t3)

    ; --- Linha 212: (91,59) -> (279,229) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003B005B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E50117
    sw      t0, 0x1810(t3)

    ; --- Linha 213: (87,63) -> (276,232) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0057
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E80114
    sw      t0, 0x1810(t3)

    ; --- Linha 214: (84,67) -> (272,236) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00430054
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC0110
    sw      t0, 0x1810(t3)

    ; --- Linha 215: (81,70) -> (269,240) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00460051
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F0010D
    sw      t0, 0x1810(t3)

    ; --- Poly-line 216: 3 v�rtices ---
    li      t0, 0x5AFFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004A004D              ; V0 (77,74)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00F4010A              ; V1 (266,244)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00F3009F              ; V2 (159,243)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 217: (74,78) -> (262,247) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004E004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F70106
    sw      t0, 0x1810(t3)

    ; --- Linha 218: (240,47) -> (294,212) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002F00F0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D40126
    sw      t0, 0x1810(t3)

    ; --- Linha 219: (239,47) -> (293,212) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002F00EF
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D40125
    sw      t0, 0x1810(t3)

    ; --- Linha 220: (236,48) -> (290,213) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003000EC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D50122
    sw      t0, 0x1810(t3)

    ; --- Linha 221: (235,49) -> (289,214) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003100EB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D60121
    sw      t0, 0x1810(t3)

    ; --- Poly-line 222: 3 v�rtices ---
    li      t0, 0x5AFFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003100E9              ; V0 (233,49)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00D6011F              ; V1 (287,214)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00CA0075              ; V2 (117,202)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 223: 3 v�rtices ---
    li      t0, 0x5AFFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003200E8              ; V0 (232,50)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00D7011E              ; V1 (286,215)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB0075              ; V2 (117,203)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 224: (230,50) -> (284,215) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003200E6
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D7011C
    sw      t0, 0x1810(t3)

    ; --- Linha 225: (229,51) -> (283,216) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003300E5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D8011B
    sw      t0, 0x1810(t3)

    ; --- Linha 226: (228,51) -> (282,216) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003300E4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D8011A
    sw      t0, 0x1810(t3)

    ; --- Linha 227: (117,92) -> (278,189) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005C0075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD0116
    sw      t0, 0x1810(t3)

    ; --- Linha 228: (116,93) -> (278,191) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005D0074
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF0116
    sw      t0, 0x1810(t3)

    ; --- Linha 229: (115,96) -> (276,193) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600073
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C10114
    sw      t0, 0x1810(t3)

    ; --- Poly-line 230: 3 v�rtices ---
    li      t0, 0x5AFFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00610072              ; V0 (114,97)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C20113              ; V1 (275,194)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00E7              ; V2 (231,190)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 231: 3 v�rtices ---
    li      t0, 0x5AFFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00620071              ; V0 (113,98)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C40113              ; V1 (275,196)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00F400E5              ; V2 (229,244)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 232: (112,99) -> (274,197) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00630070
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C50112
    sw      t0, 0x1810(t3)

    ; --- Poly-line 233: 3 v�rtices ---
    li      t0, 0x5AFFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00650070              ; V0 (112,101)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C60111              ; V1 (273,198)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00F200F3              ; V2 (243,242)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 234: (111,102) -> (272,199) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0066006F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C70110
    sw      t0, 0x1810(t3)

    ; --- Linha 235: (110,103) -> (272,201) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0067006E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C90110
    sw      t0, 0x1810(t3)

    ; --- Linha 236: (73,126) -> (310,160) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007E0049
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A00136
    sw      t0, 0x1810(t3)

    ; --- Linha 237: (73,127) -> (310,162) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007F0049
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20136
    sw      t0, 0x1810(t3)

    ; --- Linha 238: (73,129) -> (310,163) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00810049
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A30136
    sw      t0, 0x1810(t3)

    ; --- Linha 239: (72,130) -> (309,165) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00820048
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A50135
    sw      t0, 0x1810(t3)

    ; --- Linha 240: (72,132) -> (309,166) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00840048
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60135
    sw      t0, 0x1810(t3)

    ; --- Linha 241: (72,133) -> (309,168) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00850048
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A80135
    sw      t0, 0x1810(t3)

    ; --- Linha 242: (72,135) -> (309,169) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00870048
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90135
    sw      t0, 0x1810(t3)

    ; --- Linha 243: (71,136) -> (308,171) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00880047
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0134
    sw      t0, 0x1810(t3)

    ; --- Linha 244: (71,138) -> (308,172) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0047
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC0134
    sw      t0, 0x1810(t3)

    ; --- Linha 245: (71,139) -> (308,174) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0047
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0134
    sw      t0, 0x1810(t3)

    ; --- Linha 246: (75,57) -> (297,65) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0039004B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00410129
    sw      t0, 0x1810(t3)

    ; --- Linha 247: (75,59) -> (297,67) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003B004B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00430129
    sw      t0, 0x1810(t3)

    ; --- Linha 248: (75,60) -> (297,68) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003C004B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00440129
    sw      t0, 0x1810(t3)

    ; --- Linha 249: (75,62) -> (297,70) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003E004B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00460129
    sw      t0, 0x1810(t3)

    ; --- Linha 250: (75,63) -> (297,71) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003F004B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00470129
    sw      t0, 0x1810(t3)

    ; --- Linha 251: (75,65) -> (296,73) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0041004B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00490128
    sw      t0, 0x1810(t3)

    ; --- Linha 252: (75,66) -> (296,74) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0042004B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0128
    sw      t0, 0x1810(t3)

    ; --- Linha 253: (75,68) -> (296,76) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0044004B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0128
    sw      t0, 0x1810(t3)

    ; --- Linha 254: (75,69) -> (296,77) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0045004B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0128
    sw      t0, 0x1810(t3)

    ; --- Linha 255: (75,71) -> (296,79) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0047004B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0128
    sw      t0, 0x1810(t3)

    ; --- Linha 256: (84,26) -> (286,46) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001A0054
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x002E011E
    sw      t0, 0x1810(t3)

    ; --- Poly-line 257: 3 v�rtices ---
    li      t0, 0x5AFFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0054              ; V0 (84,27)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x0030011E              ; V1 (286,48)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005B010F              ; V2 (271,91)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 258: (83,29) -> (286,49) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001D0053
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0031011E
    sw      t0, 0x1810(t3)

    ; --- Linha 259: (83,30) -> (286,51) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0053
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0033011E
    sw      t0, 0x1810(t3)

    ; --- Linha 260: (83,32) -> (286,52) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00200053
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0034011E
    sw      t0, 0x1810(t3)

    ; --- Linha 261: (83,33) -> (285,54) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00210053
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0036011D
    sw      t0, 0x1810(t3)

    ; --- Linha 262: (83,35) -> (285,55) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00230053
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0037011D
    sw      t0, 0x1810(t3)

    ; --- Linha 263: (83,36) -> (285,57) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00240053
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0039011D
    sw      t0, 0x1810(t3)

    ; --- Linha 264: (82,38) -> (285,58) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00260052
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003A011D
    sw      t0, 0x1810(t3)

    ; --- Linha 265: (82,39) -> (285,60) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00270052
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003C011D
    sw      t0, 0x1810(t3)

    ; --- Linha 266: (95,16) -> (243,15) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0010005F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x000F00F3
    sw      t0, 0x1810(t3)

    ; --- Linha 267: (95,18) -> (243,17) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0012005F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x001100F3
    sw      t0, 0x1810(t3)

    ; --- Linha 268: (95,19) -> (243,18) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0013005F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x001200F3
    sw      t0, 0x1810(t3)

    ; --- Linha 269: (95,21) -> (243,20) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0015005F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x001400F3
    sw      t0, 0x1810(t3)

    ; --- Linha 270: (95,22) -> (243,21) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0016005F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x001500F3
    sw      t0, 0x1810(t3)

    ; --- Linha 271: (96,24) -> (243,23) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00180060
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x001700F3
    sw      t0, 0x1810(t3)

    ; --- Linha 272: (96,25) -> (243,24) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00190060
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x001800F3
    sw      t0, 0x1810(t3)

    ; --- Linha 273: (96,27) -> (243,26) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0060
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x001A00F3
    sw      t0, 0x1810(t3)

    ; --- Poly-line 274: 3 v�rtices ---
    li      t0, 0x5AFFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001C0060              ; V0 (96,28)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x001B00F3              ; V1 (243,27)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005300F7              ; V2 (247,83)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 275: (96,30) -> (243,29) ---
    li      t0, 0x52FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0060
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x001D00F3
    sw      t0, 0x1810(t3)

    ; --- Linha 276: (52,136) -> (253,106) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00880034
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006A00FD
    sw      t0, 0x1810(t3)

    ; --- Linha 277: (52,138) -> (253,108) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0034
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006C00FD
    sw      t0, 0x1810(t3)

    ; --- Linha 278: (52,139) -> (253,109) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0034
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006D00FD
    sw      t0, 0x1810(t3)

    ; --- Linha 279: (52,141) -> (253,111) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0034
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00FD
    sw      t0, 0x1810(t3)

    ; --- Poly-line 280: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0034              ; V0 (52,142)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007000FD              ; V1 (253,112)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00810101              ; V2 (257,129)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 281: (53,144) -> (254,114) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00900035
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007200FE
    sw      t0, 0x1810(t3)

    ; --- Linha 282: (53,145) -> (254,115) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00910035
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007300FE
    sw      t0, 0x1810(t3)

    ; --- Linha 283: (53,147) -> (254,117) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00930035
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007500FE
    sw      t0, 0x1810(t3)

    ; --- Linha 284: (53,148) -> (254,118) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00940035
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007600FE
    sw      t0, 0x1810(t3)

    ; --- Linha 285: (53,150) -> (254,120) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00960035
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007800FE
    sw      t0, 0x1810(t3)

    ; --- Linha 286: (62,121) -> (244,84) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0079003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005400F4
    sw      t0, 0x1810(t3)

    ; --- Linha 287: (62,122) -> (244,86) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007A003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005600F4
    sw      t0, 0x1810(t3)

    ; --- Linha 288: (62,124) -> (245,87) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005700F5
    sw      t0, 0x1810(t3)

    ; --- Linha 289: (63,125) -> (245,89) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D003F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005900F5
    sw      t0, 0x1810(t3)

    ; --- Linha 290: (63,127) -> (245,90) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F003F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00F5
    sw      t0, 0x1810(t3)

    ; --- Linha 291: (63,128) -> (246,92) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0080003F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00F6
    sw      t0, 0x1810(t3)

    ; --- Linha 292: (63,130) -> (246,93) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0082003F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00F6
    sw      t0, 0x1810(t3)

    ; --- Linha 293: (64,131) -> (246,95) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00830040
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00F6
    sw      t0, 0x1810(t3)

    ; --- Linha 294: (64,133) -> (247,96) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00850040
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006000F7
    sw      t0, 0x1810(t3)

    ; --- Linha 295: (64,134) -> (247,98) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00860040
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006200F7
    sw      t0, 0x1810(t3)

    ; --- Linha 296: (67,102) -> (228,68) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00660043
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004400E4
    sw      t0, 0x1810(t3)

    ; --- Linha 297: (67,103) -> (228,69) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00670043
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004500E4
    sw      t0, 0x1810(t3)

    ; --- Linha 298: (67,105) -> (228,71) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00690043
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004700E4
    sw      t0, 0x1810(t3)

    ; --- Linha 299: (68,106) -> (229,72) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006A0044
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004800E5
    sw      t0, 0x1810(t3)

    ; --- Linha 300: (68,108) -> (229,74) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006C0044
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00E5
    sw      t0, 0x1810(t3)

    ; --- Poly-line 301: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006D0044              ; V0 (68,109)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004B00E5              ; V1 (229,75)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x001700E3              ; V2 (227,23)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 302: (68,111) -> (229,77) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F0044
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00E5
    sw      t0, 0x1810(t3)

    ; --- Linha 303: (69,112) -> (230,78) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00700045
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00E6
    sw      t0, 0x1810(t3)

    ; --- Linha 304: (69,114) -> (230,80) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00720045
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005000E6
    sw      t0, 0x1810(t3)

    ; --- Linha 305: (69,115) -> (230,81) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00730045
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005100E6
    sw      t0, 0x1810(t3)

    ; --- Linha 306: (73,81) -> (211,68) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00510049
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004400D3
    sw      t0, 0x1810(t3)

    ; --- Linha 307: (73,82) -> (212,70) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00520049
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004600D4
    sw      t0, 0x1810(t3)

    ; --- Linha 308: (73,84) -> (212,71) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00540049
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004700D4
    sw      t0, 0x1810(t3)

    ; --- Linha 309: (73,85) -> (212,73) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00550049
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004900D4
    sw      t0, 0x1810(t3)

    ; --- Linha 310: (73,87) -> (212,74) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00570049
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00D4
    sw      t0, 0x1810(t3)

    ; --- Linha 311: (74,88) -> (212,76) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0058004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C00D4
    sw      t0, 0x1810(t3)

    ; --- Poly-line 312: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005A004A              ; V0 (74,90)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00D4              ; V1 (212,77)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0102              ; V2 (258,75)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 313: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B004A              ; V0 (74,91)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00D4              ; V1 (212,79)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0102              ; V2 (258,76)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 314: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D004A              ; V0 (74,93)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D4              ; V1 (212,80)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0102              ; V2 (258,78)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 315: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E004A              ; V0 (74,94)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D5              ; V1 (213,82)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0103              ; V2 (259,79)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 316: (65,70) -> (227,49) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00460041
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003100E3
    sw      t0, 0x1810(t3)

    ; --- Linha 317: (65,72) -> (227,51) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00480041
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003300E3
    sw      t0, 0x1810(t3)

    ; --- Linha 318: (65,73) -> (228,52) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00490041
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003400E4
    sw      t0, 0x1810(t3)

    ; --- Linha 319: (65,75) -> (228,54) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0041
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003600E4
    sw      t0, 0x1810(t3)

    ; --- Linha 320: (65,76) -> (228,55) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0041
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003700E4
    sw      t0, 0x1810(t3)

    ; --- Linha 321: (66,78) -> (228,57) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0042
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003900E4
    sw      t0, 0x1810(t3)

    ; --- Linha 322: (66,79) -> (228,58) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0042
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00E4
    sw      t0, 0x1810(t3)

    ; --- Linha 323: (66,81) -> (228,60) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00510042
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00E4
    sw      t0, 0x1810(t3)

    ; --- Linha 324: (66,82) -> (229,61) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00520042
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00E5
    sw      t0, 0x1810(t3)

    ; --- Linha 325: (66,84) -> (229,63) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00540042
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00E5
    sw      t0, 0x1810(t3)

    ; --- Linha 326: (86,45) -> (208,44) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x002D0056
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x002C00D0
    sw      t0, 0x1810(t3)

    ; --- Linha 327: (86,47) -> (208,46) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x002F0056
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x002E00D0
    sw      t0, 0x1810(t3)

    ; --- Linha 328: (86,48) -> (208,47) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00300056
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x002F00D0
    sw      t0, 0x1810(t3)

    ; --- Linha 329: (86,50) -> (208,49) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00320056
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003100D0
    sw      t0, 0x1810(t3)

    ; --- Linha 330: (86,51) -> (208,50) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00330056
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003200D0
    sw      t0, 0x1810(t3)

    ; --- Linha 331: (86,53) -> (209,52) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00350056
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003400D1
    sw      t0, 0x1810(t3)

    ; --- Linha 332: (86,54) -> (209,53) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00360056
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003500D1
    sw      t0, 0x1810(t3)

    ; --- Linha 333: (86,56) -> (209,55) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00380056
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003700D1
    sw      t0, 0x1810(t3)

    ; --- Linha 334: (86,57) -> (209,56) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00390056
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003800D1
    sw      t0, 0x1810(t3)

    ; --- Linha 335: (86,59) -> (209,58) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0056
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00D1
    sw      t0, 0x1810(t3)

    ; --- Linha 336: (54,25) -> (322,18) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00190036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00120142
    sw      t0, 0x1810(t3)

    ; --- Linha 337: (54,27) -> (322,20) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00140142
    sw      t0, 0x1810(t3)

    ; --- Linha 338: (54,28) -> (322,21) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x001C0036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00150142
    sw      t0, 0x1810(t3)

    ; --- Linha 339: (54,30) -> (322,23) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00170142
    sw      t0, 0x1810(t3)

    ; --- Linha 340: (54,31) -> (322,24) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x001F0036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00180142
    sw      t0, 0x1810(t3)

    ; --- Linha 341: (54,33) -> (323,26) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00210036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x001A0143
    sw      t0, 0x1810(t3)

    ; --- Linha 342: (54,36) -> (323,29) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00240036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x001D0143
    sw      t0, 0x1810(t3)

    ; --- Linha 343: (54,37) -> (323,30) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00250036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0143
    sw      t0, 0x1810(t3)

    ; --- Linha 344: (54,39) -> (323,32) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00270036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00200143
    sw      t0, 0x1810(t3)

    ; --- Linha 345: (61,42) -> (309,24) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x002A003D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00180135
    sw      t0, 0x1810(t3)

    ; --- Linha 346: (61,44) -> (309,25) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x002C003D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00190135
    sw      t0, 0x1810(t3)

    ; --- Linha 347: (61,45) -> (309,27) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x002D003D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0135
    sw      t0, 0x1810(t3)

    ; --- Linha 348: (61,47) -> (309,28) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x002F003D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x001C0135
    sw      t0, 0x1810(t3)

    ; --- Linha 349: (61,48) -> (309,30) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0030003D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0135
    sw      t0, 0x1810(t3)

    ; --- Linha 350: (62,50) -> (310,31) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0032003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x001F0136
    sw      t0, 0x1810(t3)

    ; --- Linha 351: (62,51) -> (310,33) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0033003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00210136
    sw      t0, 0x1810(t3)

    ; --- Linha 352: (62,53) -> (310,34) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0035003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00220136
    sw      t0, 0x1810(t3)

    ; --- Linha 353: (62,54) -> (310,36) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0036003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00240136
    sw      t0, 0x1810(t3)

    ; --- Linha 354: (62,56) -> (310,37) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0038003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00250136
    sw      t0, 0x1810(t3)

    ; --- Linha 355: (73,49) -> (295,48) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00310049
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00300127
    sw      t0, 0x1810(t3)

    ; --- Linha 356: (73,51) -> (295,49) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00330049
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00310127
    sw      t0, 0x1810(t3)

    ; --- Linha 357: (73,52) -> (295,51) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00340049
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00330127
    sw      t0, 0x1810(t3)

    ; --- Linha 358: (73,54) -> (295,52) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00360049
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00340127
    sw      t0, 0x1810(t3)

    ; --- Linha 359: (73,55) -> (295,54) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00370049
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00360127
    sw      t0, 0x1810(t3)

    ; --- Linha 360: (74,57) -> (296,55) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0039004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00370128
    sw      t0, 0x1810(t3)

    ; --- Linha 361: (74,58) -> (296,57) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x003A004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00390128
    sw      t0, 0x1810(t3)

    ; --- Linha 362: (74,60) -> (296,58) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x003C004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0128
    sw      t0, 0x1810(t3)

    ; --- Linha 363: (74,61) -> (296,60) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x003D004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0128
    sw      t0, 0x1810(t3)

    ; --- Linha 364: (74,63) -> (296,61) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x003F004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0128
    sw      t0, 0x1810(t3)

    ; --- Linha 365: (21,59) -> (260,59) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0015
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0104
    sw      t0, 0x1810(t3)

    ; --- Linha 366: (21,61) -> (260,61) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0015
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0104
    sw      t0, 0x1810(t3)

    ; --- Linha 367: (21,62) -> (260,62) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0015
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0104
    sw      t0, 0x1810(t3)

    ; --- Linha 368: (21,64) -> (260,64) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00400015
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00400104
    sw      t0, 0x1810(t3)

    ; --- Linha 369: (21,65) -> (260,65) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00410015
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00410104
    sw      t0, 0x1810(t3)

    ; --- Linha 370: (21,67) -> (260,67) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00430015
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00430104
    sw      t0, 0x1810(t3)

    ; --- Linha 371: (21,68) -> (260,68) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00440015
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00440104
    sw      t0, 0x1810(t3)

    ; --- Linha 372: (21,70) -> (260,70) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00460015
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00460104
    sw      t0, 0x1810(t3)

    ; --- Linha 373: (21,71) -> (260,71) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00470015
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00470104
    sw      t0, 0x1810(t3)

    ; --- Linha 374: (21,73) -> (260,73) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00490015
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00490104
    sw      t0, 0x1810(t3)

    ; --- Linha 375: (54,74) -> (271,74) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A010F
    sw      t0, 0x1810(t3)

    ; --- Linha 376: (54,76) -> (271,75) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004B010F
    sw      t0, 0x1810(t3)

    ; --- Linha 377: (54,77) -> (271,77) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D010F
    sw      t0, 0x1810(t3)

    ; --- Linha 378: (54,79) -> (271,78) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004E010F
    sw      t0, 0x1810(t3)

    ; --- Linha 379: (54,80) -> (271,80) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00500036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0050010F
    sw      t0, 0x1810(t3)

    ; --- Poly-line 380: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00520037              ; V0 (55,82)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00510110              ; V1 (272,81)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x001D010F              ; V2 (271,29)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x001500CD              ; V3 (205,21)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 381: (55,83) -> (272,83) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00530037
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00530110
    sw      t0, 0x1810(t3)

    ; --- Linha 382: (55,86) -> (272,86) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00560037
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00560110
    sw      t0, 0x1810(t3)

    ; --- Linha 383: (55,88) -> (272,87) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00580037
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00570110
    sw      t0, 0x1810(t3)

    ; --- Linha 384: (78,98) -> (314,125) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0062004E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D013A
    sw      t0, 0x1810(t3)

    ; --- Linha 385: (78,100) -> (314,126) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0064004E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E013A
    sw      t0, 0x1810(t3)

    ; --- Linha 386: (77,101) -> (313,128) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0065004D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00800139
    sw      t0, 0x1810(t3)

    ; --- Linha 387: (77,103) -> (313,129) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0067004D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00810139
    sw      t0, 0x1810(t3)

    ; --- Linha 388: (77,104) -> (313,131) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0068004D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00830139
    sw      t0, 0x1810(t3)

    ; --- Linha 389: (77,106) -> (313,132) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006A004D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00840139
    sw      t0, 0x1810(t3)

    ; --- Linha 390: (77,107) -> (313,134) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006B004D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00860139
    sw      t0, 0x1810(t3)

    ; --- Poly-line 391: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006D004D              ; V0 (77,109)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00870139              ; V1 (313,135)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x0086002D              ; V2 (45,134)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 392: (76,110) -> (312,137) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006E004C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00890138
    sw      t0, 0x1810(t3)

    ; --- Linha 393: (76,112) -> (312,138) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0070004C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0138
    sw      t0, 0x1810(t3)

    ; --- Linha 394: (87,82) -> (295,82) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00520057
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00520127
    sw      t0, 0x1810(t3)

    ; --- Linha 395: (87,84) -> (295,83) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00540057
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00530127
    sw      t0, 0x1810(t3)

    ; --- Linha 396: (87,85) -> (295,85) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00550057
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00550127
    sw      t0, 0x1810(t3)

    ; --- Linha 397: (87,87) -> (295,86) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00570057
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00560127
    sw      t0, 0x1810(t3)

    ; --- Linha 398: (87,88) -> (295,88) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00580057
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00580127
    sw      t0, 0x1810(t3)

    ; --- Linha 399: (88,90) -> (295,89) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005A0058
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00590127
    sw      t0, 0x1810(t3)

    ; --- Linha 400: (88,91) -> (295,91) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B0058
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B0127
    sw      t0, 0x1810(t3)

    ; --- Linha 401: (88,93) -> (295,92) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D0058
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005C0127
    sw      t0, 0x1810(t3)

    ; --- Linha 402: (88,94) -> (295,94) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0058
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0127
    sw      t0, 0x1810(t3)

    ; --- Linha 403: (88,96) -> (295,95) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00600058
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0127
    sw      t0, 0x1810(t3)

    ; --- Linha 404: (61,88) -> (292,95) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0058003D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0124
    sw      t0, 0x1810(t3)

    ; --- Linha 405: (61,90) -> (292,96) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005A003D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00600124
    sw      t0, 0x1810(t3)

    ; --- Linha 406: (61,91) -> (292,98) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B003D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00620124
    sw      t0, 0x1810(t3)

    ; --- Linha 407: (61,93) -> (292,99) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D003D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00630124
    sw      t0, 0x1810(t3)

    ; --- Linha 408: (61,94) -> (292,101) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E003D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00650124
    sw      t0, 0x1810(t3)

    ; --- Linha 409: (61,96) -> (292,102) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0060003D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00660124
    sw      t0, 0x1810(t3)

    ; --- Poly-line 410: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0061003D              ; V0 (61,97)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00680124              ; V1 (292,104)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x0051010E              ; V2 (270,81)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x005000DD              ; V3 (221,80)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 411: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0063003D              ; V0 (61,99)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00690124              ; V1 (292,105)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A8011B              ; V2 (283,168)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00E600F8              ; V3 (248,230)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 412: (61,100) -> (292,107) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0064003D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006B0124
    sw      t0, 0x1810(t3)

    ; --- Linha 413: (61,102) -> (292,108) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0066003D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006C0124
    sw      t0, 0x1810(t3)

    ; --- Linha 414: (114,111) -> (304,111) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F0072
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F0130
    sw      t0, 0x1810(t3)

    ; --- Linha 415: (114,112) -> (304,112) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00700072
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00700130
    sw      t0, 0x1810(t3)

    ; --- Linha 416: (114,114) -> (304,114) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00720072
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00720130
    sw      t0, 0x1810(t3)

    ; --- Linha 417: (114,115) -> (304,115) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00730072
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00730130
    sw      t0, 0x1810(t3)

    ; --- Linha 418: (114,117) -> (304,117) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00750072
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00750130
    sw      t0, 0x1810(t3)

    ; --- Linha 419: (114,118) -> (304,118) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00760072
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00760130
    sw      t0, 0x1810(t3)

    ; --- Linha 420: (114,120) -> (304,120) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00780072
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00780130
    sw      t0, 0x1810(t3)

    ; --- Linha 421: (114,121) -> (304,121) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00790072
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00790130
    sw      t0, 0x1810(t3)

    ; --- Linha 422: (114,123) -> (304,123) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007B0072
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007B0130
    sw      t0, 0x1810(t3)

    ; --- Linha 423: (114,124) -> (304,124) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C0072
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C0130
    sw      t0, 0x1810(t3)

    ; --- Linha 424: (107,130) -> (270,129) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0082006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0081010E
    sw      t0, 0x1810(t3)

    ; --- Linha 425: (107,132) -> (270,131) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0084006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0083010E
    sw      t0, 0x1810(t3)

    ; --- Linha 426: (107,133) -> (270,132) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0085006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0084010E
    sw      t0, 0x1810(t3)

    ; --- Linha 427: (107,135) -> (270,134) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0087006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0086010E
    sw      t0, 0x1810(t3)

    ; --- Linha 428: (107,136) -> (270,135) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0088006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0087010E
    sw      t0, 0x1810(t3)

    ; --- Linha 429: (107,138) -> (270,137) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0089010E
    sw      t0, 0x1810(t3)

    ; --- Linha 430: (107,139) -> (270,138) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A010E
    sw      t0, 0x1810(t3)

    ; --- Linha 431: (107,141) -> (270,140) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C010E
    sw      t0, 0x1810(t3)

    ; --- Linha 432: (107,142) -> (270,141) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D010E
    sw      t0, 0x1810(t3)

    ; --- Linha 433: (107,144) -> (270,143) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0090006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F010E
    sw      t0, 0x1810(t3)

    ; --- Linha 434: (45,136) -> (314,137) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0088002D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0089013A
    sw      t0, 0x1810(t3)

    ; --- Linha 435: (45,137) -> (314,138) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0089002D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A013A
    sw      t0, 0x1810(t3)

    ; --- Linha 436: (45,139) -> (314,140) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B002D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C013A
    sw      t0, 0x1810(t3)

    ; --- Linha 437: (45,140) -> (314,141) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C002D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D013A
    sw      t0, 0x1810(t3)

    ; --- Linha 438: (44,142) -> (313,143) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E002C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F0139
    sw      t0, 0x1810(t3)

    ; --- Linha 439: (44,143) -> (313,144) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F002C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00900139
    sw      t0, 0x1810(t3)

    ; --- Linha 440: (44,145) -> (313,146) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0091002C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00920139
    sw      t0, 0x1810(t3)

    ; --- Linha 441: (44,146) -> (313,147) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0092002C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00930139
    sw      t0, 0x1810(t3)

    ; --- Linha 442: (44,148) -> (313,149) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0094002C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00950139
    sw      t0, 0x1810(t3)

    ; --- Linha 443: (85,133) -> (330,133) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00850055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0085014A
    sw      t0, 0x1810(t3)

    ; --- Linha 444: (85,135) -> (330,135) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00870055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0087014A
    sw      t0, 0x1810(t3)

    ; --- Linha 445: (85,136) -> (330,136) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00880055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0088014A
    sw      t0, 0x1810(t3)

    ; --- Linha 446: (85,138) -> (330,138) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A014A
    sw      t0, 0x1810(t3)

    ; --- Linha 447: (85,139) -> (330,139) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B014A
    sw      t0, 0x1810(t3)

    ; --- Linha 448: (85,141) -> (330,141) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D014A
    sw      t0, 0x1810(t3)

    ; --- Linha 449: (85,142) -> (330,142) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E014A
    sw      t0, 0x1810(t3)

    ; --- Linha 450: (85,144) -> (330,144) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00900055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0090014A
    sw      t0, 0x1810(t3)

    ; --- Linha 451: (85,145) -> (330,145) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00910055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0091014A
    sw      t0, 0x1810(t3)

    ; --- Linha 452: (85,147) -> (330,147) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00930055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0093014A
    sw      t0, 0x1810(t3)

    ; --- Linha 453: (92,139) -> (328,140) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B005C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0148
    sw      t0, 0x1810(t3)

    ; --- Linha 454: (92,141) -> (328,141) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D005C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0148
    sw      t0, 0x1810(t3)

    ; --- Linha 455: (92,142) -> (328,143) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E005C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F0148
    sw      t0, 0x1810(t3)

    ; --- Linha 456: (92,144) -> (328,144) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0090005C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00900148
    sw      t0, 0x1810(t3)

    ; --- Linha 457: (92,145) -> (328,146) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0091005C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00920148
    sw      t0, 0x1810(t3)

    ; --- Linha 458: (91,147) -> (328,147) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0093005B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00930148
    sw      t0, 0x1810(t3)

    ; --- Linha 459: (91,148) -> (328,149) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0094005B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00950148
    sw      t0, 0x1810(t3)

    ; --- Linha 460: (91,150) -> (328,150) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0096005B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00960148
    sw      t0, 0x1810(t3)

    ; --- Linha 461: (91,151) -> (328,152) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0097005B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00980148
    sw      t0, 0x1810(t3)

    ; --- Linha 462: (91,153) -> (328,153) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0099005B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00990148
    sw      t0, 0x1810(t3)

    ; --- Linha 463: (117,151) -> (316,151) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00970075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0097013C
    sw      t0, 0x1810(t3)

    ; --- Linha 464: (117,152) -> (316,152) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00980075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0098013C
    sw      t0, 0x1810(t3)

    ; --- Linha 465: (117,154) -> (316,154) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009A0075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009A013C
    sw      t0, 0x1810(t3)

    ; --- Linha 466: (117,155) -> (316,155) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009B013C
    sw      t0, 0x1810(t3)

    ; --- Linha 467: (117,157) -> (316,157) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009D013C
    sw      t0, 0x1810(t3)

    ; --- Linha 468: (117,158) -> (316,158) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009E013C
    sw      t0, 0x1810(t3)

    ; --- Linha 469: (117,160) -> (316,160) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A00075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A0013C
    sw      t0, 0x1810(t3)

    ; --- Linha 470: (117,161) -> (316,161) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1013C
    sw      t0, 0x1810(t3)

    ; --- Linha 471: (117,163) -> (316,163) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A30075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3013C
    sw      t0, 0x1810(t3)

    ; --- Linha 472: (117,164) -> (316,164) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A4013C
    sw      t0, 0x1810(t3)

    ; --- Linha 473: (119,164) -> (328,165) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40077
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A50148
    sw      t0, 0x1810(t3)

    ; --- Linha 474: (119,165) -> (328,166) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A50077
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60148
    sw      t0, 0x1810(t3)

    ; --- Linha 475: (119,167) -> (328,168) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A70077
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A80148
    sw      t0, 0x1810(t3)

    ; --- Linha 476: (119,168) -> (328,169) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A80077
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90148
    sw      t0, 0x1810(t3)

    ; --- Linha 477: (119,170) -> (328,171) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0077
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0148
    sw      t0, 0x1810(t3)

    ; --- Linha 478: (118,171) -> (327,172) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0076
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC0147
    sw      t0, 0x1810(t3)

    ; --- Linha 479: (118,173) -> (327,174) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0076
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0147
    sw      t0, 0x1810(t3)

    ; --- Linha 480: (118,174) -> (327,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0076
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF0147
    sw      t0, 0x1810(t3)

    ; --- Linha 481: (118,176) -> (327,177) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B00076
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B10147
    sw      t0, 0x1810(t3)

    ; --- Linha 482: (118,177) -> (327,178) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B10076
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B20147
    sw      t0, 0x1810(t3)

    ; --- Linha 483: (93,173) -> (285,173) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD005D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD011D
    sw      t0, 0x1810(t3)

    ; --- Linha 484: (93,175) -> (285,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF005D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF011D
    sw      t0, 0x1810(t3)

    ; --- Linha 485: (93,176) -> (285,176) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B0005D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B0011D
    sw      t0, 0x1810(t3)

    ; --- Linha 486: (93,178) -> (285,178) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B2005D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B2011D
    sw      t0, 0x1810(t3)

    ; --- Linha 487: (93,179) -> (285,179) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B3005D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B3011D
    sw      t0, 0x1810(t3)

    ; --- Linha 488: (93,181) -> (285,181) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B5005D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B5011D
    sw      t0, 0x1810(t3)

    ; --- Linha 489: (93,182) -> (285,182) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B6005D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B6011D
    sw      t0, 0x1810(t3)

    ; --- Linha 490: (93,184) -> (285,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B8005D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B8011D
    sw      t0, 0x1810(t3)

    ; --- Linha 491: (93,185) -> (285,185) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B9005D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B9011D
    sw      t0, 0x1810(t3)

    ; --- Linha 492: (93,187) -> (285,187) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB005D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB011D
    sw      t0, 0x1810(t3)

    ; --- Linha 493: (124,180) -> (295,180) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B4007C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B40127
    sw      t0, 0x1810(t3)

    ; --- Linha 494: (124,182) -> (295,182) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B6007C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B60127
    sw      t0, 0x1810(t3)

    ; --- Linha 495: (124,183) -> (295,183) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B7007C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B70127
    sw      t0, 0x1810(t3)

    ; --- Linha 496: (124,185) -> (295,185) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B9007C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B90127
    sw      t0, 0x1810(t3)

    ; --- Linha 497: (124,186) -> (295,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA007C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA0127
    sw      t0, 0x1810(t3)

    ; --- Linha 498: (124,188) -> (295,188) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC007C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC0127
    sw      t0, 0x1810(t3)

    ; --- Linha 499: (124,189) -> (295,189) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD007C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD0127
    sw      t0, 0x1810(t3)

    ; --- Linha 500: (124,191) -> (295,191) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF007C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF0127
    sw      t0, 0x1810(t3)

    ; --- Linha 501: (124,192) -> (295,192) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C0007C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C00127
    sw      t0, 0x1810(t3)

    ; --- Linha 502: (124,194) -> (295,194) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C2007C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C20127
    sw      t0, 0x1810(t3)

    ; --- Linha 503: (118,194) -> (287,206) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C20076
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CE011F
    sw      t0, 0x1810(t3)

    ; --- Linha 504: (118,196) -> (287,207) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C40076
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF011F
    sw      t0, 0x1810(t3)

    ; --- Linha 505: (118,197) -> (287,209) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C50076
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D1011F
    sw      t0, 0x1810(t3)

    ; --- Linha 506: (118,199) -> (287,210) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C70076
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D2011F
    sw      t0, 0x1810(t3)

    ; --- Linha 507: (118,200) -> (287,212) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C80076
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D4011F
    sw      t0, 0x1810(t3)

    ; --- Linha 508: (117,205) -> (287,216) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD0075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D8011F
    sw      t0, 0x1810(t3)

    ; --- Linha 509: (117,206) -> (287,218) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CE0075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA011F
    sw      t0, 0x1810(t3)

    ; --- Linha 510: (117,208) -> (287,219) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D00075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB011F
    sw      t0, 0x1810(t3)

    ; --- Linha 511: (105,209) -> (266,209) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D10069
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D1010A
    sw      t0, 0x1810(t3)

    ; --- Linha 512: (105,210) -> (266,211) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D20069
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D3010A
    sw      t0, 0x1810(t3)

    ; --- Linha 513: (105,212) -> (266,212) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D40069
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D4010A
    sw      t0, 0x1810(t3)

    ; --- Poly-line 514: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D50069              ; V0 (105,213)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00D6010A              ; V1 (266,214)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00B70106              ; V2 (262,183)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 515: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D70069              ; V0 (105,215)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00D7010A              ; V1 (266,215)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00B70105              ; V2 (261,183)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 516: (105,216) -> (266,217) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D80069
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D9010A
    sw      t0, 0x1810(t3)

    ; --- Poly-line 517: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA0069              ; V0 (105,218)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA010A              ; V1 (266,218)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00F300E2              ; V2 (226,243)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 518: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB0069              ; V0 (105,219)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00DC010A              ; V1 (266,220)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00F500E3              ; V2 (227,245)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 519: (105,221) -> (266,221) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD0069
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD010A
    sw      t0, 0x1810(t3)

    ; --- Linha 520: (105,222) -> (266,223) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DE0069
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DF010A
    sw      t0, 0x1810(t3)

    ; --- Linha 521: (123,219) -> (241,223) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB007B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DF00F1
    sw      t0, 0x1810(t3)

    ; --- Linha 522: (123,221) -> (241,224) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD007B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E000F1
    sw      t0, 0x1810(t3)

    ; --- Linha 523: (123,222) -> (241,226) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DE007B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E200F1
    sw      t0, 0x1810(t3)

    ; --- Linha 524: (123,224) -> (241,227) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E0007B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E300F1
    sw      t0, 0x1810(t3)

    ; --- Linha 525: (123,225) -> (241,229) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E1007B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E500F1
    sw      t0, 0x1810(t3)

    ; --- Linha 526: (122,227) -> (240,230) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E3007A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E600F0
    sw      t0, 0x1810(t3)

    ; --- Linha 527: (122,228) -> (240,232) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E4007A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E800F0
    sw      t0, 0x1810(t3)

    ; --- Linha 528: (122,230) -> (240,233) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E6007A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E900F0
    sw      t0, 0x1810(t3)

    ; --- Linha 529: (122,231) -> (240,235) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E7007A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB00F0
    sw      t0, 0x1810(t3)

    ; --- Linha 530: (122,233) -> (240,236) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E9007A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC00F0
    sw      t0, 0x1810(t3)

    ; --- Linha 531: (155,239) -> (259,239) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EF009B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EF0103
    sw      t0, 0x1810(t3)

    ; --- Linha 532: (155,240) -> (259,240) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F0009B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00103
    sw      t0, 0x1810(t3)

    ; --- Linha 533: (155,242) -> (259,242) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F2009B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F20103
    sw      t0, 0x1810(t3)

    ; --- Linha 534: (155,243) -> (259,243) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F3009B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F30103
    sw      t0, 0x1810(t3)

    ; --- Linha 535: (155,245) -> (259,245) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F5009B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F50103
    sw      t0, 0x1810(t3)

    ; --- Linha 536: (155,246) -> (259,246) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F6009B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F60103
    sw      t0, 0x1810(t3)

    ; --- Linha 537: (155,248) -> (259,248) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F8009B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F80103
    sw      t0, 0x1810(t3)

    ; --- Linha 538: (155,249) -> (259,249) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F9009B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F90103
    sw      t0, 0x1810(t3)

    ; --- Linha 539: (155,251) -> (259,251) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FB009B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FB0103
    sw      t0, 0x1810(t3)

    ; --- Linha 540: (155,252) -> (259,252) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC009B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC0103
    sw      t0, 0x1810(t3)

    ; --- Linha 541: (138,179) -> (249,180) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B3008A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400F9
    sw      t0, 0x1810(t3)

    ; --- Linha 542: (138,181) -> (249,182) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B5008A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B600F9
    sw      t0, 0x1810(t3)

    ; --- Linha 543: (138,182) -> (249,183) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B6008A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700F9
    sw      t0, 0x1810(t3)

    ; --- Linha 544: (138,184) -> (249,185) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B8008A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B900F9
    sw      t0, 0x1810(t3)

    ; --- Linha 545: (138,185) -> (249,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B9008A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00F9
    sw      t0, 0x1810(t3)

    ; --- Linha 546: (138,187) -> (248,188) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB008A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00F8
    sw      t0, 0x1810(t3)

    ; --- Linha 547: (138,188) -> (248,189) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC008A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00F8
    sw      t0, 0x1810(t3)

    ; --- Linha 548: (138,190) -> (248,191) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE008A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00F8
    sw      t0, 0x1810(t3)

    ; --- Poly-line 549: 6 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF008A              ; V0 (138,191)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000F8              ; V1 (248,192)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000FD              ; V2 (253,160)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00820112              ; V3 (274,130)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x007600F2              ; V4 (242,118)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 5
    sw      t0, 0x1810(t3)
    li      t0, 0x006400F5              ; V5 (245,100)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 550: (138,193) -> (248,194) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C1008A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200F8
    sw      t0, 0x1810(t3)

    ; --- Poly-line 551: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA0079              ; V0 (121,186)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00F3              ; V1 (243,187)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC0105              ; V2 (261,204)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 552: (121,188) -> (243,188) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC0079
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00F3
    sw      t0, 0x1810(t3)

    ; --- Linha 553: (121,189) -> (243,190) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD0079
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00F3
    sw      t0, 0x1810(t3)

    ; --- Poly-line 554: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF0079              ; V0 (121,191)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00F3              ; V1 (243,191)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00F8              ; V2 (248,159)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 555: (121,192) -> (243,193) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C00079
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100F3
    sw      t0, 0x1810(t3)

    ; --- Linha 556: (120,194) -> (243,194) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C20078
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200F3
    sw      t0, 0x1810(t3)

    ; --- Linha 557: (120,195) -> (243,196) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C30078
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400F3
    sw      t0, 0x1810(t3)

    ; --- Linha 558: (120,197) -> (243,197) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C50078
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C500F3
    sw      t0, 0x1810(t3)

    ; --- Linha 559: (120,198) -> (243,199) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C60078
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C700F3
    sw      t0, 0x1810(t3)

    ; --- Linha 560: (120,200) -> (243,200) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C80078
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C800F3
    sw      t0, 0x1810(t3)

    ; --- Poly-line 561: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A50064              ; V0 (100,165)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500DC              ; V1 (220,165)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500D4              ; V2 (212,181)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 562: (100,167) -> (220,166) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A70064
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A600DC
    sw      t0, 0x1810(t3)

    ; --- Linha 563: (100,168) -> (220,168) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A80064
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800DC
    sw      t0, 0x1810(t3)

    ; --- Poly-line 564: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0064              ; V0 (100,170)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900DC              ; V1 (220,169)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00B300D9              ; V2 (217,179)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 565: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0064              ; V0 (100,171)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00DC              ; V1 (220,171)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00B300DA              ; V2 (218,179)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 566: (100,173) -> (220,172) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0064
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00DC
    sw      t0, 0x1810(t3)

    ; --- Linha 567: (100,174) -> (220,174) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0064
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00DC
    sw      t0, 0x1810(t3)

    ; --- Linha 568: (100,176) -> (220,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B00064
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00DC
    sw      t0, 0x1810(t3)

    ; --- Linha 569: (100,177) -> (220,177) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B10064
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B100DC
    sw      t0, 0x1810(t3)

    ; --- Linha 570: (100,179) -> (220,178) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B30064
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B200DC
    sw      t0, 0x1810(t3)

    ; --- Linha 571: (74,121) -> (205,115) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0079004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007300CD
    sw      t0, 0x1810(t3)

    ; --- Linha 572: (74,123) -> (205,117) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007B004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007500CD
    sw      t0, 0x1810(t3)

    ; --- Poly-line 573: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C004A              ; V0 (74,124)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007600CD              ; V1 (205,118)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006100CC              ; V2 (204,97)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 574: (74,126) -> (205,120) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007800CD
    sw      t0, 0x1810(t3)

    ; --- Linha 575: (74,127) -> (205,121) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007900CD
    sw      t0, 0x1810(t3)

    ; --- Poly-line 576: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0081004A              ; V0 (74,129)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00CD              ; V1 (205,123)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006400CC              ; V2 (204,100)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 577: (74,130) -> (205,124) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0082004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00CD
    sw      t0, 0x1810(t3)

    ; --- Linha 578: (74,132) -> (205,126) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0084004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00CD
    sw      t0, 0x1810(t3)

    ; --- Linha 579: (74,133) -> (205,127) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0085004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00CD
    sw      t0, 0x1810(t3)

    ; --- Linha 580: (74,135) -> (205,129) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0087004A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008100CD
    sw      t0, 0x1810(t3)

    ; --- Linha 581: (62,111) -> (174,111) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00AE
    sw      t0, 0x1810(t3)

    ; --- Linha 582: (62,113) -> (174,113) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0071003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100AE
    sw      t0, 0x1810(t3)

    ; --- Linha 583: (62,114) -> (174,114) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0072003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007200AE
    sw      t0, 0x1810(t3)

    ; --- Linha 584: (62,116) -> (174,116) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0074003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007400AE
    sw      t0, 0x1810(t3)

    ; --- Linha 585: (62,117) -> (174,117) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0075003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007500AE
    sw      t0, 0x1810(t3)

    ; --- Linha 586: (62,119) -> (174,119) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0077003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007700AE
    sw      t0, 0x1810(t3)

    ; --- Linha 587: (62,120) -> (174,120) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0078003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007800AE
    sw      t0, 0x1810(t3)

    ; --- Poly-line 588: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007A003E              ; V0 (62,122)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00AE              ; V1 (174,122)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005800A9              ; V2 (169,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 589: (62,123) -> (174,123) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007B003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00AE
    sw      t0, 0x1810(t3)

    ; --- Linha 590: (62,125) -> (174,125) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D003E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00AE
    sw      t0, 0x1810(t3)

    ; --- Linha 591: (59,85) -> (170,71) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0055003B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004700AA
    sw      t0, 0x1810(t3)

    ; --- Linha 592: (59,87) -> (170,72) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0057003B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004800AA
    sw      t0, 0x1810(t3)

    ; --- Linha 593: (59,88) -> (171,74) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0058003B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00AB
    sw      t0, 0x1810(t3)

    ; --- Linha 594: (59,90) -> (171,75) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005A003B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004B00AB
    sw      t0, 0x1810(t3)

    ; --- Poly-line 595: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B003B              ; V0 (59,91)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00AB              ; V1 (171,77)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005E00AE              ; V2 (174,94)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00AF              ; V3 (175,139)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 596: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D003C              ; V0 (60,93)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00AB              ; V1 (171,78)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0085              ; V2 (133,77)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 597: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E003C              ; V0 (60,94)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005000AB              ; V1 (171,80)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0085              ; V2 (133,79)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 598: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0060003C              ; V0 (60,96)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005100AB              ; V1 (171,81)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00500085              ; V2 (133,80)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 599: (60,97) -> (172,83) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0061003C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005300AC
    sw      t0, 0x1810(t3)

    ; --- Linha 600: (60,99) -> (172,84) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0063003C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005400AC
    sw      t0, 0x1810(t3)

    ; --- Linha 601: (84,148) -> (197,165) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00940054
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500C5
    sw      t0, 0x1810(t3)

    ; --- Linha 602: (84,149) -> (197,167) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00950054
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700C5
    sw      t0, 0x1810(t3)

    ; --- Poly-line 603: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00970054              ; V0 (84,151)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800C5              ; V1 (197,168)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00B900C6              ; V2 (198,185)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD009D              ; V3 (157,189)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 604: (83,152) -> (196,170) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00980053
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA00C4
    sw      t0, 0x1810(t3)

    ; --- Linha 605: (83,154) -> (196,171) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009A0053
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00C4
    sw      t0, 0x1810(t3)

    ; --- Linha 606: (83,155) -> (196,173) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0053
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00C4
    sw      t0, 0x1810(t3)

    ; --- Poly-line 607: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0053              ; V0 (83,157)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00C4              ; V1 (196,174)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00C1              ; V2 (193,186)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00EB              ; V3 (235,188)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 608: (82,161) -> (195,179) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10052
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B300C3
    sw      t0, 0x1810(t3)

    ; --- Poly-line 609: 8 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B10055              ; V0 (85,177)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700B5              ; V1 (181,183)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900B5              ; V2 (181,169)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700B7              ; V3 (183,183)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900B8              ; V4 (184,169)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 5
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700BA              ; V5 (186,183)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 6
    sw      t0, 0x1810(t3)
    li      t0, 0x00B900D7              ; V6 (215,185)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 7
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800D8              ; V7 (216,168)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 610: 5 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B30055              ; V0 (85,179)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800B5              ; V1 (181,184)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA00B3              ; V2 (179,170)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800B5              ; V3 (181,184)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA00B2              ; V4 (178,170)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 611: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B40055              ; V0 (85,180)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00B5              ; V1 (181,186)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800B5              ; V2 (181,168)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 612: (85,182) -> (181,187) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B60055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00B5
    sw      t0, 0x1810(t3)

    ; --- Poly-line 613: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B70055              ; V0 (85,183)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00B5              ; V1 (181,189)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00B4              ; V2 (180,175)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 614: (85,185) -> (180,190) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B90055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00B4
    sw      t0, 0x1810(t3)

    ; --- Poly-line 615: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA0055              ; V0 (85,186)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000B4              ; V1 (180,192)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00B100B5              ; V2 (181,177)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00A5              ; V3 (165,175)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 616: (85,188) -> (180,193) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC0055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100B4
    sw      t0, 0x1810(t3)

    ; --- Linha 617: (85,189) -> (180,195) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD0055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300B4
    sw      t0, 0x1810(t3)

    ; --- Linha 618: (85,191) -> (180,196) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF0055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400B4
    sw      t0, 0x1810(t3)

    ; --- Linha 619: (88,207) -> (179,211) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF0058
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D300B3
    sw      t0, 0x1810(t3)

    ; --- Linha 620: (88,208) -> (179,212) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D00058
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D400B3
    sw      t0, 0x1810(t3)

    ; --- Linha 621: (88,210) -> (179,214) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D20058
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D600B3
    sw      t0, 0x1810(t3)

    ; --- Linha 622: (88,211) -> (179,215) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D30058
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D700B3
    sw      t0, 0x1810(t3)

    ; --- Linha 623: (88,213) -> (179,217) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D50058
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D900B3
    sw      t0, 0x1810(t3)

    ; --- Linha 624: (87,214) -> (178,218) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D60057
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA00B2
    sw      t0, 0x1810(t3)

    ; --- Linha 625: (87,216) -> (178,220) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D80057
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DC00B2
    sw      t0, 0x1810(t3)

    ; --- Linha 626: (87,217) -> (178,221) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D90057
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD00B2
    sw      t0, 0x1810(t3)

    ; --- Linha 627: (87,219) -> (178,223) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB0057
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DF00B2
    sw      t0, 0x1810(t3)

    ; --- Linha 628: (87,220) -> (178,224) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DC0057
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E000B2
    sw      t0, 0x1810(t3)

    ; --- Linha 629: (120,231) -> (185,232) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E70078
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E800B9
    sw      t0, 0x1810(t3)

    ; --- Linha 630: (120,232) -> (185,234) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E80078
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA00B9
    sw      t0, 0x1810(t3)

    ; --- Linha 631: (120,234) -> (185,235) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA0078
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB00B9
    sw      t0, 0x1810(t3)

    ; --- Linha 632: (120,235) -> (185,237) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB0078
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00ED00B9
    sw      t0, 0x1810(t3)

    ; --- Linha 633: (120,237) -> (185,238) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00ED0078
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE00B9
    sw      t0, 0x1810(t3)

    ; --- Linha 634: (120,238) -> (184,240) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE0078
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F000B8
    sw      t0, 0x1810(t3)

    ; --- Linha 635: (120,240) -> (184,241) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00078
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F100B8
    sw      t0, 0x1810(t3)

    ; --- Linha 636: (120,241) -> (184,243) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F10078
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F300B8
    sw      t0, 0x1810(t3)

    ; --- Linha 637: (120,243) -> (184,244) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F30078
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F400B8
    sw      t0, 0x1810(t3)

    ; --- Linha 638: (120,244) -> (184,246) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F40078
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F600B8
    sw      t0, 0x1810(t3)

    ; --- Poly-line 639: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C0005E              ; V0 (94,192)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00AA              ; V1 (170,191)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00B000AA              ; V2 (170,176)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 640: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C2005E              ; V0 (94,194)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100AA              ; V1 (170,193)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200B8              ; V2 (184,194)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 641: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C3005E              ; V0 (94,195)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200AA              ; V1 (170,194)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300B7              ; V2 (183,195)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 642: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C5005E              ; V0 (94,197)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400AA              ; V1 (170,196)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00AA              ; V2 (170,171)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 643: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C6005E              ; V0 (94,198)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C500AA              ; V1 (170,197)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00D10099              ; V2 (153,209)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 644: (95,200) -> (170,199) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C8005F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C700AA
    sw      t0, 0x1810(t3)

    ; --- Linha 645: (95,201) -> (170,200) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C9005F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C800AA
    sw      t0, 0x1810(t3)

    ; --- Linha 646: (95,203) -> (170,202) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB005F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CA00AA
    sw      t0, 0x1810(t3)

    ; --- Linha 647: (95,204) -> (170,203) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC005F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB00AA
    sw      t0, 0x1810(t3)

    ; --- Linha 648: (95,206) -> (170,205) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CE005F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD00AA
    sw      t0, 0x1810(t3)

    ; --- Linha 649: (93,169) -> (169,156) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A9005D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00A9
    sw      t0, 0x1810(t3)

    ; --- Linha 650: (94,171) -> (169,157) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB005E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00A9
    sw      t0, 0x1810(t3)

    ; --- Linha 651: (94,172) -> (169,159) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC005E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00A9
    sw      t0, 0x1810(t3)

    ; --- Linha 652: (94,174) -> (170,160) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE005E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000AA
    sw      t0, 0x1810(t3)

    ; --- Linha 653: (94,175) -> (170,162) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF005E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200AA
    sw      t0, 0x1810(t3)

    ; --- Linha 654: (95,177) -> (170,163) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B1005F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300AA
    sw      t0, 0x1810(t3)

    ; --- Linha 655: (95,178) -> (170,165) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B2005F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500AA
    sw      t0, 0x1810(t3)

    ; --- Linha 656: (95,180) -> (171,166) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B4005F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A600AB
    sw      t0, 0x1810(t3)

    ; --- Poly-line 657: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B5005F              ; V0 (95,181)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AB              ; V1 (171,168)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00AC              ; V2 (172,186)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800A5              ; V3 (165,168)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 658: (96,183) -> (171,169) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B70060
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900AB
    sw      t0, 0x1810(t3)

    ; --- Linha 659: (165,205) -> (219,206) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD00A5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CE00DB
    sw      t0, 0x1810(t3)

    ; --- Linha 660: (165,208) -> (219,209) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D000A5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D100DB
    sw      t0, 0x1810(t3)

    ; --- Linha 661: (165,210) -> (219,210) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D200A5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D200DB
    sw      t0, 0x1810(t3)

    ; --- Linha 662: (165,211) -> (219,212) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D300A5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D400DB
    sw      t0, 0x1810(t3)

    ; --- Linha 663: (165,213) -> (219,213) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D500A5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D500DB
    sw      t0, 0x1810(t3)

    ; --- Linha 664: (165,214) -> (219,215) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D600A5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D700DB
    sw      t0, 0x1810(t3)

    ; --- Linha 665: (165,216) -> (219,216) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D800A5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D800DB
    sw      t0, 0x1810(t3)

    ; --- Linha 666: (165,217) -> (219,218) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D900A5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA00DB
    sw      t0, 0x1810(t3)

    ; --- Linha 667: (165,219) -> (219,219) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB00A5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB00DB
    sw      t0, 0x1810(t3)

    ; --- Linha 668: (162,201) -> (201,201) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C900A2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C900C9
    sw      t0, 0x1810(t3)

    ; --- Linha 669: (162,203) -> (201,203) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB00A2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB00C9
    sw      t0, 0x1810(t3)

    ; --- Linha 670: (162,204) -> (201,204) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC00A2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC00C9
    sw      t0, 0x1810(t3)

    ; --- Linha 671: (162,206) -> (201,206) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CE00A2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CE00C9
    sw      t0, 0x1810(t3)

    ; --- Linha 672: (162,207) -> (201,207) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF00A2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF00C9
    sw      t0, 0x1810(t3)

    ; --- Linha 673: (162,209) -> (201,209) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D100A2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D100C9
    sw      t0, 0x1810(t3)

    ; --- Linha 674: (162,210) -> (201,210) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D200A2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D200C9
    sw      t0, 0x1810(t3)

    ; --- Linha 675: (162,212) -> (201,212) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D400A2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D400C9
    sw      t0, 0x1810(t3)

    ; --- Linha 676: (162,213) -> (201,213) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D500A2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D500C9
    sw      t0, 0x1810(t3)

    ; --- Poly-line 677: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C10096              ; V0 (150,193)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100C5              ; V1 (197,193)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100E2              ; V2 (226,193)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 678: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C30096              ; V0 (150,195)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300C5              ; V1 (197,195)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300E2              ; V2 (226,195)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 679: (150,199) -> (197,199) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C70096
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C700C5
    sw      t0, 0x1810(t3)

    ; --- Linha 680: (150,201) -> (197,201) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C90096
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C900C5
    sw      t0, 0x1810(t3)

    ; --- Linha 681: (150,202) -> (197,202) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CA0096
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CA00C5
    sw      t0, 0x1810(t3)

    ; --- Linha 682: (150,204) -> (197,204) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC0096
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC00C5
    sw      t0, 0x1810(t3)

    ; --- Linha 683: (150,205) -> (197,205) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD0096
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD00C5
    sw      t0, 0x1810(t3)

    ; --- Poly-line 684: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA009C              ; V0 (156,186)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00B600C5              ; V1 (197,182)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900C6              ; V2 (198,169)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00B900C8              ; V3 (200,185)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 685: (157,187) -> (198,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB009D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800C6
    sw      t0, 0x1810(t3)

    ; --- Poly-line 686: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE009D              ; V0 (157,190)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00C6              ; V1 (198,187)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00C7              ; V2 (199,174)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 687: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C0009D              ; V0 (157,192)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00C6              ; V1 (198,188)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00C30094              ; V2 (148,195)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 688: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C3009D              ; V0 (157,195)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00C6              ; V1 (198,191)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00C80095              ; V2 (149,200)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 689: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C4009D              ; V0 (157,196)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100C6              ; V1 (198,193)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00C90095              ; V2 (149,201)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 690: 5 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C6009D              ; V0 (157,198)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200C6              ; V1 (198,194)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB0095              ; V2 (149,203)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000A7              ; V3 (167,192)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x00B000A9              ; V4 (169,176)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 691: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C7009E              ; V0 (158,199)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400C7              ; V1 (199,196)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00CA00DA              ; V2 (218,202)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 692: (187,178) -> (216,180) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B200BB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400D8
    sw      t0, 0x1810(t3)

    ; --- Poly-line 693: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B300BB              ; V0 (187,179)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00B600D7              ; V1 (215,182)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700DF              ; V2 (223,167)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 694: (187,181) -> (215,183) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500BB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700D7
    sw      t0, 0x1810(t3)

    ; --- Poly-line 695: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800BB              ; V0 (187,184)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00D7              ; V1 (215,186)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800D6              ; V2 (214,168)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 696: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B900BA              ; V0 (186,185)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00D7              ; V1 (215,188)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00D8              ; V2 (216,174)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 697: 5 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00BA              ; V0 (186,187)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00D7              ; V1 (215,189)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00A5              ; V2 (165,187)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009F              ; V3 (159,170)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0098              ; V4 (152,173)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 698: 5 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00BA              ; V0 (186,188)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00D7              ; V1 (215,191)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00A5              ; V2 (165,189)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC009E              ; V3 (158,172)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x00C3009D              ; V4 (157,195)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 699: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00BA              ; V0 (186,190)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000D7              ; V1 (215,192)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00A5              ; V2 (165,190)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00DC0091              ; V3 (145,220)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 700: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00BA              ; V0 (186,191)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200D6              ; V1 (214,194)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000A5              ; V2 (165,192)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 701: (196,184) -> (226,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800C4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800E2
    sw      t0, 0x1810(t3)

    ; --- Linha 702: (196,186) -> (226,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00C4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00E2
    sw      t0, 0x1810(t3)

    ; --- Poly-line 703: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00C4              ; V0 (196,187)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00E2              ; V1 (226,187)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00E8              ; V2 (232,171)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700C9              ; V3 (201,167)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 704: (196,189) -> (226,189) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00C4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00E2
    sw      t0, 0x1810(t3)

    ; --- Linha 705: (196,190) -> (226,190) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00C4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00E2
    sw      t0, 0x1810(t3)

    ; --- Poly-line 706: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000C4              ; V0 (196,192)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000E2              ; V1 (226,192)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00E000F9              ; V2 (249,224)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 707: (150,207) -> (162,209) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF0096
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D100A2
    sw      t0, 0x1810(t3)

    ; --- Linha 708: (150,209) -> (162,210) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D10096
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D200A2
    sw      t0, 0x1810(t3)

    ; --- Linha 709: (149,210) -> (161,212) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D20095
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D400A1
    sw      t0, 0x1810(t3)

    ; --- Linha 710: (149,212) -> (161,213) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D40095
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D500A1
    sw      t0, 0x1810(t3)

    ; --- Linha 711: (149,213) -> (161,215) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D50095
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D700A1
    sw      t0, 0x1810(t3)

    ; --- Linha 712: (149,215) -> (161,216) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D70095
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D800A1
    sw      t0, 0x1810(t3)

    ; --- Linha 713: (149,216) -> (161,218) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D80095
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA00A1
    sw      t0, 0x1810(t3)

    ; --- Linha 714: (149,218) -> (161,219) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA0095
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB00A1
    sw      t0, 0x1810(t3)

    ; --- Linha 715: (148,219) -> (160,221) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB0094
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD00A0
    sw      t0, 0x1810(t3)

    ; --- Linha 716: (148,221) -> (160,222) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD0094
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DE00A0
    sw      t0, 0x1810(t3)

    ; --- Linha 717: (138,200) -> (184,196) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C8008A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400B8
    sw      t0, 0x1810(t3)

    ; --- Linha 718: (139,201) -> (185,197) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C9008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C500B9
    sw      t0, 0x1810(t3)

    ; --- Linha 719: (139,203) -> (185,199) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C700B9
    sw      t0, 0x1810(t3)

    ; --- Linha 720: (139,204) -> (185,200) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C800B9
    sw      t0, 0x1810(t3)

    ; --- Linha 721: (139,206) -> (185,202) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CE008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CA00B9
    sw      t0, 0x1810(t3)

    ; --- Linha 722: (139,207) -> (185,203) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB00B9
    sw      t0, 0x1810(t3)

    ; --- Linha 723: (139,209) -> (185,205) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D1008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD00B9
    sw      t0, 0x1810(t3)

    ; --- Linha 724: (139,210) -> (185,206) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D2008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CE00B9
    sw      t0, 0x1810(t3)

    ; --- Linha 725: (139,212) -> (185,208) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D4008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D000B9
    sw      t0, 0x1810(t3)

    ; --- Linha 726: (140,213) -> (186,209) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D5008C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D100BA
    sw      t0, 0x1810(t3)

    ; --- Linha 727: (193,178) -> (235,181) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B200C1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500EB
    sw      t0, 0x1810(t3)

    ; --- Linha 728: (193,180) -> (235,182) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400C1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B600EB
    sw      t0, 0x1810(t3)

    ; --- Linha 729: (193,181) -> (235,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500C1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800EB
    sw      t0, 0x1810(t3)

    ; --- Linha 730: (193,183) -> (235,185) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700C1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B900EB
    sw      t0, 0x1810(t3)

    ; --- Linha 731: (193,184) -> (235,187) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800C1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00EB
    sw      t0, 0x1810(t3)

    ; --- Linha 732: (193,187) -> (235,190) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00C1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00EB
    sw      t0, 0x1810(t3)

    ; --- Poly-line 733: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00C1              ; V0 (193,189)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00EB              ; V1 (235,191)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00D900F7              ; V2 (247,217)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 734: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00C1              ; V0 (193,190)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100EB              ; V1 (235,193)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00D900F6              ; V2 (246,217)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 735: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000C1              ; V0 (193,192)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200EB              ; V1 (235,194)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00C900F7              ; V2 (247,201)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 736: (237,192) -> (249,199) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000ED
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C700F9
    sw      t0, 0x1810(t3)

    ; --- Linha 737: (236,193) -> (248,200) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100EC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C800F8
    sw      t0, 0x1810(t3)

    ; --- Linha 738: (235,196) -> (246,203) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400EB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB00F6
    sw      t0, 0x1810(t3)

    ; --- Linha 739: (234,197) -> (245,204) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C500EA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC00F5
    sw      t0, 0x1810(t3)

    ; --- Linha 740: (233,198) -> (245,205) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C600E9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD00F5
    sw      t0, 0x1810(t3)

    ; --- Linha 741: (232,199) -> (244,206) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C700E8
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CE00F4
    sw      t0, 0x1810(t3)

    ; --- Linha 742: (232,201) -> (243,208) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C900E8
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D000F3
    sw      t0, 0x1810(t3)

    ; --- Linha 743: (231,202) -> (242,209) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CA00E7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D100F2
    sw      t0, 0x1810(t3)

    ; --- Linha 744: (230,203) -> (241,210) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB00E6
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D200F1
    sw      t0, 0x1810(t3)

    ; --- Linha 745: (179,110) -> (201,115) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006E00B3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007300C9
    sw      t0, 0x1810(t3)

    ; --- Linha 746: (179,112) -> (201,117) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007000B3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007500C9
    sw      t0, 0x1810(t3)

    ; --- Poly-line 747: 6 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100B3              ; V0 (179,113)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007600C9              ; V1 (201,118)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006100C8              ; V2 (200,97)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x006400B1              ; V3 (177,100)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x006400C7              ; V4 (199,100)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 5
    sw      t0, 0x1810(t3)
    li      t0, 0x006200D6              ; V5 (214,98)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 748: 6 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007300B2              ; V0 (178,115)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007800C8              ; V1 (200,120)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006200C6              ; V2 (198,98)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x006100B1              ; V3 (177,97)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x005E00C7              ; V4 (199,94)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 5
    sw      t0, 0x1810(t3)
    li      t0, 0x005B00CD              ; V5 (205,91)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 749: (178,116) -> (200,121) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007400B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007900C8
    sw      t0, 0x1810(t3)

    ; --- Poly-line 750: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007600B2              ; V0 (178,118)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00C8              ; V1 (200,123)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006400C6              ; V2 (198,100)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 751: (178,119) -> (200,124) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007700B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00C8
    sw      t0, 0x1810(t3)

    ; --- Linha 752: (177,121) -> (199,126) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007900B1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00C7
    sw      t0, 0x1810(t3)

    ; --- Linha 753: (177,122) -> (199,127) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00B1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00C7
    sw      t0, 0x1810(t3)

    ; --- Linha 754: (177,124) -> (199,129) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00B1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008100C7
    sw      t0, 0x1810(t3)

    ; --- Poly-line 755: 9 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006800AF              ; V0 (175,104)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x006700C6              ; V1 (198,103)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006700B1              ; V2 (177,103)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x006400C8              ; V3 (200,100)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00CB              ; V4 (203,123)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 5
    sw      t0, 0x1810(t3)
    li      t0, 0x007900B3              ; V5 (179,121)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 6
    sw      t0, 0x1810(t3)
    li      t0, 0x005800AD              ; V6 (173,88)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 7
    sw      t0, 0x1810(t3)
    li      t0, 0x00520082              ; V7 (130,82)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 8
    sw      t0, 0x1810(t3)
    li      t0, 0x005200B9              ; V8 (185,82)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 756: 6 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006900AF              ; V0 (175,105)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x006800C6              ; V1 (198,104)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006900B1              ; V2 (177,105)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00B2              ; V3 (178,127)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x008200C9              ; V4 (201,130)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 5
    sw      t0, 0x1810(t3)
    li      t0, 0x008200B3              ; V5 (179,130)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 757: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006B00AF              ; V0 (175,107)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x006A00C6              ; V1 (198,106)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006A00B1              ; V2 (177,106)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 758: 5 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006C00AF              ; V0 (175,108)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x006B00C6              ; V1 (198,107)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006C00B1              ; V2 (177,108)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00B1              ; V3 (177,127)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x006900B0              ; V4 (176,105)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 759: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006E00AF              ; V0 (175,110)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x006D00C6              ; V1 (198,109)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006D00B1              ; V2 (177,109)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 760: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00B0              ; V0 (176,111)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x006E00C7              ; V1 (199,110)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00B1              ; V2 (177,111)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 761: (176,113) -> (199,112) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100B0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007000C7
    sw      t0, 0x1810(t3)

    ; --- Linha 762: (176,114) -> (199,113) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007200B0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100C7
    sw      t0, 0x1810(t3)

    ; --- Linha 763: (176,116) -> (199,115) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007400B0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007300C7
    sw      t0, 0x1810(t3)

    ; --- Linha 764: (176,117) -> (199,116) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007500B0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007400C7
    sw      t0, 0x1810(t3)

    ; --- Poly-line 765: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006300B1              ; V0 (177,99)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x006300C7              ; V1 (199,99)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006000D5              ; V2 (213,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 766: (177,102) -> (199,102) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006600B1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006600C7
    sw      t0, 0x1810(t3)

    ; --- Linha 767: (175,90) -> (198,86) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00AF
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005600C6
    sw      t0, 0x1810(t3)

    ; --- Linha 768: (176,91) -> (198,88) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B00B0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005800C6
    sw      t0, 0x1810(t3)

    ; --- Poly-line 769: 6 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00B0              ; V0 (176,93)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005900C6              ; V1 (198,89)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005500DA              ; V2 (218,85)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00C8              ; V3 (200,90)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x005700DA              ; V4 (218,87)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 5
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00C8              ; V5 (200,92)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 770: (176,94) -> (199,91) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E00B0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B00C7
    sw      t0, 0x1810(t3)

    ; --- Poly-line 771: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006000B0              ; V0 (176,96)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00C7              ; V1 (199,92)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005800DA              ; V2 (218,88)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00C9              ; V3 (201,93)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 772: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006300B1              ; V0 (177,99)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00C7              ; V1 (199,95)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00CE              ; V2 (206,92)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 773: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006600B1              ; V0 (177,102)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x006200C8              ; V1 (200,98)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00CF              ; V2 (207,95)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 774: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B1              ; V0 (177,79)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00C3              ; V1 (195,79)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0106              ; V2 (262,79)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 775: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B1              ; V0 (177,81)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C3              ; V1 (195,80)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00500106              ; V2 (262,80)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0092              ; V3 (146,75)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 776: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005200B1              ; V0 (177,82)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C3              ; V1 (195,82)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00520106              ; V2 (262,82)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0106              ; V3 (262,30)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 777: (177,84) -> (195,83) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005400B1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C3
    sw      t0, 0x1810(t3)

    ; --- Linha 778: (177,85) -> (195,85) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005500B1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C3
    sw      t0, 0x1810(t3)

    ; --- Linha 779: (178,87) -> (196,86) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005700B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005600C4
    sw      t0, 0x1810(t3)

    ; --- Poly-line 780: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005800B2              ; V0 (178,88)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005800C4              ; V1 (196,88)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C9              ; V2 (201,84)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0112              ; V3 (274,79)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 781: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00B2              ; V0 (178,90)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005900C4              ; V1 (196,89)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005700CB              ; V2 (203,87)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 782: (178,91) -> (196,91) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B00B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B00C4
    sw      t0, 0x1810(t3)

    ; --- Linha 783: (178,93) -> (196,92) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00C4
    sw      t0, 0x1810(t3)

    ; --- Poly-line 784: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004900B1              ; V0 (177,73)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004900C8              ; V1 (200,73)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00430111              ; V2 (273,67)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 785: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00B1              ; V0 (177,74)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00C8              ; V1 (200,74)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x0046010C              ; V2 (268,70)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 786: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C00B1              ; V0 (177,76)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004C00C8              ; V1 (200,76)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x0047010C              ; V2 (268,71)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 787: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00B1              ; V0 (177,77)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C8              ; V1 (200,77)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x0049010C              ; V2 (268,73)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 788: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B1              ; V0 (177,79)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00C8              ; V1 (200,79)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004A010C              ; V2 (268,74)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 789: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B1              ; V0 (177,80)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C8              ; V1 (200,80)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004C010C              ; V2 (268,76)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 790: (177,82) -> (200,82) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005200B1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C8
    sw      t0, 0x1810(t3)

    ; --- Linha 791: (177,83) -> (200,83) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C8
    sw      t0, 0x1810(t3)

    ; --- Linha 792: (177,85) -> (200,85) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005500B1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C8
    sw      t0, 0x1810(t3)

    ; --- Linha 793: (177,86) -> (200,86) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005600B1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005600C8
    sw      t0, 0x1810(t3)

    ; --- Poly-line 794: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008400B3              ; V0 (179,132)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008200CA              ; V1 (202,130)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008000B2              ; V2 (178,128)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 795: (179,133) -> (202,132) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008500B3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008400CA
    sw      t0, 0x1810(t3)

    ; --- Poly-line 796: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008700B3              ; V0 (179,135)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008500CA              ; V1 (202,133)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008300DA              ; V2 (218,131)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 797: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008800B3              ; V0 (179,136)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008700CA              ; V1 (202,135)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008500DB              ; V2 (219,133)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 798: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B4              ; V0 (180,138)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008800CA              ; V1 (202,136)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008600DB              ; V2 (219,134)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 799: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B4              ; V0 (180,139)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00CA              ; V1 (202,138)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008800DB              ; V2 (219,136)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 800: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B4              ; V0 (180,141)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00CA              ; V1 (202,139)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00D6              ; V2 (214,141)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 801: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00B4              ; V0 (180,142)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00CA              ; V1 (202,141)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00D6              ; V2 (214,142)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 802: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009000B4              ; V0 (180,144)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00CA              ; V1 (202,142)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009000D6              ; V2 (214,144)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 803: (179,122) -> (202,125) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00B3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00CA
    sw      t0, 0x1810(t3)

    ; --- Linha 804: (178,124) -> (201,127) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00C9
    sw      t0, 0x1810(t3)

    ; --- Linha 805: (178,125) -> (201,128) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008000C9
    sw      t0, 0x1810(t3)

    ; --- Linha 806: (178,130) -> (201,133) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008200B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008500C9
    sw      t0, 0x1810(t3)

    ; --- Poly-line 807: 5 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008300B2              ; V0 (178,131)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008600C9              ; V1 (201,134)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B1              ; V2 (177,134)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x008900C8              ; V3 (200,137)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x008700B1              ; V4 (177,135)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 808: (177,133) -> (200,136) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008500B1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008800C8
    sw      t0, 0x1810(t3)

    ; --- Poly-line 809: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B1              ; V0 (177,137)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00C9              ; V1 (201,138)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00D9              ; V2 (217,139)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 810: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B1              ; V0 (177,138)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00C9              ; V1 (201,139)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00D9              ; V2 (217,141)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00DF              ; V3 (223,122)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 811: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B1              ; V0 (177,140)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00C9              ; V1 (201,141)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00D8              ; V2 (216,142)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 812: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B1              ; V0 (177,141)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00C8              ; V1 (200,142)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009000D8              ; V2 (216,144)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 813: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00B1              ; V0 (177,143)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C8              ; V1 (200,144)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009100D8              ; V2 (216,145)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 814: 5 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009000B1              ; V0 (177,144)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x009100C8              ; V1 (200,145)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009300D8              ; V2 (216,147)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x009100C9              ; V3 (201,145)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x009400D5              ; V4 (213,148)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 815: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B1              ; V0 (177,146)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x009300C8              ; V1 (200,147)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009400D8              ; V2 (216,148)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x009300C9              ; V3 (201,147)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 816: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009300B1              ; V0 (177,147)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x009400C8              ; V1 (200,148)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009500D7              ; V2 (215,149)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 817: (178,140) -> (197,141) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00C5
    sw      t0, 0x1810(t3)

    ; --- Linha 818: (178,141) -> (197,142) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00C5
    sw      t0, 0x1810(t3)

    ; --- Linha 819: (178,143) -> (197,144) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C5
    sw      t0, 0x1810(t3)

    ; --- Linha 820: (178,144) -> (197,145) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009000B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009100C5
    sw      t0, 0x1810(t3)

    ; --- Linha 821: (178,146) -> (197,147) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009300C5
    sw      t0, 0x1810(t3)

    ; --- Linha 822: (178,147) -> (197,148) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009300B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009400C5
    sw      t0, 0x1810(t3)

    ; --- Linha 823: (178,149) -> (197,150) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009500B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009600C5
    sw      t0, 0x1810(t3)

    ; --- Linha 824: (178,150) -> (197,151) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009600B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C5
    sw      t0, 0x1810(t3)

    ; --- Linha 825: (178,152) -> (197,153) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009800B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009900C5
    sw      t0, 0x1810(t3)

    ; --- Linha 826: (178,153) -> (197,154) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009A00C5
    sw      t0, 0x1810(t3)

    ; --- Poly-line 827: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009E              ; V0 (158,136)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008800B6              ; V1 (182,136)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008800AB              ; V2 (171,136)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x008700A3              ; V3 (163,135)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 828: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A009E              ; V0 (158,138)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B6              ; V1 (182,138)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008900AB              ; V2 (171,137)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A3              ; V3 (163,137)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 829: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B009E              ; V0 (158,139)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B6              ; V1 (182,139)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00AB              ; V2 (171,139)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00A3              ; V3 (163,138)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 830: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D009E              ; V0 (158,141)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B6              ; V1 (182,141)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00AB              ; V2 (171,142)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 831: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E009E              ; V0 (158,142)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00B6              ; V1 (182,142)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00AB              ; V2 (171,143)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 832: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0090009E              ; V0 (158,144)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x009000B6              ; V1 (182,144)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009100AB              ; V2 (171,145)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 833: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0091009E              ; V0 (158,145)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x009100B6              ; V1 (182,145)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009200AB              ; V2 (171,146)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 834: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0093009E              ; V0 (158,147)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x009300B6              ; V1 (182,147)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009200A5              ; V2 (165,146)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 835: 6 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0094009E              ; V0 (158,148)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x009400B6              ; V1 (182,148)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009200A0              ; V2 (160,146)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x009400B5              ; V3 (181,148)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x009400A0              ; V4 (160,148)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 5
    sw      t0, 0x1810(t3)
    li      t0, 0x009600B5              ; V5 (181,150)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 836: (158,150) -> (182,150) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0096009E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009600B6
    sw      t0, 0x1810(t3)

    ; --- Linha 837: (171,133) -> (182,132) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008500AB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008400B6
    sw      t0, 0x1810(t3)

    ; --- Poly-line 838: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008600AB              ; V0 (171,134)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B6              ; V1 (182,134)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008400A6              ; V2 (166,132)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x008500B4              ; V3 (180,133)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 839: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00AB              ; V0 (171,140)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B7              ; V1 (183,140)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00A6              ; V2 (166,138)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 840: (167,134) -> (180,134) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B4
    sw      t0, 0x1810(t3)

    ; --- Linha 841: (167,136) -> (180,136) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008800A7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008800B4
    sw      t0, 0x1810(t3)

    ; --- Linha 842: (167,137) -> (180,137) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B4
    sw      t0, 0x1810(t3)

    ; --- Poly-line 843: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00A7              ; V0 (167,139)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B4              ; V1 (180,139)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005E00B3              ; V2 (179,94)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00B1              ; V3 (177,77)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 844: (167,140) -> (180,140) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00A7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B4
    sw      t0, 0x1810(t3)

    ; --- Linha 845: (167,142) -> (180,142) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00A7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00B4
    sw      t0, 0x1810(t3)

    ; --- Linha 846: (167,143) -> (180,143) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00A7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00B4
    sw      t0, 0x1810(t3)

    ; --- Linha 847: (167,145) -> (180,145) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009100A7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009100B4
    sw      t0, 0x1810(t3)

    ; --- Poly-line 848: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009200A7              ; V0 (167,146)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B4              ; V1 (180,146)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00B5              ; V2 (181,124)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 849: (204,133) -> (215,135) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008500CC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008700D7
    sw      t0, 0x1810(t3)

    ; --- Linha 850: (204,134) -> (215,136) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008600CC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008800D7
    sw      t0, 0x1810(t3)

    ; --- Linha 851: (204,136) -> (215,138) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008800CC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00D7
    sw      t0, 0x1810(t3)

    ; --- Linha 852: (203,137) -> (214,139) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008900CB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00D6
    sw      t0, 0x1810(t3)

    ; --- Linha 853: (202,143) -> (213,145) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00CA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009100D5
    sw      t0, 0x1810(t3)

    ; --- Linha 854: (202,145) -> (213,147) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009100CA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009300D5
    sw      t0, 0x1810(t3)

    ; --- Linha 855: (202,139) -> (219,137) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00CA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008900DB
    sw      t0, 0x1810(t3)

    ; --- Linha 856: (203,140) -> (219,139) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00CB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00DB
    sw      t0, 0x1810(t3)

    ; --- Linha 857: (203,142) -> (219,140) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00CB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00DB
    sw      t0, 0x1810(t3)

    ; --- Poly-line 858: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00CB              ; V0 (203,143)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00DB              ; V1 (219,142)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00E0              ; V2 (224,122)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 859: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009100CB              ; V0 (203,145)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00DB              ; V1 (219,143)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00E2              ; V2 (226,123)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 860: (203,146) -> (220,145) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009200CB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009100DC
    sw      t0, 0x1810(t3)

    ; --- Linha 861: (202,133) -> (217,135) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008500CA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008700D9
    sw      t0, 0x1810(t3)

    ; --- Linha 862: (202,134) -> (217,136) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008600CA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008800D9
    sw      t0, 0x1810(t3)

    ; --- Linha 863: (201,136) -> (217,138) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008800C9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00D9
    sw      t0, 0x1810(t3)

    ; --- Poly-line 864: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A6              ; V0 (166,134)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008700B7              ; V1 (183,135)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A1              ; V2 (161,134)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 865: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008700A6              ; V0 (166,135)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B7              ; V1 (183,137)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008800A1              ; V2 (161,136)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 866: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A6              ; V0 (166,137)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B7              ; V1 (183,138)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A1              ; V2 (161,137)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 867: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00A5              ; V0 (165,140)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B6              ; V1 (182,141)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00A1              ; V2 (161,139)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 868: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00A5              ; V0 (165,141)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00B6              ; V1 (182,143)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00A1              ; V2 (161,140)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 869: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00A5              ; V0 (165,143)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x009000B6              ; V1 (182,144)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00A0              ; V2 (160,142)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 870: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009000A5              ; V0 (165,144)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B6              ; V1 (182,146)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00A0              ; V2 (160,143)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 871: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009100A0              ; V0 (160,145)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B6              ; V1 (182,146)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00A1              ; V2 (161,143)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00910099              ; V3 (153,145)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 872: (122,69) -> (179,69) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0045007A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004500B3
    sw      t0, 0x1810(t3)

    ; --- Linha 873: (122,71) -> (179,71) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0047007A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004700B3
    sw      t0, 0x1810(t3)

    ; --- Linha 874: (122,72) -> (179,72) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0048007A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004800B3
    sw      t0, 0x1810(t3)

    ; --- Linha 875: (122,74) -> (179,74) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A007A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00B3
    sw      t0, 0x1810(t3)

    ; --- Poly-line 876: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004B007A              ; V0 (122,75)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004B00B3              ; V1 (179,75)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00B7              ; V2 (183,93)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B6              ; V3 (182,139)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 877: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007A              ; V0 (122,77)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00B3              ; V1 (179,77)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00460088              ; V2 (136,70)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 878: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004E007A              ; V0 (122,78)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00B3              ; V1 (179,78)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00470087              ; V2 (135,71)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 879: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007A              ; V0 (122,80)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B3              ; V1 (179,80)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00490087              ; V2 (135,73)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 880: (122,81) -> (179,81) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0051007A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B3
    sw      t0, 0x1810(t3)

    ; --- Poly-line 881: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0053007A              ; V0 (122,83)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B3              ; V1 (179,83)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00B7              ; V2 (183,126)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 882: (113,68) -> (184,67) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00440071
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004300B8
    sw      t0, 0x1810(t3)

    ; --- Linha 883: (113,69) -> (184,69) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00450071
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004500B8
    sw      t0, 0x1810(t3)

    ; --- Linha 884: (113,71) -> (184,70) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00470071
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004600B8
    sw      t0, 0x1810(t3)

    ; --- Linha 885: (113,72) -> (184,72) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00480071
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004800B8
    sw      t0, 0x1810(t3)

    ; --- Linha 886: (113,74) -> (184,73) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0071
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004900B8
    sw      t0, 0x1810(t3)

    ; --- Linha 887: (114,75) -> (184,75) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0072
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004B00B8
    sw      t0, 0x1810(t3)

    ; --- Linha 888: (114,77) -> (184,76) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0072
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C00B8
    sw      t0, 0x1810(t3)

    ; --- Poly-line 889: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0072              ; V0 (114,78)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00B8              ; V1 (184,78)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0081              ; V2 (129,77)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x005000A8              ; V3 (168,80)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 890: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00500072              ; V0 (114,80)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B8              ; V1 (184,79)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0081              ; V2 (129,78)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x005100A8              ; V3 (168,81)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 891: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00510072              ; V0 (114,81)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B8              ; V1 (184,81)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00500081              ; V2 (129,80)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x005500AD              ; V3 (173,85)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 892: (129,71) -> (185,71) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00470081
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004700B9
    sw      t0, 0x1810(t3)

    ; --- Linha 893: (129,72) -> (185,73) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00480081
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004900B9
    sw      t0, 0x1810(t3)

    ; --- Linha 894: (129,74) -> (185,74) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0081
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00B9
    sw      t0, 0x1810(t3)

    ; --- Linha 895: (129,75) -> (185,76) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0081
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C00B9
    sw      t0, 0x1810(t3)

    ; --- Poly-line 896: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00530081              ; V0 (129,83)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B9              ; V1 (185,83)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00BD              ; V2 (189,126)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 897: (129,84) -> (185,85) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00540081
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005500B9
    sw      t0, 0x1810(t3)

    ; --- Linha 898: (139,68) -> (181,68) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0044008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004400B5
    sw      t0, 0x1810(t3)

    ; --- Linha 899: (139,70) -> (181,70) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0046008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004600B5
    sw      t0, 0x1810(t3)

    ; --- Linha 900: (139,71) -> (181,71) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0047008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004700B5
    sw      t0, 0x1810(t3)

    ; --- Linha 901: (139,73) -> (181,73) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0049008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004900B5
    sw      t0, 0x1810(t3)

    ; --- Linha 902: (139,74) -> (181,74) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00B5
    sw      t0, 0x1810(t3)

    ; --- Poly-line 903: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C008B              ; V0 (139,76)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004C00B5              ; V1 (181,76)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00B8              ; V2 (184,92)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 904: (139,77) -> (181,77) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00B5
    sw      t0, 0x1810(t3)

    ; --- Linha 905: (139,79) -> (181,79) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B5
    sw      t0, 0x1810(t3)

    ; --- Linha 906: (139,80) -> (181,80) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B5
    sw      t0, 0x1810(t3)

    ; --- Linha 907: (139,82) -> (181,82) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0052008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005200B5
    sw      t0, 0x1810(t3)

    ; --- Linha 908: (139,67) -> (190,68) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0043008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004400BE
    sw      t0, 0x1810(t3)

    ; --- Linha 909: (139,68) -> (190,70) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0044008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004600BE
    sw      t0, 0x1810(t3)

    ; --- Linha 910: (139,70) -> (190,71) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0046008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004700BE
    sw      t0, 0x1810(t3)

    ; --- Linha 911: (139,71) -> (190,73) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0047008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004900BE
    sw      t0, 0x1810(t3)

    ; --- Linha 912: (139,73) -> (190,74) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0049008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00BE
    sw      t0, 0x1810(t3)

    ; --- Linha 913: (139,74) -> (189,76) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C00BD
    sw      t0, 0x1810(t3)

    ; --- Linha 914: (139,76) -> (189,77) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00BD
    sw      t0, 0x1810(t3)

    ; --- Linha 915: (139,77) -> (189,79) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BD
    sw      t0, 0x1810(t3)

    ; --- Linha 916: (139,79) -> (189,80) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BD
    sw      t0, 0x1810(t3)

    ; --- Poly-line 917: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008B              ; V0 (139,80)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005200BD              ; V1 (189,82)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00C1              ; V2 (193,126)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 918: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004400A2              ; V0 (162,68)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004500C5              ; V1 (197,69)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004700F9              ; V2 (249,71)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 919: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004500A2              ; V0 (162,69)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004700C5              ; V1 (197,71)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004800F9              ; V2 (249,72)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 920: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004700A2              ; V0 (162,71)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004800C5              ; V1 (197,72)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00F9              ; V2 (249,74)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x001600F7              ; V3 (247,22)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 921: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004800A2              ; V0 (162,72)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00C5              ; V1 (197,74)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004B00F9              ; V2 (249,75)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 922: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00A2              ; V0 (162,74)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004B00C5              ; V1 (197,75)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00F9              ; V2 (249,77)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 923: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004B00A1              ; V0 (161,75)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C5              ; V1 (197,77)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00F9              ; V2 (249,78)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 924: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00A1              ; V0 (161,77)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C5              ; V1 (197,78)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005000F9              ; V2 (249,80)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 925: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00A1              ; V0 (161,78)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C5              ; V1 (197,80)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005100F9              ; V2 (249,81)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 926: (161,80) -> (197,81) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005000A1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C5
    sw      t0, 0x1810(t3)

    ; --- Linha 927: (161,81) -> (197,83) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005100A1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C5
    sw      t0, 0x1810(t3)

    ; --- Linha 928: (249,69) -> (197,68) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004500F9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004400C5
    sw      t0, 0x1810(t3)

    ; --- Linha 929: (249,68) -> (197,67) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004400F9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004300C5
    sw      t0, 0x1810(t3)

    ; --- Linha 930: (194,70) -> (239,67) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004600C2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004300EF
    sw      t0, 0x1810(t3)

    ; --- Linha 931: (194,71) -> (239,69) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004700C2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004500EF
    sw      t0, 0x1810(t3)

    ; --- Linha 932: (194,73) -> (239,70) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004900C2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004600EF
    sw      t0, 0x1810(t3)

    ; --- Linha 933: (194,74) -> (239,72) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00C2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004800EF
    sw      t0, 0x1810(t3)

    ; --- Linha 934: (194,76) -> (239,73) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C00C2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004900EF
    sw      t0, 0x1810(t3)

    ; --- Poly-line 935: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C2              ; V0 (194,77)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004B00F0              ; V1 (240,75)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x001700ED              ; V2 (237,23)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 936: (194,79) -> (240,76) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00C2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C00F0
    sw      t0, 0x1810(t3)

    ; --- Linha 937: (194,80) -> (240,78) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00F0
    sw      t0, 0x1810(t3)

    ; --- Linha 938: (194,82) -> (240,79) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00F0
    sw      t0, 0x1810(t3)

    ; --- Linha 939: (194,83) -> (240,81) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005100F0
    sw      t0, 0x1810(t3)

    ; --- Linha 940: (196,68) -> (262,68) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004400C4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00440106
    sw      t0, 0x1810(t3)

    ; --- Poly-line 941: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004600C4              ; V0 (196,70)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00460106              ; V1 (262,70)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00410092              ; V2 (146,65)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 942: (196,71) -> (262,71) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004700C4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00470106
    sw      t0, 0x1810(t3)

    ; --- Poly-line 943: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004900C4              ; V0 (196,73)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00490106              ; V1 (262,73)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00440092              ; V2 (146,68)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 944: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00C4              ; V0 (196,74)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0106              ; V1 (262,74)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00460092              ; V2 (146,70)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 945: (196,76) -> (262,76) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C00C4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0106
    sw      t0, 0x1810(t3)

    ; --- Poly-line 946: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C4              ; V0 (196,77)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0106              ; V1 (262,77)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00490092              ; V2 (146,73)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 947: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0062006C              ; V0 (108,98)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x006700A6              ; V1 (166,103)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006000A2              ; V2 (162,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 948: 5 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0064006C              ; V0 (108,100)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x006800A5              ; V1 (165,104)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00A6              ; V2 (166,127)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x006B00A7              ; V3 (167,107)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x0066006E              ; V4 (110,102)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 949: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0065006C              ; V0 (108,101)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x006A00A5              ; V1 (165,106)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006C0088              ; V2 (136,108)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x006C009C              ; V3 (156,108)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 950: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0067006C              ; V0 (108,103)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x006B00A5              ; V1 (165,107)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00A5              ; V2 (165,126)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 951: (108,104) -> (165,109) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0068006C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006D00A5
    sw      t0, 0x1810(t3)

    ; --- Linha 952: (107,106) -> (165,110) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006A006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006E00A5
    sw      t0, 0x1810(t3)

    ; --- Linha 953: (107,107) -> (165,112) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006B006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007000A5
    sw      t0, 0x1810(t3)

    ; --- Linha 954: (107,109) -> (165,113) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006D006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100A5
    sw      t0, 0x1810(t3)

    ; --- Linha 955: (107,110) -> (165,115) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006E006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007300A5
    sw      t0, 0x1810(t3)

    ; --- Linha 956: (107,112) -> (164,116) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0070006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007400A4
    sw      t0, 0x1810(t3)

    ; --- Linha 957: (109,103) -> (167,109) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0067006D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006D00A7
    sw      t0, 0x1810(t3)

    ; --- Linha 958: (109,105) -> (167,110) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006E00A7
    sw      t0, 0x1810(t3)

    ; --- Linha 959: (109,106) -> (167,112) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006A006D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007000A7
    sw      t0, 0x1810(t3)

    ; --- Linha 960: (109,108) -> (167,113) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006C006D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100A7
    sw      t0, 0x1810(t3)

    ; --- Linha 961: (109,109) -> (166,115) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006D006D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007300A6
    sw      t0, 0x1810(t3)

    ; --- Linha 962: (109,111) -> (166,116) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F006D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007400A6
    sw      t0, 0x1810(t3)

    ; --- Linha 963: (109,112) -> (166,118) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0070006D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007600A6
    sw      t0, 0x1810(t3)

    ; --- Linha 964: (109,114) -> (166,119) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0072006D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007700A6
    sw      t0, 0x1810(t3)

    ; --- Linha 965: (108,115) -> (166,121) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0073006C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007900A6
    sw      t0, 0x1810(t3)

    ; --- Linha 966: (107,115) -> (158,114) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0073006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0072009E
    sw      t0, 0x1810(t3)

    ; --- Linha 967: (107,116) -> (158,116) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0074006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0074009E
    sw      t0, 0x1810(t3)

    ; --- Linha 968: (107,118) -> (158,117) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0076006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0075009E
    sw      t0, 0x1810(t3)

    ; --- Linha 969: (107,119) -> (158,119) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0077009E
    sw      t0, 0x1810(t3)

    ; --- Linha 970: (107,121) -> (158,120) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0079006B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0078009E
    sw      t0, 0x1810(t3)

    ; --- Linha 971: (108,122) -> (158,122) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007A006C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007A009E
    sw      t0, 0x1810(t3)

    ; --- Linha 972: (108,124) -> (158,123) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C006C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007B009E
    sw      t0, 0x1810(t3)

    ; --- Linha 973: (108,125) -> (158,125) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D006C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D009E
    sw      t0, 0x1810(t3)

    ; --- Linha 974: (108,127) -> (158,126) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F006C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E009E
    sw      t0, 0x1810(t3)

    ; --- Linha 975: (108,128) -> (158,128) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0080006C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0080009E
    sw      t0, 0x1810(t3)

    ; --- Poly-line 976: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005F007C              ; V0 (124,95)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00800088              ; V1 (136,128)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0083              ; V2 (131,95)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 977: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005F007A              ; V0 (122,95)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00800087              ; V1 (135,128)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00600081              ; V2 (129,96)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x005B009E              ; V3 (158,91)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 978: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00600079              ; V0 (121,96)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00810086              ; V1 (134,129)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00600080              ; V2 (128,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 979: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00600078              ; V0 (120,96)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00810084              ; V1 (132,129)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x0060007E              ; V2 (126,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 980: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00610076              ; V0 (118,97)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00820083              ; V1 (131,130)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x0061007B              ; V2 (123,97)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 981: (117,97) -> (129,130) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00610075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00820081
    sw      t0, 0x1810(t3)

    ; --- Linha 982: (115,98) -> (128,131) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00620073
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00830080
    sw      t0, 0x1810(t3)

    ; --- Linha 983: (114,98) -> (126,131) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00620072
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0083007E
    sw      t0, 0x1810(t3)

    ; --- Linha 984: (113,99) -> (125,132) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00630071
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0084007D
    sw      t0, 0x1810(t3)

    ; --- Poly-line 985: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0063006F              ; V0 (111,99)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x0084007C              ; V1 (124,132)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x0079007E              ; V2 (126,121)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 986: (137,94) -> (143,126) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0089
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E008F
    sw      t0, 0x1810(t3)

    ; --- Linha 987: (135,94) -> (142,126) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0087
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E008E
    sw      t0, 0x1810(t3)

    ; --- Linha 988: (134,95) -> (140,127) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0086
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F008C
    sw      t0, 0x1810(t3)

    ; --- Linha 989: (132,95) -> (139,127) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0084
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F008B
    sw      t0, 0x1810(t3)

    ; --- Linha 990: (125,97) -> (131,129) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0061007D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00810083
    sw      t0, 0x1810(t3)

    ; --- Linha 991: (148,99) -> (146,135) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00630094
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00870092
    sw      t0, 0x1810(t3)

    ; --- Linha 992: (147,99) -> (144,135) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00630093
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00870090
    sw      t0, 0x1810(t3)

    ; --- Linha 993: (145,99) -> (143,135) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00630091
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0087008F
    sw      t0, 0x1810(t3)

    ; --- Linha 994: (144,99) -> (141,135) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00630090
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0087008D
    sw      t0, 0x1810(t3)

    ; --- Linha 995: (142,99) -> (140,135) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0063008E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0087008C
    sw      t0, 0x1810(t3)

    ; --- Linha 996: (141,99) -> (138,134) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0063008D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0086008A
    sw      t0, 0x1810(t3)

    ; --- Poly-line 997: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0063008B              ; V0 (139,99)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00860089              ; V1 (137,134)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007B008A              ; V2 (138,123)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 998: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0063008A              ; V0 (138,99)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00860087              ; V1 (135,134)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0089              ; V2 (137,122)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 999: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00630088              ; V0 (136,99)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00860086              ; V1 (134,134)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0087              ; V2 (135,122)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1000: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00630087              ; V0 (135,99)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00860084              ; V1 (132,134)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0086              ; V2 (134,122)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1001: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0069009C              ; V0 (156,105)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0094              ; V1 (148,139)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x0083006D              ; V2 (109,131)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x002B006E              ; V3 (110,43)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1002: (155,104) -> (146,138) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0068009B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0092
    sw      t0, 0x1810(t3)

    ; --- Linha 1003: (153,104) -> (145,138) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00680099
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0091
    sw      t0, 0x1810(t3)

    ; --- Linha 1004: (152,104) -> (143,138) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00680098
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008F
    sw      t0, 0x1810(t3)

    ; --- Linha 1005: (150,103) -> (142,137) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00670096
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0089008E
    sw      t0, 0x1810(t3)

    ; --- Linha 1006: (149,103) -> (140,137) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00670095
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0089008C
    sw      t0, 0x1810(t3)

    ; --- Linha 1007: (147,102) -> (139,136) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00660093
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0088008B
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1008: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00660092              ; V0 (146,102)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00880089              ; V1 (137,136)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0089              ; V2 (137,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1009: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00660090              ; V0 (144,102)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00880088              ; V1 (136,136)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0088              ; V2 (136,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1010: (143,101) -> (134,135) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0065008F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00870086
    sw      t0, 0x1810(t3)

    ; --- Linha 1011: (163,106) -> (152,134) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006A00A3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00860098
    sw      t0, 0x1810(t3)

    ; --- Linha 1012: (162,105) -> (150,133) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006900A2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00850096
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1013: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006800A0              ; V0 (160,104)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00840095              ; V1 (149,132)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007D006F              ; V2 (111,125)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1014: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0068009F              ; V0 (159,104)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00840094              ; V1 (148,132)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00810075              ; V2 (117,129)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1015: 5 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0067009E              ; V0 (158,103)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00830092              ; V1 (146,131)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008F0074              ; V2 (116,143)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00C30072              ; V3 (114,195)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x00220071              ; V4 (113,34)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1016: (156,103) -> (145,131) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0067009C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00830091
    sw      t0, 0x1810(t3)

    ; --- Linha 1017: (155,102) -> (143,130) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0066009B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0082008F
    sw      t0, 0x1810(t3)

    ; --- Linha 1018: (154,102) -> (142,130) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0066009A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0082008E
    sw      t0, 0x1810(t3)

    ; --- Linha 1019: (152,101) -> (141,129) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00650098
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0081008D
    sw      t0, 0x1810(t3)

    ; --- Linha 1020: (151,100) -> (139,128) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00640097
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0080008B
    sw      t0, 0x1810(t3)

    ; --- Linha 1021: (112,119) -> (150,127) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00770070
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F0096
    sw      t0, 0x1810(t3)

    ; --- Linha 1022: (112,120) -> (150,128) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00780070
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00800096
    sw      t0, 0x1810(t3)

    ; --- Linha 1023: (111,122) -> (149,130) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007A006F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00820095
    sw      t0, 0x1810(t3)

    ; --- Linha 1024: (111,123) -> (149,131) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007B006F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00830095
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1025: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E006E              ; V0 (110,126)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00860094              ; V1 (148,134)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00840075              ; V2 (117,132)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1026: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0080006E              ; V0 (110,128)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00880094              ; V1 (148,136)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00850074              ; V2 (116,133)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1027: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0081006E              ; V0 (110,129)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00890094              ; V1 (148,137)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00870074              ; V2 (116,135)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1028: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0084006D              ; V0 (109,132)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0093              ; V1 (147,140)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0074              ; V2 (116,138)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1029: (117,126) -> (148,128) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E0075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00800094
    sw      t0, 0x1810(t3)

    ; --- Linha 1030: (117,127) -> (148,130) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F0075
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00820094
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1031: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00820075              ; V0 (117,130)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00850094              ; V1 (148,133)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00900075              ; V2 (117,144)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1032: (116,136) -> (147,139) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00880074
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0093
    sw      t0, 0x1810(t3)

    ; --- Linha 1033: (116,139) -> (147,142) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0074
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0093
    sw      t0, 0x1810(t3)

    ; --- Linha 1034: (115,139) -> (145,127) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0073
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F0091
    sw      t0, 0x1810(t3)

    ; --- Linha 1035: (115,140) -> (146,129) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0073
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00810092
    sw      t0, 0x1810(t3)

    ; --- Linha 1036: (116,141) -> (146,130) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0074
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00820092
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1037: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00920075              ; V0 (117,146)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00860094              ; V1 (148,134)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x0096007A              ; V2 (122,150)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1038: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00930076              ; V0 (118,147)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00880094              ; V1 (148,136)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x0097007B              ; V2 (123,151)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1039: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00950076              ; V0 (118,149)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00890095              ; V1 (149,137)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x0098007C              ; V2 (124,152)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1040: (119,150) -> (149,138) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00960077
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0095
    sw      t0, 0x1810(t3)

    ; --- Linha 1041: (119,151) -> (150,140) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00970077
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0096
    sw      t0, 0x1810(t3)

    ; --- Linha 1042: (121,148) -> (146,132) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00940079
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00840092
    sw      t0, 0x1810(t3)

    ; --- Linha 1043: (125,153) -> (150,137) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0099007D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00890096
    sw      t0, 0x1810(t3)

    ; --- Linha 1044: (125,155) -> (150,139) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009B007D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0096
    sw      t0, 0x1810(t3)

    ; --- Linha 1045: (126,156) -> (151,140) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009C007E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0097
    sw      t0, 0x1810(t3)

    ; --- Linha 1046: (127,157) -> (152,141) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0098
    sw      t0, 0x1810(t3)

    ; --- Linha 1047: (128,158) -> (153,142) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0080
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0099
    sw      t0, 0x1810(t3)

    ; --- Linha 1048: (129,160) -> (154,144) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A00081
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0090009A
    sw      t0, 0x1810(t3)

    ; --- Linha 1049: (133,144) -> (149,144) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00900085
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00900095
    sw      t0, 0x1810(t3)

    ; --- Linha 1050: (133,146) -> (149,146) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00920085
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00920095
    sw      t0, 0x1810(t3)

    ; --- Linha 1051: (133,147) -> (149,147) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00930085
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00930095
    sw      t0, 0x1810(t3)

    ; --- Linha 1052: (133,149) -> (149,149) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00950085
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00950095
    sw      t0, 0x1810(t3)

    ; --- Linha 1053: (133,150) -> (149,150) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00960085
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00960095
    sw      t0, 0x1810(t3)

    ; --- Linha 1054: (133,152) -> (149,152) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00980085
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00980095
    sw      t0, 0x1810(t3)

    ; --- Linha 1055: (133,153) -> (149,153) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00990085
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00990095
    sw      t0, 0x1810(t3)

    ; --- Linha 1056: (133,155) -> (149,155) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0085
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0095
    sw      t0, 0x1810(t3)

    ; --- Linha 1057: (133,156) -> (149,156) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0085
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0095
    sw      t0, 0x1810(t3)

    ; --- Linha 1058: (133,158) -> (149,158) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0085
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0095
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1059: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00970084              ; V0 (132,151)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00950099              ; V1 (153,149)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009400A3              ; V2 (163,148)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1060: (132,152) -> (153,151) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00980084
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00970099
    sw      t0, 0x1810(t3)

    ; --- Linha 1061: (132,154) -> (153,152) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009A0084
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00980099
    sw      t0, 0x1810(t3)

    ; --- Linha 1062: (132,155) -> (153,154) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0084
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009A0099
    sw      t0, 0x1810(t3)

    ; --- Linha 1063: (132,157) -> (153,155) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0084
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0099
    sw      t0, 0x1810(t3)

    ; --- Linha 1064: (132,158) -> (154,157) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0084
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009D009A
    sw      t0, 0x1810(t3)

    ; --- Linha 1065: (132,160) -> (154,158) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A00084
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009E009A
    sw      t0, 0x1810(t3)

    ; --- Linha 1066: (132,161) -> (154,160) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10084
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A0009A
    sw      t0, 0x1810(t3)

    ; --- Linha 1067: (132,163) -> (154,161) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A30084
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009A
    sw      t0, 0x1810(t3)

    ; --- Linha 1068: (132,164) -> (154,163) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40084
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3009A
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1069: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800B6              ; V0 (182,168)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00B6              ; V1 (182,186)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB009F              ; V2 (159,187)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00D8008B              ; V3 (139,216)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1070: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800B3              ; V0 (179,168)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00B3              ; V1 (179,186)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800A4              ; V2 (164,184)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1071: (178,168) -> (178,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00B2
    sw      t0, 0x1810(t3)

    ; --- Linha 1072: (176,168) -> (176,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800B0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00B0
    sw      t0, 0x1810(t3)

    ; --- Linha 1073: (175,168) -> (175,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AF
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00AF
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1074: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AD              ; V0 (173,168)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00AD              ; V1 (173,186)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900A6              ; V2 (166,169)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1075: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AA              ; V0 (170,168)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00AA              ; V1 (170,186)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800A4              ; V2 (164,168)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1076: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800A9              ; V0 (169,168)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00A9              ; V1 (169,186)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900A2              ; V2 (162,169)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500E1              ; V3 (225,165)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1077: (194,169) -> (194,183) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900C2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700C2
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1078: 15 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900C1              ; V0 (193,169)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700C1              ; V1 (193,183)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800BF              ; V2 (191,168)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700BF              ; V3 (191,183)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800BE              ; V4 (190,168)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 5
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700BE              ; V5 (190,183)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 6
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800BC              ; V6 (188,168)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 7
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700BC              ; V7 (188,183)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 8
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900BB              ; V8 (187,169)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 9
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700BB              ; V9 (187,183)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 10
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900B9              ; V10 (185,169)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 11
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700B9              ; V11 (185,183)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 12
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900B6              ; V12 (182,169)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 13
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700B6              ; V13 (182,183)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 14
    sw      t0, 0x1810(t3)
    li      t0, 0x00B8009F              ; V14 (159,184)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1079: (201,169) -> (203,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900C9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800CB
    sw      t0, 0x1810(t3)

    ; --- Linha 1080: (200,169) -> (201,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900C8
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800C9
    sw      t0, 0x1810(t3)

    ; --- Linha 1081: (195,169) -> (197,185) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900C3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B900C5
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1082: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA00C2              ; V0 (194,170)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00B900C3              ; V1 (195,185)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00C4              ; V2 (196,174)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1083: (192,170) -> (194,185) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA00C0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B900C2
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1084: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA00BF              ; V0 (191,170)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00B900C0              ; V1 (192,185)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00C1              ; V2 (193,173)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1085: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA00BD              ; V0 (189,170)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00BF              ; V1 (191,186)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800EF              ; V2 (239,184)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1086: (188,170) -> (189,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA00BC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00BD
    sw      t0, 0x1810(t3)

    ; --- Linha 1087: (211,169) -> (211,183) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900D3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700D3
    sw      t0, 0x1810(t3)

    ; --- Linha 1088: (210,169) -> (209,183) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900D2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700D1
    sw      t0, 0x1810(t3)

    ; --- Linha 1089: (208,169) -> (208,183) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900D0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700D0
    sw      t0, 0x1810(t3)

    ; --- Linha 1090: (207,169) -> (206,183) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900CF
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700CE
    sw      t0, 0x1810(t3)

    ; --- Linha 1091: (205,169) -> (205,183) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900CD
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700CD
    sw      t0, 0x1810(t3)

    ; --- Linha 1092: (204,169) -> (203,182) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900CC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B600CB
    sw      t0, 0x1810(t3)

    ; --- Linha 1093: (202,169) -> (202,182) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900CA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B600CA
    sw      t0, 0x1810(t3)

    ; --- Linha 1094: (201,169) -> (200,182) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900C9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B600C8
    sw      t0, 0x1810(t3)

    ; --- Linha 1095: (199,169) -> (199,182) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900C7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B600C7
    sw      t0, 0x1810(t3)

    ; --- Linha 1096: (219,168) -> (219,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800DB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00DB
    sw      t0, 0x1810(t3)

    ; --- Linha 1097: (217,168) -> (217,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800D9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00D9
    sw      t0, 0x1810(t3)

    ; --- Linha 1098: (213,168) -> (213,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800D5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00D5
    sw      t0, 0x1810(t3)

    ; --- Linha 1099: (211,168) -> (211,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800D3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00D3
    sw      t0, 0x1810(t3)

    ; --- Linha 1100: (210,168) -> (210,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800D2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00D2
    sw      t0, 0x1810(t3)

    ; --- Linha 1101: (208,168) -> (208,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800D0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00D0
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1102: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800CF              ; V0 (207,168)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00CF              ; V1 (207,186)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00D1              ; V2 (209,173)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1103: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800CD              ; V0 (205,168)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00CD              ; V1 (205,186)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00CF              ; V2 (207,173)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1104: (169,166) -> (175,183) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A600A9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700AF
    sw      t0, 0x1810(t3)

    ; --- Linha 1105: (168,167) -> (174,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700A8
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800AE
    sw      t0, 0x1810(t3)

    ; --- Linha 1106: (167,167) -> (173,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700A7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800AD
    sw      t0, 0x1810(t3)

    ; --- Linha 1107: (161,169) -> (167,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900A1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00A7
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1108: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009E              ; V0 (158,170)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00A4              ; V1 (164,187)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00B3              ; V2 (179,189)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1109: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB009D              ; V0 (157,171)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00A3              ; V1 (163,188)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB008F              ; V2 (143,219)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1110: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900A5              ; V0 (165,169)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00AB              ; V1 (171,187)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00DC0074              ; V2 (116,220)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1111: (164,170) -> (170,187) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA00A4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00AA
    sw      t0, 0x1810(t3)

    ; --- Linha 1112: (162,170) -> (168,188) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA00A2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00A8
    sw      t0, 0x1810(t3)

    ; --- Linha 1113: (161,171) -> (167,188) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00A1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00A7
    sw      t0, 0x1810(t3)

    ; --- Linha 1114: (156,172) -> (162,190) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC009C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00A2
    sw      t0, 0x1810(t3)

    ; --- Linha 1115: (155,173) -> (161,190) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00A1
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1116: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009A              ; V0 (154,173)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00A0              ; V1 (160,191)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00B7              ; V2 (183,190)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1117: (194,169) -> (194,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900C2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800C2
    sw      t0, 0x1810(t3)

    ; --- Linha 1118: (192,169) -> (193,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900C0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800C1
    sw      t0, 0x1810(t3)

    ; --- Linha 1119: (191,169) -> (191,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900BF
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800BF
    sw      t0, 0x1810(t3)

    ; --- Linha 1120: (189,169) -> (190,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900BD
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800BE
    sw      t0, 0x1810(t3)

    ; --- Linha 1121: (188,169) -> (188,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900BC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800BC
    sw      t0, 0x1810(t3)

    ; --- Linha 1122: (186,169) -> (187,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900BA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800BB
    sw      t0, 0x1810(t3)

    ; --- Linha 1123: (185,169) -> (185,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900B9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800B9
    sw      t0, 0x1810(t3)

    ; --- Linha 1124: (183,169) -> (184,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900B7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800B8
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1125: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900B6              ; V0 (182,169)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800B6              ; V1 (182,184)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00B9009F              ; V2 (159,185)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1126: (231,174) -> (228,183) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00E7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700E4
    sw      t0, 0x1810(t3)

    ; --- Linha 1127: (229,173) -> (226,182) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00E5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B600E2
    sw      t0, 0x1810(t3)

    ; --- Linha 1128: (228,173) -> (225,182) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00E4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B600E1
    sw      t0, 0x1810(t3)

    ; --- Linha 1129: (227,172) -> (224,181) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00E3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500E0
    sw      t0, 0x1810(t3)

    ; --- Linha 1130: (225,172) -> (222,181) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00E1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500DE
    sw      t0, 0x1810(t3)

    ; --- Linha 1131: (224,171) -> (221,180) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00E0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400DD
    sw      t0, 0x1810(t3)

    ; --- Linha 1132: (222,171) -> (219,180) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00DE
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400DB
    sw      t0, 0x1810(t3)

    ; --- Linha 1133: (218,169) -> (215,178) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900DA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B200D7
    sw      t0, 0x1810(t3)

    ; --- Linha 1134: (231,171) -> (223,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00E7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00DF
    sw      t0, 0x1810(t3)

    ; --- Linha 1135: (229,170) -> (222,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA00E5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00DE
    sw      t0, 0x1810(t3)

    ; --- Linha 1136: (228,169) -> (221,185) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900E4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B900DD
    sw      t0, 0x1810(t3)

    ; --- Linha 1137: (227,169) -> (219,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900E3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800DB
    sw      t0, 0x1810(t3)

    ; --- Linha 1138: (225,168) -> (218,184) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800E1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800DA
    sw      t0, 0x1810(t3)

    ; --- Linha 1139: (224,168) -> (216,183) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800E0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700D8
    sw      t0, 0x1810(t3)

    ; --- Linha 1140: (221,166) -> (214,182) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A600DD
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B600D6
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1141: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300A0              ; V0 (160,195)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00A1              ; V1 (161,171)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800E1              ; V2 (225,168)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A9009B              ; V3 (155,169)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1142: (162,195) -> (162,171) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300A2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00A2
    sw      t0, 0x1810(t3)

    ; --- Linha 1143: (163,195) -> (164,171) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300A3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00A4
    sw      t0, 0x1810(t3)

    ; --- Linha 1144: (166,196) -> (167,171) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400A6
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00A7
    sw      t0, 0x1810(t3)

    ; --- Linha 1145: (168,196) -> (168,171) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400A8
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00A8
    sw      t0, 0x1810(t3)

    ; --- Linha 1146: (171,196) -> (171,171) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400AB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00AB
    sw      t0, 0x1810(t3)

    ; --- Linha 1147: (166,191) -> (167,176) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00A6
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B000A7
    sw      t0, 0x1810(t3)

    ; --- Linha 1148: (171,191) -> (172,176) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00AB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B000AC
    sw      t0, 0x1810(t3)

    ; --- Linha 1149: (172,191) -> (173,176) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00AC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B000AD
    sw      t0, 0x1810(t3)

    ; --- Linha 1150: (174,192) -> (175,177) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000AE
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B100AF
    sw      t0, 0x1810(t3)

    ; --- Linha 1151: (175,192) -> (176,177) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000AF
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B100B0
    sw      t0, 0x1810(t3)

    ; --- Linha 1152: (177,192) -> (178,177) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000B1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B100B2
    sw      t0, 0x1810(t3)

    ; --- Linha 1153: (178,192) -> (179,177) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000B2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B100B3
    sw      t0, 0x1810(t3)

    ; --- Linha 1154: (181,189) -> (181,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00B5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00B5
    sw      t0, 0x1810(t3)

    ; --- Linha 1155: (183,189) -> (183,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00B7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00B7
    sw      t0, 0x1810(t3)

    ; --- Linha 1156: (184,189) -> (184,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00B8
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00B8
    sw      t0, 0x1810(t3)

    ; --- Linha 1157: (186,189) -> (186,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00BA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00BA
    sw      t0, 0x1810(t3)

    ; --- Linha 1158: (187,189) -> (187,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00BB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00BB
    sw      t0, 0x1810(t3)

    ; --- Linha 1159: (189,189) -> (189,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00BD
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00BD
    sw      t0, 0x1810(t3)

    ; --- Linha 1160: (190,189) -> (190,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00BE
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00BE
    sw      t0, 0x1810(t3)

    ; --- Linha 1161: (192,189) -> (192,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00C0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00C0
    sw      t0, 0x1810(t3)

    ; --- Linha 1162: (193,189) -> (193,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00C1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00C1
    sw      t0, 0x1810(t3)

    ; --- Linha 1163: (196,186) -> (198,174) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00C4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00C6
    sw      t0, 0x1810(t3)

    ; --- Linha 1164: (199,187) -> (201,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00C7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00C9
    sw      t0, 0x1810(t3)

    ; --- Linha 1165: (200,187) -> (202,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00C8
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00CA
    sw      t0, 0x1810(t3)

    ; --- Linha 1166: (202,187) -> (204,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00CA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00CC
    sw      t0, 0x1810(t3)

    ; --- Linha 1167: (203,187) -> (205,175) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00CB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00CD
    sw      t0, 0x1810(t3)

    ; --- Linha 1168: (205,188) -> (207,176) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00CD
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B000CF
    sw      t0, 0x1810(t3)

    ; --- Linha 1169: (201,186) -> (203,172) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00C9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00CB
    sw      t0, 0x1810(t3)

    ; --- Linha 1170: (202,186) -> (204,172) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00CA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00CC
    sw      t0, 0x1810(t3)

    ; --- Linha 1171: (204,186) -> (206,172) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00CC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00CE
    sw      t0, 0x1810(t3)

    ; --- Linha 1172: (208,187) -> (210,173) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00D0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00D2
    sw      t0, 0x1810(t3)

    ; --- Linha 1173: (210,187) -> (212,173) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00D2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00D4
    sw      t0, 0x1810(t3)

    ; --- Linha 1174: (211,187) -> (213,174) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00D3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00D5
    sw      t0, 0x1810(t3)

    ; --- Linha 1175: (213,187) -> (215,174) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00D5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00D7
    sw      t0, 0x1810(t3)

    ; --- Linha 1176: (148,194) -> (198,186) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C20094
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00C6
    sw      t0, 0x1810(t3)

    ; --- Linha 1177: (148,197) -> (198,189) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C50094
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00C6
    sw      t0, 0x1810(t3)

    ; --- Linha 1178: (150,204) -> (200,196) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC0096
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400C8
    sw      t0, 0x1810(t3)

    ; --- Linha 1179: (150,206) -> (200,198) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CE0096
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C600C8
    sw      t0, 0x1810(t3)

    ; --- Linha 1180: (218,120) -> (214,104) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007800DA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006800D6
    sw      t0, 0x1810(t3)

    ; --- Linha 1181: (219,120) -> (216,104) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007800DB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006800D8
    sw      t0, 0x1810(t3)

    ; --- Linha 1182: (221,119) -> (217,103) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007700DD
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006700D9
    sw      t0, 0x1810(t3)

    ; --- Linha 1183: (222,119) -> (219,103) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007700DE
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006700DB
    sw      t0, 0x1810(t3)

    ; --- Linha 1184: (224,119) -> (220,103) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007700E0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006700DC
    sw      t0, 0x1810(t3)

    ; --- Linha 1185: (225,118) -> (222,102) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007600E1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006600DE
    sw      t0, 0x1810(t3)

    ; --- Linha 1186: (227,118) -> (223,102) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007600E3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006600DF
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1187: 5 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007600E4              ; V0 (228,118)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x006600E1              ; V1 (225,102)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00720117              ; V2 (279,114)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00250111              ; V3 (273,37)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x0017010E              ; V4 (270,23)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1188: (230,117) -> (226,101) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007500E6
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006500E2
    sw      t0, 0x1810(t3)

    ; --- Linha 1189: (231,117) -> (228,101) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007500E7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006500E4
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1190: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100E3              ; V0 (227,113)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00E3              ; V1 (227,92)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00680119              ; V2 (281,104)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A70112              ; V3 (274,167)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1191: (228,113) -> (229,92) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100E4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00E5
    sw      t0, 0x1810(t3)

    ; --- Linha 1192: (230,113) -> (230,92) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100E6
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00E6
    sw      t0, 0x1810(t3)

    ; --- Linha 1193: (231,113) -> (232,92) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100E7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00E8
    sw      t0, 0x1810(t3)

    ; --- Linha 1194: (233,113) -> (233,92) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100E9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00E9
    sw      t0, 0x1810(t3)

    ; --- Linha 1195: (234,113) -> (235,93) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100EA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00EB
    sw      t0, 0x1810(t3)

    ; --- Linha 1196: (236,113) -> (236,93) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100EC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00EC
    sw      t0, 0x1810(t3)

    ; --- Linha 1197: (237,113) -> (238,93) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100ED
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00EE
    sw      t0, 0x1810(t3)

    ; --- Linha 1198: (239,113) -> (239,93) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100EF
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00EF
    sw      t0, 0x1810(t3)

    ; --- Linha 1199: (240,113) -> (241,93) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100F0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00F1
    sw      t0, 0x1810(t3)

    ; --- Linha 1200: (229,98) -> (237,122) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006200E5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00ED
    sw      t0, 0x1810(t3)

    ; --- Linha 1201: (227,98) -> (235,122) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006200E3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00EB
    sw      t0, 0x1810(t3)

    ; --- Linha 1202: (226,99) -> (234,123) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006300E2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00EA
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1203: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006300E1              ; V0 (225,99)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00E9              ; V1 (233,123)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00F3              ; V2 (243,122)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x006700FA              ; V3 (250,103)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1204: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006400DF              ; V0 (223,100)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00E7              ; V1 (231,124)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009400E7              ; V2 (231,148)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1205: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006400DE              ; V0 (222,100)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00E6              ; V1 (230,124)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009300E5              ; V2 (229,147)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1206: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006500DC              ; V0 (220,101)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00E4              ; V1 (228,125)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009300E4              ; V2 (228,147)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1207: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006500DB              ; V0 (219,101)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00E3              ; V1 (227,125)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009300E2              ; V2 (226,147)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1208: (218,102) -> (226,126) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006600DA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00E2
    sw      t0, 0x1810(t3)

    ; --- Linha 1209: (216,102) -> (224,126) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006600D8
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00E0
    sw      t0, 0x1810(t3)

    ; --- Linha 1210: (245,97) -> (244,117) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006100F5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007500F4
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1211: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006100F3              ; V0 (243,97)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007500F3              ; V1 (243,117)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007700E7              ; V2 (231,119)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1212: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006100F2              ; V0 (242,97)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007500F1              ; V1 (241,117)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006400F3              ; V2 (243,100)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1213: 5 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006100F0              ; V0 (240,97)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007500F0              ; V1 (240,117)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006400F2              ; V2 (242,100)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x007200F1              ; V3 (241,114)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 4
    sw      t0, 0x1810(t3)
    li      t0, 0x007400E7              ; V4 (231,116)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1214: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006100EF              ; V0 (239,97)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007500EE              ; V1 (238,117)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006300F0              ; V2 (240,99)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x007200F0              ; V3 (240,114)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1215: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006100ED              ; V0 (237,97)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007500ED              ; V1 (237,117)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006300EF              ; V2 (239,99)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x007200EE              ; V3 (238,114)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1216: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006100EC              ; V0 (236,97)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007500EB              ; V1 (235,117)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006300ED              ; V2 (237,99)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x007200ED              ; V3 (237,114)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1217: (234,97) -> (234,117) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006100EA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007500EA
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1218: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006100E9              ; V0 (233,97)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007500E8              ; V1 (232,117)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007400F2              ; V2 (242,116)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1219: (231,97) -> (231,117) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006100E7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007500E7
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1220: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006500FB              ; V0 (251,101)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007700F8              ; V1 (248,119)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007600D7              ; V2 (215,118)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1221: (249,101) -> (247,119) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006500F9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007700F7
    sw      t0, 0x1810(t3)

    ; --- Linha 1222: (248,101) -> (245,119) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006500F8
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007700F5
    sw      t0, 0x1810(t3)

    ; --- Linha 1223: (246,100) -> (244,118) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006400F6
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007600F4
    sw      t0, 0x1810(t3)

    ; --- Linha 1224: (236,99) -> (235,114) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006300EC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007200EB
    sw      t0, 0x1810(t3)

    ; --- Linha 1225: (234,98) -> (234,114) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006200EA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007200EA
    sw      t0, 0x1810(t3)

    ; --- Linha 1226: (233,98) -> (232,114) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006200E9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007200E8
    sw      t0, 0x1810(t3)

    ; --- Linha 1227: (231,98) -> (231,114) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006200E7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007200E7
    sw      t0, 0x1810(t3)

    ; --- Linha 1228: (230,98) -> (229,114) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006200E6
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007200E5
    sw      t0, 0x1810(t3)

    ; --- Linha 1229: (228,98) -> (228,114) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006200E4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007200E4
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1230: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006B0104              ; V0 (260,107)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00FC              ; V1 (252,126)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006D010A              ; V2 (266,109)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1231: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006A0102              ; V0 (258,106)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00FB              ; V1 (251,125)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006C0109              ; V2 (265,108)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1232: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006A0101              ; V0 (257,106)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00F9              ; V1 (249,124)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006C0108              ; V2 (264,108)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1233: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00690100              ; V0 (256,105)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00F8              ; V1 (248,124)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x006B0107              ; V2 (263,107)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1234: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006900FE              ; V0 (254,105)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00F7              ; V1 (247,123)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00740109              ; V2 (265,116)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1235: (253,104) -> (245,123) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006800FD
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00F5
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1236: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006800FB              ; V0 (251,104)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00F4              ; V1 (244,122)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0105              ; V2 (261,139)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1237: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006700F9              ; V0 (249,103)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007900F1              ; V1 (241,121)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00840111              ; V2 (273,132)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1238: (247,102) -> (240,120) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006600F7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007800F0
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1239: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0070010E              ; V0 (270,112)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008100FF              ; V1 (255,129)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007000FC              ; V2 (252,112)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1240: (268,111) -> (254,128) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F010C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008000FE
    sw      t0, 0x1810(t3)

    ; --- Linha 1241: (267,110) -> (253,127) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006E010B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00FD
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1242: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x006A0106              ; V0 (262,106)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00F7              ; V1 (247,122)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x00720109              ; V2 (265,114)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1243: (261,105) -> (246,121) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00690105
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007900F6
    sw      t0, 0x1810(t3)

    ; --- Linha 1244: (259,104) -> (245,120) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00680103
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007800F5
    sw      t0, 0x1810(t3)

    ; --- Linha 1245: (270,127) -> (252,135) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F010E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008700FC
    sw      t0, 0x1810(t3)

    ; --- Linha 1246: (270,125) -> (252,133) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D010E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008500FC
    sw      t0, 0x1810(t3)

    ; --- Linha 1247: (269,124) -> (251,132) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C010D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008400FB
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1248: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007B010C              ; V0 (268,123)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008300FA              ; V1 (250,131)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007100F8              ; V2 (248,113)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x007000D8              ; V3 (216,112)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1249: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0079010C              ; V0 (268,121)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008100FA              ; V1 (250,129)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007100F6              ; V2 (246,113)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1250: (267,120) -> (249,128) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0078010B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008000F9
    sw      t0, 0x1810(t3)

    ; --- Linha 1251: (267,118) -> (249,126) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0076010B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00F9
    sw      t0, 0x1810(t3)

    ; --- Linha 1252: (266,117) -> (248,125) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x0075010A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00F8
    sw      t0, 0x1810(t3)

    ; --- Linha 1253: (263,140) -> (244,142) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0107
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00F4
    sw      t0, 0x1810(t3)

    ; --- Linha 1254: (263,138) -> (244,141) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0107
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00F4
    sw      t0, 0x1810(t3)

    ; --- Linha 1255: (262,137) -> (243,139) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00890106
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00F3
    sw      t0, 0x1810(t3)

    ; --- Linha 1256: (262,135) -> (243,138) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00870106
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00F3
    sw      t0, 0x1810(t3)

    ; --- Linha 1257: (262,134) -> (243,136) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00860106
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008800F3
    sw      t0, 0x1810(t3)

    ; --- Linha 1258: (262,132) -> (243,135) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00840106
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008700F3
    sw      t0, 0x1810(t3)

    ; --- Linha 1259: (262,131) -> (243,133) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00830106
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008500F3
    sw      t0, 0x1810(t3)

    ; --- Linha 1260: (262,129) -> (243,132) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00810106
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008400F3
    sw      t0, 0x1810(t3)

    ; --- Linha 1261: (261,128) -> (242,130) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x00800105
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008200F2
    sw      t0, 0x1810(t3)

    ; --- Linha 1262: (261,126) -> (242,129) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E0105
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008100F2
    sw      t0, 0x1810(t3)

    ; --- Linha 1263: (251,149) -> (234,132) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009500FB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008400EA
    sw      t0, 0x1810(t3)

    ; --- Linha 1264: (252,148) -> (235,131) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009400FC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008300EB
    sw      t0, 0x1810(t3)

    ; --- Linha 1265: (253,147) -> (236,130) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009300FD
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008200EC
    sw      t0, 0x1810(t3)

    ; --- Linha 1266: (254,146) -> (237,129) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009200FE
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008100ED
    sw      t0, 0x1810(t3)

    ; --- Linha 1267: (255,145) -> (238,128) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009100FF
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008000EE
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1268: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F0101              ; V0 (257,143)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00F0              ; V1 (240,126)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009000F5              ; V2 (245,144)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1269: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0102              ; V0 (258,142)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00F1              ; V1 (241,125)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009000F7              ; V2 (247,144)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1270: (259,141) -> (242,124) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0103
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00F2
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1271: 4 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0104              ; V0 (260,140)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00F3              ; V1 (243,123)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00E8              ; V2 (232,125)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 3
    sw      t0, 0x1810(t3)
    li      t0, 0x009400E8              ; V3 (232,148)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1272: (234,148) -> (228,130) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009400EA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008200E4
    sw      t0, 0x1810(t3)

    ; --- Linha 1273: (236,148) -> (230,129) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009400EC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008100E6
    sw      t0, 0x1810(t3)

    ; --- Linha 1274: (237,147) -> (231,129) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009300ED
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008100E7
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1275: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009300EE              ; V0 (238,147)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x008000E8              ; V1 (232,128)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00F3              ; V2 (243,126)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1276: (240,146) -> (234,128) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009200F0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008000EA
    sw      t0, 0x1810(t3)

    ; --- Linha 1277: (241,146) -> (235,127) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009200F1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00EB
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1278: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009100F3              ; V0 (243,145)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00ED              ; V1 (237,127)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009100E6              ; V2 (230,145)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1279: (244,145) -> (238,126) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009100F4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00EE
    sw      t0, 0x1810(t3)

    ; --- Linha 1280: (223,147) -> (224,124) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009300DF
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00E0
    sw      t0, 0x1810(t3)

    ; --- Linha 1281: (225,147) -> (225,124) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009300E1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00E1
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1282: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009400EA              ; V0 (234,148)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00EA              ; V1 (234,125)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x009100E5              ; V2 (229,145)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1283: (235,148) -> (236,125) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009400EB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00EC
    sw      t0, 0x1810(t3)

    ; --- Linha 1284: (237,148) -> (237,125) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009400ED
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00ED
    sw      t0, 0x1810(t3)

    ; --- Linha 1285: (221,143) -> (227,123) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00DD
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00E3
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1286: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00DF              ; V0 (223,143)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00E5              ; V1 (229,124)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x008100D7              ; V2 (215,129)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1287: (224,144) -> (230,124) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009000E0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00E6
    sw      t0, 0x1810(t3)

    ; --- Linha 1288: (226,144) -> (232,125) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009000E2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00E8
    sw      t0, 0x1810(t3)

    ; --- Linha 1289: (227,145) -> (233,125) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x009100E3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00E9
    sw      t0, 0x1810(t3)

    ; --- Linha 1290: (211,119) -> (224,114) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007700D3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007200E0
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1291: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007900D4              ; V0 (212,121)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007300E1              ; V1 (225,115)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007300FF              ; V2 (255,115)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1292: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00D5              ; V0 (213,122)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007500E2              ; V1 (226,117)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007400FF              ; V2 (255,116)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1293: 3 v�rtices ---
    li      t0, 0x5AC08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00D5              ; V0 (213,123)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 1
    sw      t0, 0x1810(t3)
    li      t0, 0x007600E2              ; V1 (226,118)
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000              ; Cor 2
    sw      t0, 0x1810(t3)
    li      t0, 0x007600FF              ; V2 (255,118)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1294: (214,125) -> (227,119) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00D6
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007700E3
    sw      t0, 0x1810(t3)

    ; --- Linha 1295: (214,126) -> (227,121) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00D6
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007900E3
    sw      t0, 0x1810(t3)

    ; --- Linha 1296: (215,128) -> (228,122) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008000D7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00E4
    sw      t0, 0x1810(t3)

    ; --- Linha 1297: (216,130) -> (229,125) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008200D8
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00E5
    sw      t0, 0x1810(t3)

    ; --- Linha 1298: (217,132) -> (230,126) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008400D9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00E6
    sw      t0, 0x1810(t3)

    ; --- Linha 1299: (232,120) -> (242,119) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007800E8
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007700F2
    sw      t0, 0x1810(t3)

    ; --- Linha 1300: (232,122) -> (242,120) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00E8
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007800F2
    sw      t0, 0x1810(t3)

    ; --- Linha 1301: (233,126) -> (243,125) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00E9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00F3
    sw      t0, 0x1810(t3)

    ; --- Linha 1302: (233,129) -> (243,128) ---
    li      t0, 0x52C08000
    sw      t0, 0x1810(t3)
    li      t0, 0x008100E9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008000F3
    sw      t0, 0x1810(t3)

    ; --- Linha 1303: (285,36) -> (291,112) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0024011D
    sw      t0, 0x1810(t3)
    li      t0, 0x00700123
    sw      t0, 0x1810(t3)

    ; --- Linha 1304: (284,36) -> (290,112) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0024011C
    sw      t0, 0x1810(t3)
    li      t0, 0x00700122
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1305: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00240119              ; V0 (281,36)
    sw      t0, 0x1810(t3)
    li      t0, 0x0070011F              ; V1 (287,112)
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB0119              ; V2 (281,235)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1306: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00240117              ; V0 (279,36)
    sw      t0, 0x1810(t3)
    li      t0, 0x0070011D              ; V1 (285,112)
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB0118              ; V2 (280,235)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1307: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00250116              ; V0 (278,37)
    sw      t0, 0x1810(t3)
    li      t0, 0x0071011C              ; V1 (284,113)
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB0116              ; V2 (278,235)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1308: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00250113              ; V0 (275,37)
    sw      t0, 0x1810(t3)
    li      t0, 0x00710119              ; V1 (281,113)
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB0113              ; V2 (275,235)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1309: (291,113) -> (286,235) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00710123
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB011E
    sw      t0, 0x1810(t3)

    ; --- Linha 1310: (279,113) -> (274,235) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00710117
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB0112
    sw      t0, 0x1810(t3)

    ; --- Linha 1311: (290,106) -> (282,168) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006A0122
    sw      t0, 0x1810(t3)
    li      t0, 0x00A8011A
    sw      t0, 0x1810(t3)

    ; --- Linha 1312: (288,105) -> (280,167) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00690120
    sw      t0, 0x1810(t3)
    li      t0, 0x00A70118
    sw      t0, 0x1810(t3)

    ; --- Linha 1313: (287,105) -> (279,167) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0069011F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A70117
    sw      t0, 0x1810(t3)

    ; --- Linha 1314: (285,105) -> (277,167) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0069011D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A70115
    sw      t0, 0x1810(t3)

    ; --- Linha 1315: (284,105) -> (276,167) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0069011C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A70114
    sw      t0, 0x1810(t3)

    ; --- Linha 1316: (281,105) -> (273,167) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00690119
    sw      t0, 0x1810(t3)
    li      t0, 0x00A70111
    sw      t0, 0x1810(t3)

    ; --- Linha 1317: (279,104) -> (271,166) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00680117
    sw      t0, 0x1810(t3)
    li      t0, 0x00A6010F
    sw      t0, 0x1810(t3)

    ; --- Linha 1318: (279,225) -> (261,255) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E10117
    sw      t0, 0x1810(t3)
    li      t0, 0x00FF0105
    sw      t0, 0x1810(t3)

    ; --- Linha 1319: (278,224) -> (259,254) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E00116
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE0103
    sw      t0, 0x1810(t3)

    ; --- Linha 1320: (277,223) -> (258,253) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DF0115
    sw      t0, 0x1810(t3)
    li      t0, 0x00FD0102
    sw      t0, 0x1810(t3)

    ; --- Linha 1321: (275,222) -> (257,253) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DE0113
    sw      t0, 0x1810(t3)
    li      t0, 0x00FD0101
    sw      t0, 0x1810(t3)

    ; --- Linha 1322: (274,221) -> (256,252) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD0112
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC0100
    sw      t0, 0x1810(t3)

    ; --- Linha 1323: (273,221) -> (254,251) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD0111
    sw      t0, 0x1810(t3)
    li      t0, 0x00FB00FE
    sw      t0, 0x1810(t3)

    ; --- Linha 1324: (272,220) -> (253,250) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DC0110
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA00FD
    sw      t0, 0x1810(t3)

    ; --- Linha 1325: (270,219) -> (252,250) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB010E
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA00FC
    sw      t0, 0x1810(t3)

    ; --- Linha 1326: (269,218) -> (251,249) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA010D
    sw      t0, 0x1810(t3)
    li      t0, 0x00F900FB
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1327: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D9010C              ; V0 (268,217)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F800F9              ; V1 (249,248)
    sw      t0, 0x1810(t3)
    li      t0, 0x00CA0118              ; V2 (280,202)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1328: (144,233) -> (250,233) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E90090
    sw      t0, 0x1810(t3)
    li      t0, 0x00E900FA
    sw      t0, 0x1810(t3)

    ; --- Linha 1329: (144,234) -> (250,235) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA0090
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB00FA
    sw      t0, 0x1810(t3)

    ; --- Linha 1330: (144,236) -> (250,236) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC0090
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC00FA
    sw      t0, 0x1810(t3)

    ; --- Linha 1331: (144,237) -> (250,238) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00ED0090
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE00FA
    sw      t0, 0x1810(t3)

    ; --- Linha 1332: (144,239) -> (250,239) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EF0090
    sw      t0, 0x1810(t3)
    li      t0, 0x00EF00FA
    sw      t0, 0x1810(t3)

    ; --- Linha 1333: (144,240) -> (250,241) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00090
    sw      t0, 0x1810(t3)
    li      t0, 0x00F100FA
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1334: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F20090              ; V0 (144,242)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F200FA              ; V1 (250,242)
    sw      t0, 0x1810(t3)
    li      t0, 0x00DF00D1              ; V2 (209,223)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1335: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F30090              ; V0 (144,243)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F400FA              ; V1 (250,244)
    sw      t0, 0x1810(t3)
    li      t0, 0x00E100D0              ; V2 (208,225)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1336: (144,245) -> (250,245) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F50090
    sw      t0, 0x1810(t3)
    li      t0, 0x00F500FA
    sw      t0, 0x1810(t3)

    ; --- Linha 1337: (144,246) -> (250,247) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F60090
    sw      t0, 0x1810(t3)
    li      t0, 0x00F700FA
    sw      t0, 0x1810(t3)

    ; --- Linha 1338: (159,238) -> (266,239) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00EF010A
    sw      t0, 0x1810(t3)

    ; --- Linha 1339: (159,240) -> (266,241) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F0009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00F1010A
    sw      t0, 0x1810(t3)

    ; --- Linha 1340: (159,241) -> (266,242) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F1009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00F2010A
    sw      t0, 0x1810(t3)

    ; --- Linha 1341: (159,244) -> (266,245) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F4009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00F5010A
    sw      t0, 0x1810(t3)

    ; --- Linha 1342: (158,246) -> (265,247) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F6009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00F70109
    sw      t0, 0x1810(t3)

    ; --- Linha 1343: (158,247) -> (265,248) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F7009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00F80109
    sw      t0, 0x1810(t3)

    ; --- Linha 1344: (158,249) -> (265,250) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F9009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA0109
    sw      t0, 0x1810(t3)

    ; --- Linha 1345: (158,250) -> (265,251) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00FB0109
    sw      t0, 0x1810(t3)

    ; --- Linha 1346: (158,252) -> (265,253) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00FD0109
    sw      t0, 0x1810(t3)

    ; --- Linha 1347: (239,240) -> (268,195) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F000EF
    sw      t0, 0x1810(t3)
    li      t0, 0x00C3010C
    sw      t0, 0x1810(t3)

    ; --- Linha 1348: (240,241) -> (270,196) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F100F0
    sw      t0, 0x1810(t3)
    li      t0, 0x00C4010E
    sw      t0, 0x1810(t3)

    ; --- Linha 1349: (241,241) -> (271,196) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F100F1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C4010F
    sw      t0, 0x1810(t3)

    ; --- Linha 1350: (244,243) -> (273,198) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F300F4
    sw      t0, 0x1810(t3)
    li      t0, 0x00C60111
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1351: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F400F5              ; V0 (245,244)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C70113              ; V1 (275,199)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300E7              ; V2 (231,195)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1352: (246,245) -> (276,200) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F500F6
    sw      t0, 0x1810(t3)
    li      t0, 0x00C80114
    sw      t0, 0x1810(t3)

    ; --- Linha 1353: (248,246) -> (277,201) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F600F8
    sw      t0, 0x1810(t3)
    li      t0, 0x00C90115
    sw      t0, 0x1810(t3)

    ; --- Linha 1354: (249,246) -> (278,201) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F600F9
    sw      t0, 0x1810(t3)
    li      t0, 0x00C90116
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1355: 4 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F500E6              ; V0 (230,245)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C40113              ; V1 (275,196)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100E7              ; V2 (231,193)
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA00F3              ; V3 (243,218)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1356: (231,246) -> (276,197) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F600E7
    sw      t0, 0x1810(t3)
    li      t0, 0x00C50114
    sw      t0, 0x1810(t3)

    ; --- Linha 1357: (232,247) -> (277,198) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F700E8
    sw      t0, 0x1810(t3)
    li      t0, 0x00C60115
    sw      t0, 0x1810(t3)

    ; --- Linha 1358: (233,248) -> (278,199) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F800E9
    sw      t0, 0x1810(t3)
    li      t0, 0x00C70116
    sw      t0, 0x1810(t3)

    ; --- Linha 1359: (235,250) -> (280,200) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA00EB
    sw      t0, 0x1810(t3)
    li      t0, 0x00C80118
    sw      t0, 0x1810(t3)

    ; --- Linha 1360: (236,251) -> (281,201) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FB00EC
    sw      t0, 0x1810(t3)
    li      t0, 0x00C90119
    sw      t0, 0x1810(t3)

    ; --- Linha 1361: (237,252) -> (282,202) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC00ED
    sw      t0, 0x1810(t3)
    li      t0, 0x00CA011A
    sw      t0, 0x1810(t3)

    ; --- Linha 1362: (238,253) -> (283,203) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FD00EE
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB011B
    sw      t0, 0x1810(t3)

    ; --- Linha 1363: (239,254) -> (284,204) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE00EF
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC011C
    sw      t0, 0x1810(t3)

    ; --- Linha 1364: (249,231) -> (284,169) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E700F9
    sw      t0, 0x1810(t3)
    li      t0, 0x00A9011C
    sw      t0, 0x1810(t3)

    ; --- Linha 1365: (250,232) -> (285,170) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E800FA
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA011D
    sw      t0, 0x1810(t3)

    ; --- Linha 1366: (252,232) -> (287,170) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E800FC
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA011F
    sw      t0, 0x1810(t3)

    ; --- Linha 1367: (253,233) -> (288,171) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E900FD
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0120
    sw      t0, 0x1810(t3)

    ; --- Linha 1368: (254,234) -> (289,172) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA00FE
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC0121
    sw      t0, 0x1810(t3)

    ; --- Linha 1369: (255,235) -> (290,173) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB00FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0122
    sw      t0, 0x1810(t3)

    ; --- Linha 1370: (257,235) -> (292,173) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB0101
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0124
    sw      t0, 0x1810(t3)

    ; --- Linha 1371: (258,236) -> (293,174) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC0102
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0125
    sw      t0, 0x1810(t3)

    ; --- Linha 1372: (259,237) -> (294,175) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00ED0103
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF0126
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1373: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0030011C              ; V0 (284,48)
    sw      t0, 0x1810(t3)
    li      t0, 0x005B010E              ; V1 (270,91)
    sw      t0, 0x1810(t3)
    li      t0, 0x005900DD              ; V2 (221,89)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1374: (283,47) -> (269,90) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002F011B
    sw      t0, 0x1810(t3)
    li      t0, 0x005A010D
    sw      t0, 0x1810(t3)

    ; --- Linha 1375: (281,47) -> (267,90) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002F0119
    sw      t0, 0x1810(t3)
    li      t0, 0x005A010B
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1376: 4 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002E0118              ; V0 (280,46)
    sw      t0, 0x1810(t3)
    li      t0, 0x0059010A              ; V1 (266,89)
    sw      t0, 0x1810(t3)
    li      t0, 0x00660113              ; V2 (275,102)
    sw      t0, 0x1810(t3)
    li      t0, 0x006200FC              ; V3 (252,98)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1377: (278,46) -> (264,89) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002E0116
    sw      t0, 0x1810(t3)
    li      t0, 0x00590108
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1378: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002D0115              ; V0 (277,45)
    sw      t0, 0x1810(t3)
    li      t0, 0x00580107              ; V1 (263,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x006E011E              ; V2 (286,110)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1379: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002D0113              ; V0 (275,45)
    sw      t0, 0x1810(t3)
    li      t0, 0x00580105              ; V1 (261,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x006F011D              ; V2 (285,111)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1380: (274,44) -> (260,87) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002C0112
    sw      t0, 0x1810(t3)
    li      t0, 0x00570104
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1381: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002C0111              ; V0 (273,44)
    sw      t0, 0x1810(t3)
    li      t0, 0x00570103              ; V1 (259,87)
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00D1              ; V2 (209,90)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1382: (269,82) -> (291,105) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0052010D
    sw      t0, 0x1810(t3)
    li      t0, 0x00690123
    sw      t0, 0x1810(t3)

    ; --- Linha 1383: (268,83) -> (290,106) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0053010C
    sw      t0, 0x1810(t3)
    li      t0, 0x006A0122
    sw      t0, 0x1810(t3)

    ; --- Linha 1384: (267,84) -> (289,107) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0054010B
    sw      t0, 0x1810(t3)
    li      t0, 0x006B0121
    sw      t0, 0x1810(t3)

    ; --- Linha 1385: (266,85) -> (288,108) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0055010A
    sw      t0, 0x1810(t3)
    li      t0, 0x006C0120
    sw      t0, 0x1810(t3)

    ; --- Linha 1386: (264,87) -> (287,109) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00570108
    sw      t0, 0x1810(t3)
    li      t0, 0x006D011F
    sw      t0, 0x1810(t3)

    ; --- Linha 1387: (261,90) -> (284,112) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005A0105
    sw      t0, 0x1810(t3)
    li      t0, 0x0070011C
    sw      t0, 0x1810(t3)

    ; --- Linha 1388: (260,91) -> (283,113) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B0104
    sw      t0, 0x1810(t3)
    li      t0, 0x0071011B
    sw      t0, 0x1810(t3)

    ; --- Linha 1389: (276,81) -> (285,93) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00510114
    sw      t0, 0x1810(t3)
    li      t0, 0x005D011D
    sw      t0, 0x1810(t3)

    ; --- Linha 1390: (275,82) -> (284,94) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00520113
    sw      t0, 0x1810(t3)
    li      t0, 0x005E011C
    sw      t0, 0x1810(t3)

    ; --- Linha 1391: (274,83) -> (283,95) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00530112
    sw      t0, 0x1810(t3)
    li      t0, 0x005F011B
    sw      t0, 0x1810(t3)

    ; --- Linha 1392: (273,84) -> (282,96) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00540111
    sw      t0, 0x1810(t3)
    li      t0, 0x0060011A
    sw      t0, 0x1810(t3)

    ; --- Linha 1393: (270,86) -> (279,98) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0056010E
    sw      t0, 0x1810(t3)
    li      t0, 0x00620117
    sw      t0, 0x1810(t3)

    ; --- Linha 1394: (269,87) -> (278,99) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0057010D
    sw      t0, 0x1810(t3)
    li      t0, 0x00630116
    sw      t0, 0x1810(t3)

    ; --- Linha 1395: (268,88) -> (277,100) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0058010C
    sw      t0, 0x1810(t3)
    li      t0, 0x00640115
    sw      t0, 0x1810(t3)

    ; --- Linha 1396: (267,89) -> (276,101) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0059010B
    sw      t0, 0x1810(t3)
    li      t0, 0x00650114
    sw      t0, 0x1810(t3)

    ; --- Linha 1397: (284,116) -> (275,182) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0074011C
    sw      t0, 0x1810(t3)
    li      t0, 0x00B60113
    sw      t0, 0x1810(t3)

    ; --- Linha 1398: (282,116) -> (273,182) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0074011A
    sw      t0, 0x1810(t3)
    li      t0, 0x00B60111
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1399: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00740119              ; V0 (281,116)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B60110              ; V1 (272,182)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D50114              ; V2 (276,213)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1400: (279,116) -> (270,182) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00740117
    sw      t0, 0x1810(t3)
    li      t0, 0x00B6010E
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1401: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00730113              ; V0 (275,115)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B5010A              ; V1 (266,181)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D6010F              ; V2 (271,214)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1402: (272,115) -> (263,181) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00730110
    sw      t0, 0x1810(t3)
    li      t0, 0x00B50107
    sw      t0, 0x1810(t3)

    ; --- Linha 1403: (270,115) -> (261,181) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0073010E
    sw      t0, 0x1810(t3)
    li      t0, 0x00B50105
    sw      t0, 0x1810(t3)

    ; --- Linha 1404: (274,181) -> (279,213) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B50112
    sw      t0, 0x1810(t3)
    li      t0, 0x00D50117
    sw      t0, 0x1810(t3)

    ; --- Linha 1405: (268,182) -> (273,214) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B6010C
    sw      t0, 0x1810(t3)
    li      t0, 0x00D60111
    sw      t0, 0x1810(t3)

    ; --- Linha 1406: (265,182) -> (270,214) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B60109
    sw      t0, 0x1810(t3)
    li      t0, 0x00D6010E
    sw      t0, 0x1810(t3)

    ; --- Linha 1407: (264,183) -> (268,215) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B70108
    sw      t0, 0x1810(t3)
    li      t0, 0x00D7010C
    sw      t0, 0x1810(t3)

    ; --- Linha 1408: (277,189) -> (269,216) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD0115
    sw      t0, 0x1810(t3)
    li      t0, 0x00D8010D
    sw      t0, 0x1810(t3)

    ; --- Linha 1409: (275,188) -> (268,216) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC0113
    sw      t0, 0x1810(t3)
    li      t0, 0x00D8010C
    sw      t0, 0x1810(t3)

    ; --- Linha 1410: (274,188) -> (266,215) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC0112
    sw      t0, 0x1810(t3)
    li      t0, 0x00D7010A
    sw      t0, 0x1810(t3)

    ; --- Linha 1411: (272,188) -> (265,215) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC0110
    sw      t0, 0x1810(t3)
    li      t0, 0x00D70109
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1412: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB010F              ; V0 (271,187)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D70107              ; V1 (263,215)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F000E0              ; V2 (224,240)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1413: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB010D              ; V0 (269,187)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D60106              ; V1 (262,214)
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE00DF              ; V2 (223,238)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1414: (268,186) -> (260,214) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA010C
    sw      t0, 0x1810(t3)
    li      t0, 0x00D60104
    sw      t0, 0x1810(t3)

    ; --- Linha 1415: (266,186) -> (259,214) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA010A
    sw      t0, 0x1810(t3)
    li      t0, 0x00D60103
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1416: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA0109              ; V0 (265,186)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D50101              ; V1 (257,213)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100F1              ; V2 (241,193)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1417: 4 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B90107              ; V0 (263,185)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D50100              ; V1 (256,213)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200F0              ; V2 (240,194)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200C0              ; V3 (192,194)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1418: (264,218) -> (225,242) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA0108
    sw      t0, 0x1810(t3)
    li      t0, 0x00F200E1
    sw      t0, 0x1810(t3)

    ; --- Linha 1419: (264,216) -> (225,241) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D80108
    sw      t0, 0x1810(t3)
    li      t0, 0x00F100E1
    sw      t0, 0x1810(t3)

    ; --- Linha 1420: (261,213) -> (222,237) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D50105
    sw      t0, 0x1810(t3)
    li      t0, 0x00ED00DE
    sw      t0, 0x1810(t3)

    ; --- Linha 1421: (261,211) -> (222,236) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D30105
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC00DE
    sw      t0, 0x1810(t3)

    ; --- Linha 1422: (260,210) -> (221,235) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D20104
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB00DD
    sw      t0, 0x1810(t3)

    ; --- Linha 1423: (259,209) -> (220,233) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D10103
    sw      t0, 0x1810(t3)
    li      t0, 0x00E900DC
    sw      t0, 0x1810(t3)

    ; --- Linha 1424: (269,38) -> (266,24) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0026010D
    sw      t0, 0x1810(t3)
    li      t0, 0x0018010A
    sw      t0, 0x1810(t3)

    ; --- Linha 1425: (270,38) -> (267,24) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0026010E
    sw      t0, 0x1810(t3)
    li      t0, 0x0018010B
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1426: 4 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00250113              ; V0 (275,37)
    sw      t0, 0x1810(t3)
    li      t0, 0x00170110              ; V1 (272,23)
    sw      t0, 0x1810(t3)
    li      t0, 0x000D00CE              ; V2 (206,13)
    sw      t0, 0x1810(t3)
    li      t0, 0x001200AD              ; V3 (173,18)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1427: (278,37) -> (275,23) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00250116
    sw      t0, 0x1810(t3)
    li      t0, 0x00170113
    sw      t0, 0x1810(t3)

    ; --- Linha 1428: (279,36) -> (276,22) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00240117
    sw      t0, 0x1810(t3)
    li      t0, 0x00160114
    sw      t0, 0x1810(t3)

    ; --- Linha 1429: (281,36) -> (278,22) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00240119
    sw      t0, 0x1810(t3)
    li      t0, 0x00160116
    sw      t0, 0x1810(t3)

    ; --- Linha 1430: (272,28) -> (205,19) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001C0110
    sw      t0, 0x1810(t3)
    li      t0, 0x001300CD
    sw      t0, 0x1810(t3)

    ; --- Linha 1431: (272,27) -> (205,18) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0110
    sw      t0, 0x1810(t3)
    li      t0, 0x001200CD
    sw      t0, 0x1810(t3)

    ; --- Linha 1432: (272,25) -> (206,16) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00190110
    sw      t0, 0x1810(t3)
    li      t0, 0x001000CE
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1433: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00150111              ; V0 (273,21)
    sw      t0, 0x1810(t3)
    li      t0, 0x000C00CE              ; V1 (206,12)
    sw      t0, 0x1810(t3)
    li      t0, 0x001000AD              ; V2 (173,16)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1434: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00130111              ; V0 (273,19)
    sw      t0, 0x1810(t3)
    li      t0, 0x000A00CF              ; V1 (207,10)
    sw      t0, 0x1810(t3)
    li      t0, 0x000F00AC              ; V2 (172,15)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1435: (273,18) -> (207,9) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00120111
    sw      t0, 0x1810(t3)
    li      t0, 0x000900CF
    sw      t0, 0x1810(t3)

    ; --- Linha 1436: (273,16) -> (207,7) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00100111
    sw      t0, 0x1810(t3)
    li      t0, 0x000700CF
    sw      t0, 0x1810(t3)

    ; --- Linha 1437: (206,7) -> (275,24) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x000700CE
    sw      t0, 0x1810(t3)
    li      t0, 0x00180113
    sw      t0, 0x1810(t3)

    ; --- Linha 1438: (205,9) -> (274,26) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x000900CD
    sw      t0, 0x1810(t3)
    li      t0, 0x001A0112
    sw      t0, 0x1810(t3)

    ; --- Linha 1439: (205,10) -> (274,27) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x000A00CD
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0112
    sw      t0, 0x1810(t3)

    ; --- Linha 1440: (205,12) -> (274,29) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x000C00CD
    sw      t0, 0x1810(t3)
    li      t0, 0x001D0112
    sw      t0, 0x1810(t3)

    ; --- Linha 1441: (204,13) -> (273,30) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x000D00CC
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0111
    sw      t0, 0x1810(t3)

    ; --- Linha 1442: (204,15) -> (273,32) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x000F00CC
    sw      t0, 0x1810(t3)
    li      t0, 0x00200111
    sw      t0, 0x1810(t3)

    ; --- Linha 1443: (203,16) -> (272,33) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001000CB
    sw      t0, 0x1810(t3)
    li      t0, 0x00210110
    sw      t0, 0x1810(t3)

    ; --- Linha 1444: (203,18) -> (272,35) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001200CB
    sw      t0, 0x1810(t3)
    li      t0, 0x00230110
    sw      t0, 0x1810(t3)

    ; --- Linha 1445: (203,19) -> (272,36) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001300CB
    sw      t0, 0x1810(t3)
    li      t0, 0x00240110
    sw      t0, 0x1810(t3)

    ; --- Linha 1446: (202,21) -> (271,38) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001500CA
    sw      t0, 0x1810(t3)
    li      t0, 0x0026010F
    sw      t0, 0x1810(t3)

    ; --- Linha 1447: (207,18) -> (173,22) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001200CF
    sw      t0, 0x1810(t3)
    li      t0, 0x001600AD
    sw      t0, 0x1810(t3)

    ; --- Linha 1448: (207,16) -> (173,21) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001000CF
    sw      t0, 0x1810(t3)
    li      t0, 0x001500AD
    sw      t0, 0x1810(t3)

    ; --- Linha 1449: (206,9) -> (172,13) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x000900CE
    sw      t0, 0x1810(t3)
    li      t0, 0x000D00AC
    sw      t0, 0x1810(t3)

    ; --- Linha 1450: (206,7) -> (172,12) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x000700CE
    sw      t0, 0x1810(t3)
    li      t0, 0x000C00AC
    sw      t0, 0x1810(t3)

    ; --- Linha 1451: (205,6) -> (172,10) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x000600CD
    sw      t0, 0x1810(t3)
    li      t0, 0x000A00AC
    sw      t0, 0x1810(t3)

    ; --- Linha 1452: (205,4) -> (172,9) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x000400CD
    sw      t0, 0x1810(t3)
    li      t0, 0x000900AC
    sw      t0, 0x1810(t3)

    ; --- Linha 1453: (149,243) -> (130,240) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F30095
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00082
    sw      t0, 0x1810(t3)

    ; --- Linha 1454: (149,241) -> (130,239) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F10095
    sw      t0, 0x1810(t3)
    li      t0, 0x00EF0082
    sw      t0, 0x1810(t3)

    ; --- Linha 1455: (150,240) -> (131,237) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00096
    sw      t0, 0x1810(t3)
    li      t0, 0x00ED0083
    sw      t0, 0x1810(t3)

    ; --- Linha 1456: (150,238) -> (131,236) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE0096
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC0083
    sw      t0, 0x1810(t3)

    ; --- Linha 1457: (150,237) -> (131,234) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00ED0096
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA0083
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1458: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB0096              ; V0 (150,235)
    sw      t0, 0x1810(t3)
    li      t0, 0x00E90083              ; V1 (131,233)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C40072              ; V2 (114,196)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1459: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA0096              ; V0 (150,234)
    sw      t0, 0x1810(t3)
    li      t0, 0x00E70083              ; V1 (131,231)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D00076              ; V2 (118,208)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1460: (150,232) -> (131,230) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E80096
    sw      t0, 0x1810(t3)
    li      t0, 0x00E60083
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1461: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E70097              ; V0 (151,231)
    sw      t0, 0x1810(t3)
    li      t0, 0x00E40084              ; V1 (132,228)
    sw      t0, 0x1810(t3)
    li      t0, 0x01090082              ; V2 (130,265)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1462: (151,229) -> (132,227) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E50097
    sw      t0, 0x1810(t3)
    li      t0, 0x00E30084
    sw      t0, 0x1810(t3)

    ; --- Linha 1463: (122,215) -> (155,231) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D7007A
    sw      t0, 0x1810(t3)
    li      t0, 0x00E7009B
    sw      t0, 0x1810(t3)

    ; --- Linha 1464: (122,217) -> (154,232) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D9007A
    sw      t0, 0x1810(t3)
    li      t0, 0x00E8009A
    sw      t0, 0x1810(t3)

    ; --- Linha 1465: (121,218) -> (154,234) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA0079
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA009A
    sw      t0, 0x1810(t3)

    ; --- Linha 1466: (120,219) -> (153,235) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB0078
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB0099
    sw      t0, 0x1810(t3)

    ; --- Linha 1467: (120,221) -> (152,236) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD0078
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC0098
    sw      t0, 0x1810(t3)

    ; --- Linha 1468: (119,222) -> (152,238) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DE0077
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE0098
    sw      t0, 0x1810(t3)

    ; --- Linha 1469: (119,224) -> (151,239) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E00077
    sw      t0, 0x1810(t3)
    li      t0, 0x00EF0097
    sw      t0, 0x1810(t3)

    ; --- Linha 1470: (118,225) -> (150,240) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E10076
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00096
    sw      t0, 0x1810(t3)

    ; --- Linha 1471: (117,226) -> (150,242) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E20075
    sw      t0, 0x1810(t3)
    li      t0, 0x00F20096
    sw      t0, 0x1810(t3)

    ; --- Linha 1472: (117,228) -> (149,243) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E40075
    sw      t0, 0x1810(t3)
    li      t0, 0x00F30095
    sw      t0, 0x1810(t3)

    ; --- Linha 1473: (135,228) -> (133,265) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E40087
    sw      t0, 0x1810(t3)
    li      t0, 0x01090085
    sw      t0, 0x1810(t3)

    ; --- Linha 1474: (134,228) -> (131,265) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E40086
    sw      t0, 0x1810(t3)
    li      t0, 0x01090083
    sw      t0, 0x1810(t3)

    ; --- Linha 1475: (131,228) -> (128,265) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E40083
    sw      t0, 0x1810(t3)
    li      t0, 0x01090080
    sw      t0, 0x1810(t3)

    ; --- Linha 1476: (129,228) -> (127,265) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E40081
    sw      t0, 0x1810(t3)
    li      t0, 0x0109007F
    sw      t0, 0x1810(t3)

    ; --- Linha 1477: (128,228) -> (125,264) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E40080
    sw      t0, 0x1810(t3)
    li      t0, 0x0108007D
    sw      t0, 0x1810(t3)

    ; --- Linha 1478: (126,228) -> (124,264) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E4007E
    sw      t0, 0x1810(t3)
    li      t0, 0x0108007C
    sw      t0, 0x1810(t3)

    ; --- Linha 1479: (125,228) -> (122,264) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E4007D
    sw      t0, 0x1810(t3)
    li      t0, 0x0108007A
    sw      t0, 0x1810(t3)

    ; --- Linha 1480: (123,228) -> (121,264) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E4007B
    sw      t0, 0x1810(t3)
    li      t0, 0x01080079
    sw      t0, 0x1810(t3)

    ; --- Linha 1481: (122,228) -> (119,264) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E4007A
    sw      t0, 0x1810(t3)
    li      t0, 0x01080077
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1482: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C30075              ; V0 (117,195)
    sw      t0, 0x1810(t3)
    li      t0, 0x00E70086              ; V1 (134,231)
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF0078              ; V2 (120,207)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1483: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C40073              ; V0 (115,196)
    sw      t0, 0x1810(t3)
    li      t0, 0x00E80085              ; V1 (133,232)
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF0077              ; V2 (119,207)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1484: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C50071              ; V0 (113,197)
    sw      t0, 0x1810(t3)
    li      t0, 0x00E90082              ; V1 (130,233)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D10074              ; V2 (116,209)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1485: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C6006F              ; V0 (111,198)
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA0081              ; V1 (129,234)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D20073              ; V2 (115,210)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1486: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C6006E              ; V0 (110,198)
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA007F              ; V1 (127,234)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D20072              ; V2 (114,210)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1487: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C7006C              ; V0 (108,199)
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB007E              ; V1 (126,235)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D30071              ; V2 (113,211)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1488: 4 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C8006B              ; V0 (107,200)
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC007D              ; V1 (125,236)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D4006F              ; V2 (111,212)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400A6              ; V3 (166,180)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1489: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C8006A              ; V0 (106,200)
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC007B              ; V1 (123,236)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D5006E              ; V2 (110,213)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1490: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C90068              ; V0 (104,201)
    sw      t0, 0x1810(t3)
    li      t0, 0x00ED007A              ; V1 (122,237)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D5006D              ; V2 (109,213)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1491: 4 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005700D1              ; V0 (209,87)
    sw      t0, 0x1810(t3)
    li      t0, 0x00540102              ; V1 (258,84)
    sw      t0, 0x1810(t3)
    li      t0, 0x005600D5              ; V2 (213,86)
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00C5              ; V3 (197,90)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1492: (209,88) -> (258,85) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005800D1
    sw      t0, 0x1810(t3)
    li      t0, 0x00550102
    sw      t0, 0x1810(t3)

    ; --- Linha 1493: (209,91) -> (258,88) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B00D1
    sw      t0, 0x1810(t3)
    li      t0, 0x00580102
    sw      t0, 0x1810(t3)

    ; --- Linha 1494: (209,93) -> (258,90) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00D1
    sw      t0, 0x1810(t3)
    li      t0, 0x005A0102
    sw      t0, 0x1810(t3)

    ; --- Linha 1495: (209,94) -> (259,91) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E00D1
    sw      t0, 0x1810(t3)
    li      t0, 0x005B0103
    sw      t0, 0x1810(t3)

    ; --- Linha 1496: (209,96) -> (259,93) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006000D1
    sw      t0, 0x1810(t3)
    li      t0, 0x005D0103
    sw      t0, 0x1810(t3)

    ; --- Linha 1497: (209,97) -> (259,94) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006100D1
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0103
    sw      t0, 0x1810(t3)

    ; --- Linha 1498: (209,99) -> (259,96) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006300D1
    sw      t0, 0x1810(t3)
    li      t0, 0x00600103
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1499: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006400D1              ; V0 (209,100)
    sw      t0, 0x1810(t3)
    li      t0, 0x00610103              ; V1 (259,97)
    sw      t0, 0x1810(t3)
    li      t0, 0x00970100              ; V2 (256,151)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1500: 5 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006000D0              ; V0 (208,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x006300C9              ; V1 (201,99)
    sw      t0, 0x1810(t3)
    li      t0, 0x006000DC              ; V2 (220,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x006500CB              ; V3 (203,101)
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00CC              ; V4 (204,123)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1501: 5 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00CE              ; V0 (206,93)
    sw      t0, 0x1810(t3)
    li      t0, 0x006100C8              ; V1 (200,97)
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00DB              ; V2 (219,93)
    sw      t0, 0x1810(t3)
    li      t0, 0x006200CA              ; V3 (202,98)
    sw      t0, 0x1810(t3)
    li      t0, 0x007700CC              ; V4 (204,119)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1502: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005900CC              ; V0 (204,89)
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00C6              ; V1 (198,93)
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00D4              ; V2 (212,90)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1503: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005800CB              ; V0 (203,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00C5              ; V1 (197,92)
    sw      t0, 0x1810(t3)
    li      t0, 0x005900D4              ; V2 (212,89)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1504: (202,85) -> (196,89) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005500CA
    sw      t0, 0x1810(t3)
    li      t0, 0x005900C4
    sw      t0, 0x1810(t3)

    ; --- Linha 1505: (197,87) -> (211,84) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005700C5
    sw      t0, 0x1810(t3)
    li      t0, 0x005400D3
    sw      t0, 0x1810(t3)

    ; --- Linha 1506: (197,88) -> (212,86) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005800C5
    sw      t0, 0x1810(t3)
    li      t0, 0x005600D4
    sw      t0, 0x1810(t3)

    ; --- Linha 1507: (198,94) -> (213,92) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E00C6
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00D5
    sw      t0, 0x1810(t3)

    ; --- Linha 1508: (198,96) -> (213,93) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006000C6
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00D5
    sw      t0, 0x1810(t3)

    ; --- Linha 1509: (199,97) -> (213,95) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006100C7
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00D5
    sw      t0, 0x1810(t3)

    ; --- Linha 1510: (199,87) -> (216,83) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005700C7
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D8
    sw      t0, 0x1810(t3)

    ; --- Linha 1511: (200,89) -> (217,84) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005900C8
    sw      t0, 0x1810(t3)
    li      t0, 0x005400D9
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1512: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00C9              ; V0 (201,95)
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00DA              ; V1 (218,90)
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00C8              ; V2 (200,93)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1513: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006000CA              ; V0 (202,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00DB              ; V1 (219,92)
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00C8              ; V2 (200,95)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1514: 4 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006300CA              ; V0 (202,99)
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00DB              ; V1 (219,95)
    sw      t0, 0x1810(t3)
    li      t0, 0x006200C8              ; V2 (200,98)
    sw      t0, 0x1810(t3)
    li      t0, 0x007700CB              ; V3 (203,119)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1515: (221,78) -> (270,79) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00DD
    sw      t0, 0x1810(t3)
    li      t0, 0x004F010E
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1516: 3 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005100DD              ; V0 (221,81)
    sw      t0, 0x1810(t3)
    li      t0, 0x0052010E              ; V1 (270,82)
    sw      t0, 0x1810(t3)
    li      t0, 0x001D010D              ; V2 (269,29)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1517: (221,83) -> (270,84) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005300DD
    sw      t0, 0x1810(t3)
    li      t0, 0x0054010E
    sw      t0, 0x1810(t3)

    ; --- Linha 1518: (221,84) -> (270,85) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005400DD
    sw      t0, 0x1810(t3)
    li      t0, 0x0055010E
    sw      t0, 0x1810(t3)

    ; --- Linha 1519: (221,86) -> (270,87) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005600DD
    sw      t0, 0x1810(t3)
    li      t0, 0x0057010E
    sw      t0, 0x1810(t3)

    ; --- Linha 1520: (221,87) -> (270,88) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005700DD
    sw      t0, 0x1810(t3)
    li      t0, 0x0058010E
    sw      t0, 0x1810(t3)

    ; --- Linha 1521: (221,90) -> (270,91) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00DD
    sw      t0, 0x1810(t3)
    li      t0, 0x005B010E
    sw      t0, 0x1810(t3)

    ; --- Linha 1522: (221,92) -> (270,93) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00DD
    sw      t0, 0x1810(t3)
    li      t0, 0x005D010E
    sw      t0, 0x1810(t3)

    ; --- Linha 1523: (254,87) -> (276,91) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005700FE
    sw      t0, 0x1810(t3)
    li      t0, 0x005B0114
    sw      t0, 0x1810(t3)

    ; --- Linha 1524: (253,89) -> (275,92) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005900FD
    sw      t0, 0x1810(t3)
    li      t0, 0x005C0113
    sw      t0, 0x1810(t3)

    ; --- Linha 1525: (253,90) -> (275,94) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00FD
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0113
    sw      t0, 0x1810(t3)

    ; --- Linha 1526: (253,92) -> (275,95) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00FD
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0113
    sw      t0, 0x1810(t3)

    ; --- Linha 1527: (253,93) -> (275,97) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00FD
    sw      t0, 0x1810(t3)
    li      t0, 0x00610113
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1528: 4 v�rtices ---
    li      t0, 0x4A000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00FC              ; V0 (252,95)
    sw      t0, 0x1810(t3)
    li      t0, 0x00620112              ; V1 (274,98)
    sw      t0, 0x1810(t3)
    li      t0, 0x0098010F              ; V2 (271,152)
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200F1              ; V3 (241,162)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1529: (252,96) -> (274,100) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006000FC
    sw      t0, 0x1810(t3)
    li      t0, 0x00640112
    sw      t0, 0x1810(t3)

    ; --- Linha 1530: (252,99) -> (274,103) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006300FC
    sw      t0, 0x1810(t3)
    li      t0, 0x00670112
    sw      t0, 0x1810(t3)

    ; --- Linha 1531: (251,101) -> (273,104) ---
    li      t0, 0x42000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006500FB
    sw      t0, 0x1810(t3)
    li      t0, 0x00680111
    sw      t0, 0x1810(t3)

    ; --- Linha 1532: (206,97) -> (207,119) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006100CE
    sw      t0, 0x1810(t3)
    li      t0, 0x007700CF
    sw      t0, 0x1810(t3)

    ; --- Linha 1533: (197,98) -> (198,119) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006200C5
    sw      t0, 0x1810(t3)
    li      t0, 0x007700C6
    sw      t0, 0x1810(t3)

    ; --- Linha 1534: (195,98) -> (197,119) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006200C3
    sw      t0, 0x1810(t3)
    li      t0, 0x007700C5
    sw      t0, 0x1810(t3)

    ; --- Linha 1535: (194,98) -> (195,119) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006200C2
    sw      t0, 0x1810(t3)
    li      t0, 0x007700C3
    sw      t0, 0x1810(t3)

    ; --- Linha 1536: (192,98) -> (194,119) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006200C0
    sw      t0, 0x1810(t3)
    li      t0, 0x007700C2
    sw      t0, 0x1810(t3)

    ; --- Linha 1537: (211,99) -> (213,122) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006300D3
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00D5
    sw      t0, 0x1810(t3)

    ; --- Linha 1538: (210,99) -> (212,122) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006300D2
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00D4
    sw      t0, 0x1810(t3)

    ; --- Linha 1539: (208,99) -> (210,122) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006300D0
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00D2
    sw      t0, 0x1810(t3)

    ; --- Linha 1540: (207,99) -> (209,122) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006300CF
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00D1
    sw      t0, 0x1810(t3)

    ; --- Linha 1541: (205,99) -> (207,122) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006300CD
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00CF
    sw      t0, 0x1810(t3)

    ; --- Linha 1542: (199,100) -> (201,123) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006400C7
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00C9
    sw      t0, 0x1810(t3)

    ; --- Linha 1543: (201,101) -> (220,97) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006500C9
    sw      t0, 0x1810(t3)
    li      t0, 0x006100DC
    sw      t0, 0x1810(t3)

    ; --- Linha 1544: (201,102) -> (220,99) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006600C9
    sw      t0, 0x1810(t3)
    li      t0, 0x006300DC
    sw      t0, 0x1810(t3)

    ; --- Linha 1545: (280,134) -> (260,163) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00860118
    sw      t0, 0x1810(t3)
    li      t0, 0x00A30104
    sw      t0, 0x1810(t3)

    ; --- Linha 1546: (279,133) -> (259,162) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00850117
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20103
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1547: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00850116              ; V0 (278,133)
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20102              ; V1 (258,162)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100FD              ; V2 (253,193)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1548: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00840114              ; V0 (276,132)
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10100              ; V1 (256,161)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000FA              ; V2 (250,192)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1549: (275,131) -> (255,160) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00830113
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000FF
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1550: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00810111              ; V0 (273,129)
    sw      t0, 0x1810(t3)
    li      t0, 0x009E00FD              ; V1 (253,158)
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF00FB              ; V2 (251,207)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1551: (271,128) -> (251,157) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0080010F
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00FB
    sw      t0, 0x1810(t3)

    ; --- Linha 1552: (270,128) -> (250,157) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0080010E
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00FA
    sw      t0, 0x1810(t3)

    ; --- Linha 1553: (269,127) -> (249,156) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F010D
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00F9
    sw      t0, 0x1810(t3)

    ; --- Linha 1554: (244,155) -> (264,143) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00F4
    sw      t0, 0x1810(t3)
    li      t0, 0x008F0108
    sw      t0, 0x1810(t3)

    ; --- Linha 1555: (244,156) -> (265,144) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00F4
    sw      t0, 0x1810(t3)
    li      t0, 0x00900109
    sw      t0, 0x1810(t3)

    ; --- Linha 1556: (245,157) -> (266,146) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00F5
    sw      t0, 0x1810(t3)
    li      t0, 0x0092010A
    sw      t0, 0x1810(t3)

    ; --- Linha 1557: (246,159) -> (266,147) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00F6
    sw      t0, 0x1810(t3)
    li      t0, 0x0093010A
    sw      t0, 0x1810(t3)

    ; --- Linha 1558: (247,160) -> (267,148) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000F7
    sw      t0, 0x1810(t3)
    li      t0, 0x0094010B
    sw      t0, 0x1810(t3)

    ; --- Linha 1559: (247,161) -> (268,150) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100F7
    sw      t0, 0x1810(t3)
    li      t0, 0x0096010C
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1560: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200F8              ; V0 (248,162)
    sw      t0, 0x1810(t3)
    li      t0, 0x0097010D              ; V1 (269,151)
    sw      t0, 0x1810(t3)
    li      t0, 0x0062010F              ; V2 (271,98)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1561: (249,164) -> (269,152) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A400F9
    sw      t0, 0x1810(t3)
    li      t0, 0x0098010D
    sw      t0, 0x1810(t3)

    ; --- Linha 1562: (250,165) -> (270,154) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500FA
    sw      t0, 0x1810(t3)
    li      t0, 0x009A010E
    sw      t0, 0x1810(t3)

    ; --- Linha 1563: (250,166) -> (271,155) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A600FA
    sw      t0, 0x1810(t3)
    li      t0, 0x009B010F
    sw      t0, 0x1810(t3)

    ; --- Linha 1564: (237,152) -> (268,142) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009800ED
    sw      t0, 0x1810(t3)
    li      t0, 0x008E010C
    sw      t0, 0x1810(t3)

    ; --- Linha 1565: (238,154) -> (269,143) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009A00EE
    sw      t0, 0x1810(t3)
    li      t0, 0x008F010D
    sw      t0, 0x1810(t3)

    ; --- Linha 1566: (238,155) -> (269,144) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00EE
    sw      t0, 0x1810(t3)
    li      t0, 0x0090010D
    sw      t0, 0x1810(t3)

    ; --- Linha 1567: (239,156) -> (270,146) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00EF
    sw      t0, 0x1810(t3)
    li      t0, 0x0092010E
    sw      t0, 0x1810(t3)

    ; --- Linha 1568: (239,158) -> (270,147) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009E00EF
    sw      t0, 0x1810(t3)
    li      t0, 0x0093010E
    sw      t0, 0x1810(t3)

    ; --- Linha 1569: (240,159) -> (271,149) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00F0
    sw      t0, 0x1810(t3)
    li      t0, 0x0095010F
    sw      t0, 0x1810(t3)

    ; --- Linha 1570: (240,161) -> (271,150) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100F0
    sw      t0, 0x1810(t3)
    li      t0, 0x0096010F
    sw      t0, 0x1810(t3)

    ; --- Linha 1571: (241,163) -> (272,153) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300F1
    sw      t0, 0x1810(t3)
    li      t0, 0x00990110
    sw      t0, 0x1810(t3)

    ; --- Linha 1572: (242,165) -> (273,154) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500F2
    sw      t0, 0x1810(t3)
    li      t0, 0x009A0111
    sw      t0, 0x1810(t3)

    ; --- Linha 1573: (265,159) -> (263,208) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0109
    sw      t0, 0x1810(t3)
    li      t0, 0x00D00107
    sw      t0, 0x1810(t3)

    ; --- Linha 1574: (263,159) -> (261,208) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0107
    sw      t0, 0x1810(t3)
    li      t0, 0x00D00105
    sw      t0, 0x1810(t3)

    ; --- Linha 1575: (262,159) -> (260,208) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0106
    sw      t0, 0x1810(t3)
    li      t0, 0x00D00104
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1576: 4 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0104              ; V0 (260,159)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D00102              ; V1 (258,208)
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00F0              ; V2 (240,190)
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00BF              ; V3 (191,191)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1577: 4 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0103              ; V0 (259,159)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D00101              ; V1 (257,208)
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00EE              ; V2 (238,191)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D700FA              ; V3 (250,215)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1578: (257,159) -> (255,207) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0101
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF00FF
    sw      t0, 0x1810(t3)

    ; --- Linha 1579: (256,159) -> (254,207) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0100
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF00FE
    sw      t0, 0x1810(t3)

    ; --- Linha 1580: (254,159) -> (252,207) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00FE
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF00FC
    sw      t0, 0x1810(t3)

    ; --- Linha 1581: (251,159) -> (249,207) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00FB
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF00F9
    sw      t0, 0x1810(t3)

    ; --- Linha 1582: (191,186) -> (239,185) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B900EF
    sw      t0, 0x1810(t3)

    ; --- Linha 1583: (191,188) -> (239,187) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00EF
    sw      t0, 0x1810(t3)

    ; --- Linha 1584: (191,189) -> (239,188) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00EF
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1585: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000C0              ; V0 (192,192)
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00F0              ; V1 (240,191)
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00F6              ; V2 (246,159)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1586: (192,195) -> (240,194) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300C0
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200F0
    sw      t0, 0x1810(t3)

    ; --- Linha 1587: (192,197) -> (240,196) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C500C0
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400F0
    sw      t0, 0x1810(t3)

    ; --- Linha 1588: (192,198) -> (240,197) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C600C0
    sw      t0, 0x1810(t3)
    li      t0, 0x00C500F0
    sw      t0, 0x1810(t3)

    ; --- Linha 1589: (231,188) -> (254,221) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00E7
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD00FE
    sw      t0, 0x1810(t3)

    ; --- Linha 1590: (229,189) -> (252,221) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00E5
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD00FC
    sw      t0, 0x1810(t3)

    ; --- Linha 1591: (228,190) -> (251,222) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00E4
    sw      t0, 0x1810(t3)
    li      t0, 0x00DE00FB
    sw      t0, 0x1810(t3)

    ; --- Linha 1592: (227,191) -> (250,223) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00E3
    sw      t0, 0x1810(t3)
    li      t0, 0x00DF00FA
    sw      t0, 0x1810(t3)

    ; --- Linha 1593: (224,192) -> (247,225) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000E0
    sw      t0, 0x1810(t3)
    li      t0, 0x00E100F7
    sw      t0, 0x1810(t3)

    ; --- Linha 1594: (223,193) -> (246,226) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100DF
    sw      t0, 0x1810(t3)
    li      t0, 0x00E200F6
    sw      t0, 0x1810(t3)

    ; --- Linha 1595: (222,194) -> (245,227) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200DE
    sw      t0, 0x1810(t3)
    li      t0, 0x00E300F5
    sw      t0, 0x1810(t3)

    ; --- Linha 1596: (221,195) -> (244,228) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300DD
    sw      t0, 0x1810(t3)
    li      t0, 0x00E400F4
    sw      t0, 0x1810(t3)

    ; --- Linha 1597: (219,196) -> (242,228) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400DB
    sw      t0, 0x1810(t3)
    li      t0, 0x00E400F2
    sw      t0, 0x1810(t3)

    ; --- Linha 1598: (240,190) -> (251,215) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00F0
    sw      t0, 0x1810(t3)
    li      t0, 0x00D700FB
    sw      t0, 0x1810(t3)

    ; --- Linha 1599: (237,191) -> (248,216) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00ED
    sw      t0, 0x1810(t3)
    li      t0, 0x00D800F8
    sw      t0, 0x1810(t3)

    ; --- Linha 1600: (233,193) -> (244,218) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100E9
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA00F4
    sw      t0, 0x1810(t3)

    ; --- Linha 1601: (230,194) -> (242,219) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200E6
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB00F2
    sw      t0, 0x1810(t3)

    ; --- Linha 1602: (229,195) -> (240,220) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300E5
    sw      t0, 0x1810(t3)
    li      t0, 0x00DC00F0
    sw      t0, 0x1810(t3)

    ; --- Linha 1603: (227,195) -> (239,220) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300E3
    sw      t0, 0x1810(t3)
    li      t0, 0x00DC00EF
    sw      t0, 0x1810(t3)

    ; --- Linha 1604: (238,195) -> (255,215) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300EE
    sw      t0, 0x1810(t3)
    li      t0, 0x00D700FF
    sw      t0, 0x1810(t3)

    ; --- Linha 1605: (237,196) -> (254,216) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400ED
    sw      t0, 0x1810(t3)
    li      t0, 0x00D800FE
    sw      t0, 0x1810(t3)

    ; --- Linha 1606: (236,197) -> (253,217) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C500EC
    sw      t0, 0x1810(t3)
    li      t0, 0x00D900FD
    sw      t0, 0x1810(t3)

    ; --- Linha 1607: (235,197) -> (252,217) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C500EB
    sw      t0, 0x1810(t3)
    li      t0, 0x00D900FC
    sw      t0, 0x1810(t3)

    ; --- Linha 1608: (234,198) -> (251,218) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C600EA
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA00FB
    sw      t0, 0x1810(t3)

    ; --- Linha 1609: (233,199) -> (250,219) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C700E9
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB00FA
    sw      t0, 0x1810(t3)

    ; --- Linha 1610: (231,200) -> (248,220) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C800E7
    sw      t0, 0x1810(t3)
    li      t0, 0x00DC00F8
    sw      t0, 0x1810(t3)

    ; --- Linha 1611: (230,201) -> (247,221) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C900E6
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD00F7
    sw      t0, 0x1810(t3)

    ; --- Linha 1612: (244,186) -> (262,203) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00F4
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB0106
    sw      t0, 0x1810(t3)

    ; --- Linha 1613: (242,188) -> (260,205) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00F2
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD0104
    sw      t0, 0x1810(t3)

    ; --- Linha 1614: (241,189) -> (259,206) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00F1
    sw      t0, 0x1810(t3)
    li      t0, 0x00CE0103
    sw      t0, 0x1810(t3)

    ; --- Linha 1615: (237,192) -> (255,209) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000ED
    sw      t0, 0x1810(t3)
    li      t0, 0x00D100FF
    sw      t0, 0x1810(t3)

    ; --- Linha 1616: (236,193) -> (254,210) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100EC
    sw      t0, 0x1810(t3)
    li      t0, 0x00D200FE
    sw      t0, 0x1810(t3)

    ; --- Linha 1617: (235,194) -> (253,211) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200EB
    sw      t0, 0x1810(t3)
    li      t0, 0x00D300FD
    sw      t0, 0x1810(t3)

    ; --- Linha 1618: (234,195) -> (252,212) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300EA
    sw      t0, 0x1810(t3)
    li      t0, 0x00D400FC
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1619: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001D010C              ; V0 (268,29)
    sw      t0, 0x1810(t3)
    li      t0, 0x0051010D              ; V1 (269,81)
    sw      t0, 0x1810(t3)
    li      t0, 0x005700C9              ; V2 (201,87)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1620: (266,29) -> (267,81) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001D010A
    sw      t0, 0x1810(t3)
    li      t0, 0x0051010B
    sw      t0, 0x1810(t3)

    ; --- Linha 1621: (265,29) -> (266,81) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001D0109
    sw      t0, 0x1810(t3)
    li      t0, 0x0051010A
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1622: 4 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0107              ; V0 (263,30)
    sw      t0, 0x1810(t3)
    li      t0, 0x00520108              ; V1 (264,82)
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0104              ; V2 (260,27)
    sw      t0, 0x1810(t3)
    li      t0, 0x001900DE              ; V3 (222,25)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1623: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0104              ; V0 (260,30)
    sw      t0, 0x1810(t3)
    li      t0, 0x00520105              ; V1 (261,82)
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0102              ; V2 (258,27)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1624: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0103              ; V0 (259,30)
    sw      t0, 0x1810(t3)
    li      t0, 0x00520104              ; V1 (260,82)
    sw      t0, 0x1810(t3)
    li      t0, 0x001B00FF              ; V2 (255,27)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1625: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0101              ; V0 (257,30)
    sw      t0, 0x1810(t3)
    li      t0, 0x00520102              ; V1 (258,82)
    sw      t0, 0x1810(t3)
    li      t0, 0x005500D5              ; V2 (213,85)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1626: (253,27) -> (257,82) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001B00FD
    sw      t0, 0x1810(t3)
    li      t0, 0x00520101
    sw      t0, 0x1810(t3)

    ; --- Linha 1627: (250,27) -> (254,82) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001B00FA
    sw      t0, 0x1810(t3)
    li      t0, 0x005200FE
    sw      t0, 0x1810(t3)

    ; --- Linha 1628: (248,28) -> (252,83) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001C00F8
    sw      t0, 0x1810(t3)
    li      t0, 0x005300FC
    sw      t0, 0x1810(t3)

    ; --- Linha 1629: (245,28) -> (249,83) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001C00F5
    sw      t0, 0x1810(t3)
    li      t0, 0x005300F9
    sw      t0, 0x1810(t3)

    ; --- Linha 1630: (240,28) -> (244,83) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001C00F0
    sw      t0, 0x1810(t3)
    li      t0, 0x005300F4
    sw      t0, 0x1810(t3)

    ; --- Linha 1631: (238,28) -> (242,83) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001C00EE
    sw      t0, 0x1810(t3)
    li      t0, 0x005300F2
    sw      t0, 0x1810(t3)

    ; --- Linha 1632: (249,22) -> (252,74) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001600F9
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00FC
    sw      t0, 0x1810(t3)

    ; --- Linha 1633: (244,22) -> (247,74) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001600F4
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00F7
    sw      t0, 0x1810(t3)

    ; --- Linha 1634: (242,22) -> (245,74) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001600F2
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00F5
    sw      t0, 0x1810(t3)

    ; --- Linha 1635: (239,22) -> (242,74) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001600EF
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00F2
    sw      t0, 0x1810(t3)

    ; --- Linha 1636: (234,23) -> (237,75) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001700EA
    sw      t0, 0x1810(t3)
    li      t0, 0x004B00ED
    sw      t0, 0x1810(t3)

    ; --- Linha 1637: (232,23) -> (235,75) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001700E8
    sw      t0, 0x1810(t3)
    li      t0, 0x004B00EB
    sw      t0, 0x1810(t3)

    ; --- Linha 1638: (229,23) -> (232,75) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001700E5
    sw      t0, 0x1810(t3)
    li      t0, 0x004B00E8
    sw      t0, 0x1810(t3)

    ; --- Linha 1639: (276,98) -> (274,152) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00620114
    sw      t0, 0x1810(t3)
    li      t0, 0x00980112
    sw      t0, 0x1810(t3)

    ; --- Linha 1640: (269,98) -> (266,152) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0062010D
    sw      t0, 0x1810(t3)
    li      t0, 0x0098010A
    sw      t0, 0x1810(t3)

    ; --- Linha 1641: (266,98) -> (264,152) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0062010A
    sw      t0, 0x1810(t3)
    li      t0, 0x00980108
    sw      t0, 0x1810(t3)

    ; --- Linha 1642: (264,97) -> (261,151) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00610108
    sw      t0, 0x1810(t3)
    li      t0, 0x00970105
    sw      t0, 0x1810(t3)

    ; --- Linha 1643: (261,97) -> (259,151) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00610105
    sw      t0, 0x1810(t3)
    li      t0, 0x00970103
    sw      t0, 0x1810(t3)

    ; --- Linha 1644: (256,97) -> (254,151) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00610100
    sw      t0, 0x1810(t3)
    li      t0, 0x009700FE
    sw      t0, 0x1810(t3)

    ; --- Linha 1645: (254,97) -> (251,151) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006100FE
    sw      t0, 0x1810(t3)
    li      t0, 0x009700FB
    sw      t0, 0x1810(t3)

    ; --- Linha 1646: (268,162) -> (263,194) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2010C
    sw      t0, 0x1810(t3)
    li      t0, 0x00C20107
    sw      t0, 0x1810(t3)

    ; --- Linha 1647: (266,162) -> (260,194) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2010A
    sw      t0, 0x1810(t3)
    li      t0, 0x00C20104
    sw      t0, 0x1810(t3)

    ; --- Linha 1648: (263,162) -> (258,194) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20107
    sw      t0, 0x1810(t3)
    li      t0, 0x00C20102
    sw      t0, 0x1810(t3)

    ; --- Linha 1649: (261,161) -> (255,193) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10105
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100FF
    sw      t0, 0x1810(t3)

    ; --- Linha 1650: (251,159) -> (245,191) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00FB
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00F5
    sw      t0, 0x1810(t3)

    ; --- Linha 1651: (245,211) -> (225,245) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D300F5
    sw      t0, 0x1810(t3)
    li      t0, 0x00F500E1
    sw      t0, 0x1810(t3)

    ; --- Linha 1652: (243,210) -> (222,244) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D200F3
    sw      t0, 0x1810(t3)
    li      t0, 0x00F400DE
    sw      t0, 0x1810(t3)

    ; --- Linha 1653: (241,209) -> (220,242) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D100F1
    sw      t0, 0x1810(t3)
    li      t0, 0x00F200DC
    sw      t0, 0x1810(t3)

    ; --- Linha 1654: (239,207) -> (218,241) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF00EF
    sw      t0, 0x1810(t3)
    li      t0, 0x00F100DA
    sw      t0, 0x1810(t3)

    ; --- Linha 1655: (237,206) -> (216,240) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CE00ED
    sw      t0, 0x1810(t3)
    li      t0, 0x00F000D8
    sw      t0, 0x1810(t3)

    ; --- Linha 1656: (234,205) -> (214,238) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD00EA
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE00D6
    sw      t0, 0x1810(t3)

    ; --- Linha 1657: (232,204) -> (212,237) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC00E8
    sw      t0, 0x1810(t3)
    li      t0, 0x00ED00D4
    sw      t0, 0x1810(t3)

    ; --- Linha 1658: (230,202) -> (210,236) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CA00E6
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC00D2
    sw      t0, 0x1810(t3)

    ; --- Linha 1659: (228,201) -> (208,234) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C900E4
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA00D0
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1660: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C800E2              ; V0 (226,200)
    sw      t0, 0x1810(t3)
    li      t0, 0x00E900CD              ; V1 (205,233)
    sw      t0, 0x1810(t3)
    li      t0, 0x00FB00F6              ; V2 (246,251)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1661: (200,62) -> (272,57) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x00390110
    sw      t0, 0x1810(t3)

    ; --- Linha 1662: (200,64) -> (272,59) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x004000C8
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0110
    sw      t0, 0x1810(t3)

    ; --- Linha 1663: (201,67) -> (273,62) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x004300C9
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0111
    sw      t0, 0x1810(t3)

    ; --- Linha 1664: (201,69) -> (273,64) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x004500C9
    sw      t0, 0x1810(t3)
    li      t0, 0x00400111
    sw      t0, 0x1810(t3)

    ; --- Linha 1665: (201,74) -> (273,69) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x00450111
    sw      t0, 0x1810(t3)

    ; --- Linha 1666: (201,77) -> (273,72) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x00480111
    sw      t0, 0x1810(t3)

    ; --- Linha 1667: (201,79) -> (273,74) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0111
    sw      t0, 0x1810(t3)

    ; --- Linha 1668: (202,82) -> (274,77) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CA
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0112
    sw      t0, 0x1810(t3)

    ; --- Linha 1669: (223,20) -> (261,22) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001400DF
    sw      t0, 0x1810(t3)
    li      t0, 0x00160105
    sw      t0, 0x1810(t3)

    ; --- Linha 1670: (222,22) -> (261,24) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001600DE
    sw      t0, 0x1810(t3)
    li      t0, 0x00180105
    sw      t0, 0x1810(t3)

    ; --- Linha 1671: (222,27) -> (261,29) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001B00DE
    sw      t0, 0x1810(t3)
    li      t0, 0x001D0105
    sw      t0, 0x1810(t3)

    ; --- Linha 1672: (222,30) -> (261,32) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001E00DE
    sw      t0, 0x1810(t3)
    li      t0, 0x00200105
    sw      t0, 0x1810(t3)

    ; --- Linha 1673: (222,32) -> (260,34) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002000DE
    sw      t0, 0x1810(t3)
    li      t0, 0x00220104
    sw      t0, 0x1810(t3)

    ; --- Linha 1674: (222,35) -> (260,37) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002300DE
    sw      t0, 0x1810(t3)
    li      t0, 0x00250104
    sw      t0, 0x1810(t3)

    ; --- Linha 1675: (222,37) -> (260,39) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002500DE
    sw      t0, 0x1810(t3)
    li      t0, 0x00270104
    sw      t0, 0x1810(t3)

    ; --- Linha 1676: (222,40) -> (260,42) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002800DE
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0104
    sw      t0, 0x1810(t3)

    ; --- Linha 1677: (221,42) -> (260,44) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002A00DD
    sw      t0, 0x1810(t3)
    li      t0, 0x002C0104
    sw      t0, 0x1810(t3)

    ; --- Linha 1678: (232,173) -> (277,177) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00E8
    sw      t0, 0x1810(t3)
    li      t0, 0x00B10115
    sw      t0, 0x1810(t3)

    ; --- Linha 1679: (232,175) -> (277,179) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00E8
    sw      t0, 0x1810(t3)
    li      t0, 0x00B30115
    sw      t0, 0x1810(t3)

    ; --- Linha 1680: (232,178) -> (277,182) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B200E8
    sw      t0, 0x1810(t3)
    li      t0, 0x00B60115
    sw      t0, 0x1810(t3)

    ; --- Linha 1681: (232,180) -> (277,184) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400E8
    sw      t0, 0x1810(t3)
    li      t0, 0x00B80115
    sw      t0, 0x1810(t3)

    ; --- Linha 1682: (232,183) -> (277,187) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700E8
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB0115
    sw      t0, 0x1810(t3)

    ; --- Linha 1683: (231,185) -> (276,189) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B900E7
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD0114
    sw      t0, 0x1810(t3)

    ; --- Linha 1684: (231,188) -> (276,192) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00E7
    sw      t0, 0x1810(t3)
    li      t0, 0x00C00114
    sw      t0, 0x1810(t3)

    ; --- Linha 1685: (214,212) -> (256,231) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D400D6
    sw      t0, 0x1810(t3)
    li      t0, 0x00E70100
    sw      t0, 0x1810(t3)

    ; --- Linha 1686: (213,214) -> (255,233) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D600D5
    sw      t0, 0x1810(t3)
    li      t0, 0x00E900FF
    sw      t0, 0x1810(t3)

    ; --- Linha 1687: (212,216) -> (254,235) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00D800D4
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB00FE
    sw      t0, 0x1810(t3)

    ; --- Linha 1688: (211,219) -> (253,238) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB00D3
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE00FD
    sw      t0, 0x1810(t3)

    ; --- Linha 1689: (210,221) -> (252,240) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD00D2
    sw      t0, 0x1810(t3)
    li      t0, 0x00F000FC
    sw      t0, 0x1810(t3)

    ; --- Linha 1690: (207,228) -> (248,247) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E400CF
    sw      t0, 0x1810(t3)
    li      t0, 0x00F700F8
    sw      t0, 0x1810(t3)

    ; --- Linha 1691: (206,230) -> (247,249) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E600CE
    sw      t0, 0x1810(t3)
    li      t0, 0x00F900F7
    sw      t0, 0x1810(t3)

    ; --- Linha 1692: (229,84) -> (283,97) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005400E5
    sw      t0, 0x1810(t3)
    li      t0, 0x0061011B
    sw      t0, 0x1810(t3)

    ; --- Linha 1693: (228,86) -> (282,99) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005600E4
    sw      t0, 0x1810(t3)
    li      t0, 0x0063011A
    sw      t0, 0x1810(t3)

    ; --- Linha 1694: (228,89) -> (282,101) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005900E4
    sw      t0, 0x1810(t3)
    li      t0, 0x0065011A
    sw      t0, 0x1810(t3)

    ; --- Linha 1695: (227,94) -> (281,106) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E00E3
    sw      t0, 0x1810(t3)
    li      t0, 0x006A0119
    sw      t0, 0x1810(t3)

    ; --- Linha 1696: (226,96) -> (280,109) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006000E2
    sw      t0, 0x1810(t3)
    li      t0, 0x006D0118
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1697: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006300E2              ; V0 (226,99)
    sw      t0, 0x1810(t3)
    li      t0, 0x006F0118              ; V1 (280,111)
    sw      t0, 0x1810(t3)
    li      t0, 0x006300F9              ; V2 (249,99)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1698: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006800E1              ; V0 (225,104)
    sw      t0, 0x1810(t3)
    li      t0, 0x00740117              ; V1 (279,116)
    sw      t0, 0x1810(t3)
    li      t0, 0x006800F7              ; V2 (247,104)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1699: (248,102) -> (279,113) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006600F8
    sw      t0, 0x1810(t3)
    li      t0, 0x00710117
    sw      t0, 0x1810(t3)

    ; --- Linha 1700: (245,111) -> (276,122) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00F5
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0114
    sw      t0, 0x1810(t3)

    ; --- Linha 1701: (244,114) -> (275,125) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x007200F4
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0113
    sw      t0, 0x1810(t3)

    ; --- Linha 1702: (243,116) -> (274,127) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x007400F3
    sw      t0, 0x1810(t3)
    li      t0, 0x007F0112
    sw      t0, 0x1810(t3)

    ; --- Linha 1703: (146,53) -> (263,58) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00350092
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0107
    sw      t0, 0x1810(t3)

    ; --- Linha 1704: (146,55) -> (263,60) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00370092
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0107
    sw      t0, 0x1810(t3)

    ; --- Linha 1705: (146,58) -> (263,63) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0092
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0107
    sw      t0, 0x1810(t3)

    ; --- Linha 1706: (146,60) -> (263,65) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0092
    sw      t0, 0x1810(t3)
    li      t0, 0x00410107
    sw      t0, 0x1810(t3)

    ; --- Linha 1707: (146,63) -> (263,68) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0092
    sw      t0, 0x1810(t3)
    li      t0, 0x00440107
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1708: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00220076              ; V0 (118,34)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C40076              ; V1 (118,196)
    sw      t0, 0x1810(t3)
    li      t0, 0x008F0079              ; V2 (121,143)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1709: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00220073              ; V0 (115,34)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C40074              ; V1 (116,196)
    sw      t0, 0x1810(t3)
    li      t0, 0x008F0076              ; V2 (118,143)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1710: (110,34) -> (111,196) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0022006E
    sw      t0, 0x1810(t3)
    li      t0, 0x00C4006F
    sw      t0, 0x1810(t3)

    ; --- Linha 1711: (108,34) -> (108,196) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0022006C
    sw      t0, 0x1810(t3)
    li      t0, 0x00C4006C
    sw      t0, 0x1810(t3)

    ; --- Linha 1712: (105,35) -> (106,196) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00230069
    sw      t0, 0x1810(t3)
    li      t0, 0x00C4006A
    sw      t0, 0x1810(t3)

    ; --- Linha 1713: (103,35) -> (103,196) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00230067
    sw      t0, 0x1810(t3)
    li      t0, 0x00C40067
    sw      t0, 0x1810(t3)

    ; --- Linha 1714: (100,35) -> (101,196) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00230064
    sw      t0, 0x1810(t3)
    li      t0, 0x00C40065
    sw      t0, 0x1810(t3)

    ; --- Linha 1715: (98,35) -> (98,196) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00230062
    sw      t0, 0x1810(t3)
    li      t0, 0x00C40062
    sw      t0, 0x1810(t3)

    ; --- Linha 1716: (95,35) -> (96,196) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0023005F
    sw      t0, 0x1810(t3)
    li      t0, 0x00C40060
    sw      t0, 0x1810(t3)

    ; --- Linha 1717: (101,28) -> (137,1) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001C0065
    sw      t0, 0x1810(t3)
    li      t0, 0x00010089
    sw      t0, 0x1810(t3)

    ; --- Linha 1718: (102,30) -> (139,3) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0066
    sw      t0, 0x1810(t3)
    li      t0, 0x0003008B
    sw      t0, 0x1810(t3)

    ; --- Linha 1719: (104,32) -> (140,5) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00200068
    sw      t0, 0x1810(t3)
    li      t0, 0x0005008C
    sw      t0, 0x1810(t3)

    ; --- Linha 1720: (105,34) -> (142,7) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00220069
    sw      t0, 0x1810(t3)
    li      t0, 0x0007008E
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1721: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0024006B              ; V0 (107,36)
    sw      t0, 0x1810(t3)
    li      t0, 0x0009008F              ; V1 (143,9)
    sw      t0, 0x1810(t3)
    li      t0, 0x000500C4              ; V2 (196,5)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1722: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0027006C              ; V0 (108,39)
    sw      t0, 0x1810(t3)
    li      t0, 0x000C0091              ; V1 (145,12)
    sw      t0, 0x1810(t3)
    li      t0, 0x000800C4              ; V2 (196,8)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1723: (110,41) -> (146,14) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0029006E
    sw      t0, 0x1810(t3)
    li      t0, 0x000E0092
    sw      t0, 0x1810(t3)

    ; --- Linha 1724: (111,43) -> (148,16) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002B006F
    sw      t0, 0x1810(t3)
    li      t0, 0x00100094
    sw      t0, 0x1810(t3)

    ; --- Linha 1725: (113,45) -> (149,18) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002D0071
    sw      t0, 0x1810(t3)
    li      t0, 0x00120095
    sw      t0, 0x1810(t3)

    ; --- Linha 1726: (114,47) -> (151,20) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002F0072
    sw      t0, 0x1810(t3)
    li      t0, 0x00140097
    sw      t0, 0x1810(t3)

    ; --- Linha 1727: (143,0) -> (195,-4) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0000008F
    sw      t0, 0x1810(t3)
    li      t0, 0x03FC00C3
    sw      t0, 0x1810(t3)

    ; --- Linha 1728: (143,2) -> (195,-1) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0002008F
    sw      t0, 0x1810(t3)
    li      t0, 0x03FF00C3
    sw      t0, 0x1810(t3)

    ; --- Linha 1729: (144,4) -> (196,0) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00040090
    sw      t0, 0x1810(t3)
    li      t0, 0x000000C4
    sw      t0, 0x1810(t3)

    ; --- Linha 1730: (144,7) -> (196,3) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00070090
    sw      t0, 0x1810(t3)
    li      t0, 0x000300C4
    sw      t0, 0x1810(t3)

    ; --- Linha 1731: (144,14) -> (196,10) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x000E0090
    sw      t0, 0x1810(t3)
    li      t0, 0x000A00C4
    sw      t0, 0x1810(t3)

    ; --- Linha 1732: (144,17) -> (196,13) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00110090
    sw      t0, 0x1810(t3)
    li      t0, 0x000D00C4
    sw      t0, 0x1810(t3)

    ; --- Linha 1733: (145,19) -> (197,15) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00130091
    sw      t0, 0x1810(t3)
    li      t0, 0x000F00C5
    sw      t0, 0x1810(t3)

    ; --- Linha 1734: (145,22) -> (197,18) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00160091
    sw      t0, 0x1810(t3)
    li      t0, 0x001200C5
    sw      t0, 0x1810(t3)

    ; --- Linha 1735: (94,32) -> (102,203) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0020005E
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB0066
    sw      t0, 0x1810(t3)

    ; --- Linha 1736: (92,33) -> (100,203) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0021005C
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB0064
    sw      t0, 0x1810(t3)

    ; --- Linha 1737: (89,33) -> (97,203) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00210059
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB0061
    sw      t0, 0x1810(t3)

    ; --- Linha 1738: (87,33) -> (95,203) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00210057
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB005F
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1739: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00210054              ; V0 (84,33)
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB005C              ; V1 (92,203)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F0005B              ; V2 (91,240)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1740: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00210052              ; V0 (82,33)
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC005A              ; V1 (90,204)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00058              ; V2 (88,240)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1741: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0021004F              ; V0 (79,33)
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC0057              ; V1 (87,204)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00056              ; V2 (86,240)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1742: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0021004D              ; V0 (77,33)
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC0055              ; V1 (85,204)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00053              ; V2 (83,240)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1743: (74,33) -> (82,204) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0021004A
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC0052
    sw      t0, 0x1810(t3)

    ; --- Linha 1744: (72,34) -> (80,204) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00220048
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC0050
    sw      t0, 0x1810(t3)

    ; --- Linha 1745: (95,42) -> (101,207) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002A005F
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF0065
    sw      t0, 0x1810(t3)

    ; --- Linha 1746: (93,42) -> (98,207) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002A005D
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF0062
    sw      t0, 0x1810(t3)

    ; --- Linha 1747: (90,42) -> (96,207) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002A005A
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF0060
    sw      t0, 0x1810(t3)

    ; --- Linha 1748: (88,42) -> (93,207) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0058
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF005D
    sw      t0, 0x1810(t3)

    ; --- Linha 1749: (85,42) -> (91,207) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0055
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF005B
    sw      t0, 0x1810(t3)

    ; --- Linha 1750: (83,42) -> (88,207) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0053
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF0058
    sw      t0, 0x1810(t3)

    ; --- Linha 1751: (80,42) -> (86,207) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0050
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF0056
    sw      t0, 0x1810(t3)

    ; --- Linha 1752: (78,42) -> (83,207) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002A004E
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF0053
    sw      t0, 0x1810(t3)

    ; --- Linha 1753: (75,42) -> (81,207) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002A004B
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF0051
    sw      t0, 0x1810(t3)

    ; --- Linha 1754: (73,42) -> (78,207) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0049
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF004E
    sw      t0, 0x1810(t3)

    ; --- Linha 1755: (100,54) -> (107,229) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00360064
    sw      t0, 0x1810(t3)
    li      t0, 0x00E5006B
    sw      t0, 0x1810(t3)

    ; --- Linha 1756: (98,54) -> (105,229) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00360062
    sw      t0, 0x1810(t3)
    li      t0, 0x00E50069
    sw      t0, 0x1810(t3)

    ; --- Linha 1757: (95,54) -> (102,229) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0036005F
    sw      t0, 0x1810(t3)
    li      t0, 0x00E50066
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1758: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0036005D              ; V0 (93,54)
    sw      t0, 0x1810(t3)
    li      t0, 0x00E50064              ; V1 (100,229)
    sw      t0, 0x1810(t3)
    li      t0, 0x00FD0080              ; V2 (128,253)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1759: (90,54) -> (97,229) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0036005A
    sw      t0, 0x1810(t3)
    li      t0, 0x00E50061
    sw      t0, 0x1810(t3)

    ; --- Linha 1760: (88,55) -> (95,230) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00370058
    sw      t0, 0x1810(t3)
    li      t0, 0x00E6005F
    sw      t0, 0x1810(t3)

    ; --- Linha 1761: (85,55) -> (92,230) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00370055
    sw      t0, 0x1810(t3)
    li      t0, 0x00E6005C
    sw      t0, 0x1810(t3)

    ; --- Linha 1762: (83,55) -> (90,230) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00370053
    sw      t0, 0x1810(t3)
    li      t0, 0x00E6005A
    sw      t0, 0x1810(t3)

    ; --- Linha 1763: (80,55) -> (87,230) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00370050
    sw      t0, 0x1810(t3)
    li      t0, 0x00E60057
    sw      t0, 0x1810(t3)

    ; --- Linha 1764: (78,55) -> (85,230) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0037004E
    sw      t0, 0x1810(t3)
    li      t0, 0x00E60055
    sw      t0, 0x1810(t3)

    ; --- Linha 1765: (107,205) -> (106,241) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD006B
    sw      t0, 0x1810(t3)
    li      t0, 0x00F1006A
    sw      t0, 0x1810(t3)

    ; --- Linha 1766: (104,205) -> (103,241) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD0068
    sw      t0, 0x1810(t3)
    li      t0, 0x00F10067
    sw      t0, 0x1810(t3)

    ; --- Linha 1767: (102,205) -> (101,241) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD0066
    sw      t0, 0x1810(t3)
    li      t0, 0x00F10065
    sw      t0, 0x1810(t3)

    ; --- Linha 1768: (99,205) -> (98,241) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD0063
    sw      t0, 0x1810(t3)
    li      t0, 0x00F10062
    sw      t0, 0x1810(t3)

    ; --- Linha 1769: (97,205) -> (96,241) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD0061
    sw      t0, 0x1810(t3)
    li      t0, 0x00F10060
    sw      t0, 0x1810(t3)

    ; --- Linha 1770: (94,204) -> (93,240) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC005E
    sw      t0, 0x1810(t3)
    li      t0, 0x00F0005D
    sw      t0, 0x1810(t3)

    ; --- Linha 1771: (109,218) -> (109,245) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA006D
    sw      t0, 0x1810(t3)
    li      t0, 0x00F5006D
    sw      t0, 0x1810(t3)

    ; --- Linha 1772: (106,218) -> (106,245) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA006A
    sw      t0, 0x1810(t3)
    li      t0, 0x00F5006A
    sw      t0, 0x1810(t3)

    ; --- Linha 1773: (104,218) -> (104,245) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA0068
    sw      t0, 0x1810(t3)
    li      t0, 0x00F50068
    sw      t0, 0x1810(t3)

    ; --- Linha 1774: (101,218) -> (101,245) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA0065
    sw      t0, 0x1810(t3)
    li      t0, 0x00F50065
    sw      t0, 0x1810(t3)

    ; --- Linha 1775: (99,218) -> (99,245) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA0063
    sw      t0, 0x1810(t3)
    li      t0, 0x00F50063
    sw      t0, 0x1810(t3)

    ; --- Linha 1776: (96,218) -> (96,245) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA0060
    sw      t0, 0x1810(t3)
    li      t0, 0x00F50060
    sw      t0, 0x1810(t3)

    ; --- Linha 1777: (94,218) -> (94,245) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA005E
    sw      t0, 0x1810(t3)
    li      t0, 0x00F5005E
    sw      t0, 0x1810(t3)

    ; --- Linha 1778: (91,218) -> (91,245) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA005B
    sw      t0, 0x1810(t3)
    li      t0, 0x00F5005B
    sw      t0, 0x1810(t3)

    ; --- Linha 1779: (89,218) -> (89,245) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA0059
    sw      t0, 0x1810(t3)
    li      t0, 0x00F50059
    sw      t0, 0x1810(t3)

    ; --- Linha 1780: (86,218) -> (86,245) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA0056
    sw      t0, 0x1810(t3)
    li      t0, 0x00F50056
    sw      t0, 0x1810(t3)

    ; --- Linha 1781: (111,233) -> (111,252) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E9006F
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC006F
    sw      t0, 0x1810(t3)

    ; --- Linha 1782: (108,233) -> (108,252) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E9006C
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC006C
    sw      t0, 0x1810(t3)

    ; --- Linha 1783: (106,233) -> (106,252) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E9006A
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC006A
    sw      t0, 0x1810(t3)

    ; --- Linha 1784: (103,233) -> (103,252) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E90067
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC0067
    sw      t0, 0x1810(t3)

    ; --- Linha 1785: (101,233) -> (101,252) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E90065
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC0065
    sw      t0, 0x1810(t3)

    ; --- Linha 1786: (98,233) -> (98,252) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E90062
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC0062
    sw      t0, 0x1810(t3)

    ; --- Linha 1787: (96,233) -> (96,252) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E90060
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC0060
    sw      t0, 0x1810(t3)

    ; --- Linha 1788: (93,233) -> (93,252) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E9005D
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC005D
    sw      t0, 0x1810(t3)

    ; --- Linha 1789: (91,233) -> (91,252) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E9005B
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC005B
    sw      t0, 0x1810(t3)

    ; --- Linha 1790: (88,233) -> (88,252) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E90058
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC0058
    sw      t0, 0x1810(t3)

    ; --- Linha 1791: (108,220) -> (136,244) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DC006C
    sw      t0, 0x1810(t3)
    li      t0, 0x00F40088
    sw      t0, 0x1810(t3)

    ; --- Linha 1792: (107,222) -> (135,246) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00DE006B
    sw      t0, 0x1810(t3)
    li      t0, 0x00F60087
    sw      t0, 0x1810(t3)

    ; --- Linha 1793: (105,224) -> (133,248) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E00069
    sw      t0, 0x1810(t3)
    li      t0, 0x00F80085
    sw      t0, 0x1810(t3)

    ; --- Linha 1794: (103,226) -> (131,250) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E20067
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA0083
    sw      t0, 0x1810(t3)

    ; --- Linha 1795: (102,228) -> (130,252) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E40066
    sw      t0, 0x1810(t3)
    li      t0, 0x00FC0082
    sw      t0, 0x1810(t3)

    ; --- Linha 1796: (99,232) -> (127,255) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E80063
    sw      t0, 0x1810(t3)
    li      t0, 0x00FF007F
    sw      t0, 0x1810(t3)

    ; --- Linha 1797: (97,234) -> (125,257) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA0061
    sw      t0, 0x1810(t3)
    li      t0, 0x0101007D
    sw      t0, 0x1810(t3)

    ; --- Linha 1798: (95,236) -> (123,259) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC005F
    sw      t0, 0x1810(t3)
    li      t0, 0x0103007B
    sw      t0, 0x1810(t3)

    ; --- Linha 1799: (94,238) -> (122,261) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EE005E
    sw      t0, 0x1810(t3)
    li      t0, 0x0105007A
    sw      t0, 0x1810(t3)

    ; --- Linha 1800: (89,44) -> (105,15) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002C0059
    sw      t0, 0x1810(t3)
    li      t0, 0x000F0069
    sw      t0, 0x1810(t3)

    ; --- Linha 1801: (91,46) -> (107,17) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002E005B
    sw      t0, 0x1810(t3)
    li      t0, 0x0011006B
    sw      t0, 0x1810(t3)

    ; --- Linha 1802: (93,47) -> (110,18) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002F005D
    sw      t0, 0x1810(t3)
    li      t0, 0x0012006E
    sw      t0, 0x1810(t3)

    ; --- Linha 1803: (95,48) -> (112,19) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0030005F
    sw      t0, 0x1810(t3)
    li      t0, 0x00130070
    sw      t0, 0x1810(t3)

    ; --- Linha 1804: (97,49) -> (114,20) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00310061
    sw      t0, 0x1810(t3)
    li      t0, 0x00140072
    sw      t0, 0x1810(t3)

    ; --- Linha 1805: (100,51) -> (116,22) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00330064
    sw      t0, 0x1810(t3)
    li      t0, 0x00160074
    sw      t0, 0x1810(t3)

    ; --- Linha 1806: (102,52) -> (118,23) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00340066
    sw      t0, 0x1810(t3)
    li      t0, 0x00170076
    sw      t0, 0x1810(t3)

    ; --- Linha 1807: (104,53) -> (120,24) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00350068
    sw      t0, 0x1810(t3)
    li      t0, 0x00180078
    sw      t0, 0x1810(t3)

    ; --- Linha 1808: (106,54) -> (123,25) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0036006A
    sw      t0, 0x1810(t3)
    li      t0, 0x0019007B
    sw      t0, 0x1810(t3)

    ; --- Linha 1809: (108,56) -> (125,27) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0038006C
    sw      t0, 0x1810(t3)
    li      t0, 0x001B007D
    sw      t0, 0x1810(t3)

    ; --- Linha 1810: (127,85) -> (157,81) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0055007F
    sw      t0, 0x1810(t3)
    li      t0, 0x0051009D
    sw      t0, 0x1810(t3)

    ; --- Linha 1811: (127,87) -> (157,84) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0057007F
    sw      t0, 0x1810(t3)
    li      t0, 0x0054009D
    sw      t0, 0x1810(t3)

    ; --- Linha 1812: (128,90) -> (158,86) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005A0080
    sw      t0, 0x1810(t3)
    li      t0, 0x0056009E
    sw      t0, 0x1810(t3)

    ; --- Linha 1813: (128,92) -> (158,89) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005C0080
    sw      t0, 0x1810(t3)
    li      t0, 0x0059009E
    sw      t0, 0x1810(t3)

    ; --- Linha 1814: (129,97) -> (159,94) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00610081
    sw      t0, 0x1810(t3)
    li      t0, 0x005E009F
    sw      t0, 0x1810(t3)

    ; --- Linha 1815: (129,100) -> (159,96) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00640081
    sw      t0, 0x1810(t3)
    li      t0, 0x0060009F
    sw      t0, 0x1810(t3)

    ; --- Linha 1816: (129,102) -> (159,99) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00660081
    sw      t0, 0x1810(t3)
    li      t0, 0x0063009F
    sw      t0, 0x1810(t3)

    ; --- Linha 1817: (130,105) -> (160,101) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00690082
    sw      t0, 0x1810(t3)
    li      t0, 0x006500A0
    sw      t0, 0x1810(t3)

    ; --- Linha 1818: (130,107) -> (160,104) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006B0082
    sw      t0, 0x1810(t3)
    li      t0, 0x006800A0
    sw      t0, 0x1810(t3)

    ; --- Linha 1819: (129,83) -> (173,88) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00530081
    sw      t0, 0x1810(t3)
    li      t0, 0x005800AD
    sw      t0, 0x1810(t3)

    ; --- Linha 1820: (129,85) -> (173,90) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00550081
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00AD
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1821: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00560081              ; V0 (129,86)
    sw      t0, 0x1810(t3)
    li      t0, 0x005B00AD              ; V1 (173,91)
    sw      t0, 0x1810(t3)
    li      t0, 0x006300B1              ; V2 (177,99)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1822: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00580081              ; V0 (129,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00AC              ; V1 (172,93)
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00AD              ; V2 (173,139)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1823: 4 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00590081              ; V0 (129,89)
    sw      t0, 0x1810(t3)
    li      t0, 0x005E00AC              ; V1 (172,94)
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00A9              ; V2 (169,78)
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0082              ; V3 (130,76)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1824: (129,91) -> (172,96) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B0081
    sw      t0, 0x1810(t3)
    li      t0, 0x006000AC
    sw      t0, 0x1810(t3)

    ; --- Linha 1825: (128,92) -> (172,97) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005C0080
    sw      t0, 0x1810(t3)
    li      t0, 0x006100AC
    sw      t0, 0x1810(t3)

    ; --- Linha 1826: (128,94) -> (172,99) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0080
    sw      t0, 0x1810(t3)
    li      t0, 0x006300AC
    sw      t0, 0x1810(t3)

    ; --- Linha 1827: (137,98) -> (104,102) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00620089
    sw      t0, 0x1810(t3)
    li      t0, 0x00660068
    sw      t0, 0x1810(t3)

    ; --- Linha 1828: (137,97) -> (104,101) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00610089
    sw      t0, 0x1810(t3)
    li      t0, 0x00650068
    sw      t0, 0x1810(t3)

    ; --- Linha 1829: (137,95) -> (104,99) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0089
    sw      t0, 0x1810(t3)
    li      t0, 0x00630068
    sw      t0, 0x1810(t3)

    ; --- Linha 1830: (137,94) -> (104,98) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0089
    sw      t0, 0x1810(t3)
    li      t0, 0x00620068
    sw      t0, 0x1810(t3)

    ; --- Linha 1831: (137,92) -> (104,96) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005C0089
    sw      t0, 0x1810(t3)
    li      t0, 0x00600068
    sw      t0, 0x1810(t3)

    ; --- Linha 1832: (136,91) -> (103,95) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B0088
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0067
    sw      t0, 0x1810(t3)

    ; --- Linha 1833: (136,89) -> (103,93) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00590088
    sw      t0, 0x1810(t3)
    li      t0, 0x005D0067
    sw      t0, 0x1810(t3)

    ; --- Linha 1834: (136,88) -> (103,92) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00580088
    sw      t0, 0x1810(t3)
    li      t0, 0x005C0067
    sw      t0, 0x1810(t3)

    ; --- Linha 1835: (136,86) -> (103,90) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00560088
    sw      t0, 0x1810(t3)
    li      t0, 0x005A0067
    sw      t0, 0x1810(t3)

    ; --- Linha 1836: (136,85) -> (103,89) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00550088
    sw      t0, 0x1810(t3)
    li      t0, 0x00590067
    sw      t0, 0x1810(t3)

    ; --- Linha 1837: (144,94) -> (122,103) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0090
    sw      t0, 0x1810(t3)
    li      t0, 0x0067007A
    sw      t0, 0x1810(t3)

    ; --- Linha 1838: (143,92) -> (122,101) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005C008F
    sw      t0, 0x1810(t3)
    li      t0, 0x0065007A
    sw      t0, 0x1810(t3)

    ; --- Linha 1839: (142,91) -> (121,100) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B008E
    sw      t0, 0x1810(t3)
    li      t0, 0x00640079
    sw      t0, 0x1810(t3)

    ; --- Linha 1840: (142,90) -> (120,99) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005A008E
    sw      t0, 0x1810(t3)
    li      t0, 0x00630078
    sw      t0, 0x1810(t3)

    ; --- Linha 1841: (141,88) -> (120,97) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0058008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00610078
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1842: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0057008D              ; V0 (141,87)
    sw      t0, 0x1810(t3)
    li      t0, 0x00600077              ; V1 (119,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x0058008F              ; V2 (143,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1843: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0055008C              ; V0 (140,85)
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0077              ; V1 (119,94)
    sw      t0, 0x1810(t3)
    li      t0, 0x0057008E              ; V2 (142,87)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1844: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0054008C              ; V0 (140,84)
    sw      t0, 0x1810(t3)
    li      t0, 0x005D0076              ; V1 (118,93)
    sw      t0, 0x1810(t3)
    li      t0, 0x0055008E              ; V2 (142,85)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1845: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0053008B              ; V0 (139,83)
    sw      t0, 0x1810(t3)
    li      t0, 0x005C0075              ; V1 (117,92)
    sw      t0, 0x1810(t3)
    li      t0, 0x0054008D              ; V2 (141,84)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1846: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0051008A              ; V0 (138,81)
    sw      t0, 0x1810(t3)
    li      t0, 0x005A0075              ; V1 (117,90)
    sw      t0, 0x1810(t3)
    li      t0, 0x0053008D              ; V2 (141,83)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1847: (119,97) -> (143,90) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00610077
    sw      t0, 0x1810(t3)
    li      t0, 0x005A008F
    sw      t0, 0x1810(t3)

    ; --- Linha 1848: (119,99) -> (144,91) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00630077
    sw      t0, 0x1810(t3)
    li      t0, 0x005B0090
    sw      t0, 0x1810(t3)

    ; --- Linha 1849: (120,100) -> (144,93) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00640078
    sw      t0, 0x1810(t3)
    li      t0, 0x005D0090
    sw      t0, 0x1810(t3)

    ; --- Linha 1850: (120,102) -> (145,94) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00660078
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0091
    sw      t0, 0x1810(t3)

    ; --- Linha 1851: (120,103) -> (145,95) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00670078
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0091
    sw      t0, 0x1810(t3)

    ; --- Linha 1852: (172,91) -> (175,99) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B00AC
    sw      t0, 0x1810(t3)
    li      t0, 0x006300AF
    sw      t0, 0x1810(t3)

    ; --- Linha 1853: (170,92) -> (174,100) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00AA
    sw      t0, 0x1810(t3)
    li      t0, 0x006400AE
    sw      t0, 0x1810(t3)

    ; --- Linha 1854: (169,93) -> (173,101) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00A9
    sw      t0, 0x1810(t3)
    li      t0, 0x006500AD
    sw      t0, 0x1810(t3)

    ; --- Linha 1855: (168,93) -> (171,101) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00A8
    sw      t0, 0x1810(t3)
    li      t0, 0x006500AB
    sw      t0, 0x1810(t3)

    ; --- Linha 1856: (166,94) -> (170,102) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E00A6
    sw      t0, 0x1810(t3)
    li      t0, 0x006600AA
    sw      t0, 0x1810(t3)

    ; --- Linha 1857: (165,94) -> (168,102) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x006600A8
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1858: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00A4              ; V0 (164,95)
    sw      t0, 0x1810(t3)
    li      t0, 0x006700A7              ; V1 (167,103)
    sw      t0, 0x1810(t3)
    li      t0, 0x008200A9              ; V2 (169,130)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1859: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006000A1              ; V0 (161,96)
    sw      t0, 0x1810(t3)
    li      t0, 0x006800A4              ; V1 (164,104)
    sw      t0, 0x1810(t3)
    li      t0, 0x008200A6              ; V2 (166,130)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1860: (179,108) -> (178,127) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006C00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00B2
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1861: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006C00B0              ; V0 (176,108)
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00AF              ; V1 (175,127)
    sw      t0, 0x1810(t3)
    li      t0, 0x006900AF              ; V2 (175,105)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1862: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006C00AF              ; V0 (175,108)
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00AE              ; V1 (174,127)
    sw      t0, 0x1810(t3)
    li      t0, 0x006900AD              ; V2 (173,105)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1863: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006C00AD              ; V0 (173,108)
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00AC              ; V1 (172,127)
    sw      t0, 0x1810(t3)
    li      t0, 0x006900AC              ; V2 (172,105)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1864: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006B00AC              ; V0 (172,107)
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00AB              ; V1 (171,126)
    sw      t0, 0x1810(t3)
    li      t0, 0x006900AA              ; V2 (170,105)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1865: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006B00AA              ; V0 (170,107)
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00A9              ; V1 (169,126)
    sw      t0, 0x1810(t3)
    li      t0, 0x006900A9              ; V2 (169,105)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1866: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006B00A9              ; V0 (169,107)
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00A8              ; V1 (168,126)
    sw      t0, 0x1810(t3)
    li      t0, 0x006900A7              ; V2 (167,105)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1867: (179,105) -> (180,127) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006900B3
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00B4
    sw      t0, 0x1810(t3)

    ; --- Linha 1868: (175,87) -> (180,121) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005700AF
    sw      t0, 0x1810(t3)
    li      t0, 0x007900B4
    sw      t0, 0x1810(t3)

    ; --- Linha 1869: (172,88) -> (177,122) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005800AC
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00B1
    sw      t0, 0x1810(t3)

    ; --- Linha 1870: (170,88) -> (176,122) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005800AA
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00B0
    sw      t0, 0x1810(t3)

    ; --- Linha 1871: (167,89) -> (173,123) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005900A7
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00AD
    sw      t0, 0x1810(t3)

    ; --- Linha 1872: (166,89) -> (171,123) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005900A6
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00AB
    sw      t0, 0x1810(t3)

    ; --- Linha 1873: (164,89) -> (170,123) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005900A4
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00AA
    sw      t0, 0x1810(t3)

    ; --- Linha 1874: (163,89) -> (168,123) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005900A3
    sw      t0, 0x1810(t3)
    li      t0, 0x007B00A8
    sw      t0, 0x1810(t3)

    ; --- Linha 1875: (161,90) -> (167,124) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00A1
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00A7
    sw      t0, 0x1810(t3)

    ; --- Linha 1876: (163,130) -> (161,104) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x008200A3
    sw      t0, 0x1810(t3)
    li      t0, 0x006800A1
    sw      t0, 0x1810(t3)

    ; --- Linha 1877: (164,130) -> (163,104) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x008200A4
    sw      t0, 0x1810(t3)
    li      t0, 0x006800A3
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1878: 4 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x008200A7              ; V0 (167,130)
    sw      t0, 0x1810(t3)
    li      t0, 0x006800A6              ; V1 (166,104)
    sw      t0, 0x1810(t3)
    li      t0, 0x006B0088              ; V2 (136,107)
    sw      t0, 0x1810(t3)
    li      t0, 0x006A009C              ; V3 (156,106)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1879: (170,129) -> (169,103) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x008100AA
    sw      t0, 0x1810(t3)
    li      t0, 0x006700A9
    sw      t0, 0x1810(t3)

    ; --- Linha 1880: (172,129) -> (170,103) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x008100AC
    sw      t0, 0x1810(t3)
    li      t0, 0x006700AA
    sw      t0, 0x1810(t3)

    ; --- Linha 1881: (173,129) -> (172,103) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x008100AD
    sw      t0, 0x1810(t3)
    li      t0, 0x006700AC
    sw      t0, 0x1810(t3)

    ; --- Linha 1882: (175,129) -> (173,103) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x008100AF
    sw      t0, 0x1810(t3)
    li      t0, 0x006700AD
    sw      t0, 0x1810(t3)

    ; --- Linha 1883: (176,129) -> (175,103) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x008100B0
    sw      t0, 0x1810(t3)
    li      t0, 0x006700AF
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1884: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006600A6              ; V0 (166,102)
    sw      t0, 0x1810(t3)
    li      t0, 0x00690087              ; V1 (135,105)
    sw      t0, 0x1810(t3)
    li      t0, 0x0069009C              ; V2 (156,105)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1885: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006500A6              ; V0 (166,101)
    sw      t0, 0x1810(t3)
    li      t0, 0x00680087              ; V1 (135,104)
    sw      t0, 0x1810(t3)
    li      t0, 0x0067009C              ; V2 (156,103)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1886: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006300A6              ; V0 (166,99)
    sw      t0, 0x1810(t3)
    li      t0, 0x00660087              ; V1 (135,102)
    sw      t0, 0x1810(t3)
    li      t0, 0x0066009C              ; V2 (156,102)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1887: (165,98) -> (135,101) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006200A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00650087
    sw      t0, 0x1810(t3)

    ; --- Linha 1888: (165,96) -> (135,99) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x006000A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00630087
    sw      t0, 0x1810(t3)

    ; --- Linha 1889: (165,95) -> (135,98) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00620087
    sw      t0, 0x1810(t3)

    ; --- Linha 1890: (165,93) -> (134,96) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00600086
    sw      t0, 0x1810(t3)

    ; --- Linha 1891: (165,92) -> (134,95) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005C00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0086
    sw      t0, 0x1810(t3)

    ; --- Linha 1892: (136,94) -> (156,94) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0088
    sw      t0, 0x1810(t3)
    li      t0, 0x005E009C
    sw      t0, 0x1810(t3)

    ; --- Linha 1893: (136,96) -> (156,96) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00600088
    sw      t0, 0x1810(t3)
    li      t0, 0x0060009C
    sw      t0, 0x1810(t3)

    ; --- Linha 1894: (136,97) -> (156,97) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00610088
    sw      t0, 0x1810(t3)
    li      t0, 0x0061009C
    sw      t0, 0x1810(t3)

    ; --- Linha 1895: (136,99) -> (156,99) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00630088
    sw      t0, 0x1810(t3)
    li      t0, 0x0063009C
    sw      t0, 0x1810(t3)

    ; --- Linha 1896: (136,100) -> (156,100) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00640088
    sw      t0, 0x1810(t3)
    li      t0, 0x0064009C
    sw      t0, 0x1810(t3)

    ; --- Linha 1897: (162,140) -> (182,142) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00A2
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00B6
    sw      t0, 0x1810(t3)

    ; --- Linha 1898: (162,141) -> (182,144) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00A2
    sw      t0, 0x1810(t3)
    li      t0, 0x009000B6
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1899: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009000A1              ; V0 (161,144)
    sw      t0, 0x1810(t3)
    li      t0, 0x009300B5              ; V1 (181,147)
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00B6              ; V2 (182,124)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1900: (161,149) -> (181,151) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009500A1
    sw      t0, 0x1810(t3)
    li      t0, 0x009700B5
    sw      t0, 0x1810(t3)

    ; --- Linha 1901: (161,150) -> (181,153) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009600A1
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B5
    sw      t0, 0x1810(t3)

    ; --- Linha 1902: (160,152) -> (180,154) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009800A0
    sw      t0, 0x1810(t3)
    li      t0, 0x009A00B4
    sw      t0, 0x1810(t3)

    ; --- Linha 1903: (160,153) -> (180,156) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009900A0
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B4
    sw      t0, 0x1810(t3)

    ; --- Linha 1904: (165,155) -> (155,157) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x009D009B
    sw      t0, 0x1810(t3)

    ; --- Linha 1905: (165,154) -> (155,156) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009A00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x009C009B
    sw      t0, 0x1810(t3)

    ; --- Linha 1906: (164,152) -> (155,154) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009800A4
    sw      t0, 0x1810(t3)
    li      t0, 0x009A009B
    sw      t0, 0x1810(t3)

    ; --- Linha 1907: (164,151) -> (154,153) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009700A4
    sw      t0, 0x1810(t3)
    li      t0, 0x0099009A
    sw      t0, 0x1810(t3)

    ; --- Linha 1908: (164,149) -> (154,151) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009500A4
    sw      t0, 0x1810(t3)
    li      t0, 0x0097009A
    sw      t0, 0x1810(t3)

    ; --- Linha 1909: (163,146) -> (154,148) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009200A3
    sw      t0, 0x1810(t3)
    li      t0, 0x0094009A
    sw      t0, 0x1810(t3)

    ; --- Linha 1910: (163,145) -> (153,147) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009100A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00930099
    sw      t0, 0x1810(t3)

    ; --- Linha 1911: (162,142) -> (153,144) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00A2
    sw      t0, 0x1810(t3)
    li      t0, 0x00900099
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1912: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100B7              ; V0 (183,193)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200A0              ; V1 (160,194)
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB0088              ; V2 (136,219)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1913: (183,191) -> (160,193) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100A0
    sw      t0, 0x1810(t3)

    ; --- Linha 1914: (183,188) -> (160,190) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00A0
    sw      t0, 0x1810(t3)

    ; --- Linha 1915: (183,187) -> (160,188) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00A0
    sw      t0, 0x1810(t3)

    ; --- Linha 1916: (182,181) -> (159,182) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500B6
    sw      t0, 0x1810(t3)
    li      t0, 0x00B6009F
    sw      t0, 0x1810(t3)

    ; --- Linha 1917: (182,179) -> (159,181) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B300B6
    sw      t0, 0x1810(t3)
    li      t0, 0x00B5009F
    sw      t0, 0x1810(t3)

    ; --- Linha 1918: (159,194) -> (135,218) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C2009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA0087
    sw      t0, 0x1810(t3)

    ; --- Linha 1919: (157,192) -> (133,216) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C0009D
    sw      t0, 0x1810(t3)
    li      t0, 0x00D80085
    sw      t0, 0x1810(t3)

    ; --- Linha 1920: (156,191) -> (132,215) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00D70084
    sw      t0, 0x1810(t3)

    ; --- Linha 1921: (154,189) -> (131,213) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD009A
    sw      t0, 0x1810(t3)
    li      t0, 0x00D50083
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1922: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC0099              ; V0 (153,188)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D40082              ; V1 (130,212)
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0076              ; V2 (118,174)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1923: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB0098              ; V0 (152,187)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D30081              ; V1 (129,211)
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0075              ; V2 (117,174)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1924: (151,186) -> (128,210) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA0097
    sw      t0, 0x1810(t3)
    li      t0, 0x00D20080
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1925: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B90096              ; V0 (150,185)
    sw      t0, 0x1810(t3)
    li      t0, 0x00D1007F              ; V1 (127,209)
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA007C              ; V2 (124,186)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1926: (162,188) -> (141,218) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00A2
    sw      t0, 0x1810(t3)
    li      t0, 0x00DA008D
    sw      t0, 0x1810(t3)

    ; --- Linha 1927: (161,187) -> (140,217) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00D9008C
    sw      t0, 0x1810(t3)

    ; --- Linha 1928: (158,185) -> (138,215) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B9009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00D7008A
    sw      t0, 0x1810(t3)

    ; --- Linha 1929: (157,184) -> (136,214) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B8009D
    sw      t0, 0x1810(t3)
    li      t0, 0x00D60088
    sw      t0, 0x1810(t3)

    ; --- Linha 1930: (156,184) -> (135,214) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B8009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00D60087
    sw      t0, 0x1810(t3)

    ; --- Linha 1931: (154,183) -> (134,213) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B7009A
    sw      t0, 0x1810(t3)
    li      t0, 0x00D50086
    sw      t0, 0x1810(t3)

    ; --- Linha 1932: (173,191) -> (118,224) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x00E00076
    sw      t0, 0x1810(t3)

    ; --- Linha 1933: (172,190) -> (117,223) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00AC
    sw      t0, 0x1810(t3)
    li      t0, 0x00DF0075
    sw      t0, 0x1810(t3)

    ; --- Linha 1934: (171,189) -> (116,221) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00AB
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD0074
    sw      t0, 0x1810(t3)

    ; --- Linha 1935: (170,186) -> (115,219) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00AA
    sw      t0, 0x1810(t3)
    li      t0, 0x00DB0073
    sw      t0, 0x1810(t3)

    ; --- Linha 1936: (169,185) -> (114,217) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B900A9
    sw      t0, 0x1810(t3)
    li      t0, 0x00D90072
    sw      t0, 0x1810(t3)

    ; --- Linha 1937: (168,184) -> (113,216) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800A8
    sw      t0, 0x1810(t3)
    li      t0, 0x00D80071
    sw      t0, 0x1810(t3)

    ; --- Linha 1938: (168,182) -> (113,215) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B600A8
    sw      t0, 0x1810(t3)
    li      t0, 0x00D70071
    sw      t0, 0x1810(t3)

    ; --- Linha 1939: (167,181) -> (112,213) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500A7
    sw      t0, 0x1810(t3)
    li      t0, 0x00D50070
    sw      t0, 0x1810(t3)

    ; --- Linha 1940: (124,172) -> (136,210) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC007C
    sw      t0, 0x1810(t3)
    li      t0, 0x00D20088
    sw      t0, 0x1810(t3)

    ; --- Linha 1941: (122,172) -> (135,210) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC007A
    sw      t0, 0x1810(t3)
    li      t0, 0x00D20087
    sw      t0, 0x1810(t3)

    ; --- Linha 1942: (121,173) -> (134,211) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0079
    sw      t0, 0x1810(t3)
    li      t0, 0x00D30086
    sw      t0, 0x1810(t3)

    ; --- Linha 1943: (120,173) -> (132,211) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0078
    sw      t0, 0x1810(t3)
    li      t0, 0x00D30084
    sw      t0, 0x1810(t3)

    ; --- Linha 1944: (115,175) -> (128,213) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF0073
    sw      t0, 0x1810(t3)
    li      t0, 0x00D50080
    sw      t0, 0x1810(t3)

    ; --- Linha 1945: (114,175) -> (126,213) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF0072
    sw      t0, 0x1810(t3)
    li      t0, 0x00D5007E
    sw      t0, 0x1810(t3)

    ; --- Linha 1946: (113,176) -> (125,214) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B00071
    sw      t0, 0x1810(t3)
    li      t0, 0x00D6007D
    sw      t0, 0x1810(t3)

    ; --- Linha 1947: (111,176) -> (124,214) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B0006F
    sw      t0, 0x1810(t3)
    li      t0, 0x00D6007C
    sw      t0, 0x1810(t3)

    ; --- Linha 1948: (116,126) -> (138,149) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E0074
    sw      t0, 0x1810(t3)
    li      t0, 0x0095008A
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1949: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F0073              ; V0 (115,127)
    sw      t0, 0x1810(t3)
    li      t0, 0x00960089              ; V1 (137,150)
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0075              ; V2 (117,139)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1950: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00800072              ; V0 (114,128)
    sw      t0, 0x1810(t3)
    li      t0, 0x00970088              ; V1 (136,151)
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0074              ; V2 (116,140)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1951: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00810071              ; V0 (113,129)
    sw      t0, 0x1810(t3)
    li      t0, 0x00980087              ; V1 (135,152)
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0074              ; V2 (116,141)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1952: 4 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00820070              ; V0 (112,130)
    sw      t0, 0x1810(t3)
    li      t0, 0x00990086              ; V1 (134,153)
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0073              ; V2 (115,142)
    sw      t0, 0x1810(t3)
    li      t0, 0x00C30070              ; V3 (112,195)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 1953: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0083006F              ; V0 (111,131)
    sw      t0, 0x1810(t3)
    li      t0, 0x009A0084              ; V1 (132,154)
    sw      t0, 0x1810(t3)
    li      t0, 0x00900072              ; V2 (114,144)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 1954: (110,132) -> (131,155) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0084006E
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0083
    sw      t0, 0x1810(t3)

    ; --- Linha 1955: (109,133) -> (130,156) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0085006D
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0082
    sw      t0, 0x1810(t3)

    ; --- Linha 1956: (108,134) -> (129,157) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0086006C
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0081
    sw      t0, 0x1810(t3)

    ; --- Linha 1957: (107,135) -> (128,158) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0087006B
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0080
    sw      t0, 0x1810(t3)

    ; --- Linha 1958: (119,135) -> (138,146) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00870077
    sw      t0, 0x1810(t3)
    li      t0, 0x0092008A
    sw      t0, 0x1810(t3)

    ; --- Linha 1959: (119,136) -> (138,147) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00880077
    sw      t0, 0x1810(t3)
    li      t0, 0x0093008A
    sw      t0, 0x1810(t3)

    ; --- Linha 1960: (118,137) -> (137,148) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00890076
    sw      t0, 0x1810(t3)
    li      t0, 0x00940089
    sw      t0, 0x1810(t3)

    ; --- Linha 1961: (113,145) -> (132,156) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00910071
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0084
    sw      t0, 0x1810(t3)

    ; --- Linha 1962: (113,146) -> (132,157) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00920071
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0084
    sw      t0, 0x1810(t3)

    ; --- Linha 1963: (128,144) -> (126,196) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00900080
    sw      t0, 0x1810(t3)
    li      t0, 0x00C4007E
    sw      t0, 0x1810(t3)

    ; --- Linha 1964: (127,144) -> (124,196) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0090007F
    sw      t0, 0x1810(t3)
    li      t0, 0x00C4007C
    sw      t0, 0x1810(t3)

    ; --- Linha 1965: (125,144) -> (123,196) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0090007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00C4007B
    sw      t0, 0x1810(t3)

    ; --- Linha 1966: (124,144) -> (121,196) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0090007C
    sw      t0, 0x1810(t3)
    li      t0, 0x00C40079
    sw      t0, 0x1810(t3)

    ; --- Linha 1967: (122,144) -> (120,196) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0090007A
    sw      t0, 0x1810(t3)
    li      t0, 0x00C40078
    sw      t0, 0x1810(t3)

    ; --- Linha 1968: (119,143) -> (117,195) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F0077
    sw      t0, 0x1810(t3)
    li      t0, 0x00C30075
    sw      t0, 0x1810(t3)

    ; --- Linha 1969: (127,147) -> (124,185) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0093007F
    sw      t0, 0x1810(t3)
    li      t0, 0x00B9007C
    sw      t0, 0x1810(t3)

    ; --- Linha 1970: (125,147) -> (123,185) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0093007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00B9007B
    sw      t0, 0x1810(t3)

    ; --- Linha 1971: (124,147) -> (121,185) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0093007C
    sw      t0, 0x1810(t3)
    li      t0, 0x00B90079
    sw      t0, 0x1810(t3)

    ; --- Linha 1972: (122,147) -> (120,185) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0093007A
    sw      t0, 0x1810(t3)
    li      t0, 0x00B90078
    sw      t0, 0x1810(t3)

    ; --- Linha 1973: (121,147) -> (118,185) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00930079
    sw      t0, 0x1810(t3)
    li      t0, 0x00B90076
    sw      t0, 0x1810(t3)

    ; --- Linha 1974: (119,147) -> (117,184) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00930077
    sw      t0, 0x1810(t3)
    li      t0, 0x00B80075
    sw      t0, 0x1810(t3)

    ; --- Linha 1975: (118,147) -> (115,184) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00930076
    sw      t0, 0x1810(t3)
    li      t0, 0x00B80073
    sw      t0, 0x1810(t3)

    ; --- Linha 1976: (116,147) -> (114,184) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00930074
    sw      t0, 0x1810(t3)
    li      t0, 0x00B80072
    sw      t0, 0x1810(t3)

    ; --- Linha 1977: (115,147) -> (112,184) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00930073
    sw      t0, 0x1810(t3)
    li      t0, 0x00B80070
    sw      t0, 0x1810(t3)

    ; --- Linha 1978: (113,147) -> (111,184) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00930071
    sw      t0, 0x1810(t3)
    li      t0, 0x00B8006F
    sw      t0, 0x1810(t3)

    ; --- Linha 1979: (131,148) -> (132,188) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00940083
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC0084
    sw      t0, 0x1810(t3)

    ; --- Linha 1980: (129,148) -> (130,188) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00940081
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC0082
    sw      t0, 0x1810(t3)

    ; --- Linha 1981: (128,148) -> (129,188) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00940080
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC0081
    sw      t0, 0x1810(t3)

    ; --- Linha 1982: (126,148) -> (127,188) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0094007E
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC007F
    sw      t0, 0x1810(t3)

    ; --- Linha 1983: (125,148) -> (126,188) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0094007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC007E
    sw      t0, 0x1810(t3)

    ; --- Linha 1984: (123,149) -> (124,189) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0095007B
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD007C
    sw      t0, 0x1810(t3)

    ; --- Linha 1985: (122,149) -> (123,189) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0095007A
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD007B
    sw      t0, 0x1810(t3)

    ; --- Linha 1986: (120,149) -> (121,189) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00950078
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD0079
    sw      t0, 0x1810(t3)

    ; --- Linha 1987: (119,149) -> (120,189) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00950077
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD0078
    sw      t0, 0x1810(t3)

    ; --- Linha 1988: (117,149) -> (118,189) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00950075
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD0076
    sw      t0, 0x1810(t3)

    ; --- Linha 1989: (130,186) -> (133,208) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA0082
    sw      t0, 0x1810(t3)
    li      t0, 0x00D00085
    sw      t0, 0x1810(t3)

    ; --- Linha 1990: (129,186) -> (131,208) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA0081
    sw      t0, 0x1810(t3)
    li      t0, 0x00D00083
    sw      t0, 0x1810(t3)

    ; --- Linha 1991: (127,186) -> (130,209) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA007F
    sw      t0, 0x1810(t3)
    li      t0, 0x00D10082
    sw      t0, 0x1810(t3)

    ; --- Linha 1992: (126,186) -> (128,209) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA007E
    sw      t0, 0x1810(t3)
    li      t0, 0x00D10080
    sw      t0, 0x1810(t3)

    ; --- Linha 1993: (123,187) -> (125,209) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB007B
    sw      t0, 0x1810(t3)
    li      t0, 0x00D1007D
    sw      t0, 0x1810(t3)

    ; --- Linha 1994: (121,187) -> (124,209) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB0079
    sw      t0, 0x1810(t3)
    li      t0, 0x00D1007C
    sw      t0, 0x1810(t3)

    ; --- Linha 1995: (120,187) -> (122,209) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB0078
    sw      t0, 0x1810(t3)
    li      t0, 0x00D1007A
    sw      t0, 0x1810(t3)

    ; --- Linha 1996: (118,187) -> (121,210) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB0076
    sw      t0, 0x1810(t3)
    li      t0, 0x00D20079
    sw      t0, 0x1810(t3)

    ; --- Linha 1997: (117,187) -> (119,210) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB0075
    sw      t0, 0x1810(t3)
    li      t0, 0x00D20077
    sw      t0, 0x1810(t3)

    ; --- Linha 1998: (165,177) -> (180,178) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B100A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00B200B4
    sw      t0, 0x1810(t3)

    ; --- Linha 1999: (165,178) -> (180,180) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B200A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400B4
    sw      t0, 0x1810(t3)

    ; --- Linha 2000: (165,180) -> (180,181) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500B4
    sw      t0, 0x1810(t3)

    ; --- Linha 2001: (165,181) -> (180,183) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700B4
    sw      t0, 0x1810(t3)

    ; --- Linha 2002: (164,183) -> (179,184) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700A4
    sw      t0, 0x1810(t3)
    li      t0, 0x00B800B3
    sw      t0, 0x1810(t3)

    ; --- Linha 2003: (164,186) -> (179,187) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00A4
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00B3
    sw      t0, 0x1810(t3)

    ; --- Linha 2004: (164,189) -> (179,190) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00A4
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00B3
    sw      t0, 0x1810(t3)

    ; --- Linha 2005: (201,144) -> (215,145) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C9
    sw      t0, 0x1810(t3)
    li      t0, 0x009100D7
    sw      t0, 0x1810(t3)

    ; --- Linha 2006: (201,150) -> (215,151) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009600C9
    sw      t0, 0x1810(t3)
    li      t0, 0x009700D7
    sw      t0, 0x1810(t3)

    ; --- Linha 2007: (200,151) -> (214,152) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C8
    sw      t0, 0x1810(t3)
    li      t0, 0x009800D6
    sw      t0, 0x1810(t3)

    ; --- Linha 2008: (200,153) -> (214,154) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009900C8
    sw      t0, 0x1810(t3)
    li      t0, 0x009A00D6
    sw      t0, 0x1810(t3)

    ; --- Linha 2009: (200,154) -> (214,155) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009A00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00D6
    sw      t0, 0x1810(t3)

    ; --- Linha 2010: (200,156) -> (214,157) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00D6
    sw      t0, 0x1810(t3)

    ; --- Linha 2011: (200,157) -> (214,158) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x009E00D6
    sw      t0, 0x1810(t3)

    ; --- Linha 2012: (107,130) -> (108,43) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0082006B
    sw      t0, 0x1810(t3)
    li      t0, 0x002B006C
    sw      t0, 0x1810(t3)

    ; --- Linha 2013: (110,130) -> (111,43) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0082006E
    sw      t0, 0x1810(t3)
    li      t0, 0x002B006F
    sw      t0, 0x1810(t3)

    ; --- Linha 2014: (112,130) -> (113,43) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00820070
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0071
    sw      t0, 0x1810(t3)

    ; --- Linha 2015: (113,130) -> (114,43) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00820071
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0072
    sw      t0, 0x1810(t3)

    ; --- Linha 2016: (115,130) -> (116,43) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00820073
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0074
    sw      t0, 0x1810(t3)

    ; --- Linha 2017: (116,130) -> (117,43) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00820074
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0075
    sw      t0, 0x1810(t3)

    ; --- Linha 2018: (118,130) -> (119,43) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00820076
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0077
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2019: 3 v�rtices ---
    li      t0, 0x48000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00820077              ; V0 (119,130)
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0078              ; V1 (120,43)
    sw      t0, 0x1810(t3)
    li      t0, 0x0014007D              ; V2 (125,20)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 2020: (121,130) -> (122,43) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00820079
    sw      t0, 0x1810(t3)
    li      t0, 0x002B007A
    sw      t0, 0x1810(t3)

    ; --- Linha 2021: (108,40) -> (111,18) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0028006C
    sw      t0, 0x1810(t3)
    li      t0, 0x0012006F
    sw      t0, 0x1810(t3)

    ; --- Linha 2022: (109,40) -> (113,18) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0028006D
    sw      t0, 0x1810(t3)
    li      t0, 0x00120071
    sw      t0, 0x1810(t3)

    ; --- Linha 2023: (111,40) -> (114,18) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x0028006F
    sw      t0, 0x1810(t3)
    li      t0, 0x00120072
    sw      t0, 0x1810(t3)

    ; --- Linha 2024: (112,41) -> (116,19) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00290070
    sw      t0, 0x1810(t3)
    li      t0, 0x00130074
    sw      t0, 0x1810(t3)

    ; --- Linha 2025: (114,41) -> (117,19) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00290072
    sw      t0, 0x1810(t3)
    li      t0, 0x00130075
    sw      t0, 0x1810(t3)

    ; --- Linha 2026: (115,41) -> (119,19) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00290073
    sw      t0, 0x1810(t3)
    li      t0, 0x00130077
    sw      t0, 0x1810(t3)

    ; --- Linha 2027: (117,41) -> (120,19) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00290075
    sw      t0, 0x1810(t3)
    li      t0, 0x00130078
    sw      t0, 0x1810(t3)

    ; --- Linha 2028: (118,42) -> (122,20) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0076
    sw      t0, 0x1810(t3)
    li      t0, 0x0014007A
    sw      t0, 0x1810(t3)

    ; --- Linha 2029: (120,42) -> (123,20) ---
    li      t0, 0x40000000
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0078
    sw      t0, 0x1810(t3)
    li      t0, 0x0014007B
    sw      t0, 0x1810(t3)

    ; --- Linha 2030: (130,70) -> (169,72) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00460082
    sw      t0, 0x1810(t3)
    li      t0, 0x004800A9
    sw      t0, 0x1810(t3)

    ; --- Linha 2031: (130,71) -> (169,74) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00470082
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00A9
    sw      t0, 0x1810(t3)

    ; --- Linha 2032: (130,73) -> (169,75) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00490082
    sw      t0, 0x1810(t3)
    li      t0, 0x004B00A9
    sw      t0, 0x1810(t3)

    ; --- Linha 2033: (130,74) -> (169,77) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0082
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00A9
    sw      t0, 0x1810(t3)

    ; --- Linha 2034: (130,80) -> (168,83) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00500082
    sw      t0, 0x1810(t3)
    li      t0, 0x005300A8
    sw      t0, 0x1810(t3)

    ; --- Linha 2035: (130,82) -> (168,84) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00520082
    sw      t0, 0x1810(t3)
    li      t0, 0x005400A8
    sw      t0, 0x1810(t3)

    ; --- Linha 2036: (130,83) -> (168,86) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00530082
    sw      t0, 0x1810(t3)
    li      t0, 0x005600A8
    sw      t0, 0x1810(t3)

    ; --- Linha 2037: (135,74) -> (178,81) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0087
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B2
    sw      t0, 0x1810(t3)

    ; --- Linha 2038: (135,76) -> (178,82) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0087
    sw      t0, 0x1810(t3)
    li      t0, 0x005200B2
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2039: 3 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0086              ; V0 (134,77)
    sw      t0, 0x1810(t3)
    li      t0, 0x005400B1              ; V1 (177,84)
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00B5              ; V2 (181,127)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 2040: (134,79) -> (177,85) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0086
    sw      t0, 0x1810(t3)
    li      t0, 0x005500B1
    sw      t0, 0x1810(t3)

    ; --- Linha 2041: (134,80) -> (177,87) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00500086
    sw      t0, 0x1810(t3)
    li      t0, 0x005700B1
    sw      t0, 0x1810(t3)

    ; --- Linha 2042: (134,82) -> (177,88) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00520086
    sw      t0, 0x1810(t3)
    li      t0, 0x005800B1
    sw      t0, 0x1810(t3)

    ; --- Linha 2043: (133,83) -> (176,90) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00530085
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00B0
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2044: 3 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x004C00B2              ; V0 (178,76)
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00B5              ; V1 (181,93)
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B5              ; V2 (181,139)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2045: 3 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00AF              ; V0 (175,77)
    sw      t0, 0x1810(t3)
    li      t0, 0x005D00B2              ; V1 (178,93)
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B2              ; V2 (178,139)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2046: 3 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00AE              ; V0 (174,77)
    sw      t0, 0x1810(t3)
    li      t0, 0x005E00B1              ; V1 (177,94)
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B0              ; V2 (176,139)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 2047: (172,77) -> (175,94) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00AC
    sw      t0, 0x1810(t3)
    li      t0, 0x005E00AF
    sw      t0, 0x1810(t3)

    ; --- Linha 2048: (168,78) -> (171,95) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00A8
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00AB
    sw      t0, 0x1810(t3)

    ; --- Linha 2049: (191,82) -> (195,125) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x005200BF
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00C3
    sw      t0, 0x1810(t3)

    ; --- Linha 2050: (188,83) -> (192,126) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x005300BC
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00C0
    sw      t0, 0x1810(t3)

    ; --- Linha 2051: (187,83) -> (190,126) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x005300BB
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00BE
    sw      t0, 0x1810(t3)

    ; --- Linha 2052: (184,83) -> (187,126) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B8
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00BB
    sw      t0, 0x1810(t3)

    ; --- Linha 2053: (182,83) -> (186,126) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B6
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00BA
    sw      t0, 0x1810(t3)

    ; --- Linha 2054: (181,83) -> (184,126) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B5
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00B8
    sw      t0, 0x1810(t3)

    ; --- Linha 2055: (187,94) -> (187,139) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E00BB
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00BB
    sw      t0, 0x1810(t3)

    ; --- Linha 2056: (185,94) -> (185,139) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E00B9
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B9
    sw      t0, 0x1810(t3)

    ; --- Linha 2057: (184,94) -> (184,139) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B8
    sw      t0, 0x1810(t3)

    ; --- Linha 2058: (193,124) -> (192,146) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00C1
    sw      t0, 0x1810(t3)
    li      t0, 0x009200C0
    sw      t0, 0x1810(t3)

    ; --- Linha 2059: (191,124) -> (191,146) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x009200BF
    sw      t0, 0x1810(t3)

    ; --- Linha 2060: (190,124) -> (189,146) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x009200BD
    sw      t0, 0x1810(t3)

    ; --- Linha 2061: (188,124) -> (188,146) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00BC
    sw      t0, 0x1810(t3)
    li      t0, 0x009200BC
    sw      t0, 0x1810(t3)

    ; --- Linha 2062: (187,124) -> (186,146) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00BB
    sw      t0, 0x1810(t3)
    li      t0, 0x009200BA
    sw      t0, 0x1810(t3)

    ; --- Linha 2063: (185,124) -> (185,146) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00B9
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B9
    sw      t0, 0x1810(t3)

    ; --- Linha 2064: (184,124) -> (183,146) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B7
    sw      t0, 0x1810(t3)

    ; --- Linha 2065: (179,124) -> (179,146) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B3
    sw      t0, 0x1810(t3)

    ; --- Linha 2066: (201,82) -> (269,77) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C9
    sw      t0, 0x1810(t3)
    li      t0, 0x004D010D
    sw      t0, 0x1810(t3)

    ; --- Linha 2067: (201,84) -> (269,79) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C9
    sw      t0, 0x1810(t3)
    li      t0, 0x004F010D
    sw      t0, 0x1810(t3)

    ; --- Linha 2068: (201,85) -> (269,80) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C9
    sw      t0, 0x1810(t3)
    li      t0, 0x0050010D
    sw      t0, 0x1810(t3)

    ; --- Linha 2069: (201,88) -> (269,83) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x005800C9
    sw      t0, 0x1810(t3)
    li      t0, 0x0053010D
    sw      t0, 0x1810(t3)

    ; --- Linha 2070: (165,186) -> (214,188) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00D6
    sw      t0, 0x1810(t3)

    ; --- Linha 2071: (164,193) -> (214,195) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100A4
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300D6
    sw      t0, 0x1810(t3)

    ; --- Linha 2072: (164,195) -> (214,197) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300A4
    sw      t0, 0x1810(t3)
    li      t0, 0x00C500D6
    sw      t0, 0x1810(t3)

    ; --- Linha 2073: (164,196) -> (214,198) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400A4
    sw      t0, 0x1810(t3)
    li      t0, 0x00C600D6
    sw      t0, 0x1810(t3)

    ; --- Linha 2074: (164,198) -> (214,200) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C600A4
    sw      t0, 0x1810(t3)
    li      t0, 0x00C800D6
    sw      t0, 0x1810(t3)

    ; --- Linha 2075: (164,199) -> (214,201) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C700A4
    sw      t0, 0x1810(t3)
    li      t0, 0x00C900D6
    sw      t0, 0x1810(t3)

    ; --- Linha 2076: (172,200) -> (155,211) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C800AC
    sw      t0, 0x1810(t3)
    li      t0, 0x00D3009B
    sw      t0, 0x1810(t3)

    ; --- Linha 2077: (171,198) -> (154,210) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C600AB
    sw      t0, 0x1810(t3)
    li      t0, 0x00D2009A
    sw      t0, 0x1810(t3)

    ; --- Linha 2078: (170,196) -> (152,207) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400AA
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF0098
    sw      t0, 0x1810(t3)

    ; --- Linha 2079: (169,195) -> (151,206) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300A9
    sw      t0, 0x1810(t3)
    li      t0, 0x00CE0097
    sw      t0, 0x1810(t3)

    ; --- Linha 2080: (168,193) -> (151,205) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100A8
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD0097
    sw      t0, 0x1810(t3)

    ; --- Linha 2081: (166,191) -> (149,202) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00CA0095
    sw      t0, 0x1810(t3)

    ; --- Linha 2082: (166,190) -> (148,201) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00C90094
    sw      t0, 0x1810(t3)

    ; --- Linha 2083: (165,188) -> (147,200) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00C80093
    sw      t0, 0x1810(t3)

    ; --- Linha 2084: (201,186) -> (221,192) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000DD
    sw      t0, 0x1810(t3)

    ; --- Linha 2085: (201,187) -> (221,193) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100DD
    sw      t0, 0x1810(t3)

    ; --- Linha 2086: (201,189) -> (220,195) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300DC
    sw      t0, 0x1810(t3)

    ; --- Linha 2087: (200,190) -> (220,196) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400DC
    sw      t0, 0x1810(t3)

    ; --- Linha 2088: (200,192) -> (219,198) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000C8
    sw      t0, 0x1810(t3)
    li      t0, 0x00C600DB
    sw      t0, 0x1810(t3)

    ; --- Linha 2089: (199,193) -> (219,199) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100C7
    sw      t0, 0x1810(t3)
    li      t0, 0x00C700DB
    sw      t0, 0x1810(t3)

    ; --- Linha 2090: (199,195) -> (218,201) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300C7
    sw      t0, 0x1810(t3)
    li      t0, 0x00C900DA
    sw      t0, 0x1810(t3)

    ; --- Linha 2091: (198,198) -> (217,204) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C600C6
    sw      t0, 0x1810(t3)
    li      t0, 0x00CC00D9
    sw      t0, 0x1810(t3)

    ; --- Linha 2092: (198,199) -> (217,205) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00C700C6
    sw      t0, 0x1810(t3)
    li      t0, 0x00CD00D9
    sw      t0, 0x1810(t3)

    ; --- Linha 2093: (128,110) -> (154,110) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006E0080
    sw      t0, 0x1810(t3)
    li      t0, 0x006E009A
    sw      t0, 0x1810(t3)

    ; --- Linha 2094: (128,112) -> (154,111) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00700080
    sw      t0, 0x1810(t3)
    li      t0, 0x006F009A
    sw      t0, 0x1810(t3)

    ; --- Linha 2095: (128,113) -> (154,113) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00710080
    sw      t0, 0x1810(t3)
    li      t0, 0x0071009A
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2096: 4 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00730080              ; V0 (128,115)
    sw      t0, 0x1810(t3)
    li      t0, 0x0072009A              ; V1 (154,114)
    sw      t0, 0x1810(t3)
    li      t0, 0x0076007C              ; V2 (124,118)
    sw      t0, 0x1810(t3)
    li      t0, 0x0076009D              ; V3 (157,118)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2097: 4 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00740080              ; V0 (128,116)
    sw      t0, 0x1810(t3)
    li      t0, 0x0074009A              ; V1 (154,116)
    sw      t0, 0x1810(t3)
    li      t0, 0x0078007C              ; V2 (124,120)
    sw      t0, 0x1810(t3)
    li      t0, 0x0078009D              ; V3 (157,120)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2098: 4 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00760080              ; V0 (128,118)
    sw      t0, 0x1810(t3)
    li      t0, 0x0075009B              ; V1 (155,117)
    sw      t0, 0x1810(t3)
    li      t0, 0x0079007C              ; V2 (124,121)
    sw      t0, 0x1810(t3)
    li      t0, 0x0079009D              ; V3 (157,121)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2099: 4 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00770080              ; V0 (128,119)
    sw      t0, 0x1810(t3)
    li      t0, 0x0077009B              ; V1 (155,119)
    sw      t0, 0x1810(t3)
    li      t0, 0x007B007C              ; V2 (124,123)
    sw      t0, 0x1810(t3)
    li      t0, 0x007B009D              ; V3 (157,123)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2100: 4 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00790080              ; V0 (128,121)
    sw      t0, 0x1810(t3)
    li      t0, 0x0078009B              ; V1 (155,120)
    sw      t0, 0x1810(t3)
    li      t0, 0x007C007C              ; V2 (124,124)
    sw      t0, 0x1810(t3)
    li      t0, 0x007C009D              ; V3 (157,124)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 2101: (128,122) -> (155,122) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0080
    sw      t0, 0x1810(t3)
    li      t0, 0x007A009B
    sw      t0, 0x1810(t3)

    ; --- Linha 2102: (128,124) -> (155,123) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C0080
    sw      t0, 0x1810(t3)
    li      t0, 0x007B009B
    sw      t0, 0x1810(t3)

    ; --- Linha 2103: (123,111) -> (153,107) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F007B
    sw      t0, 0x1810(t3)
    li      t0, 0x006B0099
    sw      t0, 0x1810(t3)

    ; --- Linha 2104: (123,112) -> (153,108) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x0070007B
    sw      t0, 0x1810(t3)
    li      t0, 0x006C0099
    sw      t0, 0x1810(t3)

    ; --- Linha 2105: (123,114) -> (153,110) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x0072007B
    sw      t0, 0x1810(t3)
    li      t0, 0x006E0099
    sw      t0, 0x1810(t3)

    ; --- Linha 2106: (123,115) -> (153,111) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x0073007B
    sw      t0, 0x1810(t3)
    li      t0, 0x006F0099
    sw      t0, 0x1810(t3)

    ; --- Linha 2107: (123,117) -> (153,113) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x0075007B
    sw      t0, 0x1810(t3)
    li      t0, 0x00710099
    sw      t0, 0x1810(t3)

    ; --- Linha 2108: (124,111) -> (157,111) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F007C
    sw      t0, 0x1810(t3)
    li      t0, 0x006F009D
    sw      t0, 0x1810(t3)

    ; --- Linha 2109: (124,112) -> (157,112) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x0070007C
    sw      t0, 0x1810(t3)
    li      t0, 0x0070009D
    sw      t0, 0x1810(t3)

    ; --- Linha 2110: (124,114) -> (157,114) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x0072007C
    sw      t0, 0x1810(t3)
    li      t0, 0x0072009D
    sw      t0, 0x1810(t3)

    ; --- Linha 2111: (124,115) -> (157,115) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x0073007C
    sw      t0, 0x1810(t3)
    li      t0, 0x0073009D
    sw      t0, 0x1810(t3)

    ; --- Linha 2112: (124,117) -> (157,117) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x0075007C
    sw      t0, 0x1810(t3)
    li      t0, 0x0075009D
    sw      t0, 0x1810(t3)

    ; --- Linha 2113: (216,107) -> (248,108) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006B00D8
    sw      t0, 0x1810(t3)
    li      t0, 0x006C00F8
    sw      t0, 0x1810(t3)

    ; --- Linha 2114: (216,109) -> (248,110) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006D00D8
    sw      t0, 0x1810(t3)
    li      t0, 0x006E00F8
    sw      t0, 0x1810(t3)

    ; --- Linha 2115: (216,110) -> (248,111) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006E00D8
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00F8
    sw      t0, 0x1810(t3)

    ; --- Linha 2116: (216,113) -> (248,114) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100D8
    sw      t0, 0x1810(t3)
    li      t0, 0x007200F8
    sw      t0, 0x1810(t3)

    ; --- Linha 2117: (215,115) -> (247,116) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007300D7
    sw      t0, 0x1810(t3)
    li      t0, 0x007400F7
    sw      t0, 0x1810(t3)

    ; --- Linha 2118: (215,116) -> (247,117) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007400D7
    sw      t0, 0x1810(t3)
    li      t0, 0x007500F7
    sw      t0, 0x1810(t3)

    ; --- Linha 2119: (215,119) -> (247,120) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007700D7
    sw      t0, 0x1810(t3)
    li      t0, 0x007800F7
    sw      t0, 0x1810(t3)

    ; --- Linha 2120: (215,121) -> (247,122) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007900D7
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00F7
    sw      t0, 0x1810(t3)

    ; --- Linha 2121: (214,107) -> (250,105) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006B00D6
    sw      t0, 0x1810(t3)
    li      t0, 0x006900FA
    sw      t0, 0x1810(t3)

    ; --- Linha 2122: (214,108) -> (250,107) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006C00D6
    sw      t0, 0x1810(t3)
    li      t0, 0x006B00FA
    sw      t0, 0x1810(t3)

    ; --- Linha 2123: (214,110) -> (250,108) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006E00D6
    sw      t0, 0x1810(t3)
    li      t0, 0x006C00FA
    sw      t0, 0x1810(t3)

    ; --- Linha 2124: (214,111) -> (250,110) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00D6
    sw      t0, 0x1810(t3)
    li      t0, 0x006E00FA
    sw      t0, 0x1810(t3)

    ; --- Linha 2125: (214,113) -> (250,111) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100D6
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00FA
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2126: 3 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007200D6              ; V0 (214,114)
    sw      t0, 0x1810(t3)
    li      t0, 0x007100FB              ; V1 (251,113)
    sw      t0, 0x1810(t3)
    li      t0, 0x008100FE              ; V2 (254,129)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 2127: (214,116) -> (251,114) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007400D6
    sw      t0, 0x1810(t3)
    li      t0, 0x007200FB
    sw      t0, 0x1810(t3)

    ; --- Linha 2128: (214,117) -> (251,116) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007500D6
    sw      t0, 0x1810(t3)
    li      t0, 0x007400FB
    sw      t0, 0x1810(t3)

    ; --- Linha 2129: (214,119) -> (251,117) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007700D6
    sw      t0, 0x1810(t3)
    li      t0, 0x007500FB
    sw      t0, 0x1810(t3)

    ; --- Linha 2130: (214,120) -> (251,119) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007800D6
    sw      t0, 0x1810(t3)
    li      t0, 0x007700FB
    sw      t0, 0x1810(t3)

    ; --- Linha 2131: (226,104) -> (256,104) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006800E2
    sw      t0, 0x1810(t3)
    li      t0, 0x00680100
    sw      t0, 0x1810(t3)

    ; --- Linha 2132: (226,105) -> (256,106) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006900E2
    sw      t0, 0x1810(t3)
    li      t0, 0x006A0100
    sw      t0, 0x1810(t3)

    ; --- Linha 2133: (226,107) -> (256,107) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006B00E2
    sw      t0, 0x1810(t3)
    li      t0, 0x006B0100
    sw      t0, 0x1810(t3)

    ; --- Linha 2134: (226,108) -> (256,109) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006C00E2
    sw      t0, 0x1810(t3)
    li      t0, 0x006D0100
    sw      t0, 0x1810(t3)

    ; --- Linha 2135: (226,110) -> (256,110) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006E00E2
    sw      t0, 0x1810(t3)
    li      t0, 0x006E0100
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2136: 3 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00E1              ; V0 (225,111)
    sw      t0, 0x1810(t3)
    li      t0, 0x007000FF              ; V1 (255,112)
    sw      t0, 0x1810(t3)
    li      t0, 0x00810102              ; V2 (258,129)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 2137: (225,113) -> (255,113) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100E1
    sw      t0, 0x1810(t3)
    li      t0, 0x007100FF
    sw      t0, 0x1810(t3)

    ; --- Linha 2138: (134,125) -> (134,137) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0086
    sw      t0, 0x1810(t3)
    li      t0, 0x00890086
    sw      t0, 0x1810(t3)

    ; --- Linha 2139: (133,125) -> (133,137) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0085
    sw      t0, 0x1810(t3)
    li      t0, 0x00890085
    sw      t0, 0x1810(t3)

    ; --- Linha 2140: (131,125) -> (131,137) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0083
    sw      t0, 0x1810(t3)
    li      t0, 0x00890083
    sw      t0, 0x1810(t3)

    ; --- Linha 2141: (130,125) -> (130,137) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0082
    sw      t0, 0x1810(t3)
    li      t0, 0x00890082
    sw      t0, 0x1810(t3)

    ; --- Linha 2142: (128,125) -> (128,137) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D0080
    sw      t0, 0x1810(t3)
    li      t0, 0x00890080
    sw      t0, 0x1810(t3)

    ; --- Linha 2143: (127,125) -> (127,137) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D007F
    sw      t0, 0x1810(t3)
    li      t0, 0x0089007F
    sw      t0, 0x1810(t3)

    ; --- Linha 2144: (125,125) -> (125,137) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D007D
    sw      t0, 0x1810(t3)
    li      t0, 0x0089007D
    sw      t0, 0x1810(t3)

    ; --- Linha 2145: (124,125) -> (124,137) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D007C
    sw      t0, 0x1810(t3)
    li      t0, 0x0089007C
    sw      t0, 0x1810(t3)

    ; --- Linha 2146: (132,122) -> (130,134) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0084
    sw      t0, 0x1810(t3)
    li      t0, 0x00860082
    sw      t0, 0x1810(t3)

    ; --- Linha 2147: (131,121) -> (129,134) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00790083
    sw      t0, 0x1810(t3)
    li      t0, 0x00860081
    sw      t0, 0x1810(t3)

    ; --- Linha 2148: (129,121) -> (127,134) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00790081
    sw      t0, 0x1810(t3)
    li      t0, 0x0086007F
    sw      t0, 0x1810(t3)

    ; --- Linha 2149: (128,121) -> (126,133) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00790080
    sw      t0, 0x1810(t3)
    li      t0, 0x0085007E
    sw      t0, 0x1810(t3)

    ; --- Linha 2150: (125,120) -> (123,133) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x0078007D
    sw      t0, 0x1810(t3)
    li      t0, 0x0085007B
    sw      t0, 0x1810(t3)

    ; --- Linha 2151: (260,111) -> (263,128) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F0104
    sw      t0, 0x1810(t3)
    li      t0, 0x00800107
    sw      t0, 0x1810(t3)

    ; --- Linha 2152: (258,111) -> (261,128) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F0102
    sw      t0, 0x1810(t3)
    li      t0, 0x00800105
    sw      t0, 0x1810(t3)

    ; --- Linha 2153: (257,111) -> (260,128) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F0101
    sw      t0, 0x1810(t3)
    li      t0, 0x00800104
    sw      t0, 0x1810(t3)

    ; --- Linha 2154: (249,113) -> (252,130) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x007100F9
    sw      t0, 0x1810(t3)
    li      t0, 0x008200FC
    sw      t0, 0x1810(t3)

    ; --- Linha 2155: (161,165) -> (225,162) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200E1
    sw      t0, 0x1810(t3)

    ; --- Linha 2156: (161,166) -> (225,164) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A600A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00A400E1
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2157: 3 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A900A1              ; V0 (161,169)
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700E1              ; V1 (225,167)
    sw      t0, 0x1810(t3)
    li      t0, 0x00A8009B              ; V2 (155,168)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2158: 3 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A2              ; V0 (162,172)
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA00E1              ; V1 (225,170)
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB009B              ; V2 (155,171)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2159: 3 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00A2              ; V0 (162,174)
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00E1              ; V1 (225,171)
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC009C              ; V2 (156,172)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2160: 3 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00A2              ; V0 (162,175)
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00E1              ; V1 (225,173)
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009C              ; V2 (156,173)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2161: 3 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B100A2              ; V0 (162,177)
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00E1              ; V1 (225,174)
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF009C              ; V2 (156,175)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 2162: 3 v�rtices ---
    li      t0, 0x48FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B200A2              ; V0 (162,178)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B000E1              ; V1 (225,176)
    sw      t0, 0x1810(t3)
    li      t0, 0x00B0009C              ; V2 (156,176)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 2163: (161,174) -> (154,177) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00B1009A
    sw      t0, 0x1810(t3)

    ; --- Linha 2164: (160,172) -> (154,175) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A0
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF009A
    sw      t0, 0x1810(t3)

    ; --- Linha 2165: (160,171) -> (153,174) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00A0
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0099
    sw      t0, 0x1810(t3)

    ; --- Linha 2166: (158,168) -> (152,171) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A8009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0098
    sw      t0, 0x1810(t3)

    ; --- Linha 2167: (158,167) -> (151,170) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A7009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0097
    sw      t0, 0x1810(t3)

    ; --- Linha 2168: (157,165) -> (151,168) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A5009D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A80097
    sw      t0, 0x1810(t3)

    ; --- Linha 2169: (156,164) -> (150,167) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A4009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A70096
    sw      t0, 0x1810(t3)

    ; --- Linha 2170: (156,163) -> (149,166) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60095
    sw      t0, 0x1810(t3)

    ; --- Linha 2171: (155,161) -> (149,164) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40095
    sw      t0, 0x1810(t3)

    ; --- Linha 2172: (202,158) -> (234,162) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x009E00CA
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200EA
    sw      t0, 0x1810(t3)

    ; --- Linha 2173: (202,159) -> (234,164) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00CA
    sw      t0, 0x1810(t3)
    li      t0, 0x00A400EA
    sw      t0, 0x1810(t3)

    ; --- Linha 2174: (202,161) -> (234,165) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100CA
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500EA
    sw      t0, 0x1810(t3)

    ; --- Linha 2175: (201,162) -> (233,167) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200C9
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700E9
    sw      t0, 0x1810(t3)

    ; --- Linha 2176: (201,164) -> (233,168) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A400C9
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800E9
    sw      t0, 0x1810(t3)

    ; --- Linha 2177: (201,165) -> (233,170) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500C9
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA00E9
    sw      t0, 0x1810(t3)

    ; --- Linha 2178: (200,168) -> (232,173) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800C8
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00E8
    sw      t0, 0x1810(t3)

    ; --- Linha 2179: (200,170) -> (232,174) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00E8
    sw      t0, 0x1810(t3)

    ; --- Linha 2180: (200,171) -> (232,176) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x00B000E8
    sw      t0, 0x1810(t3)

    ; --- Linha 2181: (191,129) -> (210,130) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x008100BF
    sw      t0, 0x1810(t3)
    li      t0, 0x008200D2
    sw      t0, 0x1810(t3)

    ; --- Linha 2182: (191,130) -> (210,131) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x008200BF
    sw      t0, 0x1810(t3)
    li      t0, 0x008300D2
    sw      t0, 0x1810(t3)

    ; --- Linha 2183: (191,132) -> (210,133) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x008400BF
    sw      t0, 0x1810(t3)
    li      t0, 0x008500D2
    sw      t0, 0x1810(t3)

    ; --- Linha 2184: (191,133) -> (210,134) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x008500BF
    sw      t0, 0x1810(t3)
    li      t0, 0x008600D2
    sw      t0, 0x1810(t3)

    ; --- Linha 2185: (191,135) -> (210,136) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x008700BF
    sw      t0, 0x1810(t3)
    li      t0, 0x008800D2
    sw      t0, 0x1810(t3)

    ; --- Linha 2186: (191,136) -> (209,137) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x008800BF
    sw      t0, 0x1810(t3)
    li      t0, 0x008900D1
    sw      t0, 0x1810(t3)

    ; --- Linha 2187: (191,138) -> (209,139) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00D1
    sw      t0, 0x1810(t3)

    ; --- Linha 2188: (191,139) -> (209,140) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00D1
    sw      t0, 0x1810(t3)

    ; --- Linha 2189: (191,141) -> (209,142) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00D1
    sw      t0, 0x1810(t3)

    ; --- Linha 2190: (191,142) -> (209,143) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00D1
    sw      t0, 0x1810(t3)

    ; --- Linha 2191: (165,47) -> (256,45) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x002F00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x002D0100
    sw      t0, 0x1810(t3)

    ; --- Linha 2192: (165,48) -> (256,46) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x003000A5
    sw      t0, 0x1810(t3)
    li      t0, 0x002E0100
    sw      t0, 0x1810(t3)

    ; --- Linha 2193: (165,50) -> (256,48) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x003200A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00300100
    sw      t0, 0x1810(t3)

    ; --- Linha 2194: (165,51) -> (256,49) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x003300A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00310100
    sw      t0, 0x1810(t3)

    ; --- Linha 2195: (165,53) -> (256,51) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x003500A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00330100
    sw      t0, 0x1810(t3)

    ; --- Linha 2196: (166,54) -> (256,52) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x003600A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00340100
    sw      t0, 0x1810(t3)

    ; --- Linha 2197: (166,56) -> (256,54) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x003800A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00360100
    sw      t0, 0x1810(t3)

    ; --- Linha 2198: (166,57) -> (256,55) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x003900A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00370100
    sw      t0, 0x1810(t3)

    ; --- Linha 2199: (166,59) -> (256,57) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00390100
    sw      t0, 0x1810(t3)

    ; --- Linha 2200: (166,60) -> (256,58) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00A6
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0100
    sw      t0, 0x1810(t3)

    ; --- Linha 2201: (160,28) -> (236,35) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x001C00A0
    sw      t0, 0x1810(t3)
    li      t0, 0x002300EC
    sw      t0, 0x1810(t3)

    ; --- Linha 2202: (159,30) -> (236,37) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x001E009F
    sw      t0, 0x1810(t3)
    li      t0, 0x002500EC
    sw      t0, 0x1810(t3)

    ; --- Linha 2203: (159,31) -> (236,38) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x001F009F
    sw      t0, 0x1810(t3)
    li      t0, 0x002600EC
    sw      t0, 0x1810(t3)

    ; --- Linha 2204: (159,33) -> (236,40) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x0021009F
    sw      t0, 0x1810(t3)
    li      t0, 0x002800EC
    sw      t0, 0x1810(t3)

    ; --- Linha 2205: (159,34) -> (236,41) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x0022009F
    sw      t0, 0x1810(t3)
    li      t0, 0x002900EC
    sw      t0, 0x1810(t3)

    ; --- Linha 2206: (159,36) -> (235,43) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x0024009F
    sw      t0, 0x1810(t3)
    li      t0, 0x002B00EB
    sw      t0, 0x1810(t3)

    ; --- Linha 2207: (159,37) -> (235,44) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x0025009F
    sw      t0, 0x1810(t3)
    li      t0, 0x002C00EB
    sw      t0, 0x1810(t3)

    ; --- Linha 2208: (159,39) -> (235,46) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x0027009F
    sw      t0, 0x1810(t3)
    li      t0, 0x002E00EB
    sw      t0, 0x1810(t3)

    ; --- Linha 2209: (159,40) -> (235,47) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x0028009F
    sw      t0, 0x1810(t3)
    li      t0, 0x002F00EB
    sw      t0, 0x1810(t3)

    ; --- Linha 2210: (158,42) -> (235,49) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x002A009E
    sw      t0, 0x1810(t3)
    li      t0, 0x003100EB
    sw      t0, 0x1810(t3)

    ; --- Linha 2211: (145,38) -> (185,40) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00260091
    sw      t0, 0x1810(t3)
    li      t0, 0x002800B9
    sw      t0, 0x1810(t3)

    ; --- Linha 2212: (145,40) -> (185,41) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00280091
    sw      t0, 0x1810(t3)
    li      t0, 0x002900B9
    sw      t0, 0x1810(t3)

    ; --- Linha 2213: (145,41) -> (185,43) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00290091
    sw      t0, 0x1810(t3)
    li      t0, 0x002B00B9
    sw      t0, 0x1810(t3)

    ; --- Linha 2214: (145,43) -> (185,44) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0091
    sw      t0, 0x1810(t3)
    li      t0, 0x002C00B9
    sw      t0, 0x1810(t3)

    ; --- Linha 2215: (145,44) -> (185,46) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x002C0091
    sw      t0, 0x1810(t3)
    li      t0, 0x002E00B9
    sw      t0, 0x1810(t3)

    ; --- Linha 2216: (145,46) -> (184,47) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x002E0091
    sw      t0, 0x1810(t3)
    li      t0, 0x002F00B8
    sw      t0, 0x1810(t3)

    ; --- Linha 2217: (145,47) -> (184,49) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x002F0091
    sw      t0, 0x1810(t3)
    li      t0, 0x003100B8
    sw      t0, 0x1810(t3)

    ; --- Linha 2218: (145,49) -> (184,50) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00310091
    sw      t0, 0x1810(t3)
    li      t0, 0x003200B8
    sw      t0, 0x1810(t3)

    ; --- Linha 2219: (145,50) -> (184,52) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00320091
    sw      t0, 0x1810(t3)
    li      t0, 0x003400B8
    sw      t0, 0x1810(t3)

    ; --- Linha 2220: (145,52) -> (184,53) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00340091
    sw      t0, 0x1810(t3)
    li      t0, 0x003500B8
    sw      t0, 0x1810(t3)

    ; --- Linha 2221: (153,48) -> (203,47) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00300099
    sw      t0, 0x1810(t3)
    li      t0, 0x002F00CB
    sw      t0, 0x1810(t3)

    ; --- Linha 2222: (153,49) -> (203,49) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00310099
    sw      t0, 0x1810(t3)
    li      t0, 0x003100CB
    sw      t0, 0x1810(t3)

    ; --- Linha 2223: (153,51) -> (203,50) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00330099
    sw      t0, 0x1810(t3)
    li      t0, 0x003200CB
    sw      t0, 0x1810(t3)

    ; --- Linha 2224: (153,52) -> (203,52) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00340099
    sw      t0, 0x1810(t3)
    li      t0, 0x003400CB
    sw      t0, 0x1810(t3)

    ; --- Linha 2225: (153,54) -> (203,53) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00360099
    sw      t0, 0x1810(t3)
    li      t0, 0x003500CB
    sw      t0, 0x1810(t3)

    ; --- Linha 2226: (153,55) -> (204,55) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00370099
    sw      t0, 0x1810(t3)
    li      t0, 0x003700CC
    sw      t0, 0x1810(t3)

    ; --- Linha 2227: (153,57) -> (204,56) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x00390099
    sw      t0, 0x1810(t3)
    li      t0, 0x003800CC
    sw      t0, 0x1810(t3)

    ; --- Linha 2228: (153,58) -> (204,58) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0099
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00CC
    sw      t0, 0x1810(t3)

    ; --- Linha 2229: (153,60) -> (204,59) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0099
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00CC
    sw      t0, 0x1810(t3)

    ; --- Linha 2230: (153,61) -> (204,61) ---
    li      t0, 0x40FF8000
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0099
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00CC
    sw      t0, 0x1810(t3)

    ; --- Linha 2231: (189,86) -> (190,141) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005600BD
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00BE
    sw      t0, 0x1810(t3)

    ; --- Linha 2232: (187,86) -> (188,141) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005600BB
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00BC
    sw      t0, 0x1810(t3)

    ; --- Linha 2233: (186,86) -> (187,141) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005600BA
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00BB
    sw      t0, 0x1810(t3)

    ; --- Linha 2234: (185,86) -> (186,141) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005600B9
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00BA
    sw      t0, 0x1810(t3)

    ; --- Linha 2235: (183,86) -> (184,141) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005600B7
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B8
    sw      t0, 0x1810(t3)

    ; --- Linha 2236: (182,86) -> (183,141) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005600B6
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B7
    sw      t0, 0x1810(t3)

    ; --- Linha 2237: (180,86) -> (181,141) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005600B4
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B5
    sw      t0, 0x1810(t3)

    ; --- Linha 2238: (133,76) -> (171,77) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0085
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00AB
    sw      t0, 0x1810(t3)

    ; --- Linha 2239: (132,81) -> (170,82) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00510084
    sw      t0, 0x1810(t3)
    li      t0, 0x005200AA
    sw      t0, 0x1810(t3)

    ; --- Linha 2240: (132,83) -> (170,84) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00530084
    sw      t0, 0x1810(t3)
    li      t0, 0x005400AA
    sw      t0, 0x1810(t3)

    ; --- Linha 2241: (132,84) -> (170,85) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00540084
    sw      t0, 0x1810(t3)
    li      t0, 0x005500AA
    sw      t0, 0x1810(t3)

    ; --- Linha 2242: (163,132) -> (170,132) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008400A3
    sw      t0, 0x1810(t3)
    li      t0, 0x008400AA
    sw      t0, 0x1810(t3)

    ; --- Linha 2243: (163,134) -> (170,134) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A3
    sw      t0, 0x1810(t3)
    li      t0, 0x008600AA
    sw      t0, 0x1810(t3)

    ; --- Linha 2244: (163,140) -> (170,140) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00A3
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00AA
    sw      t0, 0x1810(t3)

    ; --- Linha 2245: (163,141) -> (170,141) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00A3
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00AA
    sw      t0, 0x1810(t3)

    ; --- Linha 2246: (170,189) -> (184,190) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00AA
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00B8
    sw      t0, 0x1810(t3)

    ; --- Linha 2247: (170,190) -> (184,191) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE00AA
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00B8
    sw      t0, 0x1810(t3)

    ; --- Linha 2248: (170,192) -> (184,193) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000AA
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100B8
    sw      t0, 0x1810(t3)

    ; --- Linha 2249: (170,196) -> (183,197) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00C400AA
    sw      t0, 0x1810(t3)
    li      t0, 0x00C500B7
    sw      t0, 0x1810(t3)

    ; --- Linha 2250: (170,197) -> (183,198) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00C500AA
    sw      t0, 0x1810(t3)
    li      t0, 0x00C600B7
    sw      t0, 0x1810(t3)

    ; --- Linha 2251: (213,83) -> (259,80) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D5
    sw      t0, 0x1810(t3)
    li      t0, 0x00500103
    sw      t0, 0x1810(t3)

    ; --- Linha 2252: (125,112) -> (148,112) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0070007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00700094
    sw      t0, 0x1810(t3)

    ; --- Linha 2253: (125,113) -> (148,114) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0071007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00720094
    sw      t0, 0x1810(t3)

    ; --- Linha 2254: (125,115) -> (148,115) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0073007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00730094
    sw      t0, 0x1810(t3)

    ; --- Linha 2255: (125,116) -> (148,117) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0074007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00750094
    sw      t0, 0x1810(t3)

    ; --- Linha 2256: (125,117) -> (147,118) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0075007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00760093
    sw      t0, 0x1810(t3)

    ; --- Linha 2257: (125,119) -> (147,119) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0077007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00770093
    sw      t0, 0x1810(t3)

    ; --- Linha 2258: (125,120) -> (147,121) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0078007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00790093
    sw      t0, 0x1810(t3)

    ; --- Linha 2259: (131,34) -> (131,51) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00220083
    sw      t0, 0x1810(t3)
    li      t0, 0x00330083
    sw      t0, 0x1810(t3)

    ; --- Linha 2260: (130,34) -> (130,51) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00220082
    sw      t0, 0x1810(t3)
    li      t0, 0x00330082
    sw      t0, 0x1810(t3)

    ; --- Linha 2261: (128,34) -> (128,51) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00220080
    sw      t0, 0x1810(t3)
    li      t0, 0x00330080
    sw      t0, 0x1810(t3)

    ; --- Linha 2262: (127,34) -> (127,51) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0022007F
    sw      t0, 0x1810(t3)
    li      t0, 0x0033007F
    sw      t0, 0x1810(t3)

    ; --- Linha 2263: (125,34) -> (125,51) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0022007D
    sw      t0, 0x1810(t3)
    li      t0, 0x0033007D
    sw      t0, 0x1810(t3)

    ; --- Linha 2264: (124,34) -> (124,51) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0022007C
    sw      t0, 0x1810(t3)
    li      t0, 0x0033007C
    sw      t0, 0x1810(t3)

    ; --- Linha 2265: (122,34) -> (122,51) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0022007A
    sw      t0, 0x1810(t3)
    li      t0, 0x0033007A
    sw      t0, 0x1810(t3)

; ============================================================
; Loop infinito
; ============================================================
InfLoop:
    j       InfLoop
    nop

    .align 2048
ProgramEnd:
    .close