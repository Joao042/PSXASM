.psx
.create "\RelPSX\Vetores.exe", 0x80010000-0x800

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
; Desenhar linhas (método: poly-line otimizado)
; ============================================================

    ; --- Linha 0: (53,76) -> (309,77) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0035
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0135
    sw      t0, 0x1810(t3)

    ; --- Linha 1: (53,78) -> (309,78) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0035
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0135
    sw      t0, 0x1810(t3)

    ; --- Linha 2: (53,79) -> (309,80) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0035
    sw      t0, 0x1810(t3)
    li      t0, 0x00500135
    sw      t0, 0x1810(t3)

    ; --- Linha 3: (53,81) -> (309,81) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00510035
    sw      t0, 0x1810(t3)
    li      t0, 0x00510135
    sw      t0, 0x1810(t3)

    ; --- Linha 4: (53,82) -> (309,83) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00520035
    sw      t0, 0x1810(t3)
    li      t0, 0x00530135
    sw      t0, 0x1810(t3)

    ; --- Linha 5: (52,83) -> (309,84) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00530034
    sw      t0, 0x1810(t3)
    li      t0, 0x00540135
    sw      t0, 0x1810(t3)

    ; --- Linha 6: (52,85) -> (309,85) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00550034
    sw      t0, 0x1810(t3)
    li      t0, 0x00550135
    sw      t0, 0x1810(t3)

    ; --- Poly-line 7: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00560034              ; V0 (52,86)
    sw      t0, 0x1810(t3)
    li      t0, 0x00570135              ; V1 (309,87)
    sw      t0, 0x1810(t3)
    li      t0, 0x0058002F              ; V2 (47,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 8: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00580034              ; V0 (52,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x00580135              ; V1 (309,88)
    sw      t0, 0x1810(t3)
    li      t0, 0x005A002F              ; V2 (47,90)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 9: (47,92) -> (309,91) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005C002F
    sw      t0, 0x1810(t3)
    li      t0, 0x005B0135
    sw      t0, 0x1810(t3)

    ; --- Linha 10: (47,94) -> (309,93) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x005E002F
    sw      t0, 0x1810(t3)
    li      t0, 0x005D0135
    sw      t0, 0x1810(t3)

    ; --- Linha 11: (47,96) -> (310,95) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0060002F
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0136
    sw      t0, 0x1810(t3)

    ; --- Linha 12: (47,97) -> (310,97) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0061002F
    sw      t0, 0x1810(t3)
    li      t0, 0x00610136
    sw      t0, 0x1810(t3)

    ; --- Linha 13: (47,99) -> (310,99) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0063002F
    sw      t0, 0x1810(t3)
    li      t0, 0x00630136
    sw      t0, 0x1810(t3)

    ; --- Poly-line 14: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0065002F              ; V0 (47,101)
    sw      t0, 0x1810(t3)
    li      t0, 0x00650136              ; V1 (310,101)
    sw      t0, 0x1810(t3)
    li      t0, 0x0064002D              ; V2 (45,100)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 15: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0067002F              ; V0 (47,103)
    sw      t0, 0x1810(t3)
    li      t0, 0x00670136              ; V1 (310,103)
    sw      t0, 0x1810(t3)
    li      t0, 0x0066002D              ; V2 (45,102)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 16: (45,105) -> (310,105) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0069002D
    sw      t0, 0x1810(t3)
    li      t0, 0x00690136
    sw      t0, 0x1810(t3)

    ; --- Linha 17: (45,107) -> (310,108) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006B002D
    sw      t0, 0x1810(t3)
    li      t0, 0x006C0136
    sw      t0, 0x1810(t3)

    ; --- Linha 18: (45,110) -> (310,110) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x006E002D
    sw      t0, 0x1810(t3)
    li      t0, 0x006E0136
    sw      t0, 0x1810(t3)

    ; --- Linha 19: (44,112) -> (309,112) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0070002C
    sw      t0, 0x1810(t3)
    li      t0, 0x00700135
    sw      t0, 0x1810(t3)

    ; --- Linha 20: (44,114) -> (309,115) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0072002C
    sw      t0, 0x1810(t3)
    li      t0, 0x00730135
    sw      t0, 0x1810(t3)

    ; --- Linha 21: (44,117) -> (309,117) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0075002C
    sw      t0, 0x1810(t3)
    li      t0, 0x00750135
    sw      t0, 0x1810(t3)

    ; --- Linha 22: (44,119) -> (309,120) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0077002C
    sw      t0, 0x1810(t3)
    li      t0, 0x00780135
    sw      t0, 0x1810(t3)

    ; --- Linha 23: (42,117) -> (311,117) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0075002A
    sw      t0, 0x1810(t3)
    li      t0, 0x00750137
    sw      t0, 0x1810(t3)

    ; --- Linha 24: (42,120) -> (311,120) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0078002A
    sw      t0, 0x1810(t3)
    li      t0, 0x00780137
    sw      t0, 0x1810(t3)

    ; --- Linha 25: (42,123) -> (311,123) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007B002A
    sw      t0, 0x1810(t3)
    li      t0, 0x007B0137
    sw      t0, 0x1810(t3)

    ; --- Linha 26: (42,126) -> (311,126) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x007E002A
    sw      t0, 0x1810(t3)
    li      t0, 0x007E0137
    sw      t0, 0x1810(t3)

    ; --- Linha 27: (42,129) -> (311,129) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0081002A
    sw      t0, 0x1810(t3)
    li      t0, 0x00810137
    sw      t0, 0x1810(t3)

    ; --- Linha 28: (41,131) -> (311,132) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00830029
    sw      t0, 0x1810(t3)
    li      t0, 0x00840137
    sw      t0, 0x1810(t3)

    ; --- Linha 29: (41,134) -> (311,135) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00860029
    sw      t0, 0x1810(t3)
    li      t0, 0x00870137
    sw      t0, 0x1810(t3)

    ; --- Linha 30: (41,137) -> (311,138) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00890029
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0137
    sw      t0, 0x1810(t3)

    ; --- Linha 31: (41,140) -> (311,141) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0029
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0137
    sw      t0, 0x1810(t3)

    ; --- Linha 32: (35,142) -> (312,141) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0023
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0138
    sw      t0, 0x1810(t3)

    ; --- Linha 33: (35,145) -> (312,145) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00910023
    sw      t0, 0x1810(t3)
    li      t0, 0x00910138
    sw      t0, 0x1810(t3)

    ; --- Linha 34: (35,149) -> (312,148) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00950023
    sw      t0, 0x1810(t3)
    li      t0, 0x00940138
    sw      t0, 0x1810(t3)

    ; --- Linha 35: (35,152) -> (312,152) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00980023
    sw      t0, 0x1810(t3)
    li      t0, 0x00980138
    sw      t0, 0x1810(t3)

    ; --- Poly-line 36: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0024              ; V0 (36,156)
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0139              ; V1 (313,155)
    sw      t0, 0x1810(t3)
    li      t0, 0x007100D8              ; V2 (216,113)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 37: (36,159) -> (313,158) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0024
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0139
    sw      t0, 0x1810(t3)

    ; --- Linha 38: (36,162) -> (313,162) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20024
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20139
    sw      t0, 0x1810(t3)

    ; --- Linha 39: (36,166) -> (313,165) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60024
    sw      t0, 0x1810(t3)
    li      t0, 0x00A50139
    sw      t0, 0x1810(t3)

    ; --- Linha 40: (36,169) -> (313,169) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90024
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90139
    sw      t0, 0x1810(t3)

    ; --- Linha 41: (32,167) -> (315,168) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A70020
    sw      t0, 0x1810(t3)
    li      t0, 0x00A8013B
    sw      t0, 0x1810(t3)

    ; --- Linha 42: (32,171) -> (315,172) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0020
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC013B
    sw      t0, 0x1810(t3)

    ; --- Linha 43: (32,175) -> (315,176) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF0020
    sw      t0, 0x1810(t3)
    li      t0, 0x00B0013B
    sw      t0, 0x1810(t3)

    ; --- Linha 44: (32,179) -> (315,180) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B30020
    sw      t0, 0x1810(t3)
    li      t0, 0x00B4013B
    sw      t0, 0x1810(t3)

    ; --- Linha 45: (32,183) -> (315,184) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B70020
    sw      t0, 0x1810(t3)
    li      t0, 0x00B8013B
    sw      t0, 0x1810(t3)

    ; --- Linha 46: (32,187) -> (315,188) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB0020
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC013B
    sw      t0, 0x1810(t3)

    ; --- Linha 47: (32,191) -> (315,192) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF0020
    sw      t0, 0x1810(t3)
    li      t0, 0x00C0013B
    sw      t0, 0x1810(t3)

    ; --- Linha 48: (32,195) -> (315,196) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00C30020
    sw      t0, 0x1810(t3)
    li      t0, 0x00C4013B
    sw      t0, 0x1810(t3)

    ; --- Linha 49: (32,199) -> (315,200) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00C70020
    sw      t0, 0x1810(t3)
    li      t0, 0x00C8013B
    sw      t0, 0x1810(t3)

    ; --- Linha 50: (32,194) -> (316,198) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00C20020
    sw      t0, 0x1810(t3)
    li      t0, 0x00C6013C
    sw      t0, 0x1810(t3)

    ; --- Linha 51: (32,199) -> (316,203) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00C70020
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB013C
    sw      t0, 0x1810(t3)

    ; --- Linha 52: (32,203) -> (316,207) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00CB0020
    sw      t0, 0x1810(t3)
    li      t0, 0x00CF013C
    sw      t0, 0x1810(t3)

    ; --- Linha 53: (32,208) -> (316,212) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00D00020
    sw      t0, 0x1810(t3)
    li      t0, 0x00D4013C
    sw      t0, 0x1810(t3)

    ; --- Linha 54: (32,212) -> (316,216) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00D40020
    sw      t0, 0x1810(t3)
    li      t0, 0x00D8013C
    sw      t0, 0x1810(t3)

    ; --- Linha 55: (31,216) -> (316,220) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00D8001F
    sw      t0, 0x1810(t3)
    li      t0, 0x00DC013C
    sw      t0, 0x1810(t3)

    ; --- Linha 56: (31,221) -> (316,225) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD001F
    sw      t0, 0x1810(t3)
    li      t0, 0x00E1013C
    sw      t0, 0x1810(t3)

    ; --- Linha 57: (31,225) -> (316,229) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00E1001F
    sw      t0, 0x1810(t3)
    li      t0, 0x00E5013C
    sw      t0, 0x1810(t3)

    ; --- Linha 58: (31,230) -> (316,234) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00E6001F
    sw      t0, 0x1810(t3)
    li      t0, 0x00EA013C
    sw      t0, 0x1810(t3)

    ; --- Linha 59: (28,217) -> (318,216) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00D9001C
    sw      t0, 0x1810(t3)
    li      t0, 0x00D8013E
    sw      t0, 0x1810(t3)

    ; --- Linha 60: (28,222) -> (318,221) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00DE001C
    sw      t0, 0x1810(t3)
    li      t0, 0x00DD013E
    sw      t0, 0x1810(t3)

    ; --- Linha 61: (28,227) -> (318,226) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00E3001C
    sw      t0, 0x1810(t3)
    li      t0, 0x00E2013E
    sw      t0, 0x1810(t3)

    ; --- Linha 62: (28,232) -> (318,231) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00E8001C
    sw      t0, 0x1810(t3)
    li      t0, 0x00E7013E
    sw      t0, 0x1810(t3)

    ; --- Linha 63: (28,237) -> (318,236) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00ED001C
    sw      t0, 0x1810(t3)
    li      t0, 0x00EC013E
    sw      t0, 0x1810(t3)

    ; --- Linha 64: (28,241) -> (318,241) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00F1001C
    sw      t0, 0x1810(t3)
    li      t0, 0x00F1013E
    sw      t0, 0x1810(t3)

    ; --- Linha 65: (28,246) -> (318,246) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00F6001C
    sw      t0, 0x1810(t3)
    li      t0, 0x00F6013E
    sw      t0, 0x1810(t3)

    ; --- Linha 66: (28,251) -> (318,251) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00FB001C
    sw      t0, 0x1810(t3)
    li      t0, 0x00FB013E
    sw      t0, 0x1810(t3)

    ; --- Linha 67: (28,256) -> (318,256) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0100001C
    sw      t0, 0x1810(t3)
    li      t0, 0x0100013E
    sw      t0, 0x1810(t3)

    ; --- Linha 68: (35,77) -> (36,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0023
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA0024
    sw      t0, 0x1810(t3)

    ; --- Linha 69: (40,77) -> (41,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0028
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA0029
    sw      t0, 0x1810(t3)

    ; --- Linha 70: (45,77) -> (46,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004D002D
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA002E
    sw      t0, 0x1810(t3)

    ; --- Linha 71: (50,77) -> (51,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0032
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA0033
    sw      t0, 0x1810(t3)

    ; --- Linha 72: (55,78) -> (56,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0037
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA0038
    sw      t0, 0x1810(t3)

    ; --- Linha 73: (59,78) -> (60,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004E003B
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB003C
    sw      t0, 0x1810(t3)

    ; --- Linha 74: (64,78) -> (65,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0040
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB0041
    sw      t0, 0x1810(t3)

    ; --- Linha 75: (69,78) -> (70,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0045
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB0046
    sw      t0, 0x1810(t3)

    ; --- Linha 76: (74,78) -> (75,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004E004A
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB004B
    sw      t0, 0x1810(t3)

    ; --- Linha 77: (61,73) -> (61,-2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0049003D
    sw      t0, 0x1810(t3)
    li      t0, 0x03FE003D
    sw      t0, 0x1810(t3)

    ; --- Linha 78: (66,73) -> (66,-2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00490042
    sw      t0, 0x1810(t3)
    li      t0, 0x03FE0042
    sw      t0, 0x1810(t3)

    ; --- Linha 79: (71,73) -> (71,-2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00490047
    sw      t0, 0x1810(t3)
    li      t0, 0x03FE0047
    sw      t0, 0x1810(t3)

    ; --- Linha 80: (76,73) -> (76,-2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0049004C
    sw      t0, 0x1810(t3)
    li      t0, 0x03FE004C
    sw      t0, 0x1810(t3)

    ; --- Linha 81: (81,73) -> (81,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00490051
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD0051
    sw      t0, 0x1810(t3)

    ; --- Linha 82: (86,72) -> (85,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00480056
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD0055
    sw      t0, 0x1810(t3)

    ; --- Linha 83: (91,72) -> (90,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0048005B
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD005A
    sw      t0, 0x1810(t3)

    ; --- Linha 84: (96,72) -> (95,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00480060
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD005F
    sw      t0, 0x1810(t3)

    ; --- Linha 85: (101,72) -> (100,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00480065
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD0064
    sw      t0, 0x1810(t3)

    ; --- Linha 86: (83,71) -> (82,-2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00470053
    sw      t0, 0x1810(t3)
    li      t0, 0x03FE0052
    sw      t0, 0x1810(t3)

    ; --- Linha 87: (88,71) -> (87,-2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00470058
    sw      t0, 0x1810(t3)
    li      t0, 0x03FE0057
    sw      t0, 0x1810(t3)

    ; --- Linha 88: (93,71) -> (92,-2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0047005D
    sw      t0, 0x1810(t3)
    li      t0, 0x03FE005C
    sw      t0, 0x1810(t3)

    ; --- Linha 89: (98,71) -> (97,-2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00470062
    sw      t0, 0x1810(t3)
    li      t0, 0x03FE0061
    sw      t0, 0x1810(t3)

    ; --- Linha 90: (103,71) -> (102,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00470067
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD0066
    sw      t0, 0x1810(t3)

    ; --- Poly-line 91: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0046006C              ; V0 (108,70)
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD006B              ; V1 (107,-3)
    sw      t0, 0x1810(t3)
    li      t0, 0x0045006C              ; V2 (108,69)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 92: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00460071              ; V0 (113,70)
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD0070              ; V1 (112,-3)
    sw      t0, 0x1810(t3)
    li      t0, 0x00450071              ; V2 (113,69)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 93: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00460076              ; V0 (118,70)
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD0075              ; V1 (117,-3)
    sw      t0, 0x1810(t3)
    li      t0, 0x00450076              ; V2 (118,69)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 94: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0046007B              ; V0 (123,70)
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD007A              ; V1 (122,-3)
    sw      t0, 0x1810(t3)
    li      t0, 0x0045007B              ; V2 (123,69)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 95: (128,69) -> (127,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00450080
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD007F
    sw      t0, 0x1810(t3)

    ; --- Linha 96: (132,69) -> (132,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00450084
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD0084
    sw      t0, 0x1810(t3)

    ; --- Linha 97: (137,69) -> (137,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00450089
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD0089
    sw      t0, 0x1810(t3)

    ; --- Linha 98: (142,69) -> (142,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0045008E
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD008E
    sw      t0, 0x1810(t3)

    ; --- Linha 99: (147,69) -> (147,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00450093
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD0093
    sw      t0, 0x1810(t3)

    ; --- Linha 100: (132,67) -> (131,1) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00430084
    sw      t0, 0x1810(t3)
    li      t0, 0x00010083
    sw      t0, 0x1810(t3)

    ; --- Linha 101: (137,67) -> (136,1) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00430089
    sw      t0, 0x1810(t3)
    li      t0, 0x00010088
    sw      t0, 0x1810(t3)

    ; --- Linha 102: (142,67) -> (141,1) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0043008E
    sw      t0, 0x1810(t3)
    li      t0, 0x0001008D
    sw      t0, 0x1810(t3)

    ; --- Linha 103: (147,67) -> (146,1) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00430093
    sw      t0, 0x1810(t3)
    li      t0, 0x00010092
    sw      t0, 0x1810(t3)

    ; --- Linha 104: (152,67) -> (151,1) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00430098
    sw      t0, 0x1810(t3)
    li      t0, 0x00010097
    sw      t0, 0x1810(t3)

    ; --- Linha 105: (156,67) -> (155,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0043009C
    sw      t0, 0x1810(t3)
    li      t0, 0x0000009B
    sw      t0, 0x1810(t3)

    ; --- Linha 106: (161,67) -> (160,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004300A1
    sw      t0, 0x1810(t3)
    li      t0, 0x000000A0
    sw      t0, 0x1810(t3)

    ; --- Linha 107: (166,67) -> (165,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004300A6
    sw      t0, 0x1810(t3)
    li      t0, 0x000000A5
    sw      t0, 0x1810(t3)

    ; --- Linha 108: (171,67) -> (170,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004300AB
    sw      t0, 0x1810(t3)
    li      t0, 0x000000AA
    sw      t0, 0x1810(t3)

    ; --- Linha 109: (161,67) -> (165,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004300A1
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB00A5
    sw      t0, 0x1810(t3)

    ; --- Linha 110: (166,67) -> (170,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004300A6
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB00AA
    sw      t0, 0x1810(t3)

    ; --- Linha 111: (171,67) -> (175,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004300AB
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB00AF
    sw      t0, 0x1810(t3)

    ; --- Linha 112: (176,68) -> (180,-4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004400B0
    sw      t0, 0x1810(t3)
    li      t0, 0x03FC00B4
    sw      t0, 0x1810(t3)

    ; --- Linha 113: (181,68) -> (185,-4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004400B5
    sw      t0, 0x1810(t3)
    li      t0, 0x03FC00B9
    sw      t0, 0x1810(t3)

    ; --- Linha 114: (185,68) -> (190,-4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004400B9
    sw      t0, 0x1810(t3)
    li      t0, 0x03FC00BE
    sw      t0, 0x1810(t3)

    ; --- Linha 115: (190,69) -> (195,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004500BE
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD00C3
    sw      t0, 0x1810(t3)

    ; --- Linha 116: (195,69) -> (200,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004500C3
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD00C8
    sw      t0, 0x1810(t3)

    ; --- Linha 117: (200,69) -> (205,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004500C8
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD00CD
    sw      t0, 0x1810(t3)

    ; --- Poly-line 118: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004100BD              ; V0 (189,65)
    sw      t0, 0x1810(t3)
    li      t0, 0x03F900BC              ; V1 (188,-7)
    sw      t0, 0x1810(t3)
    li      t0, 0x0028010D              ; V2 (269,40)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 119: (194,65) -> (193,-7) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004100C2
    sw      t0, 0x1810(t3)
    li      t0, 0x03F900C1
    sw      t0, 0x1810(t3)

    ; --- Linha 120: (199,65) -> (198,-7) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004100C7
    sw      t0, 0x1810(t3)
    li      t0, 0x03F900C6
    sw      t0, 0x1810(t3)

    ; --- Linha 121: (204,65) -> (203,-7) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004100CC
    sw      t0, 0x1810(t3)
    li      t0, 0x03F900CB
    sw      t0, 0x1810(t3)

    ; --- Linha 122: (209,65) -> (208,-8) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004100D1
    sw      t0, 0x1810(t3)
    li      t0, 0x03F800D0
    sw      t0, 0x1810(t3)

    ; --- Linha 123: (214,64) -> (213,-8) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004000D6
    sw      t0, 0x1810(t3)
    li      t0, 0x03F800D5
    sw      t0, 0x1810(t3)

    ; --- Linha 124: (219,64) -> (218,-8) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004000DB
    sw      t0, 0x1810(t3)
    li      t0, 0x03F800DA
    sw      t0, 0x1810(t3)

    ; --- Linha 125: (224,64) -> (223,-8) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004000E0
    sw      t0, 0x1810(t3)
    li      t0, 0x03F800DF
    sw      t0, 0x1810(t3)

    ; --- Linha 126: (229,64) -> (228,-8) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004000E5
    sw      t0, 0x1810(t3)
    li      t0, 0x03F800E4
    sw      t0, 0x1810(t3)

    ; --- Linha 127: (208,63) -> (206,-8) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x03F800CE
    sw      t0, 0x1810(t3)

    ; --- Linha 128: (213,62) -> (211,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00D5
    sw      t0, 0x1810(t3)
    li      t0, 0x03F700D3
    sw      t0, 0x1810(t3)

    ; --- Linha 129: (218,62) -> (216,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00DA
    sw      t0, 0x1810(t3)
    li      t0, 0x03F700D8
    sw      t0, 0x1810(t3)

    ; --- Linha 130: (223,62) -> (221,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00DF
    sw      t0, 0x1810(t3)
    li      t0, 0x03F700DD
    sw      t0, 0x1810(t3)

    ; --- Linha 131: (228,62) -> (226,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00E4
    sw      t0, 0x1810(t3)
    li      t0, 0x03F700E2
    sw      t0, 0x1810(t3)

    ; --- Linha 132: (232,62) -> (230,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00E8
    sw      t0, 0x1810(t3)
    li      t0, 0x03F700E6
    sw      t0, 0x1810(t3)

    ; --- Linha 133: (237,62) -> (235,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00ED
    sw      t0, 0x1810(t3)
    li      t0, 0x03F700EB
    sw      t0, 0x1810(t3)

    ; --- Linha 134: (242,62) -> (240,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00F2
    sw      t0, 0x1810(t3)
    li      t0, 0x03F700F0
    sw      t0, 0x1810(t3)

    ; --- Linha 135: (247,61) -> (245,-10) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00F7
    sw      t0, 0x1810(t3)
    li      t0, 0x03F600F5
    sw      t0, 0x1810(t3)

    ; --- Linha 136: (229,59) -> (237,-14) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00E5
    sw      t0, 0x1810(t3)
    li      t0, 0x03F200ED
    sw      t0, 0x1810(t3)

    ; --- Linha 137: (234,59) -> (242,-13) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00EA
    sw      t0, 0x1810(t3)
    li      t0, 0x03F300F2
    sw      t0, 0x1810(t3)

    ; --- Poly-line 138: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00EF              ; V0 (239,60)
    sw      t0, 0x1810(t3)
    li      t0, 0x03F300F7              ; V1 (247,-13)
    sw      t0, 0x1810(t3)
    li      t0, 0x004000FB              ; V2 (251,64)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 139: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00F4              ; V0 (244,60)
    sw      t0, 0x1810(t3)
    li      t0, 0x03F400FC              ; V1 (252,-12)
    sw      t0, 0x1810(t3)
    li      t0, 0x00400100              ; V2 (256,64)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 140: (249,61) -> (257,-12) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00F9
    sw      t0, 0x1810(t3)
    li      t0, 0x03F40101
    sw      t0, 0x1810(t3)

    ; --- Linha 141: (253,62) -> (261,-11) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00FD
    sw      t0, 0x1810(t3)
    li      t0, 0x03F50105
    sw      t0, 0x1810(t3)

    ; --- Linha 142: (258,62) -> (266,-10) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0102
    sw      t0, 0x1810(t3)
    li      t0, 0x03F6010A
    sw      t0, 0x1810(t3)

    ; --- Poly-line 143: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0107              ; V0 (263,63)
    sw      t0, 0x1810(t3)
    li      t0, 0x03F6010F              ; V1 (271,-10)
    sw      t0, 0x1810(t3)
    li      t0, 0x00430115              ; V2 (277,67)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 144: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003F010C              ; V0 (268,63)
    sw      t0, 0x1810(t3)
    li      t0, 0x03F70114              ; V1 (276,-9)
    sw      t0, 0x1810(t3)
    li      t0, 0x0043011A              ; V2 (282,67)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 145: (246,65) -> (241,-12) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004100F6
    sw      t0, 0x1810(t3)
    li      t0, 0x03F400F1
    sw      t0, 0x1810(t3)

    ; --- Linha 146: (261,64) -> (256,-13) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00400105
    sw      t0, 0x1810(t3)
    li      t0, 0x03F30100
    sw      t0, 0x1810(t3)

    ; --- Linha 147: (266,64) -> (261,-13) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0040010A
    sw      t0, 0x1810(t3)
    li      t0, 0x03F30105
    sw      t0, 0x1810(t3)

    ; --- Linha 148: (270,63) -> (266,-13) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003F010E
    sw      t0, 0x1810(t3)
    li      t0, 0x03F3010A
    sw      t0, 0x1810(t3)

    ; --- Poly-line 149: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0113              ; V0 (275,63)
    sw      t0, 0x1810(t3)
    li      t0, 0x03F2010F              ; V1 (271,-14)
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0113              ; V2 (275,59)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 150: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0118              ; V0 (280,63)
    sw      t0, 0x1810(t3)
    li      t0, 0x03F20114              ; V1 (276,-14)
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0118              ; V2 (280,59)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Poly-line 151: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003E011D              ; V0 (285,62)
    sw      t0, 0x1810(t3)
    li      t0, 0x03F20119              ; V1 (281,-14)
    sw      t0, 0x1810(t3)
    li      t0, 0x003B011D              ; V2 (285,59)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 152: (265,60) -> (261,-14) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0109
    sw      t0, 0x1810(t3)
    li      t0, 0x03F20105
    sw      t0, 0x1810(t3)

    ; --- Linha 153: (270,60) -> (266,-14) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003C010E
    sw      t0, 0x1810(t3)
    li      t0, 0x03F2010A
    sw      t0, 0x1810(t3)

    ; --- Linha 154: (289,59) -> (286,-15) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0121
    sw      t0, 0x1810(t3)
    li      t0, 0x03F1011E
    sw      t0, 0x1810(t3)

    ; --- Linha 155: (294,59) -> (291,-15) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0126
    sw      t0, 0x1810(t3)
    li      t0, 0x03F10123
    sw      t0, 0x1810(t3)

    ; --- Linha 156: (299,58) -> (296,-16) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003A012B
    sw      t0, 0x1810(t3)
    li      t0, 0x03F00128
    sw      t0, 0x1810(t3)

    ; --- Linha 157: (304,58) -> (301,-16) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0130
    sw      t0, 0x1810(t3)
    li      t0, 0x03F0012D
    sw      t0, 0x1810(t3)

    ; --- Linha 158: (272,68) -> (266,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00440110
    sw      t0, 0x1810(t3)
    li      t0, 0x03F7010A
    sw      t0, 0x1810(t3)

    ; --- Linha 159: (287,66) -> (281,-11) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0042011F
    sw      t0, 0x1810(t3)
    li      t0, 0x03F50119
    sw      t0, 0x1810(t3)

    ; --- Linha 160: (292,66) -> (286,-11) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00420124
    sw      t0, 0x1810(t3)
    li      t0, 0x03F5011E
    sw      t0, 0x1810(t3)

    ; --- Linha 161: (297,66) -> (290,-11) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00420129
    sw      t0, 0x1810(t3)
    li      t0, 0x03F50122
    sw      t0, 0x1810(t3)

    ; --- Linha 162: (302,65) -> (295,-12) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0041012E
    sw      t0, 0x1810(t3)
    li      t0, 0x03F40127
    sw      t0, 0x1810(t3)

    ; --- Linha 163: (307,65) -> (300,-12) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00410133
    sw      t0, 0x1810(t3)
    li      t0, 0x03F4012C
    sw      t0, 0x1810(t3)

    ; --- Linha 164: (312,64) -> (305,-13) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00400138
    sw      t0, 0x1810(t3)
    li      t0, 0x03F30131
    sw      t0, 0x1810(t3)

    ; --- Linha 165: (25,59) -> (39,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0019
    sw      t0, 0x1810(t3)
    li      t0, 0x03F70027
    sw      t0, 0x1810(t3)

    ; --- Linha 166: (30,60) -> (44,-8) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003C001E
    sw      t0, 0x1810(t3)
    li      t0, 0x03F8002C
    sw      t0, 0x1810(t3)

    ; --- Linha 167: (35,61) -> (49,-7) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0023
    sw      t0, 0x1810(t3)
    li      t0, 0x03F90031
    sw      t0, 0x1810(t3)

    ; --- Linha 168: (40,62) -> (54,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0028
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA0036
    sw      t0, 0x1810(t3)

    ; --- Linha 169: (45,64) -> (59,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0040002D
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB003B
    sw      t0, 0x1810(t3)

    ; --- Linha 170: (49,65) -> (64,-4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00410031
    sw      t0, 0x1810(t3)
    li      t0, 0x03FC0040
    sw      t0, 0x1810(t3)

    ; --- Linha 171: (54,66) -> (69,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00420036
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD0045
    sw      t0, 0x1810(t3)

    ; --- Poly-line 172: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0043003B              ; V0 (59,67)
    sw      t0, 0x1810(t3)
    li      t0, 0x03FE004A              ; V1 (74,-2)
    sw      t0, 0x1810(t3)
    li      t0, 0x00220022              ; V2 (34,34)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 173: (64,68) -> (79,-1) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00440040
    sw      t0, 0x1810(t3)
    li      t0, 0x03FF004F
    sw      t0, 0x1810(t3)

    ; --- Linha 174: (62,65) -> (33,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0041003E
    sw      t0, 0x1810(t3)
    li      t0, 0x00000021
    sw      t0, 0x1810(t3)

    ; --- Linha 175: (67,63) -> (38,-2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0043
    sw      t0, 0x1810(t3)
    li      t0, 0x03FE0026
    sw      t0, 0x1810(t3)

    ; --- Linha 176: (71,61) -> (42,-4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0047
    sw      t0, 0x1810(t3)
    li      t0, 0x03FC002A
    sw      t0, 0x1810(t3)

    ; --- Linha 177: (76,59) -> (47,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003B004C
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA002F
    sw      t0, 0x1810(t3)

    ; --- Poly-line 178: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00390051              ; V0 (81,57)
    sw      t0, 0x1810(t3)
    li      t0, 0x03F70034              ; V1 (52,-9)
    sw      t0, 0x1810(t3)
    li      t0, 0x00320061              ; V2 (97,50)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 179: (85,54) -> (56,-11) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00360055
    sw      t0, 0x1810(t3)
    li      t0, 0x03F50038
    sw      t0, 0x1810(t3)

    ; --- Linha 180: (90,52) -> (61,-13) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0034005A
    sw      t0, 0x1810(t3)
    li      t0, 0x03F3003D
    sw      t0, 0x1810(t3)

    ; --- Linha 181: (94,50) -> (65,-15) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0032005E
    sw      t0, 0x1810(t3)
    li      t0, 0x03F10041
    sw      t0, 0x1810(t3)

    ; --- Linha 182: (99,48) -> (70,-17) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00300063
    sw      t0, 0x1810(t3)
    li      t0, 0x03EF0046
    sw      t0, 0x1810(t3)

    ; --- Linha 183: (56,35) -> (90,-27) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00230038
    sw      t0, 0x1810(t3)
    li      t0, 0x03E5005A
    sw      t0, 0x1810(t3)

    ; --- Linha 184: (61,37) -> (94,-25) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0025003D
    sw      t0, 0x1810(t3)
    li      t0, 0x03E7005E
    sw      t0, 0x1810(t3)

    ; --- Linha 185: (65,39) -> (99,-22) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00270041
    sw      t0, 0x1810(t3)
    li      t0, 0x03EA0063
    sw      t0, 0x1810(t3)

    ; --- Linha 186: (70,42) -> (103,-20) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0046
    sw      t0, 0x1810(t3)
    li      t0, 0x03EC0067
    sw      t0, 0x1810(t3)

    ; --- Linha 187: (74,44) -> (108,-18) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002C004A
    sw      t0, 0x1810(t3)
    li      t0, 0x03EE006C
    sw      t0, 0x1810(t3)

    ; --- Linha 188: (78,46) -> (112,-15) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002E004E
    sw      t0, 0x1810(t3)
    li      t0, 0x03F10070
    sw      t0, 0x1810(t3)

    ; --- Linha 189: (83,49) -> (116,-13) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00310053
    sw      t0, 0x1810(t3)
    li      t0, 0x03F30074
    sw      t0, 0x1810(t3)

    ; --- Linha 190: (87,51) -> (121,-10) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00330057
    sw      t0, 0x1810(t3)
    li      t0, 0x03F60079
    sw      t0, 0x1810(t3)

    ; --- Poly-line 191: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0035005C              ; V0 (92,53)
    sw      t0, 0x1810(t3)
    li      t0, 0x03F8007D              ; V1 (125,-8)
    sw      t0, 0x1810(t3)
    li      t0, 0x002700C7              ; V2 (199,39)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 192: (101,47) -> (55,-12) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002F0065
    sw      t0, 0x1810(t3)
    li      t0, 0x03F40037
    sw      t0, 0x1810(t3)

    ; --- Linha 193: (105,44) -> (59,-15) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002C0069
    sw      t0, 0x1810(t3)
    li      t0, 0x03F1003B
    sw      t0, 0x1810(t3)

    ; --- Linha 194: (109,41) -> (63,-18) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0029006D
    sw      t0, 0x1810(t3)
    li      t0, 0x03EE003F
    sw      t0, 0x1810(t3)

    ; --- Linha 195: (113,38) -> (67,-21) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00260071
    sw      t0, 0x1810(t3)
    li      t0, 0x03EB0043
    sw      t0, 0x1810(t3)

    ; --- Linha 196: (117,35) -> (70,-24) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00230075
    sw      t0, 0x1810(t3)
    li      t0, 0x03E80046
    sw      t0, 0x1810(t3)

    ; --- Linha 197: (121,32) -> (74,-27) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00200079
    sw      t0, 0x1810(t3)
    li      t0, 0x03E5004A
    sw      t0, 0x1810(t3)

    ; --- Linha 198: (125,29) -> (78,-30) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001D007D
    sw      t0, 0x1810(t3)
    li      t0, 0x03E2004E
    sw      t0, 0x1810(t3)

    ; --- Linha 199: (129,26) -> (82,-33) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001A0081
    sw      t0, 0x1810(t3)
    li      t0, 0x03DF0052
    sw      t0, 0x1810(t3)

    ; --- Linha 200: (106,14) -> (136,-19) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000E006A
    sw      t0, 0x1810(t3)
    li      t0, 0x03ED0088
    sw      t0, 0x1810(t3)

    ; --- Linha 201: (110,18) -> (140,-16) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0012006E
    sw      t0, 0x1810(t3)
    li      t0, 0x03F0008C
    sw      t0, 0x1810(t3)

    ; --- Linha 202: (113,21) -> (143,-13) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00150071
    sw      t0, 0x1810(t3)
    li      t0, 0x03F3008F
    sw      t0, 0x1810(t3)

    ; --- Linha 203: (117,24) -> (147,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00180075
    sw      t0, 0x1810(t3)
    li      t0, 0x03F70093
    sw      t0, 0x1810(t3)

    ; --- Linha 204: (121,28) -> (151,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001C0079
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA0097
    sw      t0, 0x1810(t3)

    ; --- Linha 205: (125,31) -> (155,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001F007D
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD009B
    sw      t0, 0x1810(t3)

    ; --- Linha 206: (129,34) -> (159,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00220081
    sw      t0, 0x1810(t3)
    li      t0, 0x0000009F
    sw      t0, 0x1810(t3)

    ; --- Linha 207: (132,37) -> (162,3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00250084
    sw      t0, 0x1810(t3)
    li      t0, 0x000300A2
    sw      t0, 0x1810(t3)

    ; --- Linha 208: (136,41) -> (166,6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00290088
    sw      t0, 0x1810(t3)
    li      t0, 0x000600A6
    sw      t0, 0x1810(t3)

    ; --- Linha 209: (130,38) -> (73,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00260082
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB0049
    sw      t0, 0x1810(t3)

    ; --- Linha 210: (133,34) -> (76,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00220085
    sw      t0, 0x1810(t3)
    li      t0, 0x03F7004C
    sw      t0, 0x1810(t3)

    ; --- Linha 211: (136,30) -> (79,-13) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0088
    sw      t0, 0x1810(t3)
    li      t0, 0x03F3004F
    sw      t0, 0x1810(t3)

    ; --- Linha 212: (139,26) -> (82,-17) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001A008B
    sw      t0, 0x1810(t3)
    li      t0, 0x03EF0052
    sw      t0, 0x1810(t3)

    ; --- Linha 213: (143,23) -> (85,-21) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0017008F
    sw      t0, 0x1810(t3)
    li      t0, 0x03EB0055
    sw      t0, 0x1810(t3)

    ; --- Linha 214: (146,19) -> (88,-25) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00130092
    sw      t0, 0x1810(t3)
    li      t0, 0x03E70058
    sw      t0, 0x1810(t3)

    ; --- Linha 215: (149,15) -> (91,-29) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000F0095
    sw      t0, 0x1810(t3)
    li      t0, 0x03E3005B
    sw      t0, 0x1810(t3)

    ; --- Linha 216: (152,11) -> (94,-33) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000B0098
    sw      t0, 0x1810(t3)
    li      t0, 0x03DF005E
    sw      t0, 0x1810(t3)

    ; --- Linha 217: (155,7) -> (97,-37) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0007009B
    sw      t0, 0x1810(t3)
    li      t0, 0x03DB0061
    sw      t0, 0x1810(t3)

    ; --- Linha 218: (136,15) -> (203,-31) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000F0088
    sw      t0, 0x1810(t3)
    li      t0, 0x03E100CB
    sw      t0, 0x1810(t3)

    ; --- Linha 219: (138,19) -> (206,-27) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0013008A
    sw      t0, 0x1810(t3)
    li      t0, 0x03E500CE
    sw      t0, 0x1810(t3)

    ; --- Linha 220: (141,23) -> (209,-23) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0017008D
    sw      t0, 0x1810(t3)
    li      t0, 0x03E900D1
    sw      t0, 0x1810(t3)

    ; --- Linha 221: (144,27) -> (212,-19) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0090
    sw      t0, 0x1810(t3)
    li      t0, 0x03ED00D4
    sw      t0, 0x1810(t3)

    ; --- Linha 222: (147,32) -> (215,-15) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00200093
    sw      t0, 0x1810(t3)
    li      t0, 0x03F100D7
    sw      t0, 0x1810(t3)

    ; --- Linha 223: (150,36) -> (217,-10) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00240096
    sw      t0, 0x1810(t3)
    li      t0, 0x03F600D9
    sw      t0, 0x1810(t3)

    ; --- Linha 224: (153,40) -> (220,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00280099
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA00DC
    sw      t0, 0x1810(t3)

    ; --- Linha 225: (156,44) -> (223,-2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002C009C
    sw      t0, 0x1810(t3)
    li      t0, 0x03FE00DF
    sw      t0, 0x1810(t3)

    ; --- Linha 226: (158,48) -> (226,1) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0030009E
    sw      t0, 0x1810(t3)
    li      t0, 0x000100E2
    sw      t0, 0x1810(t3)

    ; --- Linha 227: (194,48) -> (120,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003000C2
    sw      t0, 0x1810(t3)
    li      t0, 0x00000078
    sw      t0, 0x1810(t3)

    ; --- Linha 228: (197,43) -> (123,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002B00C5
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB007B
    sw      t0, 0x1810(t3)

    ; --- Linha 229: (202,35) -> (129,-13) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002300CA
    sw      t0, 0x1810(t3)
    li      t0, 0x03F30081
    sw      t0, 0x1810(t3)

    ; --- Linha 230: (205,31) -> (132,-17) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001F00CD
    sw      t0, 0x1810(t3)
    li      t0, 0x03EF0084
    sw      t0, 0x1810(t3)

    ; --- Linha 231: (208,27) -> (134,-21) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001B00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x03EB0086
    sw      t0, 0x1810(t3)

    ; --- Linha 232: (211,23) -> (137,-25) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001700D3
    sw      t0, 0x1810(t3)
    li      t0, 0x03E70089
    sw      t0, 0x1810(t3)

    ; --- Linha 233: (213,19) -> (140,-29) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001300D5
    sw      t0, 0x1810(t3)
    li      t0, 0x03E3008C
    sw      t0, 0x1810(t3)

    ; --- Linha 234: (216,14) -> (143,-34) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000E00D8
    sw      t0, 0x1810(t3)
    li      t0, 0x03DE008F
    sw      t0, 0x1810(t3)

    ; --- Linha 235: (214,21) -> (256,-15) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001500D6
    sw      t0, 0x1810(t3)
    li      t0, 0x03F10100
    sw      t0, 0x1810(t3)

    ; --- Linha 236: (217,25) -> (259,-11) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001900D9
    sw      t0, 0x1810(t3)
    li      t0, 0x03F50103
    sw      t0, 0x1810(t3)

    ; --- Linha 237: (220,28) -> (262,-7) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001C00DC
    sw      t0, 0x1810(t3)
    li      t0, 0x03F90106
    sw      t0, 0x1810(t3)

    ; --- Poly-line 238: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002000E0              ; V0 (224,32)
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD010A              ; V1 (266,-3)
    sw      t0, 0x1810(t3)
    li      t0, 0x00200145              ; V2 (325,32)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 239: (227,36) -> (269,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002400E3
    sw      t0, 0x1810(t3)
    li      t0, 0x0000010D
    sw      t0, 0x1810(t3)

    ; --- Linha 240: (230,40) -> (272,3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002800E6
    sw      t0, 0x1810(t3)
    li      t0, 0x00030110
    sw      t0, 0x1810(t3)

    ; --- Linha 241: (234,44) -> (276,7) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002C00EA
    sw      t0, 0x1810(t3)
    li      t0, 0x00070114
    sw      t0, 0x1810(t3)

    ; --- Linha 242: (237,47) -> (279,11) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002F00ED
    sw      t0, 0x1810(t3)
    li      t0, 0x000B0117
    sw      t0, 0x1810(t3)

    ; --- Linha 243: (240,51) -> (282,15) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003300F0
    sw      t0, 0x1810(t3)
    li      t0, 0x000F011A
    sw      t0, 0x1810(t3)

    ; --- Linha 244: (264,49) -> (182,1) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00310108
    sw      t0, 0x1810(t3)
    li      t0, 0x000100B6
    sw      t0, 0x1810(t3)

    ; --- Linha 245: (266,44) -> (185,-2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002C010A
    sw      t0, 0x1810(t3)
    li      t0, 0x03FE00B9
    sw      t0, 0x1810(t3)

    ; --- Linha 246: (271,36) -> (190,-11) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0024010F
    sw      t0, 0x1810(t3)
    li      t0, 0x03F500BE
    sw      t0, 0x1810(t3)

    ; --- Linha 247: (274,32) -> (193,-15) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00200112
    sw      t0, 0x1810(t3)
    li      t0, 0x03F100C1
    sw      t0, 0x1810(t3)

    ; --- Linha 248: (277,27) -> (195,-19) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0115
    sw      t0, 0x1810(t3)
    li      t0, 0x03ED00C3
    sw      t0, 0x1810(t3)

    ; --- Linha 249: (279,23) -> (198,-24) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00170117
    sw      t0, 0x1810(t3)
    li      t0, 0x03E800C6
    sw      t0, 0x1810(t3)

    ; --- Linha 250: (282,19) -> (200,-28) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0013011A
    sw      t0, 0x1810(t3)
    li      t0, 0x03E400C8
    sw      t0, 0x1810(t3)

    ; --- Linha 251: (284,14) -> (203,-32) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000E011C
    sw      t0, 0x1810(t3)
    li      t0, 0x03E000CB
    sw      t0, 0x1810(t3)

    ; --- Linha 252: (195,21) -> (258,-24) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001500C3
    sw      t0, 0x1810(t3)
    li      t0, 0x03E80102
    sw      t0, 0x1810(t3)

    ; --- Linha 253: (198,25) -> (261,-20) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001900C6
    sw      t0, 0x1810(t3)
    li      t0, 0x03EC0105
    sw      t0, 0x1810(t3)

    ; --- Linha 254: (201,29) -> (264,-16) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001D00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x03F00108
    sw      t0, 0x1810(t3)

    ; --- Linha 255: (204,33) -> (267,-12) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002100CC
    sw      t0, 0x1810(t3)
    li      t0, 0x03F4010B
    sw      t0, 0x1810(t3)

    ; --- Poly-line 256: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002600CF              ; V0 (207,38)
    sw      t0, 0x1810(t3)
    li      t0, 0x03F8010E              ; V1 (270,-8)
    sw      t0, 0x1810(t3)
    li      t0, 0x001C0148              ; V2 (328,28)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 257: (209,42) -> (272,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002A00D1
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD0110
    sw      t0, 0x1810(t3)

    ; --- Linha 258: (212,46) -> (275,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002E00D4
    sw      t0, 0x1810(t3)
    li      t0, 0x00000113
    sw      t0, 0x1810(t3)

    ; --- Linha 259: (215,50) -> (278,4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003200D7
    sw      t0, 0x1810(t3)
    li      t0, 0x00040116
    sw      t0, 0x1810(t3)

    ; --- Linha 260: (218,54) -> (281,8) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003600DA
    sw      t0, 0x1810(t3)
    li      t0, 0x00080119
    sw      t0, 0x1810(t3)

    ; --- Linha 261: (267,44) -> (219,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002C010B
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA00DB
    sw      t0, 0x1810(t3)

    ; --- Linha 262: (271,40) -> (223,-10) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0028010F
    sw      t0, 0x1810(t3)
    li      t0, 0x03F600DF
    sw      t0, 0x1810(t3)

    ; --- Linha 263: (274,37) -> (226,-13) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00250112
    sw      t0, 0x1810(t3)
    li      t0, 0x03F300E2
    sw      t0, 0x1810(t3)

    ; --- Linha 264: (278,33) -> (230,-17) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00210116
    sw      t0, 0x1810(t3)
    li      t0, 0x03EF00E6
    sw      t0, 0x1810(t3)

    ; --- Linha 265: (282,30) -> (234,-20) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001E011A
    sw      t0, 0x1810(t3)
    li      t0, 0x03EC00EA
    sw      t0, 0x1810(t3)

    ; --- Linha 266: (285,27) -> (237,-23) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001B011D
    sw      t0, 0x1810(t3)
    li      t0, 0x03E900ED
    sw      t0, 0x1810(t3)

    ; --- Linha 267: (289,23) -> (241,-27) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00170121
    sw      t0, 0x1810(t3)
    li      t0, 0x03E500F1
    sw      t0, 0x1810(t3)

    ; --- Linha 268: (292,20) -> (244,-30) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00140124
    sw      t0, 0x1810(t3)
    li      t0, 0x03E200F4
    sw      t0, 0x1810(t3)

    ; --- Linha 269: (296,16) -> (248,-34) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00100128
    sw      t0, 0x1810(t3)
    li      t0, 0x03DE00F8
    sw      t0, 0x1810(t3)

    ; --- Linha 270: (12,44) -> (18,-11) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002C000C
    sw      t0, 0x1810(t3)
    li      t0, 0x03F50012
    sw      t0, 0x1810(t3)

    ; --- Linha 271: (17,44) -> (23,-10) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002C0011
    sw      t0, 0x1810(t3)
    li      t0, 0x03F60017
    sw      t0, 0x1810(t3)

    ; --- Poly-line 272: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002D0016              ; V0 (22,45)
    sw      t0, 0x1810(t3)
    li      t0, 0x03F6001C              ; V1 (28,-10)
    sw      t0, 0x1810(t3)
    li      t0, 0x00190005              ; V2 (5,25)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 273: (27,45) -> (33,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002D001B
    sw      t0, 0x1810(t3)
    li      t0, 0x03F70021
    sw      t0, 0x1810(t3)

    ; --- Linha 274: (32,46) -> (38,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002E0020
    sw      t0, 0x1810(t3)
    li      t0, 0x03F70026
    sw      t0, 0x1810(t3)

    ; --- Linha 275: (36,47) -> (43,-8) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002F0024
    sw      t0, 0x1810(t3)
    li      t0, 0x03F8002B
    sw      t0, 0x1810(t3)

    ; --- Linha 276: (41,47) -> (48,-7) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002F0029
    sw      t0, 0x1810(t3)
    li      t0, 0x03F90030
    sw      t0, 0x1810(t3)

    ; --- Linha 277: (46,48) -> (53,-7) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0030002E
    sw      t0, 0x1810(t3)
    li      t0, 0x03F90035
    sw      t0, 0x1810(t3)

    ; --- Linha 278: (51,48) -> (58,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00300033
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA003A
    sw      t0, 0x1810(t3)

    ; --- Linha 279: (281,40) -> (278,-4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00280119
    sw      t0, 0x1810(t3)
    li      t0, 0x03FC0116
    sw      t0, 0x1810(t3)

    ; --- Linha 280: (286,40) -> (283,-4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0028011E
    sw      t0, 0x1810(t3)
    li      t0, 0x03FC011B
    sw      t0, 0x1810(t3)

    ; --- Linha 281: (291,39) -> (288,-4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00270123
    sw      t0, 0x1810(t3)
    li      t0, 0x03FC0120
    sw      t0, 0x1810(t3)

    ; --- Linha 282: (296,39) -> (293,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00270128
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB0125
    sw      t0, 0x1810(t3)

    ; --- Linha 283: (301,39) -> (298,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0027012D
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB012A
    sw      t0, 0x1810(t3)

    ; --- Linha 284: (306,38) -> (303,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00260132
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB012F
    sw      t0, 0x1810(t3)

    ; --- Linha 285: (311,38) -> (308,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00260137
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA0134
    sw      t0, 0x1810(t3)

    ; --- Linha 286: (316,37) -> (313,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0025013C
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA0139
    sw      t0, 0x1810(t3)

    ; --- Linha 287: (321,37) -> (318,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00250141
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA013E
    sw      t0, 0x1810(t3)

    ; --- Linha 288: (14,12) -> (53,-25) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000C000E
    sw      t0, 0x1810(t3)
    li      t0, 0x03E70035
    sw      t0, 0x1810(t3)

    ; --- Linha 289: (17,16) -> (57,-21) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00100011
    sw      t0, 0x1810(t3)
    li      t0, 0x03EB0039
    sw      t0, 0x1810(t3)

    ; --- Linha 290: (21,19) -> (60,-17) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00130015
    sw      t0, 0x1810(t3)
    li      t0, 0x03EF003C
    sw      t0, 0x1810(t3)

    ; --- Linha 291: (24,23) -> (64,-14) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00170018
    sw      t0, 0x1810(t3)
    li      t0, 0x03F20040
    sw      t0, 0x1810(t3)

    ; --- Linha 292: (28,27) -> (67,-10) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001B001C
    sw      t0, 0x1810(t3)
    li      t0, 0x03F60043
    sw      t0, 0x1810(t3)

    ; --- Linha 293: (31,30) -> (70,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001E001F
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA0046
    sw      t0, 0x1810(t3)

    ; --- Linha 294: (38,37) -> (77,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00250026
    sw      t0, 0x1810(t3)
    li      t0, 0x0000004D
    sw      t0, 0x1810(t3)

    ; --- Linha 295: (41,41) -> (81,4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00290029
    sw      t0, 0x1810(t3)
    li      t0, 0x00040051
    sw      t0, 0x1810(t3)

    ; --- Poly-line 296: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002E0037              ; V0 (55,46)
    sw      t0, 0x1810(t3)
    li      t0, 0x00060000              ; V1 (0,6)
    sw      t0, 0x1810(t3)
    li      t0, 0x004503F4              ; V2 (-12,69)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 297: (58,42) -> (2,2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002A003A
    sw      t0, 0x1810(t3)
    li      t0, 0x00020002
    sw      t0, 0x1810(t3)

    ; --- Linha 298: (61,38) -> (5,-1) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0026003D
    sw      t0, 0x1810(t3)
    li      t0, 0x03FF0005
    sw      t0, 0x1810(t3)

    ; --- Linha 299: (64,34) -> (8,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00220040
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB0008
    sw      t0, 0x1810(t3)

    ; --- Linha 300: (67,30) -> (11,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0043
    sw      t0, 0x1810(t3)
    li      t0, 0x03F7000B
    sw      t0, 0x1810(t3)

    ; --- Linha 301: (70,25) -> (14,-13) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00190046
    sw      t0, 0x1810(t3)
    li      t0, 0x03F3000E
    sw      t0, 0x1810(t3)

    ; --- Linha 302: (73,21) -> (17,-17) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00150049
    sw      t0, 0x1810(t3)
    li      t0, 0x03EF0011
    sw      t0, 0x1810(t3)

    ; --- Linha 303: (76,17) -> (20,-21) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0011004C
    sw      t0, 0x1810(t3)
    li      t0, 0x03EB0014
    sw      t0, 0x1810(t3)

    ; --- Linha 304: (79,13) -> (23,-25) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000D004F
    sw      t0, 0x1810(t3)
    li      t0, 0x03E70017
    sw      t0, 0x1810(t3)

    ; --- Poly-line 305: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00020137              ; V0 (311,2)
    sw      t0, 0x1810(t3)
    li      t0, 0x03F6014F              ; V1 (335,-10)
    sw      t0, 0x1810(t3)
    li      t0, 0x001E015D              ; V2 (349,30)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 306: (313,6) -> (337,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00060139
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB0151
    sw      t0, 0x1810(t3)

    ; --- Linha 307: (315,11) -> (339,-1) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000B013B
    sw      t0, 0x1810(t3)
    li      t0, 0x03FF0153
    sw      t0, 0x1810(t3)

    ; --- Linha 308: (318,15) -> (342,3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000F013E
    sw      t0, 0x1810(t3)
    li      t0, 0x00030156
    sw      t0, 0x1810(t3)

    ; --- Linha 309: (320,20) -> (344,7) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00140140
    sw      t0, 0x1810(t3)
    li      t0, 0x00070158
    sw      t0, 0x1810(t3)

    ; --- Linha 310: (322,24) -> (346,11) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00180142
    sw      t0, 0x1810(t3)
    li      t0, 0x000B015A
    sw      t0, 0x1810(t3)

    ; --- Linha 311: (325,28) -> (349,16) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001C0145
    sw      t0, 0x1810(t3)
    li      t0, 0x0010015D
    sw      t0, 0x1810(t3)

    ; --- Linha 312: (327,33) -> (351,20) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00210147
    sw      t0, 0x1810(t3)
    li      t0, 0x0014015F
    sw      t0, 0x1810(t3)

    ; --- Linha 313: (329,37) -> (353,25) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00250149
    sw      t0, 0x1810(t3)
    li      t0, 0x00190161
    sw      t0, 0x1810(t3)

    ; --- Linha 314: (317,45) -> (258,8) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002D013D
    sw      t0, 0x1810(t3)
    li      t0, 0x00080102
    sw      t0, 0x1810(t3)

    ; --- Linha 315: (320,41) -> (261,4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00290140
    sw      t0, 0x1810(t3)
    li      t0, 0x00040105
    sw      t0, 0x1810(t3)

    ; --- Linha 316: (323,36) -> (264,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00240143
    sw      t0, 0x1810(t3)
    li      t0, 0x00000108
    sw      t0, 0x1810(t3)

    ; --- Linha 317: (331,24) -> (272,-12) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0018014B
    sw      t0, 0x1810(t3)
    li      t0, 0x03F40110
    sw      t0, 0x1810(t3)

    ; --- Linha 318: (333,20) -> (274,-16) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0014014D
    sw      t0, 0x1810(t3)
    li      t0, 0x03F00112
    sw      t0, 0x1810(t3)

    ; --- Linha 319: (336,15) -> (277,-21) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000F0150
    sw      t0, 0x1810(t3)
    li      t0, 0x03EB0115
    sw      t0, 0x1810(t3)

    ; --- Linha 320: (339,11) -> (280,-25) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000B0153
    sw      t0, 0x1810(t3)
    li      t0, 0x03E70118
    sw      t0, 0x1810(t3)

    ; --- Linha 321: (10,28) -> (32,-7) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001C000A
    sw      t0, 0x1810(t3)
    li      t0, 0x03F90020
    sw      t0, 0x1810(t3)

    ; --- Linha 322: (14,30) -> (36,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001E000E
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB0024
    sw      t0, 0x1810(t3)

    ; --- Linha 323: (18,33) -> (40,-2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00210012
    sw      t0, 0x1810(t3)
    li      t0, 0x03FE0028
    sw      t0, 0x1810(t3)

    ; --- Linha 324: (23,36) -> (45,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00240017
    sw      t0, 0x1810(t3)
    li      t0, 0x0000002D
    sw      t0, 0x1810(t3)

    ; --- Linha 325: (27,38) -> (49,2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0026001B
    sw      t0, 0x1810(t3)
    li      t0, 0x00020031
    sw      t0, 0x1810(t3)

    ; --- Linha 326: (31,41) -> (53,5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0029001F
    sw      t0, 0x1810(t3)
    li      t0, 0x00050035
    sw      t0, 0x1810(t3)

    ; --- Linha 327: (35,43) -> (57,7) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0023
    sw      t0, 0x1810(t3)
    li      t0, 0x00070039
    sw      t0, 0x1810(t3)

    ; --- Linha 328: (40,46) -> (62,10) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002E0028
    sw      t0, 0x1810(t3)
    li      t0, 0x000A003E
    sw      t0, 0x1810(t3)

    ; --- Linha 329: (29,40) -> (-32,8) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0028001D
    sw      t0, 0x1810(t3)
    li      t0, 0x000803E0
    sw      t0, 0x1810(t3)

    ; --- Linha 330: (31,36) -> (-30,3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0024001F
    sw      t0, 0x1810(t3)
    li      t0, 0x000303E2
    sw      t0, 0x1810(t3)

    ; --- Linha 331: (33,31) -> (-27,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001F0021
    sw      t0, 0x1810(t3)
    li      t0, 0x000003E5
    sw      t0, 0x1810(t3)

    ; --- Poly-line 332: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0024              ; V0 (36,27)
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB03E7              ; V1 (-25,-5)
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0010              ; V2 (16,59)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 333: (38,23) -> (-23,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00170026
    sw      t0, 0x1810(t3)
    li      t0, 0x03F703E9
    sw      t0, 0x1810(t3)

    ; --- Linha 334: (40,18) -> (-20,-13) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00120028
    sw      t0, 0x1810(t3)
    li      t0, 0x03F303EC
    sw      t0, 0x1810(t3)

    ; --- Linha 335: (43,14) -> (-18,-18) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000E002B
    sw      t0, 0x1810(t3)
    li      t0, 0x03EE03EE
    sw      t0, 0x1810(t3)

    ; --- Linha 336: (45,9) -> (-15,-22) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0009002D
    sw      t0, 0x1810(t3)
    li      t0, 0x03EA03F1
    sw      t0, 0x1810(t3)

    ; --- Linha 337: (47,5) -> (-13,-27) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0005002F
    sw      t0, 0x1810(t3)
    li      t0, 0x03E503F3
    sw      t0, 0x1810(t3)

    ; --- Linha 338: (292,9) -> (347,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00090124
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB015B
    sw      t0, 0x1810(t3)

    ; --- Poly-line 339: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000E0126              ; V0 (294,14)
    sw      t0, 0x1810(t3)
    li      t0, 0x0000015D              ; V1 (349,0)
    sw      t0, 0x1810(t3)
    li      t0, 0x002C0163              ; V2 (355,44)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 340: (295,19) -> (350,4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00130127
    sw      t0, 0x1810(t3)
    li      t0, 0x0004015E
    sw      t0, 0x1810(t3)

    ; --- Linha 341: (296,24) -> (351,9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00180128
    sw      t0, 0x1810(t3)
    li      t0, 0x0009015F
    sw      t0, 0x1810(t3)

    ; --- Linha 342: (298,29) -> (353,14) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001D012A
    sw      t0, 0x1810(t3)
    li      t0, 0x000E0161
    sw      t0, 0x1810(t3)

    ; --- Linha 343: (299,33) -> (354,18) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0021012B
    sw      t0, 0x1810(t3)
    li      t0, 0x00120162
    sw      t0, 0x1810(t3)

    ; --- Linha 344: (300,38) -> (355,23) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0026012C
    sw      t0, 0x1810(t3)
    li      t0, 0x00170163
    sw      t0, 0x1810(t3)

    ; --- Linha 345: (301,43) -> (356,28) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002B012D
    sw      t0, 0x1810(t3)
    li      t0, 0x001C0164
    sw      t0, 0x1810(t3)

    ; --- Linha 346: (303,48) -> (358,33) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0030012F
    sw      t0, 0x1810(t3)
    li      t0, 0x00210166
    sw      t0, 0x1810(t3)

    ; --- Linha 347: (335,35) -> (321,-4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0023014F
    sw      t0, 0x1810(t3)
    li      t0, 0x03FC0141
    sw      t0, 0x1810(t3)

    ; --- Linha 348: (339,33) -> (325,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00210153
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA0145
    sw      t0, 0x1810(t3)

    ; --- Linha 349: (344,31) -> (330,-8) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001F0158
    sw      t0, 0x1810(t3)
    li      t0, 0x03F8014A
    sw      t0, 0x1810(t3)

    ; --- Linha 350: (354,28) -> (340,-11) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001C0162
    sw      t0, 0x1810(t3)
    li      t0, 0x03F50154
    sw      t0, 0x1810(t3)

    ; --- Linha 351: (358,26) -> (344,-13) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001A0166
    sw      t0, 0x1810(t3)
    li      t0, 0x03F30158
    sw      t0, 0x1810(t3)

    ; --- Linha 352: (363,25) -> (349,-14) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0019016B
    sw      t0, 0x1810(t3)
    li      t0, 0x03F2015D
    sw      t0, 0x1810(t3)

    ; --- Linha 353: (368,23) -> (354,-16) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00170170
    sw      t0, 0x1810(t3)
    li      t0, 0x03F00162
    sw      t0, 0x1810(t3)

    ; --- Linha 354: (372,21) -> (358,-18) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00150174
    sw      t0, 0x1810(t3)
    li      t0, 0x03EE0166
    sw      t0, 0x1810(t3)

    ; --- Linha 355: (-4,29) -> (37,4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001D03FC
    sw      t0, 0x1810(t3)
    li      t0, 0x00040025
    sw      t0, 0x1810(t3)

    ; --- Linha 356: (-1,33) -> (40,8) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002103FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00080028
    sw      t0, 0x1810(t3)

    ; --- Linha 357: (0,37) -> (42,12) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00250000
    sw      t0, 0x1810(t3)
    li      t0, 0x000C002A
    sw      t0, 0x1810(t3)

    ; --- Linha 358: (3,42) -> (45,17) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0003
    sw      t0, 0x1810(t3)
    li      t0, 0x0011002D
    sw      t0, 0x1810(t3)

    ; --- Linha 359: (6,46) -> (48,21) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002E0006
    sw      t0, 0x1810(t3)
    li      t0, 0x00150030
    sw      t0, 0x1810(t3)

    ; --- Linha 360: (8,50) -> (50,25) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00320008
    sw      t0, 0x1810(t3)
    li      t0, 0x00190032
    sw      t0, 0x1810(t3)

    ; --- Linha 361: (11,55) -> (53,30) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0037000B
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0035
    sw      t0, 0x1810(t3)

    ; --- Linha 362: (13,59) -> (55,34) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003B000D
    sw      t0, 0x1810(t3)
    li      t0, 0x00220037
    sw      t0, 0x1810(t3)

    ; --- Linha 363: (16,63) -> (58,38) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0010
    sw      t0, 0x1810(t3)
    li      t0, 0x0026003A
    sw      t0, 0x1810(t3)

    ; --- Linha 364: (20,57) -> (-20,-6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00390014
    sw      t0, 0x1810(t3)
    li      t0, 0x03FA03EC
    sw      t0, 0x1810(t3)

    ; --- Linha 365: (25,54) -> (-16,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00360019
    sw      t0, 0x1810(t3)
    li      t0, 0x03F703F0
    sw      t0, 0x1810(t3)

    ; --- Linha 366: (29,51) -> (-12,-12) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0033001D
    sw      t0, 0x1810(t3)
    li      t0, 0x03F403F4
    sw      t0, 0x1810(t3)

    ; --- Linha 367: (33,49) -> (-8,-15) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00310021
    sw      t0, 0x1810(t3)
    li      t0, 0x03F103F8
    sw      t0, 0x1810(t3)

    ; --- Linha 368: (37,46) -> (-3,-17) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002E0025
    sw      t0, 0x1810(t3)
    li      t0, 0x03EF03FD
    sw      t0, 0x1810(t3)

    ; --- Linha 369: (41,43) -> (0,-20) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0029
    sw      t0, 0x1810(t3)
    li      t0, 0x03EC0000
    sw      t0, 0x1810(t3)

    ; --- Linha 370: (46,40) -> (4,-23) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0028002E
    sw      t0, 0x1810(t3)
    li      t0, 0x03E90004
    sw      t0, 0x1810(t3)

    ; --- Linha 371: (50,38) -> (8,-25) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00260032
    sw      t0, 0x1810(t3)
    li      t0, 0x03E70008
    sw      t0, 0x1810(t3)

    ; --- Linha 372: (326,24) -> (384,26) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00180146
    sw      t0, 0x1810(t3)
    li      t0, 0x001A0180
    sw      t0, 0x1810(t3)

    ; --- Linha 373: (326,29) -> (383,31) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001D0146
    sw      t0, 0x1810(t3)
    li      t0, 0x001F017F
    sw      t0, 0x1810(t3)

    ; --- Linha 374: (326,34) -> (383,36) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00220146
    sw      t0, 0x1810(t3)
    li      t0, 0x0024017F
    sw      t0, 0x1810(t3)

    ; --- Linha 375: (326,39) -> (383,41) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00270146
    sw      t0, 0x1810(t3)
    li      t0, 0x0029017F
    sw      t0, 0x1810(t3)

    ; --- Linha 376: (326,44) -> (383,46) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002C0146
    sw      t0, 0x1810(t3)
    li      t0, 0x002E017F
    sw      t0, 0x1810(t3)

    ; --- Linha 377: (325,49) -> (383,50) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00310145
    sw      t0, 0x1810(t3)
    li      t0, 0x0032017F
    sw      t0, 0x1810(t3)

    ; --- Linha 378: (325,54) -> (383,55) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00360145
    sw      t0, 0x1810(t3)
    li      t0, 0x0037017F
    sw      t0, 0x1810(t3)

    ; --- Linha 379: (325,59) -> (383,60) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0145
    sw      t0, 0x1810(t3)
    li      t0, 0x003C017F
    sw      t0, 0x1810(t3)

    ; --- Linha 380: (325,64) -> (382,65) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00400145
    sw      t0, 0x1810(t3)
    li      t0, 0x0041017E
    sw      t0, 0x1810(t3)

    ; --- Linha 381: (339,13) -> (379,43) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000D0153
    sw      t0, 0x1810(t3)
    li      t0, 0x002B017B
    sw      t0, 0x1810(t3)

    ; --- Linha 382: (336,17) -> (376,47) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00110150
    sw      t0, 0x1810(t3)
    li      t0, 0x002F0178
    sw      t0, 0x1810(t3)

    ; --- Linha 383: (333,21) -> (373,51) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0015014D
    sw      t0, 0x1810(t3)
    li      t0, 0x00330175
    sw      t0, 0x1810(t3)

    ; --- Linha 384: (330,25) -> (370,55) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0019014A
    sw      t0, 0x1810(t3)
    li      t0, 0x00370172
    sw      t0, 0x1810(t3)

    ; --- Poly-line 385: 3 vértices ---
    li      t0, 0x48FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001D0147              ; V0 (327,29)
    sw      t0, 0x1810(t3)
    li      t0, 0x003B016F              ; V1 (367,59)
    sw      t0, 0x1810(t3)
    li      t0, 0x00510176              ; V2 (374,81)
    sw      t0, 0x1810(t3)
    li      t0, 0x55555555              ; Termination code
    sw      t0, 0x1810(t3)

    ; --- Linha 386: (324,33) -> (364,63) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00210144
    sw      t0, 0x1810(t3)
    li      t0, 0x003F016C
    sw      t0, 0x1810(t3)

    ; --- Linha 387: (321,37) -> (361,67) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00250141
    sw      t0, 0x1810(t3)
    li      t0, 0x00430169
    sw      t0, 0x1810(t3)

    ; --- Linha 388: (318,41) -> (358,71) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0029013E
    sw      t0, 0x1810(t3)
    li      t0, 0x00470166
    sw      t0, 0x1810(t3)

    ; --- Linha 389: (315,45) -> (355,75) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002D013B
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0163
    sw      t0, 0x1810(t3)

    ; --- Linha 390: (331,48) -> (324,3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0030014B
    sw      t0, 0x1810(t3)
    li      t0, 0x00030144
    sw      t0, 0x1810(t3)

    ; --- Linha 391: (336,47) -> (329,2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002F0150
    sw      t0, 0x1810(t3)
    li      t0, 0x00020149
    sw      t0, 0x1810(t3)

    ; --- Linha 392: (341,46) -> (334,1) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002E0155
    sw      t0, 0x1810(t3)
    li      t0, 0x0001014E
    sw      t0, 0x1810(t3)

    ; --- Linha 393: (346,45) -> (339,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002D015A
    sw      t0, 0x1810(t3)
    li      t0, 0x00000153
    sw      t0, 0x1810(t3)

    ; --- Linha 394: (351,45) -> (344,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002D015F
    sw      t0, 0x1810(t3)
    li      t0, 0x00000158
    sw      t0, 0x1810(t3)

    ; --- Linha 395: (360,43) -> (353,-1) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0168
    sw      t0, 0x1810(t3)
    li      t0, 0x03FF0161
    sw      t0, 0x1810(t3)

    ; --- Linha 396: (365,42) -> (358,-2) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002A016D
    sw      t0, 0x1810(t3)
    li      t0, 0x03FE0166
    sw      t0, 0x1810(t3)

    ; --- Linha 397: (370,41) -> (363,-3) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00290172
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD016B
    sw      t0, 0x1810(t3)

    ; --- Linha 398: (300,5) -> (367,-9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0005012C
    sw      t0, 0x1810(t3)
    li      t0, 0x03F7016F
    sw      t0, 0x1810(t3)

    ; --- Linha 399: (302,10) -> (368,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000A012E
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB0170
    sw      t0, 0x1810(t3)

    ; --- Linha 400: (303,15) -> (369,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000F012F
    sw      t0, 0x1810(t3)
    li      t0, 0x00000171
    sw      t0, 0x1810(t3)

    ; --- Linha 401: (304,20) -> (370,4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00140130
    sw      t0, 0x1810(t3)
    li      t0, 0x00040172
    sw      t0, 0x1810(t3)

    ; --- Linha 402: (305,25) -> (372,9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00190131
    sw      t0, 0x1810(t3)
    li      t0, 0x00090174
    sw      t0, 0x1810(t3)

    ; --- Linha 403: (306,29) -> (373,14) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001D0132
    sw      t0, 0x1810(t3)
    li      t0, 0x000E0175
    sw      t0, 0x1810(t3)

    ; --- Linha 404: (307,34) -> (374,19) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00220133
    sw      t0, 0x1810(t3)
    li      t0, 0x00130176
    sw      t0, 0x1810(t3)

    ; --- Linha 405: (308,39) -> (375,24) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00270134
    sw      t0, 0x1810(t3)
    li      t0, 0x00180177
    sw      t0, 0x1810(t3)

    ; --- Linha 406: (310,44) -> (376,28) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002C0136
    sw      t0, 0x1810(t3)
    li      t0, 0x001C0178
    sw      t0, 0x1810(t3)

    ; --- Linha 407: (296,-10) -> (345,-10) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x03F60128
    sw      t0, 0x1810(t3)
    li      t0, 0x03F60159
    sw      t0, 0x1810(t3)

    ; --- Linha 408: (296,-5) -> (345,-5) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB0128
    sw      t0, 0x1810(t3)
    li      t0, 0x03FB0159
    sw      t0, 0x1810(t3)

    ; --- Linha 409: (296,0) -> (345,0) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00000128
    sw      t0, 0x1810(t3)
    li      t0, 0x00000159
    sw      t0, 0x1810(t3)

    ; --- Linha 410: (296,4) -> (345,4) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00040128
    sw      t0, 0x1810(t3)
    li      t0, 0x00040159
    sw      t0, 0x1810(t3)

    ; --- Linha 411: (296,9) -> (345,9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00090128
    sw      t0, 0x1810(t3)
    li      t0, 0x00090159
    sw      t0, 0x1810(t3)

    ; --- Linha 412: (296,14) -> (345,14) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x000E0128
    sw      t0, 0x1810(t3)
    li      t0, 0x000E0159
    sw      t0, 0x1810(t3)

    ; --- Linha 413: (296,19) -> (345,19) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00130128
    sw      t0, 0x1810(t3)
    li      t0, 0x00130159
    sw      t0, 0x1810(t3)

    ; --- Linha 414: (296,24) -> (345,24) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00180128
    sw      t0, 0x1810(t3)
    li      t0, 0x00180159
    sw      t0, 0x1810(t3)

    ; --- Linha 415: (296,29) -> (345,29) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001D0128
    sw      t0, 0x1810(t3)
    li      t0, 0x001D0159
    sw      t0, 0x1810(t3)

    ; --- Linha 416: (29,43) -> (19,72) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002B001D
    sw      t0, 0x1810(t3)
    li      t0, 0x00480013
    sw      t0, 0x1810(t3)

    ; --- Linha 417: (25,41) -> (15,71) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00290019
    sw      t0, 0x1810(t3)
    li      t0, 0x0047000F
    sw      t0, 0x1810(t3)

    ; --- Linha 418: (20,40) -> (10,69) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00280014
    sw      t0, 0x1810(t3)
    li      t0, 0x0045000A
    sw      t0, 0x1810(t3)

    ; --- Linha 419: (15,38) -> (5,68) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0026000F
    sw      t0, 0x1810(t3)
    li      t0, 0x00440005
    sw      t0, 0x1810(t3)

    ; --- Linha 420: (11,37) -> (1,66) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0025000B
    sw      t0, 0x1810(t3)
    li      t0, 0x00420001
    sw      t0, 0x1810(t3)

    ; --- Linha 421: (6,35) -> (-3,64) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00230006
    sw      t0, 0x1810(t3)
    li      t0, 0x004003FD
    sw      t0, 0x1810(t3)

    ; --- Linha 422: (1,33) -> (-8,63) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00210001
    sw      t0, 0x1810(t3)
    li      t0, 0x003F03F8
    sw      t0, 0x1810(t3)

    ; --- Linha 423: (-3,32) -> (-13,61) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002003FD
    sw      t0, 0x1810(t3)
    li      t0, 0x003D03F3
    sw      t0, 0x1810(t3)

    ; --- Linha 424: (-7,30) -> (-17,60) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001E03F9
    sw      t0, 0x1810(t3)
    li      t0, 0x003C03EF
    sw      t0, 0x1810(t3)

    ; --- Linha 425: (-17,68) -> (-4,6) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004403EF
    sw      t0, 0x1810(t3)
    li      t0, 0x000603FC
    sw      t0, 0x1810(t3)

    ; --- Linha 426: (-7,70) -> (5,8) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004603F9
    sw      t0, 0x1810(t3)
    li      t0, 0x00080005
    sw      t0, 0x1810(t3)

    ; --- Linha 427: (-2,71) -> (10,9) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004703FE
    sw      t0, 0x1810(t3)
    li      t0, 0x0009000A
    sw      t0, 0x1810(t3)

    ; --- Linha 428: (2,72) -> (15,10) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00480002
    sw      t0, 0x1810(t3)
    li      t0, 0x000A000F
    sw      t0, 0x1810(t3)

    ; --- Linha 429: (7,72) -> (19,11) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00480007
    sw      t0, 0x1810(t3)
    li      t0, 0x000B0013
    sw      t0, 0x1810(t3)

    ; --- Linha 430: (12,73) -> (24,12) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0049000C
    sw      t0, 0x1810(t3)
    li      t0, 0x000C0018
    sw      t0, 0x1810(t3)

    ; --- Linha 431: (17,74) -> (29,13) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0011
    sw      t0, 0x1810(t3)
    li      t0, 0x000D001D
    sw      t0, 0x1810(t3)

    ; --- Linha 432: (22,75) -> (34,14) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0016
    sw      t0, 0x1810(t3)
    li      t0, 0x000E0022
    sw      t0, 0x1810(t3)

    ; --- Linha 433: (358,31) -> (382,67) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x001F0166
    sw      t0, 0x1810(t3)
    li      t0, 0x0043017E
    sw      t0, 0x1810(t3)

    ; --- Linha 434: (353,34) -> (378,70) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00220161
    sw      t0, 0x1810(t3)
    li      t0, 0x0046017A
    sw      t0, 0x1810(t3)

    ; --- Linha 435: (349,36) -> (374,72) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0024015D
    sw      t0, 0x1810(t3)
    li      t0, 0x00480176
    sw      t0, 0x1810(t3)

    ; --- Linha 436: (345,39) -> (370,75) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00270159
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0172
    sw      t0, 0x1810(t3)

    ; --- Linha 437: (341,42) -> (366,78) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0155
    sw      t0, 0x1810(t3)
    li      t0, 0x004E016E
    sw      t0, 0x1810(t3)

    ; --- Linha 438: (337,45) -> (361,81) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x002D0151
    sw      t0, 0x1810(t3)
    li      t0, 0x00510169
    sw      t0, 0x1810(t3)

    ; --- Linha 439: (333,48) -> (357,84) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0030014D
    sw      t0, 0x1810(t3)
    li      t0, 0x00540165
    sw      t0, 0x1810(t3)

    ; --- Linha 440: (329,50) -> (353,86) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00320149
    sw      t0, 0x1810(t3)
    li      t0, 0x00560161
    sw      t0, 0x1810(t3)

    ; --- Linha 441: (324,53) -> (349,89) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00350144
    sw      t0, 0x1810(t3)
    li      t0, 0x0059015D
    sw      t0, 0x1810(t3)

    ; --- Linha 442: (371,57) -> (379,80) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00390173
    sw      t0, 0x1810(t3)
    li      t0, 0x0050017B
    sw      t0, 0x1810(t3)

    ; --- Linha 443: (361,61) -> (369,83) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0169
    sw      t0, 0x1810(t3)
    li      t0, 0x00530171
    sw      t0, 0x1810(t3)

    ; --- Linha 444: (357,62) -> (365,85) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0165
    sw      t0, 0x1810(t3)
    li      t0, 0x0055016D
    sw      t0, 0x1810(t3)

    ; --- Linha 445: (352,64) -> (360,87) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00400160
    sw      t0, 0x1810(t3)
    li      t0, 0x00570168
    sw      t0, 0x1810(t3)

    ; --- Linha 446: (347,66) -> (355,88) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0042015B
    sw      t0, 0x1810(t3)
    li      t0, 0x00580163
    sw      t0, 0x1810(t3)

    ; --- Linha 447: (343,67) -> (351,90) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00430157
    sw      t0, 0x1810(t3)
    li      t0, 0x005A015F
    sw      t0, 0x1810(t3)

    ; --- Linha 448: (338,69) -> (346,92) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x00450152
    sw      t0, 0x1810(t3)
    li      t0, 0x005C015A
    sw      t0, 0x1810(t3)

    ; --- Linha 449: (333,71) -> (341,93) ---
    li      t0, 0x40FFFFFF
    sw      t0, 0x1810(t3)
    li      t0, 0x0047014D
    sw      t0, 0x1810(t3)
    li      t0, 0x005D0155
    sw      t0, 0x1810(t3)

    ; --- Linha 450: (99,-2) -> (254,-3) ---
    li      t0, 0x408000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x03FE0063
    sw      t0, 0x1810(t3)
    li      t0, 0x03FD00FE
    sw      t0, 0x1810(t3)

    ; --- Linha 451: (99,2) -> (254,1) ---
    li      t0, 0x408000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00020063
    sw      t0, 0x1810(t3)
    li      t0, 0x000100FE
    sw      t0, 0x1810(t3)

    ; --- Linha 452: (99,7) -> (254,6) ---
    li      t0, 0x408000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00070063
    sw      t0, 0x1810(t3)
    li      t0, 0x000600FE
    sw      t0, 0x1810(t3)

    ; --- Linha 453: (99,12) -> (254,11) ---
    li      t0, 0x408000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x000C0063
    sw      t0, 0x1810(t3)
    li      t0, 0x000B00FE
    sw      t0, 0x1810(t3)

    ; --- Linha 454: (99,17) -> (254,16) ---
    li      t0, 0x408000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00110063
    sw      t0, 0x1810(t3)
    li      t0, 0x001000FE
    sw      t0, 0x1810(t3)

    ; --- Linha 455: (99,22) -> (254,21) ---
    li      t0, 0x408000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00160063
    sw      t0, 0x1810(t3)
    li      t0, 0x001500FE
    sw      t0, 0x1810(t3)

    ; --- Linha 456: (99,27) -> (254,25) ---
    li      t0, 0x408000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0063
    sw      t0, 0x1810(t3)
    li      t0, 0x001900FE
    sw      t0, 0x1810(t3)

    ; --- Linha 457: (99,32) -> (254,30) ---
    li      t0, 0x408000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00200063
    sw      t0, 0x1810(t3)
    li      t0, 0x001E00FE
    sw      t0, 0x1810(t3)

    ; --- Linha 458: (99,37) -> (254,35) ---
    li      t0, 0x408000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00250063
    sw      t0, 0x1810(t3)
    li      t0, 0x002300FE
    sw      t0, 0x1810(t3)

    ; --- Linha 459: (99,42) -> (254,40) ---
    li      t0, 0x408000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0063
    sw      t0, 0x1810(t3)
    li      t0, 0x002800FE
    sw      t0, 0x1810(t3)

    ; --- Linha 460: (99,47) -> (254,45) ---
    li      t0, 0x408000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x002F0063
    sw      t0, 0x1810(t3)
    li      t0, 0x002D00FE
    sw      t0, 0x1810(t3)

    ; --- Linha 461: (97,96) -> (96,254) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600061
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE0060
    sw      t0, 0x1810(t3)

    ; --- Linha 462: (92,96) -> (91,254) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x0060005C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE005B
    sw      t0, 0x1810(t3)

    ; --- Linha 463: (87,96) -> (86,254) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600057
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE0056
    sw      t0, 0x1810(t3)

    ; --- Linha 464: (82,96) -> (81,254) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600052
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE0051
    sw      t0, 0x1810(t3)

    ; --- Linha 465: (77,96) -> (76,254) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x0060004D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE004C
    sw      t0, 0x1810(t3)

    ; --- Linha 466: (72,96) -> (71,254) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600048
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE0047
    sw      t0, 0x1810(t3)

    ; --- Linha 467: (67,96) -> (66,254) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600043
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE0042
    sw      t0, 0x1810(t3)

    ; --- Linha 468: (63,96) -> (62,254) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x0060003F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE003E
    sw      t0, 0x1810(t3)

    ; --- Linha 469: (58,96) -> (57,254) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x0060003A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE0039
    sw      t0, 0x1810(t3)

    ; --- Linha 470: (53,96) -> (52,254) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600035
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE0034
    sw      t0, 0x1810(t3)

    ; --- Linha 471: (48,96) -> (47,254) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600030
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE002F
    sw      t0, 0x1810(t3)

    ; --- Linha 472: (43,96) -> (42,254) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x0060002B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE002A
    sw      t0, 0x1810(t3)

    ; --- Linha 473: (38,96) -> (37,254) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600026
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE0025
    sw      t0, 0x1810(t3)

    ; --- Linha 474: (33,96) -> (32,254) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00600021
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE0020
    sw      t0, 0x1810(t3)

    ; --- Linha 475: (28,96) -> (27,254) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x0060001C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE001B
    sw      t0, 0x1810(t3)

    ; --- Linha 476: (255,249) -> (256,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00F900FF
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00650100
    sw      t0, 0x1810(t3)

    ; --- Linha 477: (260,249) -> (261,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00F90104
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00650105
    sw      t0, 0x1810(t3)

    ; --- Linha 478: (265,249) -> (266,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00F90109
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0065010A
    sw      t0, 0x1810(t3)

    ; --- Linha 479: (270,249) -> (271,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00F9010E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0065010F
    sw      t0, 0x1810(t3)

    ; --- Linha 480: (275,249) -> (276,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00F90113
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00650114
    sw      t0, 0x1810(t3)

    ; --- Linha 481: (280,249) -> (281,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00F90118
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00650119
    sw      t0, 0x1810(t3)

    ; --- Linha 482: (285,249) -> (286,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00F9011D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0065011E
    sw      t0, 0x1810(t3)

    ; --- Linha 483: (290,250) -> (291,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA0122
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00650123
    sw      t0, 0x1810(t3)

    ; --- Linha 484: (294,250) -> (296,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA0126
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00650128
    sw      t0, 0x1810(t3)

    ; --- Linha 485: (299,250) -> (301,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA012B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0065012D
    sw      t0, 0x1810(t3)

    ; --- Linha 486: (304,250) -> (306,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA0130
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00650132
    sw      t0, 0x1810(t3)

    ; --- Linha 487: (309,250) -> (311,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA0135
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00650137
    sw      t0, 0x1810(t3)

    ; --- Linha 488: (314,250) -> (316,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA013A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0065013C
    sw      t0, 0x1810(t3)

    ; --- Linha 489: (319,250) -> (321,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA013F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00650141
    sw      t0, 0x1810(t3)

    ; --- Linha 490: (324,250) -> (326,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA0144
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00650146
    sw      t0, 0x1810(t3)

    ; --- Linha 491: (99,77) -> (255,75) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0063
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004B00FF
    sw      t0, 0x1810(t3)

    ; --- Linha 492: (99,82) -> (255,80) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00520063
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005000FF
    sw      t0, 0x1810(t3)

    ; --- Linha 493: (99,87) -> (255,85) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00570063
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005500FF
    sw      t0, 0x1810(t3)

    ; --- Linha 494: (99,92) -> (255,90) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x005C0063
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00FF
    sw      t0, 0x1810(t3)

    ; --- Linha 495: (99,97) -> (255,95) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00610063
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00FF
    sw      t0, 0x1810(t3)

    ; --- Linha 496: (99,102) -> (255,100) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00660063
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006400FF
    sw      t0, 0x1810(t3)

    ; --- Linha 497: (99,107) -> (255,105) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x006B0063
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006900FF
    sw      t0, 0x1810(t3)

    ; --- Linha 498: (99,112) -> (255,110) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00700063
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006E00FF
    sw      t0, 0x1810(t3)

    ; --- Linha 499: (99,117) -> (255,115) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00750063
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007300FF
    sw      t0, 0x1810(t3)

    ; --- Linha 500: (99,122) -> (255,120) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x007A0063
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007800FF
    sw      t0, 0x1810(t3)

    ; --- Linha 501: (99,127) -> (255,125) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x007F0063
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00FF
    sw      t0, 0x1810(t3)

    ; --- Linha 502: (99,132) -> (255,130) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00840063
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008200FF
    sw      t0, 0x1810(t3)

    ; --- Linha 503: (99,137) -> (255,135) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00890063
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008700FF
    sw      t0, 0x1810(t3)

    ; --- Linha 504: (99,142) -> (255,140) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0063
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00FF
    sw      t0, 0x1810(t3)

    ; --- Linha 505: (99,147) -> (255,145) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00930063
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009100FF
    sw      t0, 0x1810(t3)

    ; --- Linha 506: (119,126) -> (268,227) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x007E0077
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E3010C
    sw      t0, 0x1810(t3)

    ; --- Linha 507: (116,130) -> (265,231) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00820074
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00E70109
    sw      t0, 0x1810(t3)

    ; --- Linha 508: (114,134) -> (263,235) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00860072
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EB0107
    sw      t0, 0x1810(t3)

    ; --- Linha 509: (111,138) -> (260,239) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x008A006F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00EF0104
    sw      t0, 0x1810(t3)

    ; --- Linha 510: (108,142) -> (257,243) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x008E006C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F30101
    sw      t0, 0x1810(t3)

    ; --- Linha 511: (105,146) -> (254,247) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00920069
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F700FE
    sw      t0, 0x1810(t3)

    ; --- Linha 512: (102,150) -> (251,251) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00960066
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00FB00FB
    sw      t0, 0x1810(t3)

    ; --- Linha 513: (100,155) -> (249,256) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0064
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x010000F9
    sw      t0, 0x1810(t3)

    ; --- Linha 514: (97,159) -> (246,260) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0061
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x010400F6
    sw      t0, 0x1810(t3)

    ; --- Linha 515: (94,163) -> (243,264) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3005E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x010800F3
    sw      t0, 0x1810(t3)

    ; --- Linha 516: (91,167) -> (240,268) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A7005B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x010C00F0
    sw      t0, 0x1810(t3)

    ; --- Linha 517: (88,171) -> (237,272) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0058
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x011000ED
    sw      t0, 0x1810(t3)

    ; --- Linha 518: (85,175) -> (234,276) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF0055
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x011400EA
    sw      t0, 0x1810(t3)

    ; --- Linha 519: (83,179) -> (232,280) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B30053
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x011800E8
    sw      t0, 0x1810(t3)

    ; --- Linha 520: (80,183) -> (229,284) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B70050
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x011C00E5
    sw      t0, 0x1810(t3)

    ; --- Linha 521: (80,239) -> (220,120) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00EF0050
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007800DC
    sw      t0, 0x1810(t3)

    ; --- Linha 522: (84,243) -> (223,124) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00F30054
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C00DF
    sw      t0, 0x1810(t3)

    ; --- Linha 523: (87,246) -> (226,127) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00F60057
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00E2
    sw      t0, 0x1810(t3)

    ; --- Linha 524: (90,250) -> (230,131) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00FA005A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008300E6
    sw      t0, 0x1810(t3)

    ; --- Linha 525: (93,254) -> (233,135) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00FE005D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008700E9
    sw      t0, 0x1810(t3)

    ; --- Linha 526: (97,258) -> (236,139) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x01020061
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00EC
    sw      t0, 0x1810(t3)

    ; --- Linha 527: (100,262) -> (239,143) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x01060064
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00EF
    sw      t0, 0x1810(t3)

    ; --- Linha 528: (103,266) -> (243,147) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x010A0067
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009300F3
    sw      t0, 0x1810(t3)

    ; --- Linha 529: (106,269) -> (246,150) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x010D006A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009600F6
    sw      t0, 0x1810(t3)

    ; --- Linha 530: (109,273) -> (249,154) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x0111006D
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009A00F9
    sw      t0, 0x1810(t3)

    ; --- Linha 531: (113,277) -> (252,158) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x01150071
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009E00FC
    sw      t0, 0x1810(t3)

    ; --- Linha 532: (116,281) -> (255,162) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x01190074
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200FF
    sw      t0, 0x1810(t3)

    ; --- Linha 533: (119,285) -> (259,166) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x011D0077
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60103
    sw      t0, 0x1810(t3)

    ; --- Linha 534: (122,288) -> (262,169) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x0120007A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90106
    sw      t0, 0x1810(t3)

    ; --- Linha 535: (126,292) -> (265,173) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x0124007E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0109
    sw      t0, 0x1810(t3)

    ; --- Linha 536: (57,62) -> (133,126) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0039
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007E0085
    sw      t0, 0x1810(t3)

    ; --- Linha 537: (54,66) -> (129,130) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00420036
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00820081
    sw      t0, 0x1810(t3)

    ; --- Linha 538: (51,69) -> (126,134) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00450033
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0086007E
    sw      t0, 0x1810(t3)

    ; --- Linha 539: (47,73) -> (123,138) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x0049002F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008A007B
    sw      t0, 0x1810(t3)

    ; --- Linha 540: (44,77) -> (120,142) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x004D002C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0078
    sw      t0, 0x1810(t3)

    ; --- Linha 541: (41,81) -> (116,145) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00510029
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00910074
    sw      t0, 0x1810(t3)

    ; --- Linha 542: (38,85) -> (113,149) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00550026
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00950071
    sw      t0, 0x1810(t3)

    ; --- Linha 543: (35,89) -> (110,153) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00590023
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0099006E
    sw      t0, 0x1810(t3)

    ; --- Linha 544: (31,92) -> (107,157) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x005C001F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x009D006B
    sw      t0, 0x1810(t3)

    ; --- Linha 545: (28,96) -> (104,161) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x0060001C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10068
    sw      t0, 0x1810(t3)

    ; --- Linha 546: (25,100) -> (100,164) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00640019
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40064
    sw      t0, 0x1810(t3)

    ; --- Linha 547: (22,104) -> (97,168) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00680016
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A80061
    sw      t0, 0x1810(t3)

    ; --- Linha 548: (18,108) -> (94,172) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x006C0012
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC005E
    sw      t0, 0x1810(t3)

    ; --- Linha 549: (15,111) -> (91,176) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x006F000F
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B0005B
    sw      t0, 0x1810(t3)

    ; --- Linha 550: (12,115) -> (87,180) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x0073000C
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B40057
    sw      t0, 0x1810(t3)

    ; --- Linha 551: (4,138) -> (88,66) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0004
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00420058
    sw      t0, 0x1810(t3)

    ; --- Linha 552: (7,142) -> (92,70) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0007
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0046005C
    sw      t0, 0x1810(t3)

    ; --- Linha 553: (10,146) -> (95,74) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x0092000A
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004A005F
    sw      t0, 0x1810(t3)

    ; --- Linha 554: (14,150) -> (98,78) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x0096000E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0062
    sw      t0, 0x1810(t3)

    ; --- Linha 555: (17,154) -> (101,82) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x009A0011
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00520065
    sw      t0, 0x1810(t3)

    ; --- Linha 556: (20,157) -> (105,85) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0014
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00550069
    sw      t0, 0x1810(t3)

    ; --- Linha 557: (23,161) -> (108,89) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10017
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0059006C
    sw      t0, 0x1810(t3)

    ; --- Linha 558: (27,165) -> (111,93) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A5001B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005D006F
    sw      t0, 0x1810(t3)

    ; --- Linha 559: (30,169) -> (114,97) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A9001E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00610072
    sw      t0, 0x1810(t3)

    ; --- Linha 560: (33,173) -> (117,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0021
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00650075
    sw      t0, 0x1810(t3)

    ; --- Linha 561: (36,176) -> (121,104) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B00024
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00680079
    sw      t0, 0x1810(t3)

    ; --- Linha 562: (39,180) -> (124,108) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B40027
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006C007C
    sw      t0, 0x1810(t3)

    ; --- Linha 563: (43,184) -> (127,112) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B8002B
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0070007F
    sw      t0, 0x1810(t3)

    ; --- Linha 564: (46,188) -> (130,116) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC002E
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00740082
    sw      t0, 0x1810(t3)

    ; --- Linha 565: (49,192) -> (134,120) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00C00031
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00780086
    sw      t0, 0x1810(t3)

    ; --- Linha 566: (233,72) -> (331,114) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x004800E9
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0072014B
    sw      t0, 0x1810(t3)

    ; --- Linha 567: (231,76) -> (329,119) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x004C00E7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00770149
    sw      t0, 0x1810(t3)

    ; --- Linha 568: (229,81) -> (327,124) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x005100E5
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x007C0147
    sw      t0, 0x1810(t3)

    ; --- Linha 569: (227,86) -> (325,128) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x005600E3
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00800145
    sw      t0, 0x1810(t3)

    ; --- Linha 570: (225,90) -> (323,133) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x005A00E1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00850143
    sw      t0, 0x1810(t3)

    ; --- Linha 571: (223,95) -> (321,137) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00DF
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00890141
    sw      t0, 0x1810(t3)

    ; --- Linha 572: (221,99) -> (319,142) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x006300DD
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x008E013F
    sw      t0, 0x1810(t3)

    ; --- Linha 573: (220,104) -> (317,147) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x006800DC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0093013D
    sw      t0, 0x1810(t3)

    ; --- Linha 574: (218,109) -> (315,151) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x006D00DA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0097013B
    sw      t0, 0x1810(t3)

    ; --- Linha 575: (214,118) -> (311,160) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x007600D6
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A00137
    sw      t0, 0x1810(t3)

    ; --- Linha 576: (212,122) -> (309,165) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x007A00D4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A50135
    sw      t0, 0x1810(t3)

    ; --- Linha 577: (210,127) -> (307,169) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00D2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90133
    sw      t0, 0x1810(t3)

    ; --- Linha 578: (208,132) -> (305,174) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x008400D0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0131
    sw      t0, 0x1810(t3)

    ; --- Linha 579: (206,136) -> (303,179) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x008800CE
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00B3012F
    sw      t0, 0x1810(t3)

    ; --- Linha 580: (208,141) -> (276,70) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00D0
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00460114
    sw      t0, 0x1810(t3)

    ; --- Linha 581: (212,144) -> (279,73) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x009000D4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00490117
    sw      t0, 0x1810(t3)

    ; --- Linha 582: (215,148) -> (283,77) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x009400D7
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x004D011B
    sw      t0, 0x1810(t3)

    ; --- Linha 583: (219,151) -> (287,80) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x009700DB
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x0050011F
    sw      t0, 0x1810(t3)

    ; --- Linha 584: (223,155) -> (290,84) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00DF
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00540122
    sw      t0, 0x1810(t3)

    ; --- Linha 585: (226,158) -> (294,87) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x009E00E2
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00570126
    sw      t0, 0x1810(t3)

    ; --- Linha 586: (230,162) -> (297,91) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200E6
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005B0129
    sw      t0, 0x1810(t3)

    ; --- Linha 587: (234,165) -> (301,94) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500EA
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x005E012D
    sw      t0, 0x1810(t3)

    ; --- Linha 588: (237,168) -> (305,97) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800ED
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00610131
    sw      t0, 0x1810(t3)

    ; --- Linha 589: (241,172) -> (308,101) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00F1
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00650134
    sw      t0, 0x1810(t3)

    ; --- Linha 590: (244,175) -> (312,104) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00F4
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00680138
    sw      t0, 0x1810(t3)

    ; --- Linha 591: (248,179) -> (315,108) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B300F8
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006C013B
    sw      t0, 0x1810(t3)

    ; --- Linha 592: (252,182) -> (319,111) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B600FC
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x006F013F
    sw      t0, 0x1810(t3)

    ; --- Linha 593: (255,186) -> (323,115) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00FF
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00730143
    sw      t0, 0x1810(t3)

    ; --- Linha 594: (259,189) -> (326,118) ---
    li      t0, 0x528000FF
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD0103
    sw      t0, 0x1810(t3)
    li      t0, 0xFF0000
    sw      t0, 0x1810(t3)
    li      t0, 0x00760146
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