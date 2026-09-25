.psx
.create "\RelPSX\FaceAnim.exe", 0x80010000-0x800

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
; Inicializacao da GPU
; ============================================================
    lui     t3, 0x1F80                  ; IO_BASE (permanece fixo no resto do programa)

    li      t0, 0x00000000
    sw      t0, 0x1814(t3)              ; Reset GPU
    li      t0, 0x03000000
    sw      t0, 0x1814(t3)              ; Display Enable
    li      t0, 0x08000001
    sw      t0, 0x1814(t3)              ; Display Mode 320x240 16bpp NTSC
    li      t0, 0x06C60260
    sw      t0, 0x1814(t3)              ; H Display Range
    li      t0, 0x07042018
    sw      t0, 0x1814(t3)              ; V Display Range

    li      t0, 0xE1000400
    sw      t0, 0x1810(t3)                  ; Texpage
    li      t0, 0xE3000000
    sw      t0, 0x1810(t3)                  ; Drawing Area TL
    li      t0, 0xE403BD3F
    sw      t0, 0x1810(t3)                  ; Drawing Area BR
    li      t0, 0xE5000000
    sw      t0, 0x1810(t3)                  ; Drawing Offset

    li      sp, 0x801FFF00

    li      s0, 0                       ; s0 = indice do frame atual
    li      s1, 0                       ; s1 = contador de VBlanks no frame atual

; ============================================================
; Loop principal de animacao
; ============================================================
MainLoop:
    jal     WaitVBlank
    nop

    li      t0, 0x02000000              ; Fill Rectangle, preto (limpa a tela)
    sw      t0, 0x1810(t3)
    li      t0, 0x00000000
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00140              ; 320x240
    sw      t0, 0x1810(t3)

    la      t1, FrameTable
    sll     t2, s0, 2
    addu    t1, t1, t2
    lw      t4, 0(t1)
    jalr    t4                          ; desenha o frame atual (FrameNNNN)
    nop

    addiu   s1, s1, 1
    li      t5, 6          ; quantos VBlanks cada frame fica visivel
    slt     t6, s1, t5
    bne     t6, zero, MainLoop
    nop

    li      s1, 0
    addiu   s0, s0, 1
    li      t5, 8
    slt     t6, s0, t5
    bne     t6, zero, MainLoop
    nop
    li      s0, 0
    j       MainLoop
    nop

; ============================================================
; Espera 1 VBlank via polling de I_STAT (bit0 = IRQ0 VBLANK)
; ============================================================
WaitVBlank:
WaitVBlankLoop:
    lw      t1, 0x1070(t3)
    andi    t1, t1, 0x0001
    beq     t1, zero, WaitVBlankLoop
    nop
    li      t1, 0xFFFFFFFE              ; ack: escreve 0 no bit0, 1 nos demais (sem alterar)
    sw      t1, 0x1070(t3)
    jr      ra
    nop

; ============================================================
; Tabela de ponteiros para as sub-rotinas de cada frame
; ============================================================
FrameTable:
    .dw Frame0000
    .dw Frame0001
    .dw Frame0002
    .dw Frame0003
    .dw Frame0004
    .dw Frame0005
    .dw Frame0006
    .dw Frame0007

Frame0000:  ; manual_0
    ; poligono 0: (105,72) (99,67) (99,59) cor=(75,72,72)
    li      t0, 0x2048484B
    sw      t0, 0x1810(t3)
    li      t0, 0x00480069
    sw      t0, 0x1810(t3)
    li      t0, 0x00430063
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0063
    sw      t0, 0x1810(t3)
    ; poligono 1: (153,158) (145,156) (161,99) cor=(50,25,20)
    li      t0, 0x20141932
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0099
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0091
    sw      t0, 0x1810(t3)
    li      t0, 0x006300A1
    sw      t0, 0x1810(t3)
    ; poligono 2: (106,114) (105,101) (113,99) cor=(66,56,50)
    li      t0, 0x20323842
    sw      t0, 0x1810(t3)
    li      t0, 0x0072006A
    sw      t0, 0x1810(t3)
    li      t0, 0x00650069
    sw      t0, 0x1810(t3)
    li      t0, 0x00630071
    sw      t0, 0x1810(t3)
    ; poligono 3: (105,101) (106,114) (98,78) cor=(60,55,48)
    li      t0, 0x2030373C
    sw      t0, 0x1810(t3)
    li      t0, 0x00650069
    sw      t0, 0x1810(t3)
    li      t0, 0x0072006A
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0062
    sw      t0, 0x1810(t3)
    ; poligono 4: (106,114) (108,127) (98,78) cor=(66,55,51)
    li      t0, 0x20333742
    sw      t0, 0x1810(t3)
    li      t0, 0x0072006A
    sw      t0, 0x1810(t3)
    li      t0, 0x007F006C
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0062
    sw      t0, 0x1810(t3)
    ; poligono 5: (220,121) (217,135) (187,101) cor=(58,38,31)
    li      t0, 0x201F263A
    sw      t0, 0x1810(t3)
    li      t0, 0x007900DC
    sw      t0, 0x1810(t3)
    li      t0, 0x008700D9
    sw      t0, 0x1810(t3)
    li      t0, 0x006500BB
    sw      t0, 0x1810(t3)
    ; poligono 6: (195,77) (196,54) (208,62) cor=(47,30,29)
    li      t0, 0x201D1E2F
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C3
    sw      t0, 0x1810(t3)
    li      t0, 0x003600C4
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00D0
    sw      t0, 0x1810(t3)
    ; poligono 7: (190,99) (220,121) (187,101) cor=(46,30,22)
    li      t0, 0x20161E2E
    sw      t0, 0x1810(t3)
    li      t0, 0x006300BE
    sw      t0, 0x1810(t3)
    li      t0, 0x007900DC
    sw      t0, 0x1810(t3)
    li      t0, 0x006500BB
    sw      t0, 0x1810(t3)
    ; poligono 8: (99,67) (100,74) (98,78) cor=(50,46,52)
    li      t0, 0x20342E32
    sw      t0, 0x1810(t3)
    li      t0, 0x00430063
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0064
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0062
    sw      t0, 0x1810(t3)
    ; poligono 9: (105,72) (100,74) (99,67) cor=(58,54,59)
    li      t0, 0x203B363A
    sw      t0, 0x1810(t3)
    li      t0, 0x00480069
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0064
    sw      t0, 0x1810(t3)
    li      t0, 0x00430063
    sw      t0, 0x1810(t3)
    ; poligono 10: (161,47) (155,76) (141,46) cor=(55,39,33)
    li      t0, 0x20212737
    sw      t0, 0x1810(t3)
    li      t0, 0x002F00A1
    sw      t0, 0x1810(t3)
    li      t0, 0x004C009B
    sw      t0, 0x1810(t3)
    li      t0, 0x002E008D
    sw      t0, 0x1810(t3)
    ; poligono 11: (105,101) (110,98) (113,99) cor=(47,46,43)
    li      t0, 0x202B2E2F
    sw      t0, 0x1810(t3)
    li      t0, 0x00650069
    sw      t0, 0x1810(t3)
    li      t0, 0x0062006E
    sw      t0, 0x1810(t3)
    li      t0, 0x00630071
    sw      t0, 0x1810(t3)
    ; poligono 12: (100,82) (105,101) (98,78) cor=(106,103,103)
    li      t0, 0x2067676A
    sw      t0, 0x1810(t3)
    li      t0, 0x00520064
    sw      t0, 0x1810(t3)
    li      t0, 0x00650069
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0062
    sw      t0, 0x1810(t3)
    ; poligono 13: (108,127) (131,155) (111,141) cor=(70,55,53)
    li      t0, 0x20353746
    sw      t0, 0x1810(t3)
    li      t0, 0x007F006C
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0083
    sw      t0, 0x1810(t3)
    li      t0, 0x008D006F
    sw      t0, 0x1810(t3)
    ; poligono 14: (216,72) (202,82) (208,62) cor=(36,30,25)
    li      t0, 0x20191E24
    sw      t0, 0x1810(t3)
    li      t0, 0x004800D8
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CA
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00D0
    sw      t0, 0x1810(t3)
    ; poligono 15: (202,82) (195,77) (208,62) cor=(45,32,30)
    li      t0, 0x201E202D
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CA
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C3
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00D0
    sw      t0, 0x1810(t3)
    ; poligono 16: (220,82) (202,82) (216,72) cor=(36,29,27)
    li      t0, 0x201B1D24
    sw      t0, 0x1810(t3)
    li      t0, 0x005200DC
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CA
    sw      t0, 0x1810(t3)
    li      t0, 0x004800D8
    sw      t0, 0x1810(t3)
    ; poligono 17: (202,82) (220,82) (222,95) cor=(37,27,26)
    li      t0, 0x201A1B25
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CA
    sw      t0, 0x1810(t3)
    li      t0, 0x005200DC
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00DE
    sw      t0, 0x1810(t3)
    ; poligono 18: (196,54) (184,74) (179,49) cor=(52,38,31)
    li      t0, 0x201F2634
    sw      t0, 0x1810(t3)
    li      t0, 0x003600C4
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x003100B3
    sw      t0, 0x1810(t3)
    ; poligono 19: (195,77) (184,74) (196,54) cor=(50,36,28)
    li      t0, 0x201C2432
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C3
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x003600C4
    sw      t0, 0x1810(t3)
    ; poligono 20: (184,74) (195,77) (191,81) cor=(23,16,14)
    li      t0, 0x200E1017
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C3
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BF
    sw      t0, 0x1810(t3)
    ; poligono 21: (221,107) (190,99) (222,95) cor=(53,40,32)
    li      t0, 0x20202835
    sw      t0, 0x1810(t3)
    li      t0, 0x006B00DD
    sw      t0, 0x1810(t3)
    li      t0, 0x006300BE
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00DE
    sw      t0, 0x1810(t3)
    ; poligono 22: (190,99) (221,107) (220,121) cor=(56,40,33)
    li      t0, 0x20212838
    sw      t0, 0x1810(t3)
    li      t0, 0x006300BE
    sw      t0, 0x1810(t3)
    li      t0, 0x006B00DD
    sw      t0, 0x1810(t3)
    li      t0, 0x007900DC
    sw      t0, 0x1810(t3)
    ; poligono 23: (217,135) (183,102) (187,101) cor=(47,31,23)
    li      t0, 0x20171F2F
    sw      t0, 0x1810(t3)
    li      t0, 0x008700D9
    sw      t0, 0x1810(t3)
    li      t0, 0x006600B7
    sw      t0, 0x1810(t3)
    li      t0, 0x006500BB
    sw      t0, 0x1810(t3)
    ; poligono 24: (183,102) (186,98) (187,101) cor=(23,8,7)
    li      t0, 0x20070817
    sw      t0, 0x1810(t3)
    li      t0, 0x006600B7
    sw      t0, 0x1810(t3)
    li      t0, 0x006200BA
    sw      t0, 0x1810(t3)
    li      t0, 0x006500BB
    sw      t0, 0x1810(t3)
    ; poligono 25: (211,149) (183,102) (217,135) cor=(59,39,32)
    li      t0, 0x2020273B
    sw      t0, 0x1810(t3)
    li      t0, 0x009500D3
    sw      t0, 0x1810(t3)
    li      t0, 0x006600B7
    sw      t0, 0x1810(t3)
    li      t0, 0x008700D9
    sw      t0, 0x1810(t3)
    ; poligono 26: (183,102) (211,149) (179,102) cor=(51,31,24)
    li      t0, 0x20181F33
    sw      t0, 0x1810(t3)
    li      t0, 0x006600B7
    sw      t0, 0x1810(t3)
    li      t0, 0x009500D3
    sw      t0, 0x1810(t3)
    li      t0, 0x006600B3
    sw      t0, 0x1810(t3)
    ; poligono 27: (151,161) (145,156) (153,158) cor=(33,20,13)
    li      t0, 0x200D1421
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10097
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0091
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0099
    sw      t0, 0x1810(t3)
    ; poligono 28: (139,171) (135,191) (129,186) cor=(32,21,18)
    li      t0, 0x20121520
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008B
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF0087
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA0081
    sw      t0, 0x1810(t3)
    ; poligono 29: (135,191) (139,171) (145,194) cor=(26,15,10)
    li      t0, 0x200A0F1A
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF0087
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008B
    sw      t0, 0x1810(t3)
    li      t0, 0x00C20091
    sw      t0, 0x1810(t3)
    ; poligono 30: (128,98) (131,155) (108,127) cor=(61,40,40)
    li      t0, 0x2028283D
    sw      t0, 0x1810(t3)
    li      t0, 0x00620080
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0083
    sw      t0, 0x1810(t3)
    li      t0, 0x007F006C
    sw      t0, 0x1810(t3)
    ; poligono 31: (145,156) (128,98) (161,99) cor=(50,31,26)
    li      t0, 0x201A1F32
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0091
    sw      t0, 0x1810(t3)
    li      t0, 0x00620080
    sw      t0, 0x1810(t3)
    li      t0, 0x006300A1
    sw      t0, 0x1810(t3)
    ; poligono 32: (131,155) (128,98) (145,156) cor=(56,32,29)
    li      t0, 0x201D2038
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0083
    sw      t0, 0x1810(t3)
    li      t0, 0x00620080
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0091
    sw      t0, 0x1810(t3)
    ; poligono 33: (125,46) (114,73) (112,48) cor=(40,29,28)
    li      t0, 0x201C1D28
    sw      t0, 0x1810(t3)
    li      t0, 0x002E007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00490072
    sw      t0, 0x1810(t3)
    li      t0, 0x00300070
    sw      t0, 0x1810(t3)
    ; poligono 34: (114,73) (103,52) (112,48) cor=(48,41,42)
    li      t0, 0x202A2930
    sw      t0, 0x1810(t3)
    li      t0, 0x00490072
    sw      t0, 0x1810(t3)
    li      t0, 0x00340067
    sw      t0, 0x1810(t3)
    li      t0, 0x00300070
    sw      t0, 0x1810(t3)
    ; poligono 35: (103,52) (114,73) (99,59) cor=(59,52,53)
    li      t0, 0x2035343B
    sw      t0, 0x1810(t3)
    li      t0, 0x00340067
    sw      t0, 0x1810(t3)
    li      t0, 0x00490072
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0063
    sw      t0, 0x1810(t3)
    ; poligono 36: (114,73) (105,72) (99,59) cor=(69,63,64)
    li      t0, 0x20403F45
    sw      t0, 0x1810(t3)
    li      t0, 0x00490072
    sw      t0, 0x1810(t3)
    li      t0, 0x00480069
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0063
    sw      t0, 0x1810(t3)
    ; poligono 37: (155,76) (126,75) (141,46) cor=(59,43,37)
    li      t0, 0x20252B3B
    sw      t0, 0x1810(t3)
    li      t0, 0x004C009B
    sw      t0, 0x1810(t3)
    li      t0, 0x004B007E
    sw      t0, 0x1810(t3)
    li      t0, 0x002E008D
    sw      t0, 0x1810(t3)
    ; poligono 38: (128,84) (126,75) (155,76) cor=(57,36,32)
    li      t0, 0x20202439
    sw      t0, 0x1810(t3)
    li      t0, 0x00540080
    sw      t0, 0x1810(t3)
    li      t0, 0x004B007E
    sw      t0, 0x1810(t3)
    li      t0, 0x004C009B
    sw      t0, 0x1810(t3)
    ; poligono 39: (141,46) (126,75) (125,46) cor=(47,33,26)
    li      t0, 0x201A212F
    sw      t0, 0x1810(t3)
    li      t0, 0x002E008D
    sw      t0, 0x1810(t3)
    li      t0, 0x004B007E
    sw      t0, 0x1810(t3)
    li      t0, 0x002E007D
    sw      t0, 0x1810(t3)
    ; poligono 40: (126,75) (114,73) (125,46) cor=(53,38,36)
    li      t0, 0x20242635
    sw      t0, 0x1810(t3)
    li      t0, 0x004B007E
    sw      t0, 0x1810(t3)
    li      t0, 0x00490072
    sw      t0, 0x1810(t3)
    li      t0, 0x002E007D
    sw      t0, 0x1810(t3)
    ; poligono 41: (106,95) (108,96) (105,101) cor=(51,49,43)
    li      t0, 0x202B3133
    sw      t0, 0x1810(t3)
    li      t0, 0x005F006A
    sw      t0, 0x1810(t3)
    li      t0, 0x0060006C
    sw      t0, 0x1810(t3)
    li      t0, 0x00650069
    sw      t0, 0x1810(t3)
    ; poligono 42: (108,96) (110,98) (105,101) cor=(55,53,49)
    li      t0, 0x20313537
    sw      t0, 0x1810(t3)
    li      t0, 0x0060006C
    sw      t0, 0x1810(t3)
    li      t0, 0x0062006E
    sw      t0, 0x1810(t3)
    li      t0, 0x00650069
    sw      t0, 0x1810(t3)
    ; poligono 43: (100,74) (100,77) (98,78) cor=(47,44,45)
    li      t0, 0x202D2C2F
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0064
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0064
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0062
    sw      t0, 0x1810(t3)
    ; poligono 44: (100,77) (100,82) (98,78) cor=(65,62,62)
    li      t0, 0x203E3E41
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0064
    sw      t0, 0x1810(t3)
    li      t0, 0x00520064
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0062
    sw      t0, 0x1810(t3)
    ; poligono 45: (190,99) (198,85) (222,95) cor=(50,36,29)
    li      t0, 0x201D2432
    sw      t0, 0x1810(t3)
    li      t0, 0x006300BE
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C6
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00DE
    sw      t0, 0x1810(t3)
    ; poligono 46: (198,85) (202,82) (222,95) cor=(45,37,33)
    li      t0, 0x2021252D
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C6
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CA
    sw      t0, 0x1810(t3)
    li      t0, 0x005F00DE
    sw      t0, 0x1810(t3)
    ; poligono 47: (198,85) (190,99) (191,81) cor=(41,26,21)
    li      t0, 0x20151A29
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C6
    sw      t0, 0x1810(t3)
    li      t0, 0x006300BE
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BF
    sw      t0, 0x1810(t3)
    ; poligono 48: (195,77) (198,85) (191,81) cor=(20,13,11)
    li      t0, 0x200B0D14
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C3
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C6
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BF
    sw      t0, 0x1810(t3)
    ; poligono 49: (202,82) (198,85) (195,77) cor=(25,17,13)
    li      t0, 0x200D1119
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CA
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C6
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C3
    sw      t0, 0x1810(t3)
    ; poligono 50: (184,74) (170,74) (179,49) cor=(55,39,33)
    li      t0, 0x20212737
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00AA
    sw      t0, 0x1810(t3)
    li      t0, 0x003100B3
    sw      t0, 0x1810(t3)
    ; poligono 51: (170,74) (161,47) (179,49) cor=(56,40,32)
    li      t0, 0x20202838
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00AA
    sw      t0, 0x1810(t3)
    li      t0, 0x002F00A1
    sw      t0, 0x1810(t3)
    li      t0, 0x003100B3
    sw      t0, 0x1810(t3)
    ; poligono 52: (161,47) (170,74) (155,76) cor=(56,40,32)
    li      t0, 0x20202838
    sw      t0, 0x1810(t3)
    li      t0, 0x002F00A1
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00AA
    sw      t0, 0x1810(t3)
    li      t0, 0x004C009B
    sw      t0, 0x1810(t3)
    ; poligono 53: (170,74) (169,80) (155,76) cor=(22,15,13)
    li      t0, 0x200D0F16
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00AA
    sw      t0, 0x1810(t3)
    li      t0, 0x005000A9
    sw      t0, 0x1810(t3)
    li      t0, 0x004C009B
    sw      t0, 0x1810(t3)
    ; poligono 54: (181,79) (184,74) (191,81) cor=(19,12,10)
    li      t0, 0x200A0C13
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B5
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BF
    sw      t0, 0x1810(t3)
    ; poligono 55: (169,80) (181,79) (177,96) cor=(22,14,10)
    li      t0, 0x200A0E16
    sw      t0, 0x1810(t3)
    li      t0, 0x005000A9
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B5
    sw      t0, 0x1810(t3)
    li      t0, 0x006000B1
    sw      t0, 0x1810(t3)
    ; poligono 56: (170,74) (181,79) (169,80) cor=(16,9,7)
    li      t0, 0x20070910
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00AA
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B5
    sw      t0, 0x1810(t3)
    li      t0, 0x005000A9
    sw      t0, 0x1810(t3)
    ; poligono 57: (181,79) (170,74) (184,74) cor=(22,14,12)
    li      t0, 0x200C0E16
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B5
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00AA
    sw      t0, 0x1810(t3)
    li      t0, 0x004A00B8
    sw      t0, 0x1810(t3)
    ; poligono 58: (188,99) (190,99) (187,101) cor=(25,10,6)
    li      t0, 0x20060A19
    sw      t0, 0x1810(t3)
    li      t0, 0x006300BC
    sw      t0, 0x1810(t3)
    li      t0, 0x006300BE
    sw      t0, 0x1810(t3)
    li      t0, 0x006500BB
    sw      t0, 0x1810(t3)
    ; poligono 59: (186,98) (188,99) (187,101) cor=(24,9,6)
    li      t0, 0x20060918
    sw      t0, 0x1810(t3)
    li      t0, 0x006200BA
    sw      t0, 0x1810(t3)
    li      t0, 0x006300BC
    sw      t0, 0x1810(t3)
    li      t0, 0x006500BB
    sw      t0, 0x1810(t3)
    ; poligono 60: (190,99) (188,99) (191,81) cor=(36,22,15)
    li      t0, 0x200F1624
    sw      t0, 0x1810(t3)
    li      t0, 0x006300BE
    sw      t0, 0x1810(t3)
    li      t0, 0x006300BC
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BF
    sw      t0, 0x1810(t3)
    ; poligono 61: (188,99) (186,98) (191,81) cor=(34,20,13)
    li      t0, 0x200D1422
    sw      t0, 0x1810(t3)
    li      t0, 0x006300BC
    sw      t0, 0x1810(t3)
    li      t0, 0x006200BA
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BF
    sw      t0, 0x1810(t3)
    ; poligono 62: (165,100) (167,97) (169,101) cor=(19,12,11)
    li      t0, 0x200B0C13
    sw      t0, 0x1810(t3)
    li      t0, 0x006400A5
    sw      t0, 0x1810(t3)
    li      t0, 0x006100A7
    sw      t0, 0x1810(t3)
    li      t0, 0x006500A9
    sw      t0, 0x1810(t3)
    ; poligono 63: (165,100) (153,158) (161,99) cor=(44,29,23)
    li      t0, 0x20171D2C
    sw      t0, 0x1810(t3)
    li      t0, 0x006400A5
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0099
    sw      t0, 0x1810(t3)
    li      t0, 0x006300A1
    sw      t0, 0x1810(t3)
    ; poligono 64: (165,100) (169,101) (153,158) cor=(46,30,24)
    li      t0, 0x20181E2E
    sw      t0, 0x1810(t3)
    li      t0, 0x006400A5
    sw      t0, 0x1810(t3)
    li      t0, 0x006500A9
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0099
    sw      t0, 0x1810(t3)
    ; poligono 65: (167,97) (172,96) (169,101) cor=(14,9,6)
    li      t0, 0x2006090E
    sw      t0, 0x1810(t3)
    li      t0, 0x006100A7
    sw      t0, 0x1810(t3)
    li      t0, 0x006000AC
    sw      t0, 0x1810(t3)
    li      t0, 0x006500A9
    sw      t0, 0x1810(t3)
    ; poligono 66: (172,96) (169,80) (177,96) cor=(33,19,12)
    li      t0, 0x200C1321
    sw      t0, 0x1810(t3)
    li      t0, 0x006000AC
    sw      t0, 0x1810(t3)
    li      t0, 0x005000A9
    sw      t0, 0x1810(t3)
    li      t0, 0x006000B1
    sw      t0, 0x1810(t3)
    ; poligono 67: (172,96) (167,97) (169,80) cor=(32,18,11)
    li      t0, 0x200B1220
    sw      t0, 0x1810(t3)
    li      t0, 0x006000AC
    sw      t0, 0x1810(t3)
    li      t0, 0x006100A7
    sw      t0, 0x1810(t3)
    li      t0, 0x005000A9
    sw      t0, 0x1810(t3)
    ; poligono 68: (169,80) (154,84) (155,76) cor=(23,16,14)
    li      t0, 0x200E1017
    sw      t0, 0x1810(t3)
    li      t0, 0x005000A9
    sw      t0, 0x1810(t3)
    li      t0, 0x0054009A
    sw      t0, 0x1810(t3)
    li      t0, 0x004C009B
    sw      t0, 0x1810(t3)
    ; poligono 69: (167,97) (154,84) (169,80) cor=(33,22,18)
    li      t0, 0x20121621
    sw      t0, 0x1810(t3)
    li      t0, 0x006100A7
    sw      t0, 0x1810(t3)
    li      t0, 0x0054009A
    sw      t0, 0x1810(t3)
    li      t0, 0x005000A9
    sw      t0, 0x1810(t3)
    ; poligono 70: (128,98) (154,84) (161,99) cor=(44,28,22)
    li      t0, 0x20161C2C
    sw      t0, 0x1810(t3)
    li      t0, 0x00620080
    sw      t0, 0x1810(t3)
    li      t0, 0x0054009A
    sw      t0, 0x1810(t3)
    li      t0, 0x006300A1
    sw      t0, 0x1810(t3)
    ; poligono 71: (154,84) (128,84) (155,76) cor=(50,33,32)
    li      t0, 0x20202132
    sw      t0, 0x1810(t3)
    li      t0, 0x0054009A
    sw      t0, 0x1810(t3)
    li      t0, 0x00540080
    sw      t0, 0x1810(t3)
    li      t0, 0x004C009B
    sw      t0, 0x1810(t3)
    ; poligono 72: (154,84) (128,98) (128,84) cor=(49,33,27)
    li      t0, 0x201B2131
    sw      t0, 0x1810(t3)
    li      t0, 0x0054009A
    sw      t0, 0x1810(t3)
    li      t0, 0x00620080
    sw      t0, 0x1810(t3)
    li      t0, 0x00540080
    sw      t0, 0x1810(t3)
    ; poligono 73: (183,102) (182,97) (186,98) cor=(27,12,12)
    li      t0, 0x200C0C1B
    sw      t0, 0x1810(t3)
    li      t0, 0x006600B7
    sw      t0, 0x1810(t3)
    li      t0, 0x006100B6
    sw      t0, 0x1810(t3)
    li      t0, 0x006200BA
    sw      t0, 0x1810(t3)
    ; poligono 74: (181,79) (182,97) (177,96) cor=(35,21,14)
    li      t0, 0x200E1523
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B5
    sw      t0, 0x1810(t3)
    li      t0, 0x006100B6
    sw      t0, 0x1810(t3)
    li      t0, 0x006000B1
    sw      t0, 0x1810(t3)
    ; poligono 75: (182,97) (179,102) (177,96) cor=(17,11,8)
    li      t0, 0x20080B11
    sw      t0, 0x1810(t3)
    li      t0, 0x006100B6
    sw      t0, 0x1810(t3)
    li      t0, 0x006600B3
    sw      t0, 0x1810(t3)
    li      t0, 0x006000B1
    sw      t0, 0x1810(t3)
    ; poligono 76: (182,97) (183,102) (179,102) cor=(23,12,11)
    li      t0, 0x200B0C17
    sw      t0, 0x1810(t3)
    li      t0, 0x006100B6
    sw      t0, 0x1810(t3)
    li      t0, 0x006600B7
    sw      t0, 0x1810(t3)
    li      t0, 0x006600B3
    sw      t0, 0x1810(t3)
    ; poligono 77: (186,98) (182,97) (191,81) cor=(33,19,12)
    li      t0, 0x200C1321
    sw      t0, 0x1810(t3)
    li      t0, 0x006200BA
    sw      t0, 0x1810(t3)
    li      t0, 0x006100B6
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BF
    sw      t0, 0x1810(t3)
    ; poligono 78: (182,97) (181,79) (191,81) cor=(30,20,18)
    li      t0, 0x2012141E
    sw      t0, 0x1810(t3)
    li      t0, 0x006100B6
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B5
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BF
    sw      t0, 0x1810(t3)
    ; poligono 79: (164,160) (174,102) (179,102) cor=(53,33,26)
    li      t0, 0x201A2135
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000A4
    sw      t0, 0x1810(t3)
    li      t0, 0x006600AE
    sw      t0, 0x1810(t3)
    li      t0, 0x006600B3
    sw      t0, 0x1810(t3)
    ; poligono 80: (172,96) (174,102) (169,101) cor=(14,6,4)
    li      t0, 0x2004060E
    sw      t0, 0x1810(t3)
    li      t0, 0x006000AC
    sw      t0, 0x1810(t3)
    li      t0, 0x006600AE
    sw      t0, 0x1810(t3)
    li      t0, 0x006500A9
    sw      t0, 0x1810(t3)
    ; poligono 81: (179,102) (174,102) (177,96) cor=(13,3,2)
    li      t0, 0x2002030D
    sw      t0, 0x1810(t3)
    li      t0, 0x006600B3
    sw      t0, 0x1810(t3)
    li      t0, 0x006600AE
    sw      t0, 0x1810(t3)
    li      t0, 0x006000B1
    sw      t0, 0x1810(t3)
    ; poligono 82: (174,102) (172,96) (177,96) cor=(14,9,6)
    li      t0, 0x2006090E
    sw      t0, 0x1810(t3)
    li      t0, 0x006600AE
    sw      t0, 0x1810(t3)
    li      t0, 0x006000AC
    sw      t0, 0x1810(t3)
    li      t0, 0x006000B1
    sw      t0, 0x1810(t3)
    ; poligono 83: (183,180) (174,186) (163,163) cor=(54,32,25)
    li      t0, 0x20192036
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400B7
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A3
    sw      t0, 0x1810(t3)
    ; poligono 84: (166,161) (183,180) (163,163) cor=(53,31,25)
    li      t0, 0x20191F35
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400B7
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A3
    sw      t0, 0x1810(t3)
    ; poligono 85: (183,180) (166,161) (194,172) cor=(58,36,30)
    li      t0, 0x201E243A
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400B7
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00C2
    sw      t0, 0x1810(t3)
    ; poligono 86: (194,172) (166,161) (203,162) cor=(58,38,31)
    li      t0, 0x201F263A
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200CB
    sw      t0, 0x1810(t3)
    ; poligono 87: (166,161) (211,149) (203,162) cor=(59,37,30)
    li      t0, 0x201E253B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A6
    sw      t0, 0x1810(t3)
    li      t0, 0x009500D3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200CB
    sw      t0, 0x1810(t3)
    ; poligono 88: (211,149) (166,161) (179,102) cor=(55,33,27)
    li      t0, 0x201B2137
    sw      t0, 0x1810(t3)
    li      t0, 0x009500D3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A6
    sw      t0, 0x1810(t3)
    li      t0, 0x006600B3
    sw      t0, 0x1810(t3)
    ; poligono 89: (166,161) (164,160) (179,102) cor=(56,31,26)
    li      t0, 0x201A1F38
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000A4
    sw      t0, 0x1810(t3)
    li      t0, 0x006600B3
    sw      t0, 0x1810(t3)
    ; poligono 90: (156,162) (159,166) (153,169) cor=(31,19,12)
    li      t0, 0x200C131F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A6009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90099
    sw      t0, 0x1810(t3)
    ; poligono 91: (174,186) (159,166) (163,163) cor=(52,30,24)
    li      t0, 0x20181E34
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00A6009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A3
    sw      t0, 0x1810(t3)
    ; poligono 92: (156,161) (151,161) (153,158) cor=(34,21,14)
    li      t0, 0x200E1522
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10097
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0099
    sw      t0, 0x1810(t3)
    ; poligono 93: (159,166) (159,161) (163,163) cor=(29,13,7)
    li      t0, 0x20070D1D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A6009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A3
    sw      t0, 0x1810(t3)
    ; poligono 94: (159,161) (159,166) (156,162) cor=(30,17,10)
    li      t0, 0x200A111E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A6009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2009C
    sw      t0, 0x1810(t3)
    ; poligono 95: (156,161) (159,161) (156,162) cor=(31,19,12)
    li      t0, 0x200C131F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2009C
    sw      t0, 0x1810(t3)
    ; poligono 96: (165,191) (156,194) (153,169) cor=(50,28,22)
    li      t0, 0x20161C32
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00C2009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90099
    sw      t0, 0x1810(t3)
    ; poligono 97: (165,191) (159,166) (174,186) cor=(53,31,25)
    li      t0, 0x20191F35
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00A6009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00AE
    sw      t0, 0x1810(t3)
    ; poligono 98: (159,166) (165,191) (153,169) cor=(51,29,23)
    li      t0, 0x20171D33
    sw      t0, 0x1810(t3)
    li      t0, 0x00A6009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90099
    sw      t0, 0x1810(t3)
    ; poligono 99: (114,154) (122,157) (117,164) cor=(60,50,47)
    li      t0, 0x202F323C
    sw      t0, 0x1810(t3)
    li      t0, 0x009A0072
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007A
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40075
    sw      t0, 0x1810(t3)
    ; poligono 100: (110,98) (111,94) (113,99) cor=(31,30,26)
    li      t0, 0x201A1E1F
    sw      t0, 0x1810(t3)
    li      t0, 0x0062006E
    sw      t0, 0x1810(t3)
    li      t0, 0x005E006F
    sw      t0, 0x1810(t3)
    li      t0, 0x00630071
    sw      t0, 0x1810(t3)
    ; poligono 101: (111,94) (115,93) (113,99) cor=(30,23,21)
    li      t0, 0x2015171E
    sw      t0, 0x1810(t3)
    li      t0, 0x005E006F
    sw      t0, 0x1810(t3)
    li      t0, 0x005D0073
    sw      t0, 0x1810(t3)
    li      t0, 0x00630071
    sw      t0, 0x1810(t3)
    ; poligono 102: (106,114) (122,99) (108,127) cor=(57,40,40)
    li      t0, 0x20282839
    sw      t0, 0x1810(t3)
    li      t0, 0x0072006A
    sw      t0, 0x1810(t3)
    li      t0, 0x0063007A
    sw      t0, 0x1810(t3)
    li      t0, 0x007F006C
    sw      t0, 0x1810(t3)
    ; poligono 103: (165,100) (163,98) (167,97) cor=(17,10,9)
    li      t0, 0x20090A11
    sw      t0, 0x1810(t3)
    li      t0, 0x006400A5
    sw      t0, 0x1810(t3)
    li      t0, 0x006200A3
    sw      t0, 0x1810(t3)
    li      t0, 0x006100A7
    sw      t0, 0x1810(t3)
    ; poligono 104: (154,84) (163,98) (161,99) cor=(32,18,11)
    li      t0, 0x200B1220
    sw      t0, 0x1810(t3)
    li      t0, 0x0054009A
    sw      t0, 0x1810(t3)
    li      t0, 0x006200A3
    sw      t0, 0x1810(t3)
    li      t0, 0x006300A1
    sw      t0, 0x1810(t3)
    ; poligono 105: (163,98) (154,84) (167,97) cor=(32,18,11)
    li      t0, 0x200B1220
    sw      t0, 0x1810(t3)
    li      t0, 0x006200A3
    sw      t0, 0x1810(t3)
    li      t0, 0x0054009A
    sw      t0, 0x1810(t3)
    li      t0, 0x006100A7
    sw      t0, 0x1810(t3)
    ; poligono 106: (159,161) (163,161) (163,163) cor=(29,10,5)
    li      t0, 0x20050A1D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A3
    sw      t0, 0x1810(t3)
    ; poligono 107: (163,161) (166,161) (163,163) cor=(35,14,10)
    li      t0, 0x200A0E23
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A3
    sw      t0, 0x1810(t3)
    ; poligono 108: (166,161) (163,161) (164,160) cor=(33,14,9)
    li      t0, 0x20090E21
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000A4
    sw      t0, 0x1810(t3)
    ; poligono 109: (169,101) (159,159) (153,158) cor=(46,24,18)
    li      t0, 0x2012182E
    sw      t0, 0x1810(t3)
    li      t0, 0x006500A9
    sw      t0, 0x1810(t3)
    li      t0, 0x009F009F
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0099
    sw      t0, 0x1810(t3)
    ; poligono 110: (159,159) (156,161) (153,158) cor=(33,20,13)
    li      t0, 0x200D1421
    sw      t0, 0x1810(t3)
    li      t0, 0x009F009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009C
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0099
    sw      t0, 0x1810(t3)
    ; poligono 111: (159,159) (159,161) (156,161) cor=(32,19,12)
    li      t0, 0x200C1320
    sw      t0, 0x1810(t3)
    li      t0, 0x009F009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009C
    sw      t0, 0x1810(t3)
    ; poligono 112: (163,161) (159,159) (164,160) cor=(33,18,12)
    li      t0, 0x200C1221
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A3
    sw      t0, 0x1810(t3)
    li      t0, 0x009F009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000A4
    sw      t0, 0x1810(t3)
    ; poligono 113: (174,102) (159,159) (169,101) cor=(50,32,27)
    li      t0, 0x201B2032
    sw      t0, 0x1810(t3)
    li      t0, 0x006600AE
    sw      t0, 0x1810(t3)
    li      t0, 0x009F009F
    sw      t0, 0x1810(t3)
    li      t0, 0x006500A9
    sw      t0, 0x1810(t3)
    ; poligono 114: (159,159) (174,102) (164,160) cor=(56,30,25)
    li      t0, 0x20191E38
    sw      t0, 0x1810(t3)
    li      t0, 0x009F009F
    sw      t0, 0x1810(t3)
    li      t0, 0x006600AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000A4
    sw      t0, 0x1810(t3)
    ; poligono 115: (125,163) (121,173) (117,164) cor=(62,48,46)
    li      t0, 0x202E303E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0079
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40075
    sw      t0, 0x1810(t3)
    ; poligono 116: (125,163) (128,167) (121,173) cor=(56,37,33)
    li      t0, 0x20212538
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A70080
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0079
    sw      t0, 0x1810(t3)
    ; poligono 117: (137,157) (131,155) (145,156) cor=(43,22,18)
    li      t0, 0x2012162B
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0089
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0083
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0091
    sw      t0, 0x1810(t3)
    ; poligono 118: (151,161) (145,162) (145,156) cor=(34,16,11)
    li      t0, 0x200B1022
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10097
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20091
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0091
    sw      t0, 0x1810(t3)
    ; poligono 119: (122,156) (122,157) (114,154) cor=(44,32,29)
    li      t0, 0x201D202C
    sw      t0, 0x1810(t3)
    li      t0, 0x009C007A
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007A
    sw      t0, 0x1810(t3)
    li      t0, 0x009A0072
    sw      t0, 0x1810(t3)
    ; poligono 120: (107,95) (108,96) (106,95) cor=(35,28,26)
    li      t0, 0x201A1C23
    sw      t0, 0x1810(t3)
    li      t0, 0x005F006B
    sw      t0, 0x1810(t3)
    li      t0, 0x0060006C
    sw      t0, 0x1810(t3)
    li      t0, 0x005F006A
    sw      t0, 0x1810(t3)
    ; poligono 121: (111,94) (115,78) (115,93) cor=(35,30,27)
    li      t0, 0x201B1E23
    sw      t0, 0x1810(t3)
    li      t0, 0x005E006F
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0073
    sw      t0, 0x1810(t3)
    li      t0, 0x005D0073
    sw      t0, 0x1810(t3)
    ; poligono 122: (115,78) (126,75) (128,84) cor=(39,26,26)
    li      t0, 0x201A1A27
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0073
    sw      t0, 0x1810(t3)
    li      t0, 0x004B007E
    sw      t0, 0x1810(t3)
    li      t0, 0x00540080
    sw      t0, 0x1810(t3)
    ; poligono 123: (126,75) (115,78) (114,73) cor=(35,25,23)
    li      t0, 0x20171923
    sw      t0, 0x1810(t3)
    li      t0, 0x004B007E
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0073
    sw      t0, 0x1810(t3)
    li      t0, 0x00490072
    sw      t0, 0x1810(t3)
    ; poligono 124: (115,93) (117,99) (113,99) cor=(25,20,15)
    li      t0, 0x200F1419
    sw      t0, 0x1810(t3)
    li      t0, 0x005D0073
    sw      t0, 0x1810(t3)
    li      t0, 0x00630075
    sw      t0, 0x1810(t3)
    li      t0, 0x00630071
    sw      t0, 0x1810(t3)
    ; poligono 125: (117,99) (106,114) (113,99) cor=(54,42,38)
    li      t0, 0x20262A36
    sw      t0, 0x1810(t3)
    li      t0, 0x00630075
    sw      t0, 0x1810(t3)
    li      t0, 0x0072006A
    sw      t0, 0x1810(t3)
    li      t0, 0x00630071
    sw      t0, 0x1810(t3)
    ; poligono 126: (117,99) (122,99) (106,114) cor=(47,33,31)
    li      t0, 0x201F212F
    sw      t0, 0x1810(t3)
    li      t0, 0x00630075
    sw      t0, 0x1810(t3)
    li      t0, 0x0063007A
    sw      t0, 0x1810(t3)
    li      t0, 0x0072006A
    sw      t0, 0x1810(t3)
    ; poligono 127: (128,98) (127,97) (128,84) cor=(27,18,10)
    li      t0, 0x200A121B
    sw      t0, 0x1810(t3)
    li      t0, 0x00620080
    sw      t0, 0x1810(t3)
    li      t0, 0x0061007F
    sw      t0, 0x1810(t3)
    li      t0, 0x00540080
    sw      t0, 0x1810(t3)
    ; poligono 128: (127,97) (124,95) (128,84) cor=(27,20,13)
    li      t0, 0x200D141B
    sw      t0, 0x1810(t3)
    li      t0, 0x0061007F
    sw      t0, 0x1810(t3)
    li      t0, 0x005F007C
    sw      t0, 0x1810(t3)
    li      t0, 0x00540080
    sw      t0, 0x1810(t3)
    ; poligono 129: (124,95) (120,94) (128,84) cor=(26,19,17)
    li      t0, 0x2011131A
    sw      t0, 0x1810(t3)
    li      t0, 0x005F007C
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0078
    sw      t0, 0x1810(t3)
    li      t0, 0x00540080
    sw      t0, 0x1810(t3)
    ; poligono 130: (120,94) (115,78) (128,84) cor=(34,23,22)
    li      t0, 0x20161722
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0078
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0073
    sw      t0, 0x1810(t3)
    li      t0, 0x00540080
    sw      t0, 0x1810(t3)
    ; poligono 131: (115,78) (120,94) (115,93) cor=(32,25,23)
    li      t0, 0x20171920
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0073
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0078
    sw      t0, 0x1810(t3)
    li      t0, 0x005D0073
    sw      t0, 0x1810(t3)
    ; poligono 132: (120,94) (124,95) (122,99) cor=(29,23,19)
    li      t0, 0x2013171D
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0078
    sw      t0, 0x1810(t3)
    li      t0, 0x005F007C
    sw      t0, 0x1810(t3)
    li      t0, 0x0063007A
    sw      t0, 0x1810(t3)
    ; poligono 133: (120,94) (117,99) (115,93) cor=(20,13,11)
    li      t0, 0x200B0D14
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0078
    sw      t0, 0x1810(t3)
    li      t0, 0x00630075
    sw      t0, 0x1810(t3)
    li      t0, 0x005D0073
    sw      t0, 0x1810(t3)
    ; poligono 134: (117,99) (120,94) (122,99) cor=(24,19,14)
    li      t0, 0x200E1318
    sw      t0, 0x1810(t3)
    li      t0, 0x00630075
    sw      t0, 0x1810(t3)
    li      t0, 0x005E0078
    sw      t0, 0x1810(t3)
    li      t0, 0x0063007A
    sw      t0, 0x1810(t3)
    ; poligono 135: (162,100) (165,100) (161,99) cor=(25,15,12)
    li      t0, 0x200C0F19
    sw      t0, 0x1810(t3)
    li      t0, 0x006400A2
    sw      t0, 0x1810(t3)
    li      t0, 0x006400A5
    sw      t0, 0x1810(t3)
    li      t0, 0x006300A1
    sw      t0, 0x1810(t3)
    ; poligono 136: (163,98) (162,100) (161,99) cor=(23,13,10)
    li      t0, 0x200A0D17
    sw      t0, 0x1810(t3)
    li      t0, 0x006200A3
    sw      t0, 0x1810(t3)
    li      t0, 0x006400A2
    sw      t0, 0x1810(t3)
    li      t0, 0x006300A1
    sw      t0, 0x1810(t3)
    ; poligono 137: (162,100) (163,98) (165,100) cor=(24,15,12)
    li      t0, 0x200C0F18
    sw      t0, 0x1810(t3)
    li      t0, 0x006400A2
    sw      t0, 0x1810(t3)
    li      t0, 0x006200A3
    sw      t0, 0x1810(t3)
    li      t0, 0x006400A5
    sw      t0, 0x1810(t3)
    ; poligono 138: (160,160) (163,161) (159,161) cor=(31,15,9)
    li      t0, 0x20090F1F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000A0
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009F
    sw      t0, 0x1810(t3)
    ; poligono 139: (159,159) (160,160) (159,161) cor=(30,15,9)
    li      t0, 0x20090F1E
    sw      t0, 0x1810(t3)
    li      t0, 0x009F009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000A0
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009F
    sw      t0, 0x1810(t3)
    ; poligono 140: (160,160) (159,159) (163,161) cor=(34,19,13)
    li      t0, 0x200D1322
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000A0
    sw      t0, 0x1810(t3)
    li      t0, 0x009F009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A3
    sw      t0, 0x1810(t3)
    ; poligono 141: (122,157) (123,160) (117,164) cor=(55,41,39)
    li      t0, 0x20272937
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007A
    sw      t0, 0x1810(t3)
    li      t0, 0x00A0007B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40075
    sw      t0, 0x1810(t3)
    ; poligono 142: (123,160) (125,163) (117,164) cor=(58,43,40)
    li      t0, 0x20282B3A
    sw      t0, 0x1810(t3)
    li      t0, 0x00A0007B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40075
    sw      t0, 0x1810(t3)
    ; poligono 143: (125,157) (123,160) (122,157) cor=(40,23,22)
    li      t0, 0x20161728
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A0007B
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007A
    sw      t0, 0x1810(t3)
    ; poligono 144: (133,170) (139,163) (139,171) cor=(43,19,17)
    li      t0, 0x2011132B
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0085
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3008B
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008B
    sw      t0, 0x1810(t3)
    ; poligono 145: (125,180) (133,170) (129,186) cor=(52,38,31)
    li      t0, 0x201F2634
    sw      t0, 0x1810(t3)
    li      t0, 0x00B4007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0085
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA0081
    sw      t0, 0x1810(t3)
    ; poligono 146: (133,170) (139,171) (129,186) cor=(40,26,19)
    li      t0, 0x20131A28
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0085
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008B
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA0081
    sw      t0, 0x1810(t3)
    ; poligono 147: (121,173) (133,170) (125,180) cor=(57,42,36)
    li      t0, 0x20242A39
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0079
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0085
    sw      t0, 0x1810(t3)
    li      t0, 0x00B4007D
    sw      t0, 0x1810(t3)
    ; poligono 148: (128,167) (133,170) (121,173) cor=(50,29,25)
    li      t0, 0x20191D32
    sw      t0, 0x1810(t3)
    li      t0, 0x00A70080
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0085
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0079
    sw      t0, 0x1810(t3)
    ; poligono 149: (139,163) (145,163) (139,171) cor=(38,17,13)
    li      t0, 0x200D1126
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3008B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A30091
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008B
    sw      t0, 0x1810(t3)
    ; poligono 150: (145,163) (145,162) (151,161) cor=(35,14,10)
    li      t0, 0x200A0E23
    sw      t0, 0x1810(t3)
    li      t0, 0x00A30091
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20091
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10097
    sw      t0, 0x1810(t3)
    ; poligono 151: (107,95) (108,94) (108,96) cor=(33,26,24)
    li      t0, 0x20181A21
    sw      t0, 0x1810(t3)
    li      t0, 0x005F006B
    sw      t0, 0x1810(t3)
    li      t0, 0x005E006C
    sw      t0, 0x1810(t3)
    li      t0, 0x0060006C
    sw      t0, 0x1810(t3)
    ; poligono 152: (108,96) (108,94) (110,98) cor=(38,33,30)
    li      t0, 0x201E2126
    sw      t0, 0x1810(t3)
    li      t0, 0x0060006C
    sw      t0, 0x1810(t3)
    li      t0, 0x005E006C
    sw      t0, 0x1810(t3)
    li      t0, 0x0062006E
    sw      t0, 0x1810(t3)
    ; poligono 153: (108,94) (111,94) (110,98) cor=(33,26,24)
    li      t0, 0x20181A21
    sw      t0, 0x1810(t3)
    li      t0, 0x005E006C
    sw      t0, 0x1810(t3)
    li      t0, 0x005E006F
    sw      t0, 0x1810(t3)
    li      t0, 0x0062006E
    sw      t0, 0x1810(t3)
    ; poligono 154: (108,94) (102,89) (111,94) cor=(49,42,40)
    li      t0, 0x20282A31
    sw      t0, 0x1810(t3)
    li      t0, 0x005E006C
    sw      t0, 0x1810(t3)
    li      t0, 0x00590066
    sw      t0, 0x1810(t3)
    li      t0, 0x005E006F
    sw      t0, 0x1810(t3)
    ; poligono 155: (102,89) (106,95) (105,101) cor=(45,38,36)
    li      t0, 0x2024262D
    sw      t0, 0x1810(t3)
    li      t0, 0x00590066
    sw      t0, 0x1810(t3)
    li      t0, 0x005F006A
    sw      t0, 0x1810(t3)
    li      t0, 0x00650069
    sw      t0, 0x1810(t3)
    ; poligono 156: (100,82) (102,89) (105,101) cor=(83,76,74)
    li      t0, 0x204A4C53
    sw      t0, 0x1810(t3)
    li      t0, 0x00520064
    sw      t0, 0x1810(t3)
    li      t0, 0x00590066
    sw      t0, 0x1810(t3)
    li      t0, 0x00650069
    sw      t0, 0x1810(t3)
    ; poligono 157: (102,89) (107,95) (106,95) cor=(52,45,43)
    li      t0, 0x202B2D34
    sw      t0, 0x1810(t3)
    li      t0, 0x00590066
    sw      t0, 0x1810(t3)
    li      t0, 0x005F006B
    sw      t0, 0x1810(t3)
    li      t0, 0x005F006A
    sw      t0, 0x1810(t3)
    ; poligono 158: (102,89) (108,94) (107,95) cor=(51,44,42)
    li      t0, 0x202A2C33
    sw      t0, 0x1810(t3)
    li      t0, 0x00590066
    sw      t0, 0x1810(t3)
    li      t0, 0x005E006C
    sw      t0, 0x1810(t3)
    li      t0, 0x005F006B
    sw      t0, 0x1810(t3)
    ; poligono 159: (127,98) (127,97) (128,98) cor=(30,22,13)
    li      t0, 0x200D161E
    sw      t0, 0x1810(t3)
    li      t0, 0x0062007F
    sw      t0, 0x1810(t3)
    li      t0, 0x0061007F
    sw      t0, 0x1810(t3)
    li      t0, 0x00620080
    sw      t0, 0x1810(t3)
    ; poligono 160: (124,95) (125,98) (122,99) cor=(26,21,16)
    li      t0, 0x2010151A
    sw      t0, 0x1810(t3)
    li      t0, 0x005F007C
    sw      t0, 0x1810(t3)
    li      t0, 0x0062007D
    sw      t0, 0x1810(t3)
    li      t0, 0x0063007A
    sw      t0, 0x1810(t3)
    ; poligono 161: (127,97) (125,98) (124,95) cor=(25,19,14)
    li      t0, 0x200E1319
    sw      t0, 0x1810(t3)
    li      t0, 0x0061007F
    sw      t0, 0x1810(t3)
    li      t0, 0x0062007D
    sw      t0, 0x1810(t3)
    li      t0, 0x005F007C
    sw      t0, 0x1810(t3)
    ; poligono 162: (127,98) (125,98) (127,97) cor=(28,21,13)
    li      t0, 0x200D151C
    sw      t0, 0x1810(t3)
    li      t0, 0x0062007F
    sw      t0, 0x1810(t3)
    li      t0, 0x0062007D
    sw      t0, 0x1810(t3)
    li      t0, 0x0061007F
    sw      t0, 0x1810(t3)
    ; poligono 163: (122,99) (125,98) (108,127) cor=(47,32,30)
    li      t0, 0x201E202F
    sw      t0, 0x1810(t3)
    li      t0, 0x0063007A
    sw      t0, 0x1810(t3)
    li      t0, 0x0062007D
    sw      t0, 0x1810(t3)
    li      t0, 0x007F006C
    sw      t0, 0x1810(t3)
    ; poligono 164: (125,98) (128,98) (108,127) cor=(42,27,25)
    li      t0, 0x20191B2A
    sw      t0, 0x1810(t3)
    li      t0, 0x0062007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00620080
    sw      t0, 0x1810(t3)
    li      t0, 0x007F006C
    sw      t0, 0x1810(t3)
    ; poligono 165: (125,98) (127,98) (128,98) cor=(30,22,13)
    li      t0, 0x200D161E
    sw      t0, 0x1810(t3)
    li      t0, 0x0062007D
    sw      t0, 0x1810(t3)
    li      t0, 0x0062007F
    sw      t0, 0x1810(t3)
    li      t0, 0x00620080
    sw      t0, 0x1810(t3)
    ; poligono 166: (129,158) (127,157) (131,155) cor=(47,26,22)
    li      t0, 0x20161A2F
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0081
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007F
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0083
    sw      t0, 0x1810(t3)
    ; poligono 167: (131,155) (126,155) (111,141) cor=(32,24,22)
    li      t0, 0x20161820
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0083
    sw      t0, 0x1810(t3)
    li      t0, 0x009B007E
    sw      t0, 0x1810(t3)
    li      t0, 0x008D006F
    sw      t0, 0x1810(t3)
    ; poligono 168: (127,157) (126,155) (131,155) cor=(50,29,25)
    li      t0, 0x20191D32
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007F
    sw      t0, 0x1810(t3)
    li      t0, 0x009B007E
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0083
    sw      t0, 0x1810(t3)
    ; poligono 169: (126,155) (127,157) (125,157) cor=(50,32,30)
    li      t0, 0x201E2032
    sw      t0, 0x1810(t3)
    li      t0, 0x009B007E
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007F
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007D
    sw      t0, 0x1810(t3)
    ; poligono 170: (131,161) (125,163) (128,159) cor=(39,18,17)
    li      t0, 0x20111227
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10083
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3007D
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0080
    sw      t0, 0x1810(t3)
    ; poligono 171: (131,161) (128,167) (125,163) cor=(43,22,22)
    li      t0, 0x2016162B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10083
    sw      t0, 0x1810(t3)
    li      t0, 0x00A70080
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3007D
    sw      t0, 0x1810(t3)
    ; poligono 172: (129,158) (131,161) (128,159) cor=(40,19,16)
    li      t0, 0x20101328
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0081
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10083
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0080
    sw      t0, 0x1810(t3)
    ; poligono 173: (134,162) (133,170) (128,167) cor=(39,18,18)
    li      t0, 0x20121227
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20086
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0085
    sw      t0, 0x1810(t3)
    li      t0, 0x00A70080
    sw      t0, 0x1810(t3)
    ; poligono 174: (131,161) (134,162) (128,167) cor=(37,16,16)
    li      t0, 0x20101025
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10083
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20086
    sw      t0, 0x1810(t3)
    li      t0, 0x00A70080
    sw      t0, 0x1810(t3)
    ; poligono 175: (133,170) (134,162) (139,163) cor=(36,15,15)
    li      t0, 0x200F0F24
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0085
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20086
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3008B
    sw      t0, 0x1810(t3)
    ; poligono 176: (134,162) (135,161) (139,163) cor=(38,17,17)
    li      t0, 0x20111126
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20086
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10087
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3008B
    sw      t0, 0x1810(t3)
    ; poligono 177: (135,161) (139,162) (139,163) cor=(38,17,17)
    li      t0, 0x20111126
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10087
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2008B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3008B
    sw      t0, 0x1810(t3)
    ; poligono 178: (139,162) (135,161) (137,157) cor=(41,20,17)
    li      t0, 0x20111429
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2008B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10087
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0089
    sw      t0, 0x1810(t3)
    ; poligono 179: (139,162) (137,157) (145,156) cor=(40,18,14)
    li      t0, 0x200E1228
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2008B
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0089
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0091
    sw      t0, 0x1810(t3)
    ; poligono 180: (145,162) (139,162) (145,156) cor=(37,16,12)
    li      t0, 0x200C1025
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20091
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2008B
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0091
    sw      t0, 0x1810(t3)
    ; poligono 181: (139,162) (145,163) (139,163) cor=(36,15,11)
    li      t0, 0x200B0F24
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2008B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A30091
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3008B
    sw      t0, 0x1810(t3)
    ; poligono 182: (145,163) (139,162) (145,162) cor=(35,14,10)
    li      t0, 0x200A0E23
    sw      t0, 0x1810(t3)
    li      t0, 0x00A30091
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2008B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20091
    sw      t0, 0x1810(t3)
    ; poligono 183: (145,163) (147,171) (139,171) cor=(39,18,14)
    li      t0, 0x200E1227
    sw      t0, 0x1810(t3)
    li      t0, 0x00A30091
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0093
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008B
    sw      t0, 0x1810(t3)
    ; poligono 184: (139,171) (147,171) (145,194) cor=(32,19,10)
    li      t0, 0x200A1320
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008B
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0093
    sw      t0, 0x1810(t3)
    li      t0, 0x00C20091
    sw      t0, 0x1810(t3)
    ; poligono 185: (147,171) (156,194) (145,194) cor=(40,21,14)
    li      t0, 0x200E1528
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0093
    sw      t0, 0x1810(t3)
    li      t0, 0x00C2009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00C20091
    sw      t0, 0x1810(t3)
    ; poligono 186: (156,194) (147,171) (153,169) cor=(45,25,18)
    li      t0, 0x2012192D
    sw      t0, 0x1810(t3)
    li      t0, 0x00C2009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0093
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90099
    sw      t0, 0x1810(t3)
    ; poligono 187: (151,162) (145,163) (151,161) cor=(34,13,9)
    li      t0, 0x20090D22
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20097
    sw      t0, 0x1810(t3)
    li      t0, 0x00A30091
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10097
    sw      t0, 0x1810(t3)
    ; poligono 188: (151,162) (156,162) (153,169) cor=(30,12,7)
    li      t0, 0x20070C1E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20097
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90099
    sw      t0, 0x1810(t3)
    ; poligono 189: (147,171) (151,162) (153,169) cor=(36,15,11)
    li      t0, 0x200B0F24
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0093
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20097
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90099
    sw      t0, 0x1810(t3)
    ; poligono 190: (151,162) (147,171) (145,163) cor=(36,15,11)
    li      t0, 0x200B0F24
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20097
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0093
    sw      t0, 0x1810(t3)
    li      t0, 0x00A30091
    sw      t0, 0x1810(t3)
    ; poligono 191: (151,162) (156,161) (156,162) cor=(32,18,11)
    li      t0, 0x200B1220
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20097
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2009C
    sw      t0, 0x1810(t3)
    ; poligono 192: (156,161) (151,162) (151,161) cor=(34,13,9)
    li      t0, 0x20090D22
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20097
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10097
    sw      t0, 0x1810(t3)
    ; poligono 193: (100,77) (102,78) (100,82) cor=(60,57,57)
    li      t0, 0x2039393C
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0064
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0066
    sw      t0, 0x1810(t3)
    li      t0, 0x00520064
    sw      t0, 0x1810(t3)
    ; poligono 194: (102,78) (100,74) (105,72) cor=(37,34,36)
    li      t0, 0x20242225
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0066
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0064
    sw      t0, 0x1810(t3)
    li      t0, 0x00480069
    sw      t0, 0x1810(t3)
    ; poligono 195: (102,78) (100,77) (100,74) cor=(47,44,44)
    li      t0, 0x202C2C2F
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0066
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0064
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0064
    sw      t0, 0x1810(t3)
    ; poligono 196: (107,77) (115,78) (111,94) cor=(44,32,34)
    li      t0, 0x2022202C
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006B
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0073
    sw      t0, 0x1810(t3)
    li      t0, 0x005E006F
    sw      t0, 0x1810(t3)
    ; poligono 197: (102,89) (107,77) (111,94) cor=(64,55,57)
    li      t0, 0x20393740
    sw      t0, 0x1810(t3)
    li      t0, 0x00590066
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006B
    sw      t0, 0x1810(t3)
    li      t0, 0x005E006F
    sw      t0, 0x1810(t3)
    ; poligono 198: (107,77) (102,78) (105,72) cor=(36,33,34)
    li      t0, 0x20222124
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006B
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0066
    sw      t0, 0x1810(t3)
    li      t0, 0x00480069
    sw      t0, 0x1810(t3)
    ; poligono 199: (107,77) (102,89) (100,82) cor=(57,48,50)
    li      t0, 0x20323039
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006B
    sw      t0, 0x1810(t3)
    li      t0, 0x00590066
    sw      t0, 0x1810(t3)
    li      t0, 0x00520064
    sw      t0, 0x1810(t3)
    ; poligono 200: (102,78) (107,77) (100,82) cor=(53,50,50)
    li      t0, 0x20323235
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0066
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006B
    sw      t0, 0x1810(t3)
    li      t0, 0x00520064
    sw      t0, 0x1810(t3)
    ; poligono 201: (114,73) (107,77) (105,72) cor=(35,32,31)
    li      t0, 0x201F2023
    sw      t0, 0x1810(t3)
    li      t0, 0x00490072
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006B
    sw      t0, 0x1810(t3)
    li      t0, 0x00480069
    sw      t0, 0x1810(t3)
    ; poligono 202: (115,78) (107,77) (114,73) cor=(30,26,24)
    li      t0, 0x20181A1E
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0073
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006B
    sw      t0, 0x1810(t3)
    li      t0, 0x00490072
    sw      t0, 0x1810(t3)
    ; poligono 203: (127,158) (123,160) (125,157) cor=(44,27,26)
    li      t0, 0x201A1B2C
    sw      t0, 0x1810(t3)
    li      t0, 0x009E007F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A0007B
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007D
    sw      t0, 0x1810(t3)
    ; poligono 204: (127,157) (127,158) (125,157) cor=(45,26,22)
    li      t0, 0x20161A2D
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007F
    sw      t0, 0x1810(t3)
    li      t0, 0x009E007F
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007D
    sw      t0, 0x1810(t3)
    ; poligono 205: (125,163) (127,158) (128,159) cor=(41,21,20)
    li      t0, 0x20141529
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3007D
    sw      t0, 0x1810(t3)
    li      t0, 0x009E007F
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0080
    sw      t0, 0x1810(t3)
    ; poligono 206: (123,160) (127,158) (125,163) cor=(48,30,28)
    li      t0, 0x201C1E30
    sw      t0, 0x1810(t3)
    li      t0, 0x00A0007B
    sw      t0, 0x1810(t3)
    li      t0, 0x009E007F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3007D
    sw      t0, 0x1810(t3)
    ; poligono 207: (127,158) (129,158) (128,159) cor=(42,21,17)
    li      t0, 0x2011152A
    sw      t0, 0x1810(t3)
    li      t0, 0x009E007F
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0081
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0080
    sw      t0, 0x1810(t3)
    ; poligono 208: (127,158) (127,157) (129,158) cor=(46,25,21)
    li      t0, 0x2015192E
    sw      t0, 0x1810(t3)
    li      t0, 0x009E007F
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007F
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0081
    sw      t0, 0x1810(t3)
    ; poligono 209: (123,156) (126,155) (125,157) cor=(48,31,30)
    li      t0, 0x201E1F30
    sw      t0, 0x1810(t3)
    li      t0, 0x009C007B
    sw      t0, 0x1810(t3)
    li      t0, 0x009B007E
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007D
    sw      t0, 0x1810(t3)
    ; poligono 210: (122,156) (123,156) (122,157) cor=(39,22,21)
    li      t0, 0x20151627
    sw      t0, 0x1810(t3)
    li      t0, 0x009C007A
    sw      t0, 0x1810(t3)
    li      t0, 0x009C007B
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007A
    sw      t0, 0x1810(t3)
    ; poligono 211: (123,156) (125,157) (122,157) cor=(39,22,21)
    li      t0, 0x20151627
    sw      t0, 0x1810(t3)
    li      t0, 0x009C007B
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007D
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007A
    sw      t0, 0x1810(t3)
    ; poligono 212: (123,156) (122,156) (114,154) cor=(41,28,26)
    li      t0, 0x201A1C29
    sw      t0, 0x1810(t3)
    li      t0, 0x009C007B
    sw      t0, 0x1810(t3)
    li      t0, 0x009C007A
    sw      t0, 0x1810(t3)
    li      t0, 0x009A0072
    sw      t0, 0x1810(t3)
    ; poligono 213: (123,156) (114,154) (111,141) cor=(38,30,28)
    li      t0, 0x201C1E26
    sw      t0, 0x1810(t3)
    li      t0, 0x009C007B
    sw      t0, 0x1810(t3)
    li      t0, 0x009A0072
    sw      t0, 0x1810(t3)
    li      t0, 0x008D006F
    sw      t0, 0x1810(t3)
    ; poligono 214: (126,155) (123,156) (111,141) cor=(35,27,25)
    li      t0, 0x20191B23
    sw      t0, 0x1810(t3)
    li      t0, 0x009B007E
    sw      t0, 0x1810(t3)
    li      t0, 0x009C007B
    sw      t0, 0x1810(t3)
    li      t0, 0x008D006F
    sw      t0, 0x1810(t3)
    ; poligono 215: (137,157) (131,160) (131,155) cor=(42,21,17)
    li      t0, 0x2011152A
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0089
    sw      t0, 0x1810(t3)
    li      t0, 0x00A00083
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0083
    sw      t0, 0x1810(t3)
    ; poligono 216: (135,161) (131,160) (137,157) cor=(41,20,16)
    li      t0, 0x20101429
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10087
    sw      t0, 0x1810(t3)
    li      t0, 0x00A00083
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0089
    sw      t0, 0x1810(t3)
    ; poligono 217: (131,160) (129,158) (131,155) cor=(43,22,18)
    li      t0, 0x2012162B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A00083
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0081
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0083
    sw      t0, 0x1810(t3)
    ; poligono 218: (131,160) (131,161) (129,158) cor=(41,20,17)
    li      t0, 0x20111429
    sw      t0, 0x1810(t3)
    li      t0, 0x00A00083
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10083
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0081
    sw      t0, 0x1810(t3)
    ; poligono 219: (134,162) (131,160) (135,161) cor=(39,18,17)
    li      t0, 0x20111227
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20086
    sw      t0, 0x1810(t3)
    li      t0, 0x00A00083
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10087
    sw      t0, 0x1810(t3)
    ; poligono 220: (131,160) (134,162) (131,161) cor=(36,15,14)
    li      t0, 0x200E0F24
    sw      t0, 0x1810(t3)
    li      t0, 0x00A00083
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20086
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10083
    sw      t0, 0x1810(t3)
    jr      ra
    nop


Frame0001:  ; manual_1
    ; poligono 0: (114,56) (103,58) (105,47) cor=(70,63,64)
    li      t0, 0x20403F46
    sw      t0, 0x1810(t3)
    li      t0, 0x00380072
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0067
    sw      t0, 0x1810(t3)
    li      t0, 0x002F0069
    sw      t0, 0x1810(t3)
    ; poligono 1: (170,138) (159,136) (171,84) cor=(42,20,16)
    li      t0, 0x2010142A
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AA
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009F
    sw      t0, 0x1810(t3)
    li      t0, 0x005400AB
    sw      t0, 0x1810(t3)
    ; poligono 2: (106,107) (105,95) (120,84) cor=(73,57,50)
    li      t0, 0x20323949
    sw      t0, 0x1810(t3)
    li      t0, 0x006B006A
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0069
    sw      t0, 0x1810(t3)
    li      t0, 0x00540078
    sw      t0, 0x1810(t3)
    ; poligono 3: (105,95) (106,107) (104,64) cor=(90,83,81)
    li      t0, 0x2051535A
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0069
    sw      t0, 0x1810(t3)
    li      t0, 0x006B006A
    sw      t0, 0x1810(t3)
    li      t0, 0x00400068
    sw      t0, 0x1810(t3)
    ; poligono 4: (106,107) (108,121) (104,64) cor=(90,77,75)
    li      t0, 0x204B4D5A
    sw      t0, 0x1810(t3)
    li      t0, 0x006B006A
    sw      t0, 0x1810(t3)
    li      t0, 0x0079006C
    sw      t0, 0x1810(t3)
    li      t0, 0x00400068
    sw      t0, 0x1810(t3)
    ; poligono 5: (224,113) (221,128) (196,86) cor=(59,45,35)
    li      t0, 0x20232D3B
    sw      t0, 0x1810(t3)
    li      t0, 0x007100E0
    sw      t0, 0x1810(t3)
    li      t0, 0x008000DD
    sw      t0, 0x1810(t3)
    li      t0, 0x005600C4
    sw      t0, 0x1810(t3)
    ; poligono 6: (205,62) (206,41) (217,50) cor=(44,34,26)
    li      t0, 0x201A222C
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00CD
    sw      t0, 0x1810(t3)
    li      t0, 0x002900CE
    sw      t0, 0x1810(t3)
    li      t0, 0x003200D9
    sw      t0, 0x1810(t3)
    ; poligono 7: (199,85) (224,113) (196,86) cor=(52,36,28)
    li      t0, 0x201C2434
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C7
    sw      t0, 0x1810(t3)
    li      t0, 0x007100E0
    sw      t0, 0x1810(t3)
    li      t0, 0x005600C4
    sw      t0, 0x1810(t3)
    ; poligono 8: (103,58) (108,59) (104,64) cor=(43,38,41)
    li      t0, 0x2029262B
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0067
    sw      t0, 0x1810(t3)
    li      t0, 0x003B006C
    sw      t0, 0x1810(t3)
    li      t0, 0x00400068
    sw      t0, 0x1810(t3)
    ; poligono 9: (114,56) (108,59) (103,58) cor=(52,45,45)
    li      t0, 0x202D2D34
    sw      t0, 0x1810(t3)
    li      t0, 0x00380072
    sw      t0, 0x1810(t3)
    li      t0, 0x003B006C
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0067
    sw      t0, 0x1810(t3)
    ; poligono 10: (173,31) (167,59) (153,30) cor=(57,41,35)
    li      t0, 0x20232939
    sw      t0, 0x1810(t3)
    li      t0, 0x001F00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00A7
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0099
    sw      t0, 0x1810(t3)
    ; poligono 11: (105,95) (117,83) (120,84) cor=(51,40,38)
    li      t0, 0x20262833
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0069
    sw      t0, 0x1810(t3)
    li      t0, 0x00530075
    sw      t0, 0x1810(t3)
    li      t0, 0x00540078
    sw      t0, 0x1810(t3)
    ; poligono 12: (106,67) (105,95) (104,64) cor=(80,73,74)
    li      t0, 0x204A4950
    sw      t0, 0x1810(t3)
    li      t0, 0x0043006A
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0069
    sw      t0, 0x1810(t3)
    li      t0, 0x00400068
    sw      t0, 0x1810(t3)
    ; poligono 13: (108,121) (140,135) (112,136) cor=(36,20,14)
    li      t0, 0x200E1424
    sw      t0, 0x1810(t3)
    li      t0, 0x0079006C
    sw      t0, 0x1810(t3)
    li      t0, 0x0087008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00880070
    sw      t0, 0x1810(t3)
    ; poligono 14: (223,61) (212,68) (217,50) cor=(36,30,23)
    li      t0, 0x20171E24
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00DF
    sw      t0, 0x1810(t3)
    li      t0, 0x004400D4
    sw      t0, 0x1810(t3)
    li      t0, 0x003200D9
    sw      t0, 0x1810(t3)
    ; poligono 15: (212,68) (205,62) (217,50) cor=(43,34,26)
    li      t0, 0x201A222B
    sw      t0, 0x1810(t3)
    li      t0, 0x004400D4
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00CD
    sw      t0, 0x1810(t3)
    li      t0, 0x003200D9
    sw      t0, 0x1810(t3)
    ; poligono 16: (227,72) (212,68) (223,61) cor=(27,25,21)
    li      t0, 0x2015191B
    sw      t0, 0x1810(t3)
    li      t0, 0x004800E3
    sw      t0, 0x1810(t3)
    li      t0, 0x004400D4
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00DF
    sw      t0, 0x1810(t3)
    ; poligono 17: (212,68) (227,72) (228,86) cor=(21,17,14)
    li      t0, 0x200E1115
    sw      t0, 0x1810(t3)
    li      t0, 0x004400D4
    sw      t0, 0x1810(t3)
    li      t0, 0x004800E3
    sw      t0, 0x1810(t3)
    li      t0, 0x005600E4
    sw      t0, 0x1810(t3)
    ; poligono 18: (206,41) (195,58) (190,34) cor=(53,39,32)
    li      t0, 0x20202735
    sw      t0, 0x1810(t3)
    li      t0, 0x002900CE
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00C3
    sw      t0, 0x1810(t3)
    li      t0, 0x002200BE
    sw      t0, 0x1810(t3)
    ; poligono 19: (205,62) (195,58) (206,41) cor=(53,41,35)
    li      t0, 0x20232935
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00CD
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00C3
    sw      t0, 0x1810(t3)
    li      t0, 0x002900CE
    sw      t0, 0x1810(t3)
    ; poligono 20: (195,58) (205,62) (201,66) cor=(24,17,15)
    li      t0, 0x200F1118
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00C3
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00CD
    sw      t0, 0x1810(t3)
    li      t0, 0x004200C9
    sw      t0, 0x1810(t3)
    ; poligono 21: (226,100) (199,85) (228,86) cor=(49,39,31)
    li      t0, 0x201F2731
    sw      t0, 0x1810(t3)
    li      t0, 0x006400E2
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C7
    sw      t0, 0x1810(t3)
    li      t0, 0x005600E4
    sw      t0, 0x1810(t3)
    ; poligono 22: (199,85) (226,100) (224,113) cor=(56,42,35)
    li      t0, 0x20232A38
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C7
    sw      t0, 0x1810(t3)
    li      t0, 0x006400E2
    sw      t0, 0x1810(t3)
    li      t0, 0x007100E0
    sw      t0, 0x1810(t3)
    ; poligono 23: (221,128) (193,87) (196,86) cor=(51,35,27)
    li      t0, 0x201B2333
    sw      t0, 0x1810(t3)
    li      t0, 0x008000DD
    sw      t0, 0x1810(t3)
    li      t0, 0x005700C1
    sw      t0, 0x1810(t3)
    li      t0, 0x005600C4
    sw      t0, 0x1810(t3)
    ; poligono 24: (193,87) (195,84) (196,86) cor=(21,7,5)
    li      t0, 0x20050715
    sw      t0, 0x1810(t3)
    li      t0, 0x005700C1
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C3
    sw      t0, 0x1810(t3)
    li      t0, 0x005600C4
    sw      t0, 0x1810(t3)
    ; poligono 25: (215,143) (193,87) (221,128) cor=(59,40,33)
    li      t0, 0x2021283B
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00D7
    sw      t0, 0x1810(t3)
    li      t0, 0x005700C1
    sw      t0, 0x1810(t3)
    li      t0, 0x008000DD
    sw      t0, 0x1810(t3)
    ; poligono 26: (193,87) (215,143) (189,87) cor=(55,39,31)
    li      t0, 0x201F2737
    sw      t0, 0x1810(t3)
    li      t0, 0x005700C1
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00D7
    sw      t0, 0x1810(t3)
    li      t0, 0x005700BD
    sw      t0, 0x1810(t3)
    ; poligono 27: (165,141) (159,136) (170,138) cor=(41,17,15)
    li      t0, 0x200F1129
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009F
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AA
    sw      t0, 0x1810(t3)
    ; poligono 28: (149,173) (141,188) (133,183) cor=(42,26,20)
    li      t0, 0x20141A2A
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0095
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00B70085
    sw      t0, 0x1810(t3)
    ; poligono 29: (141,188) (149,173) (151,191) cor=(38,24,17)
    li      t0, 0x20111826
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0095
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF0097
    sw      t0, 0x1810(t3)
    ; poligono 30: (136,83) (140,135) (108,121) cor=(44,22,18)
    li      t0, 0x2012162C
    sw      t0, 0x1810(t3)
    li      t0, 0x00530088
    sw      t0, 0x1810(t3)
    li      t0, 0x0087008C
    sw      t0, 0x1810(t3)
    li      t0, 0x0079006C
    sw      t0, 0x1810(t3)
    ; poligono 31: (159,136) (136,83) (171,84) cor=(54,38,32)
    li      t0, 0x20202636
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00530088
    sw      t0, 0x1810(t3)
    li      t0, 0x005400AB
    sw      t0, 0x1810(t3)
    ; poligono 32: (140,135) (136,83) (159,136) cor=(58,31,29)
    li      t0, 0x201D1F3A
    sw      t0, 0x1810(t3)
    li      t0, 0x0087008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00530088
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009F
    sw      t0, 0x1810(t3)
    ; poligono 33: (136,31) (124,57) (122,33) cor=(35,21,19)
    li      t0, 0x20131523
    sw      t0, 0x1810(t3)
    li      t0, 0x001F0088
    sw      t0, 0x1810(t3)
    li      t0, 0x0039007C
    sw      t0, 0x1810(t3)
    li      t0, 0x0021007A
    sw      t0, 0x1810(t3)
    ; poligono 34: (124,57) (111,39) (122,33) cor=(47,39,37)
    li      t0, 0x2025272F
    sw      t0, 0x1810(t3)
    li      t0, 0x0039007C
    sw      t0, 0x1810(t3)
    li      t0, 0x0027006F
    sw      t0, 0x1810(t3)
    li      t0, 0x0021007A
    sw      t0, 0x1810(t3)
    ; poligono 35: (111,39) (124,57) (105,47) cor=(70,60,59)
    li      t0, 0x203B3C46
    sw      t0, 0x1810(t3)
    li      t0, 0x0027006F
    sw      t0, 0x1810(t3)
    li      t0, 0x0039007C
    sw      t0, 0x1810(t3)
    li      t0, 0x002F0069
    sw      t0, 0x1810(t3)
    ; poligono 36: (124,57) (114,56) (105,47) cor=(66,57,56)
    li      t0, 0x20383942
    sw      t0, 0x1810(t3)
    li      t0, 0x0039007C
    sw      t0, 0x1810(t3)
    li      t0, 0x00380072
    sw      t0, 0x1810(t3)
    li      t0, 0x002F0069
    sw      t0, 0x1810(t3)
    ; poligono 37: (167,59) (137,59) (153,30) cor=(59,43,37)
    li      t0, 0x20252B3B
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00A7
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0099
    sw      t0, 0x1810(t3)
    ; poligono 38: (139,67) (137,59) (167,59) cor=(57,38,33)
    li      t0, 0x20212639
    sw      t0, 0x1810(t3)
    li      t0, 0x0043008B
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00A7
    sw      t0, 0x1810(t3)
    ; poligono 39: (153,30) (137,59) (136,31) cor=(47,32,26)
    li      t0, 0x201A202F
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0099
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x001F0088
    sw      t0, 0x1810(t3)
    ; poligono 40: (137,59) (124,57) (136,31) cor=(58,43,41)
    li      t0, 0x20292B3A
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x0039007C
    sw      t0, 0x1810(t3)
    li      t0, 0x001F0088
    sw      t0, 0x1810(t3)
    ; poligono 41: (112,81) (114,82) (105,95) cor=(58,51,49)
    li      t0, 0x2031333A
    sw      t0, 0x1810(t3)
    li      t0, 0x00510070
    sw      t0, 0x1810(t3)
    li      t0, 0x00520072
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0069
    sw      t0, 0x1810(t3)
    ; poligono 42: (114,82) (117,83) (105,95) cor=(54,45,44)
    li      t0, 0x202C2D36
    sw      t0, 0x1810(t3)
    li      t0, 0x00520072
    sw      t0, 0x1810(t3)
    li      t0, 0x00530075
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0069
    sw      t0, 0x1810(t3)
    ; poligono 43: (108,59) (102,68) (104,64) cor=(44,41,43)
    li      t0, 0x202B292C
    sw      t0, 0x1810(t3)
    li      t0, 0x003B006C
    sw      t0, 0x1810(t3)
    li      t0, 0x00440066
    sw      t0, 0x1810(t3)
    li      t0, 0x00400068
    sw      t0, 0x1810(t3)
    ; poligono 44: (102,68) (106,67) (104,64) cor=(58,55,57)
    li      t0, 0x2039373A
    sw      t0, 0x1810(t3)
    li      t0, 0x00440066
    sw      t0, 0x1810(t3)
    li      t0, 0x0043006A
    sw      t0, 0x1810(t3)
    li      t0, 0x00400068
    sw      t0, 0x1810(t3)
    ; poligono 45: (199,85) (208,71) (228,86) cor=(45,32,24)
    li      t0, 0x2018202D
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C7
    sw      t0, 0x1810(t3)
    li      t0, 0x004700D0
    sw      t0, 0x1810(t3)
    li      t0, 0x005600E4
    sw      t0, 0x1810(t3)
    ; poligono 46: (208,71) (212,68) (228,86) cor=(43,34,29)
    li      t0, 0x201D222B
    sw      t0, 0x1810(t3)
    li      t0, 0x004700D0
    sw      t0, 0x1810(t3)
    li      t0, 0x004400D4
    sw      t0, 0x1810(t3)
    li      t0, 0x005600E4
    sw      t0, 0x1810(t3)
    ; poligono 47: (208,71) (199,85) (201,66) cor=(42,26,25)
    li      t0, 0x20191A2A
    sw      t0, 0x1810(t3)
    li      t0, 0x004700D0
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C7
    sw      t0, 0x1810(t3)
    li      t0, 0x004200C9
    sw      t0, 0x1810(t3)
    ; poligono 48: (205,62) (208,71) (201,66) cor=(21,14,12)
    li      t0, 0x200C0E15
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00CD
    sw      t0, 0x1810(t3)
    li      t0, 0x004700D0
    sw      t0, 0x1810(t3)
    li      t0, 0x004200C9
    sw      t0, 0x1810(t3)
    ; poligono 49: (212,68) (208,71) (205,62) cor=(26,19,17)
    li      t0, 0x2011131A
    sw      t0, 0x1810(t3)
    li      t0, 0x004400D4
    sw      t0, 0x1810(t3)
    li      t0, 0x004700D0
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00CD
    sw      t0, 0x1810(t3)
    ; poligono 50: (195,58) (182,58) (190,34) cor=(59,45,38)
    li      t0, 0x20262D3B
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00C3
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x002200BE
    sw      t0, 0x1810(t3)
    ; poligono 51: (182,58) (173,31) (190,34) cor=(59,43,37)
    li      t0, 0x20252B3B
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x001F00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x002200BE
    sw      t0, 0x1810(t3)
    ; poligono 52: (173,31) (182,58) (167,59) cor=(59,43,37)
    li      t0, 0x20252B3B
    sw      t0, 0x1810(t3)
    li      t0, 0x001F00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00A7
    sw      t0, 0x1810(t3)
    ; poligono 53: (182,58) (180,63) (167,59) cor=(23,18,15)
    li      t0, 0x200F1217
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00B4
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00A7
    sw      t0, 0x1810(t3)
    ; poligono 54: (192,64) (195,58) (201,66) cor=(17,10,8)
    li      t0, 0x20080A11
    sw      t0, 0x1810(t3)
    li      t0, 0x004000C0
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00C3
    sw      t0, 0x1810(t3)
    li      t0, 0x004200C9
    sw      t0, 0x1810(t3)
    ; poligono 55: (180,63) (192,64) (186,83) cor=(35,21,14)
    li      t0, 0x200E1523
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00B4
    sw      t0, 0x1810(t3)
    li      t0, 0x004000C0
    sw      t0, 0x1810(t3)
    li      t0, 0x005300BA
    sw      t0, 0x1810(t3)
    ; poligono 56: (182,58) (192,64) (180,63) cor=(17,10,8)
    li      t0, 0x20080A11
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x004000C0
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00B4
    sw      t0, 0x1810(t3)
    ; poligono 57: (192,64) (182,58) (195,58) cor=(19,13,14)
    li      t0, 0x200E0D13
    sw      t0, 0x1810(t3)
    li      t0, 0x004000C0
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00C3
    sw      t0, 0x1810(t3)
    ; poligono 58: (197,85) (199,85) (196,86) cor=(20,6,0)
    li      t0, 0x20000614
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C5
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C7
    sw      t0, 0x1810(t3)
    li      t0, 0x005600C4
    sw      t0, 0x1810(t3)
    ; poligono 59: (195,84) (197,85) (196,86) cor=(22,7,4)
    li      t0, 0x20040716
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C3
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C5
    sw      t0, 0x1810(t3)
    li      t0, 0x005600C4
    sw      t0, 0x1810(t3)
    ; poligono 60: (199,85) (197,85) (201,66) cor=(36,22,15)
    li      t0, 0x200F1624
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C7
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C5
    sw      t0, 0x1810(t3)
    li      t0, 0x004200C9
    sw      t0, 0x1810(t3)
    ; poligono 61: (197,85) (195,84) (201,66) cor=(34,20,13)
    li      t0, 0x200D1422
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C5
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C3
    sw      t0, 0x1810(t3)
    li      t0, 0x004200C9
    sw      t0, 0x1810(t3)
    ; poligono 62: (175,85) (176,83) (179,86) cor=(14,7,5)
    li      t0, 0x2005070E
    sw      t0, 0x1810(t3)
    li      t0, 0x005500AF
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B0
    sw      t0, 0x1810(t3)
    li      t0, 0x005600B3
    sw      t0, 0x1810(t3)
    ; poligono 63: (175,85) (170,138) (171,84) cor=(46,30,24)
    li      t0, 0x20181E2E
    sw      t0, 0x1810(t3)
    li      t0, 0x005500AF
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AA
    sw      t0, 0x1810(t3)
    li      t0, 0x005400AB
    sw      t0, 0x1810(t3)
    ; poligono 64: (175,85) (179,86) (170,138) cor=(48,31,25)
    li      t0, 0x20191F30
    sw      t0, 0x1810(t3)
    li      t0, 0x005500AF
    sw      t0, 0x1810(t3)
    li      t0, 0x005600B3
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AA
    sw      t0, 0x1810(t3)
    ; poligono 65: (176,83) (181,83) (179,86) cor=(14,7,5)
    li      t0, 0x2005070E
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B0
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B5
    sw      t0, 0x1810(t3)
    li      t0, 0x005600B3
    sw      t0, 0x1810(t3)
    ; poligono 66: (181,83) (180,63) (186,83) cor=(32,18,11)
    li      t0, 0x200B1220
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B5
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00B4
    sw      t0, 0x1810(t3)
    li      t0, 0x005300BA
    sw      t0, 0x1810(t3)
    ; poligono 67: (181,83) (176,83) (180,63) cor=(32,18,11)
    li      t0, 0x200B1220
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B5
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B0
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00B4
    sw      t0, 0x1810(t3)
    ; poligono 68: (180,63) (165,68) (167,59) cor=(24,22,18)
    li      t0, 0x20121618
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00B4
    sw      t0, 0x1810(t3)
    li      t0, 0x004400A5
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00A7
    sw      t0, 0x1810(t3)
    ; poligono 69: (176,83) (165,68) (180,63) cor=(35,21,14)
    li      t0, 0x200E1523
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B0
    sw      t0, 0x1810(t3)
    li      t0, 0x004400A5
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00B4
    sw      t0, 0x1810(t3)
    ; poligono 70: (136,83) (165,68) (171,84) cor=(43,29,22)
    li      t0, 0x20161D2B
    sw      t0, 0x1810(t3)
    li      t0, 0x00530088
    sw      t0, 0x1810(t3)
    li      t0, 0x004400A5
    sw      t0, 0x1810(t3)
    li      t0, 0x005400AB
    sw      t0, 0x1810(t3)
    ; poligono 71: (165,68) (139,67) (167,59) cor=(53,35,34)
    li      t0, 0x20222335
    sw      t0, 0x1810(t3)
    li      t0, 0x004400A5
    sw      t0, 0x1810(t3)
    li      t0, 0x0043008B
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00A7
    sw      t0, 0x1810(t3)
    ; poligono 72: (165,68) (136,83) (139,67) cor=(47,31,25)
    li      t0, 0x20191F2F
    sw      t0, 0x1810(t3)
    li      t0, 0x004400A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00530088
    sw      t0, 0x1810(t3)
    li      t0, 0x0043008B
    sw      t0, 0x1810(t3)
    ; poligono 73: (193,87) (191,84) (195,84) cor=(22,10,7)
    li      t0, 0x20070A16
    sw      t0, 0x1810(t3)
    li      t0, 0x005700C1
    sw      t0, 0x1810(t3)
    li      t0, 0x005400BF
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C3
    sw      t0, 0x1810(t3)
    ; poligono 74: (192,64) (191,84) (186,83) cor=(37,23,16)
    li      t0, 0x20101725
    sw      t0, 0x1810(t3)
    li      t0, 0x004000C0
    sw      t0, 0x1810(t3)
    li      t0, 0x005400BF
    sw      t0, 0x1810(t3)
    li      t0, 0x005300BA
    sw      t0, 0x1810(t3)
    ; poligono 75: (191,84) (189,87) (186,83) cor=(17,8,4)
    li      t0, 0x20040811
    sw      t0, 0x1810(t3)
    li      t0, 0x005400BF
    sw      t0, 0x1810(t3)
    li      t0, 0x005700BD
    sw      t0, 0x1810(t3)
    li      t0, 0x005300BA
    sw      t0, 0x1810(t3)
    ; poligono 76: (191,84) (193,87) (189,87) cor=(19,8,5)
    li      t0, 0x20050813
    sw      t0, 0x1810(t3)
    li      t0, 0x005400BF
    sw      t0, 0x1810(t3)
    li      t0, 0x005700C1
    sw      t0, 0x1810(t3)
    li      t0, 0x005700BD
    sw      t0, 0x1810(t3)
    ; poligono 77: (195,84) (191,84) (201,66) cor=(35,21,14)
    li      t0, 0x200E1523
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C3
    sw      t0, 0x1810(t3)
    li      t0, 0x005400BF
    sw      t0, 0x1810(t3)
    li      t0, 0x004200C9
    sw      t0, 0x1810(t3)
    ; poligono 78: (191,84) (192,64) (201,66) cor=(40,26,19)
    li      t0, 0x20131A28
    sw      t0, 0x1810(t3)
    li      t0, 0x005400BF
    sw      t0, 0x1810(t3)
    li      t0, 0x004000C0
    sw      t0, 0x1810(t3)
    li      t0, 0x004200C9
    sw      t0, 0x1810(t3)
    ; poligono 79: (182,142) (184,87) (189,87) cor=(52,32,25)
    li      t0, 0x20192034
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x005700B8
    sw      t0, 0x1810(t3)
    li      t0, 0x005700BD
    sw      t0, 0x1810(t3)
    ; poligono 80: (181,83) (184,87) (179,86) cor=(12,6,2)
    li      t0, 0x2002060C
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B5
    sw      t0, 0x1810(t3)
    li      t0, 0x005700B8
    sw      t0, 0x1810(t3)
    li      t0, 0x005600B3
    sw      t0, 0x1810(t3)
    ; poligono 81: (189,87) (184,87) (186,83) cor=(14,8,3)
    li      t0, 0x2003080E
    sw      t0, 0x1810(t3)
    li      t0, 0x005700BD
    sw      t0, 0x1810(t3)
    li      t0, 0x005700B8
    sw      t0, 0x1810(t3)
    li      t0, 0x005300BA
    sw      t0, 0x1810(t3)
    ; poligono 82: (184,87) (181,83) (186,83) cor=(17,12,7)
    li      t0, 0x20070C11
    sw      t0, 0x1810(t3)
    li      t0, 0x005700B8
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B5
    sw      t0, 0x1810(t3)
    li      t0, 0x005300BA
    sw      t0, 0x1810(t3)
    ; poligono 83: (190,174) (182,181) (181,153) cor=(48,28,21)
    li      t0, 0x20151C30
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500B6
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B5
    sw      t0, 0x1810(t3)
    ; poligono 84: (185,146) (190,174) (181,153) cor=(51,29,22)
    li      t0, 0x20161D33
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B9
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B5
    sw      t0, 0x1810(t3)
    ; poligono 85: (190,174) (185,146) (199,166) cor=(60,38,31)
    li      t0, 0x201F263C
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B9
    sw      t0, 0x1810(t3)
    li      t0, 0x00A600C7
    sw      t0, 0x1810(t3)
    ; poligono 86: (199,166) (185,146) (207,156) cor=(57,37,27)
    li      t0, 0x201B2539
    sw      t0, 0x1810(t3)
    li      t0, 0x00A600C7
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B9
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00CF
    sw      t0, 0x1810(t3)
    ; poligono 87: (185,146) (215,143) (207,156) cor=(56,40,32)
    li      t0, 0x20202838
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B9
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00D7
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00CF
    sw      t0, 0x1810(t3)
    ; poligono 88: (215,143) (185,146) (189,87) cor=(55,33,27)
    li      t0, 0x201B2137
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00D7
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B9
    sw      t0, 0x1810(t3)
    li      t0, 0x005700BD
    sw      t0, 0x1810(t3)
    ; poligono 89: (185,146) (182,142) (189,87) cor=(45,23,17)
    li      t0, 0x2011172D
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B9
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x005700BD
    sw      t0, 0x1810(t3)
    ; poligono 90: (171,157) (176,161) (169,168) cor=(27,11,3)
    li      t0, 0x20030B1B
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00AB
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100B0
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800A9
    sw      t0, 0x1810(t3)
    ; poligono 91: (182,181) (176,161) (181,153) cor=(53,28,23)
    li      t0, 0x20171C35
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500B6
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100B0
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B5
    sw      t0, 0x1810(t3)
    ; poligono 92: (171,142) (165,141) (170,138) cor=(40,22,10)
    li      t0, 0x200A1628
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00AB
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AA
    sw      t0, 0x1810(t3)
    ; poligono 93: (176,161) (175,153) (181,153) cor=(30,16,8)
    li      t0, 0x2008101E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100B0
    sw      t0, 0x1810(t3)
    li      t0, 0x009900AF
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B5
    sw      t0, 0x1810(t3)
    ; poligono 94: (175,153) (176,161) (171,157) cor=(22,11,6)
    li      t0, 0x20060B16
    sw      t0, 0x1810(t3)
    li      t0, 0x009900AF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100B0
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00AB
    sw      t0, 0x1810(t3)
    ; poligono 95: (171,142) (175,153) (171,157) cor=(8,6,2)
    li      t0, 0x20020608
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00AB
    sw      t0, 0x1810(t3)
    li      t0, 0x009900AF
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00AB
    sw      t0, 0x1810(t3)
    ; poligono 96: (173,187) (163,191) (169,168) cor=(49,30,24)
    li      t0, 0x20181E31
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800A9
    sw      t0, 0x1810(t3)
    ; poligono 97: (173,187) (176,161) (182,181) cor=(48,28,21)
    li      t0, 0x20151C30
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100B0
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500B6
    sw      t0, 0x1810(t3)
    ; poligono 98: (176,161) (173,187) (169,168) cor=(55,33,27)
    li      t0, 0x201B2137
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100B0
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800A9
    sw      t0, 0x1810(t3)
    ; poligono 99: (116,149) (124,143) (120,159) cor=(55,36,28)
    li      t0, 0x201C2437
    sw      t0, 0x1810(t3)
    li      t0, 0x00950074
    sw      t0, 0x1810(t3)
    li      t0, 0x008F007C
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0078
    sw      t0, 0x1810(t3)
    ; poligono 100: (117,83) (119,80) (120,84) cor=(24,18,20)
    li      t0, 0x20141218
    sw      t0, 0x1810(t3)
    li      t0, 0x00530075
    sw      t0, 0x1810(t3)
    li      t0, 0x00500077
    sw      t0, 0x1810(t3)
    li      t0, 0x00540078
    sw      t0, 0x1810(t3)
    ; poligono 101: (119,80) (123,80) (120,84) cor=(27,19,17)
    li      t0, 0x2011131B
    sw      t0, 0x1810(t3)
    li      t0, 0x00500077
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007B
    sw      t0, 0x1810(t3)
    li      t0, 0x00540078
    sw      t0, 0x1810(t3)
    ; poligono 102: (106,107) (129,84) (108,121) cor=(73,54,49)
    li      t0, 0x20313649
    sw      t0, 0x1810(t3)
    li      t0, 0x006B006A
    sw      t0, 0x1810(t3)
    li      t0, 0x00540081
    sw      t0, 0x1810(t3)
    li      t0, 0x0079006C
    sw      t0, 0x1810(t3)
    ; poligono 103: (175,85) (173,84) (176,83) cor=(16,9,7)
    li      t0, 0x20070910
    sw      t0, 0x1810(t3)
    li      t0, 0x005500AF
    sw      t0, 0x1810(t3)
    li      t0, 0x005400AD
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B0
    sw      t0, 0x1810(t3)
    ; poligono 104: (165,68) (173,84) (171,84) cor=(32,18,11)
    li      t0, 0x200B1220
    sw      t0, 0x1810(t3)
    li      t0, 0x004400A5
    sw      t0, 0x1810(t3)
    li      t0, 0x005400AD
    sw      t0, 0x1810(t3)
    li      t0, 0x005400AB
    sw      t0, 0x1810(t3)
    ; poligono 105: (173,84) (165,68) (176,83) cor=(29,15,8)
    li      t0, 0x20080F1D
    sw      t0, 0x1810(t3)
    li      t0, 0x005400AD
    sw      t0, 0x1810(t3)
    li      t0, 0x004400A5
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B0
    sw      t0, 0x1810(t3)
    ; poligono 106: (175,153) (180,146) (181,153) cor=(30,14,8)
    li      t0, 0x20080E1E
    sw      t0, 0x1810(t3)
    li      t0, 0x009900AF
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B4
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B5
    sw      t0, 0x1810(t3)
    ; poligono 107: (180,146) (185,146) (181,153) cor=(44,25,18)
    li      t0, 0x2012192C
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B4
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B9
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B5
    sw      t0, 0x1810(t3)
    ; poligono 108: (185,146) (180,146) (182,142) cor=(42,24,19)
    li      t0, 0x2013182A
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B9
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B4
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00B6
    sw      t0, 0x1810(t3)
    ; poligono 109: (179,86) (176,140) (170,138) cor=(48,23,18)
    li      t0, 0x20121730
    sw      t0, 0x1810(t3)
    li      t0, 0x005600B3
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AA
    sw      t0, 0x1810(t3)
    ; poligono 110: (176,140) (171,142) (170,138) cor=(41,23,11)
    li      t0, 0x200B1729
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00AB
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AA
    sw      t0, 0x1810(t3)
    ; poligono 111: (176,140) (175,153) (171,142) cor=(12,4,1)
    li      t0, 0x2001040C
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x009900AF
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00AB
    sw      t0, 0x1810(t3)
    ; poligono 112: (180,146) (176,140) (182,142) cor=(42,24,20)
    li      t0, 0x2014182A
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B4
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00B6
    sw      t0, 0x1810(t3)
    ; poligono 113: (184,87) (176,140) (179,86) cor=(49,30,24)
    li      t0, 0x20181E31
    sw      t0, 0x1810(t3)
    li      t0, 0x005700B8
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x005600B3
    sw      t0, 0x1810(t3)
    ; poligono 114: (176,140) (184,87) (182,142) cor=(47,22,17)
    li      t0, 0x2011162F
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x005700B8
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00B6
    sw      t0, 0x1810(t3)
    ; poligono 115: (129,158) (125,168) (120,159) cor=(52,39,37)
    li      t0, 0x20252734
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0081
    sw      t0, 0x1810(t3)
    li      t0, 0x00A8007D
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0078
    sw      t0, 0x1810(t3)
    ; poligono 116: (129,158) (133,166) (125,168) cor=(65,50,48)
    li      t0, 0x20303241
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0081
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60085
    sw      t0, 0x1810(t3)
    li      t0, 0x00A8007D
    sw      t0, 0x1810(t3)
    ; poligono 117: (149,136) (140,135) (159,136) cor=(38,16,12)
    li      t0, 0x200C1026
    sw      t0, 0x1810(t3)
    li      t0, 0x00880095
    sw      t0, 0x1810(t3)
    li      t0, 0x0087008C
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009F
    sw      t0, 0x1810(t3)
    ; poligono 118: (165,141) (158,141) (159,136) cor=(49,26,25)
    li      t0, 0x20191A31
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x008D009E
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009F
    sw      t0, 0x1810(t3)
    ; poligono 119: (126,139) (124,143) (116,149) cor=(42,29,27)
    li      t0, 0x201B1D2A
    sw      t0, 0x1810(t3)
    li      t0, 0x008B007E
    sw      t0, 0x1810(t3)
    li      t0, 0x008F007C
    sw      t0, 0x1810(t3)
    li      t0, 0x00950074
    sw      t0, 0x1810(t3)
    ; poligono 120: (114,81) (114,82) (112,81) cor=(35,27,25)
    li      t0, 0x20191B23
    sw      t0, 0x1810(t3)
    li      t0, 0x00510072
    sw      t0, 0x1810(t3)
    li      t0, 0x00520072
    sw      t0, 0x1810(t3)
    li      t0, 0x00510070
    sw      t0, 0x1810(t3)
    ; poligono 121: (119,80) (125,62) (123,80) cor=(41,30,27)
    li      t0, 0x201B1E29
    sw      t0, 0x1810(t3)
    li      t0, 0x00500077
    sw      t0, 0x1810(t3)
    li      t0, 0x003E007D
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007B
    sw      t0, 0x1810(t3)
    ; poligono 122: (125,62) (137,59) (139,67) cor=(33,24,18)
    li      t0, 0x20121821
    sw      t0, 0x1810(t3)
    li      t0, 0x003E007D
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x0043008B
    sw      t0, 0x1810(t3)
    ; poligono 123: (137,59) (125,62) (124,57) cor=(34,27,26)
    li      t0, 0x201A1B22
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x003E007D
    sw      t0, 0x1810(t3)
    li      t0, 0x0039007C
    sw      t0, 0x1810(t3)
    ; poligono 124: (123,80) (125,84) (120,84) cor=(23,17,19)
    li      t0, 0x20131117
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007B
    sw      t0, 0x1810(t3)
    li      t0, 0x0054007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00540078
    sw      t0, 0x1810(t3)
    ; poligono 125: (125,84) (106,107) (120,84) cor=(55,41,34)
    li      t0, 0x20222937
    sw      t0, 0x1810(t3)
    li      t0, 0x0054007D
    sw      t0, 0x1810(t3)
    li      t0, 0x006B006A
    sw      t0, 0x1810(t3)
    li      t0, 0x00540078
    sw      t0, 0x1810(t3)
    ; poligono 126: (125,84) (129,84) (106,107) cor=(51,37,30)
    li      t0, 0x201E2533
    sw      t0, 0x1810(t3)
    li      t0, 0x0054007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00540081
    sw      t0, 0x1810(t3)
    li      t0, 0x006B006A
    sw      t0, 0x1810(t3)
    ; poligono 127: (136,83) (135,82) (139,67) cor=(30,19,16)
    li      t0, 0x2010131E
    sw      t0, 0x1810(t3)
    li      t0, 0x00530088
    sw      t0, 0x1810(t3)
    li      t0, 0x00520087
    sw      t0, 0x1810(t3)
    li      t0, 0x0043008B
    sw      t0, 0x1810(t3)
    ; poligono 128: (135,82) (132,81) (139,67) cor=(29,18,15)
    li      t0, 0x200F121D
    sw      t0, 0x1810(t3)
    li      t0, 0x00520087
    sw      t0, 0x1810(t3)
    li      t0, 0x00510084
    sw      t0, 0x1810(t3)
    li      t0, 0x0043008B
    sw      t0, 0x1810(t3)
    ; poligono 129: (132,81) (128,80) (139,67) cor=(30,19,16)
    li      t0, 0x2010131E
    sw      t0, 0x1810(t3)
    li      t0, 0x00510084
    sw      t0, 0x1810(t3)
    li      t0, 0x00500080
    sw      t0, 0x1810(t3)
    li      t0, 0x0043008B
    sw      t0, 0x1810(t3)
    ; poligono 130: (128,80) (125,62) (139,67) cor=(41,26,24)
    li      t0, 0x20181A29
    sw      t0, 0x1810(t3)
    li      t0, 0x00500080
    sw      t0, 0x1810(t3)
    li      t0, 0x003E007D
    sw      t0, 0x1810(t3)
    li      t0, 0x0043008B
    sw      t0, 0x1810(t3)
    ; poligono 131: (125,62) (128,80) (123,80) cor=(40,29,26)
    li      t0, 0x201A1D28
    sw      t0, 0x1810(t3)
    li      t0, 0x003E007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00500080
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007B
    sw      t0, 0x1810(t3)
    ; poligono 132: (128,80) (132,81) (129,84) cor=(27,16,13)
    li      t0, 0x200D101B
    sw      t0, 0x1810(t3)
    li      t0, 0x00500080
    sw      t0, 0x1810(t3)
    li      t0, 0x00510084
    sw      t0, 0x1810(t3)
    li      t0, 0x00540081
    sw      t0, 0x1810(t3)
    ; poligono 133: (128,80) (125,84) (123,80) cor=(21,13,11)
    li      t0, 0x200B0D15
    sw      t0, 0x1810(t3)
    li      t0, 0x00500080
    sw      t0, 0x1810(t3)
    li      t0, 0x0054007D
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007B
    sw      t0, 0x1810(t3)
    ; poligono 134: (125,84) (128,80) (129,84) cor=(26,15,12)
    li      t0, 0x200C0F1A
    sw      t0, 0x1810(t3)
    li      t0, 0x0054007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00500080
    sw      t0, 0x1810(t3)
    li      t0, 0x00540081
    sw      t0, 0x1810(t3)
    ; poligono 135: (172,85) (175,85) (171,84) cor=(19,12,10)
    li      t0, 0x200A0C13
    sw      t0, 0x1810(t3)
    li      t0, 0x005500AC
    sw      t0, 0x1810(t3)
    li      t0, 0x005500AF
    sw      t0, 0x1810(t3)
    li      t0, 0x005400AB
    sw      t0, 0x1810(t3)
    ; poligono 136: (173,84) (172,85) (171,84) cor=(20,13,11)
    li      t0, 0x200B0D14
    sw      t0, 0x1810(t3)
    li      t0, 0x005400AD
    sw      t0, 0x1810(t3)
    li      t0, 0x005500AC
    sw      t0, 0x1810(t3)
    li      t0, 0x005400AB
    sw      t0, 0x1810(t3)
    ; poligono 137: (172,85) (173,84) (175,85) cor=(18,11,9)
    li      t0, 0x20090B12
    sw      t0, 0x1810(t3)
    li      t0, 0x005500AC
    sw      t0, 0x1810(t3)
    li      t0, 0x005400AD
    sw      t0, 0x1810(t3)
    li      t0, 0x005500AF
    sw      t0, 0x1810(t3)
    ; poligono 138: (176,143) (180,146) (175,153) cor=(18,5,0)
    li      t0, 0x20000512
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B4
    sw      t0, 0x1810(t3)
    li      t0, 0x009900AF
    sw      t0, 0x1810(t3)
    ; poligono 139: (176,140) (176,143) (175,153) cor=(16,5,2)
    li      t0, 0x20020510
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x009900AF
    sw      t0, 0x1810(t3)
    ; poligono 140: (176,143) (176,140) (180,146) cor=(36,20,16)
    li      t0, 0x20101424
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B4
    sw      t0, 0x1810(t3)
    ; poligono 141: (124,143) (126,150) (120,159) cor=(47,36,33)
    li      t0, 0x2021242F
    sw      t0, 0x1810(t3)
    li      t0, 0x008F007C
    sw      t0, 0x1810(t3)
    li      t0, 0x0096007E
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0078
    sw      t0, 0x1810(t3)
    ; poligono 142: (126,150) (129,158) (120,159) cor=(52,40,41)
    li      t0, 0x20292834
    sw      t0, 0x1810(t3)
    li      t0, 0x0096007E
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0081
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0078
    sw      t0, 0x1810(t3)
    ; poligono 143: (129,143) (126,150) (124,143) cor=(32,28,25)
    li      t0, 0x20191C20
    sw      t0, 0x1810(t3)
    li      t0, 0x008F0081
    sw      t0, 0x1810(t3)
    li      t0, 0x0096007E
    sw      t0, 0x1810(t3)
    li      t0, 0x008F007C
    sw      t0, 0x1810(t3)
    ; poligono 144: (140,171) (150,164) (149,173) cor=(41,18,19)
    li      t0, 0x20131229
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40096
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0095
    sw      t0, 0x1810(t3)
    ; poligono 145: (129,175) (140,171) (133,183) cor=(55,41,34)
    li      t0, 0x20222937
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF0081
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00B70085
    sw      t0, 0x1810(t3)
    ; poligono 146: (140,171) (149,173) (133,183) cor=(48,24,21)
    li      t0, 0x20151830
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0095
    sw      t0, 0x1810(t3)
    li      t0, 0x00B70085
    sw      t0, 0x1810(t3)
    ; poligono 147: (125,168) (140,171) (129,175) cor=(61,44,43)
    li      t0, 0x202B2C3D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A8007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF0081
    sw      t0, 0x1810(t3)
    ; poligono 148: (133,166) (140,171) (125,168) cor=(63,46,45)
    li      t0, 0x202D2E3F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60085
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A8007D
    sw      t0, 0x1810(t3)
    ; poligono 149: (150,164) (158,163) (149,173) cor=(37,20,19)
    li      t0, 0x20131425
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40096
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0095
    sw      t0, 0x1810(t3)
    ; poligono 150: (158,163) (158,141) (165,141) cor=(18,11,9)
    li      t0, 0x20090B12
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3009E
    sw      t0, 0x1810(t3)
    li      t0, 0x008D009E
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00A5
    sw      t0, 0x1810(t3)
    ; poligono 151: (114,81) (116,81) (114,82) cor=(33,25,23)
    li      t0, 0x20171921
    sw      t0, 0x1810(t3)
    li      t0, 0x00510072
    sw      t0, 0x1810(t3)
    li      t0, 0x00510074
    sw      t0, 0x1810(t3)
    li      t0, 0x00520072
    sw      t0, 0x1810(t3)
    ; poligono 152: (114,82) (116,81) (117,83) cor=(30,22,21)
    li      t0, 0x2015161E
    sw      t0, 0x1810(t3)
    li      t0, 0x00520072
    sw      t0, 0x1810(t3)
    li      t0, 0x00510074
    sw      t0, 0x1810(t3)
    li      t0, 0x00530075
    sw      t0, 0x1810(t3)
    ; poligono 153: (116,81) (119,80) (117,83) cor=(29,21,19)
    li      t0, 0x2013151D
    sw      t0, 0x1810(t3)
    li      t0, 0x00510074
    sw      t0, 0x1810(t3)
    li      t0, 0x00500077
    sw      t0, 0x1810(t3)
    li      t0, 0x00530075
    sw      t0, 0x1810(t3)
    ; poligono 154: (116,81) (103,82) (119,80) cor=(40,30,29)
    li      t0, 0x201D1E28
    sw      t0, 0x1810(t3)
    li      t0, 0x00510074
    sw      t0, 0x1810(t3)
    li      t0, 0x00520067
    sw      t0, 0x1810(t3)
    li      t0, 0x00500077
    sw      t0, 0x1810(t3)
    ; poligono 155: (103,82) (112,81) (105,95) cor=(74,67,65)
    li      t0, 0x2041434A
    sw      t0, 0x1810(t3)
    li      t0, 0x00520067
    sw      t0, 0x1810(t3)
    li      t0, 0x00510070
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0069
    sw      t0, 0x1810(t3)
    ; poligono 156: (106,67) (103,82) (105,95) cor=(81,74,75)
    li      t0, 0x204B4A51
    sw      t0, 0x1810(t3)
    li      t0, 0x0043006A
    sw      t0, 0x1810(t3)
    li      t0, 0x00520067
    sw      t0, 0x1810(t3)
    li      t0, 0x005F0069
    sw      t0, 0x1810(t3)
    ; poligono 157: (103,82) (114,81) (112,81) cor=(54,42,45)
    li      t0, 0x202D2A36
    sw      t0, 0x1810(t3)
    li      t0, 0x00520067
    sw      t0, 0x1810(t3)
    li      t0, 0x00510072
    sw      t0, 0x1810(t3)
    li      t0, 0x00510070
    sw      t0, 0x1810(t3)
    ; poligono 158: (103,82) (116,81) (114,81) cor=(42,32,33)
    li      t0, 0x2021202A
    sw      t0, 0x1810(t3)
    li      t0, 0x00520067
    sw      t0, 0x1810(t3)
    li      t0, 0x00510074
    sw      t0, 0x1810(t3)
    li      t0, 0x00510072
    sw      t0, 0x1810(t3)
    ; poligono 159: (135,83) (135,82) (136,83) cor=(27,16,13)
    li      t0, 0x200D101B
    sw      t0, 0x1810(t3)
    li      t0, 0x00530087
    sw      t0, 0x1810(t3)
    li      t0, 0x00520087
    sw      t0, 0x1810(t3)
    li      t0, 0x00530088
    sw      t0, 0x1810(t3)
    ; poligono 160: (132,81) (133,83) (129,84) cor=(26,15,12)
    li      t0, 0x200C0F1A
    sw      t0, 0x1810(t3)
    li      t0, 0x00510084
    sw      t0, 0x1810(t3)
    li      t0, 0x00530085
    sw      t0, 0x1810(t3)
    li      t0, 0x00540081
    sw      t0, 0x1810(t3)
    ; poligono 161: (135,82) (133,83) (132,81) cor=(28,17,14)
    li      t0, 0x200E111C
    sw      t0, 0x1810(t3)
    li      t0, 0x00520087
    sw      t0, 0x1810(t3)
    li      t0, 0x00530085
    sw      t0, 0x1810(t3)
    li      t0, 0x00510084
    sw      t0, 0x1810(t3)
    ; poligono 162: (135,83) (133,83) (135,82) cor=(29,18,15)
    li      t0, 0x200F121D
    sw      t0, 0x1810(t3)
    li      t0, 0x00530087
    sw      t0, 0x1810(t3)
    li      t0, 0x00530085
    sw      t0, 0x1810(t3)
    li      t0, 0x00520087
    sw      t0, 0x1810(t3)
    ; poligono 163: (129,84) (133,83) (108,121) cor=(54,39,33)
    li      t0, 0x20212736
    sw      t0, 0x1810(t3)
    li      t0, 0x00540081
    sw      t0, 0x1810(t3)
    li      t0, 0x00530085
    sw      t0, 0x1810(t3)
    li      t0, 0x0079006C
    sw      t0, 0x1810(t3)
    ; poligono 164: (133,83) (136,83) (108,121) cor=(55,37,32)
    li      t0, 0x20202537
    sw      t0, 0x1810(t3)
    li      t0, 0x00530085
    sw      t0, 0x1810(t3)
    li      t0, 0x00530088
    sw      t0, 0x1810(t3)
    li      t0, 0x0079006C
    sw      t0, 0x1810(t3)
    ; poligono 165: (133,83) (135,83) (136,83) cor=(29,18,15)
    li      t0, 0x200F121D
    sw      t0, 0x1810(t3)
    li      t0, 0x00530085
    sw      t0, 0x1810(t3)
    li      t0, 0x00530087
    sw      t0, 0x1810(t3)
    li      t0, 0x00530088
    sw      t0, 0x1810(t3)
    ; poligono 166: (135,140) (132,141) (140,135) cor=(38,20,19)
    li      t0, 0x20131426
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0087
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0084
    sw      t0, 0x1810(t3)
    li      t0, 0x0087008C
    sw      t0, 0x1810(t3)
    ; poligono 167: (140,135) (132,136) (112,136) cor=(47,35,32)
    li      t0, 0x2020232F
    sw      t0, 0x1810(t3)
    li      t0, 0x0087008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00880084
    sw      t0, 0x1810(t3)
    li      t0, 0x00880070
    sw      t0, 0x1810(t3)
    ; poligono 168: (132,141) (132,136) (140,135) cor=(40,20,20)
    li      t0, 0x20141428
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0084
    sw      t0, 0x1810(t3)
    li      t0, 0x00880084
    sw      t0, 0x1810(t3)
    li      t0, 0x0087008C
    sw      t0, 0x1810(t3)
    ; poligono 169: (132,136) (132,141) (129,143) cor=(26,16,15)
    li      t0, 0x200F101A
    sw      t0, 0x1810(t3)
    li      t0, 0x00880084
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0084
    sw      t0, 0x1810(t3)
    li      t0, 0x008F0081
    sw      t0, 0x1810(t3)
    ; poligono 170: (137,159) (129,158) (134,155) cor=(24,9,9)
    li      t0, 0x20090918
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0089
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0081
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0086
    sw      t0, 0x1810(t3)
    ; poligono 171: (137,159) (133,166) (129,158) cor=(33,18,16)
    li      t0, 0x20101221
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0089
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60085
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0081
    sw      t0, 0x1810(t3)
    ; poligono 172: (135,140) (137,159) (134,155) cor=(14,6,4)
    li      t0, 0x2004060E
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0087
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0089
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0086
    sw      t0, 0x1810(t3)
    ; poligono 173: (142,162) (140,171) (133,166) cor=(31,16,14)
    li      t0, 0x200E101F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2008E
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60085
    sw      t0, 0x1810(t3)
    ; poligono 174: (137,159) (142,162) (133,166) cor=(28,13,11)
    li      t0, 0x200B0D1C
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0089
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2008E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60085
    sw      t0, 0x1810(t3)
    ; poligono 175: (140,171) (142,162) (150,164) cor=(32,17,15)
    li      t0, 0x200F1120
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2008E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40096
    sw      t0, 0x1810(t3)
    ; poligono 176: (142,162) (143,141) (150,164) cor=(33,19,17)
    li      t0, 0x20111321
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2008E
    sw      t0, 0x1810(t3)
    li      t0, 0x008D008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40096
    sw      t0, 0x1810(t3)
    ; poligono 177: (143,141) (150,141) (150,164) cor=(18,10,8)
    li      t0, 0x20080A12
    sw      t0, 0x1810(t3)
    li      t0, 0x008D008F
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0096
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40096
    sw      t0, 0x1810(t3)
    ; poligono 178: (150,141) (143,141) (149,136) cor=(58,41,33)
    li      t0, 0x2021293A
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0096
    sw      t0, 0x1810(t3)
    li      t0, 0x008D008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00880095
    sw      t0, 0x1810(t3)
    ; poligono 179: (150,141) (149,136) (159,136) cor=(41,19,15)
    li      t0, 0x200F1329
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0096
    sw      t0, 0x1810(t3)
    li      t0, 0x00880095
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009F
    sw      t0, 0x1810(t3)
    ; poligono 180: (158,141) (150,141) (159,136) cor=(51,28,27)
    li      t0, 0x201B1C33
    sw      t0, 0x1810(t3)
    li      t0, 0x008D009E
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0096
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009F
    sw      t0, 0x1810(t3)
    ; poligono 181: (150,141) (158,163) (150,164) cor=(28,12,11)
    li      t0, 0x200B0C1C
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0096
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40096
    sw      t0, 0x1810(t3)
    ; poligono 182: (158,163) (150,141) (158,141) cor=(17,10,8)
    li      t0, 0x20080A11
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3009E
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0096
    sw      t0, 0x1810(t3)
    li      t0, 0x008D009E
    sw      t0, 0x1810(t3)
    ; poligono 183: (158,163) (160,172) (149,173) cor=(37,15,11)
    li      t0, 0x200B0F25
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A0
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0095
    sw      t0, 0x1810(t3)
    ; poligono 184: (149,173) (160,172) (151,191) cor=(40,21,16)
    li      t0, 0x20101528
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD0095
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A0
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF0097
    sw      t0, 0x1810(t3)
    ; poligono 185: (160,172) (163,191) (151,191) cor=(41,25,19)
    li      t0, 0x20131929
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A0
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF0097
    sw      t0, 0x1810(t3)
    ; poligono 186: (163,191) (160,172) (169,168) cor=(57,32,27)
    li      t0, 0x201B2039
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A0
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800A9
    sw      t0, 0x1810(t3)
    ; poligono 187: (165,161) (158,163) (165,141) cor=(25,17,13)
    li      t0, 0x200D1119
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3009E
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00A5
    sw      t0, 0x1810(t3)
    ; poligono 188: (165,161) (171,157) (169,168) cor=(29,15,8)
    li      t0, 0x20080F1D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A5
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00AB
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800A9
    sw      t0, 0x1810(t3)
    ; poligono 189: (160,172) (165,161) (169,168) cor=(30,13,11)
    li      t0, 0x200B0D1E
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A0
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800A9
    sw      t0, 0x1810(t3)
    ; poligono 190: (165,161) (160,172) (158,163) cor=(36,21,19)
    li      t0, 0x20131524
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A0
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3009E
    sw      t0, 0x1810(t3)
    ; poligono 191: (165,161) (171,142) (171,157) cor=(12,13,9)
    li      t0, 0x20090D0C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A5
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00AB
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00AB
    sw      t0, 0x1810(t3)
    ; poligono 192: (171,142) (165,161) (165,141) cor=(15,10,7)
    li      t0, 0x20070A0F
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00AB
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A5
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00A5
    sw      t0, 0x1810(t3)
    ; poligono 193: (102,68) (110,63) (106,67) cor=(68,62,64)
    li      t0, 0x20403E44
    sw      t0, 0x1810(t3)
    li      t0, 0x00440066
    sw      t0, 0x1810(t3)
    li      t0, 0x003F006E
    sw      t0, 0x1810(t3)
    li      t0, 0x0043006A
    sw      t0, 0x1810(t3)
    ; poligono 194: (110,63) (108,59) (114,56) cor=(43,34,34)
    li      t0, 0x2022222B
    sw      t0, 0x1810(t3)
    li      t0, 0x003F006E
    sw      t0, 0x1810(t3)
    li      t0, 0x003B006C
    sw      t0, 0x1810(t3)
    li      t0, 0x00380072
    sw      t0, 0x1810(t3)
    ; poligono 195: (110,63) (102,68) (108,59) cor=(57,50,52)
    li      t0, 0x20343239
    sw      t0, 0x1810(t3)
    li      t0, 0x003F006E
    sw      t0, 0x1810(t3)
    li      t0, 0x00440066
    sw      t0, 0x1810(t3)
    li      t0, 0x003B006C
    sw      t0, 0x1810(t3)
    ; poligono 196: (116,61) (125,62) (119,80) cor=(49,36,35)
    li      t0, 0x20232431
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0074
    sw      t0, 0x1810(t3)
    li      t0, 0x003E007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00500077
    sw      t0, 0x1810(t3)
    ; poligono 197: (103,82) (116,61) (119,80) cor=(66,55,52)
    li      t0, 0x20343742
    sw      t0, 0x1810(t3)
    li      t0, 0x00520067
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0074
    sw      t0, 0x1810(t3)
    li      t0, 0x00500077
    sw      t0, 0x1810(t3)
    ; poligono 198: (116,61) (110,63) (114,56) cor=(33,30,30)
    li      t0, 0x201E1E21
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0074
    sw      t0, 0x1810(t3)
    li      t0, 0x003F006E
    sw      t0, 0x1810(t3)
    li      t0, 0x00380072
    sw      t0, 0x1810(t3)
    ; poligono 199: (116,61) (103,82) (106,67) cor=(71,61,60)
    li      t0, 0x203C3D47
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0074
    sw      t0, 0x1810(t3)
    li      t0, 0x00520067
    sw      t0, 0x1810(t3)
    li      t0, 0x0043006A
    sw      t0, 0x1810(t3)
    ; poligono 200: (110,63) (116,61) (106,67) cor=(54,45,45)
    li      t0, 0x202D2D36
    sw      t0, 0x1810(t3)
    li      t0, 0x003F006E
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0074
    sw      t0, 0x1810(t3)
    li      t0, 0x0043006A
    sw      t0, 0x1810(t3)
    ; poligono 201: (124,57) (116,61) (114,56) cor=(29,26,26)
    li      t0, 0x201A1A1D
    sw      t0, 0x1810(t3)
    li      t0, 0x0039007C
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0074
    sw      t0, 0x1810(t3)
    li      t0, 0x00380072
    sw      t0, 0x1810(t3)
    ; poligono 202: (125,62) (116,61) (124,57) cor=(29,26,26)
    li      t0, 0x201A1A1D
    sw      t0, 0x1810(t3)
    li      t0, 0x003E007D
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0074
    sw      t0, 0x1810(t3)
    li      t0, 0x0039007C
    sw      t0, 0x1810(t3)
    ; poligono 203: (132,151) (126,150) (129,143) cor=(24,16,14)
    li      t0, 0x200E1018
    sw      t0, 0x1810(t3)
    li      t0, 0x00970084
    sw      t0, 0x1810(t3)
    li      t0, 0x0096007E
    sw      t0, 0x1810(t3)
    li      t0, 0x008F0081
    sw      t0, 0x1810(t3)
    ; poligono 204: (132,141) (132,151) (129,143) cor=(11,9,5)
    li      t0, 0x2005090B
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0084
    sw      t0, 0x1810(t3)
    li      t0, 0x00970084
    sw      t0, 0x1810(t3)
    li      t0, 0x008F0081
    sw      t0, 0x1810(t3)
    ; poligono 205: (129,158) (132,151) (134,155) cor=(27,12,12)
    li      t0, 0x200C0C1B
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0081
    sw      t0, 0x1810(t3)
    li      t0, 0x00970084
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0086
    sw      t0, 0x1810(t3)
    ; poligono 206: (126,150) (132,151) (129,158) cor=(38,28,27)
    li      t0, 0x201B1C26
    sw      t0, 0x1810(t3)
    li      t0, 0x0096007E
    sw      t0, 0x1810(t3)
    li      t0, 0x00970084
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0081
    sw      t0, 0x1810(t3)
    ; poligono 207: (132,151) (135,140) (134,155) cor=(11,3,1)
    li      t0, 0x2001030B
    sw      t0, 0x1810(t3)
    li      t0, 0x00970084
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0087
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0086
    sw      t0, 0x1810(t3)
    ; poligono 208: (132,151) (132,141) (135,140) cor=(9,5,2)
    li      t0, 0x20020509
    sw      t0, 0x1810(t3)
    li      t0, 0x00970084
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0084
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0087
    sw      t0, 0x1810(t3)
    ; poligono 209: (128,137) (132,136) (129,143) cor=(43,29,27)
    li      t0, 0x201B1D2B
    sw      t0, 0x1810(t3)
    li      t0, 0x00890080
    sw      t0, 0x1810(t3)
    li      t0, 0x00880084
    sw      t0, 0x1810(t3)
    li      t0, 0x008F0081
    sw      t0, 0x1810(t3)
    ; poligono 210: (126,139) (128,137) (124,143) cor=(45,35,33)
    li      t0, 0x2021232D
    sw      t0, 0x1810(t3)
    li      t0, 0x008B007E
    sw      t0, 0x1810(t3)
    li      t0, 0x00890080
    sw      t0, 0x1810(t3)
    li      t0, 0x008F007C
    sw      t0, 0x1810(t3)
    ; poligono 211: (128,137) (129,143) (124,143) cor=(45,35,34)
    li      t0, 0x2022232D
    sw      t0, 0x1810(t3)
    li      t0, 0x00890080
    sw      t0, 0x1810(t3)
    li      t0, 0x008F0081
    sw      t0, 0x1810(t3)
    li      t0, 0x008F007C
    sw      t0, 0x1810(t3)
    ; poligono 212: (128,137) (126,139) (116,149) cor=(40,34,29)
    li      t0, 0x201D2228
    sw      t0, 0x1810(t3)
    li      t0, 0x00890080
    sw      t0, 0x1810(t3)
    li      t0, 0x008B007E
    sw      t0, 0x1810(t3)
    li      t0, 0x00950074
    sw      t0, 0x1810(t3)
    ; poligono 213: (128,137) (116,149) (112,136) cor=(59,39,39)
    li      t0, 0x2027273B
    sw      t0, 0x1810(t3)
    li      t0, 0x00890080
    sw      t0, 0x1810(t3)
    li      t0, 0x00950074
    sw      t0, 0x1810(t3)
    li      t0, 0x00880070
    sw      t0, 0x1810(t3)
    ; poligono 214: (132,136) (128,137) (112,136) cor=(34,24,24)
    li      t0, 0x20181822
    sw      t0, 0x1810(t3)
    li      t0, 0x00880084
    sw      t0, 0x1810(t3)
    li      t0, 0x00890080
    sw      t0, 0x1810(t3)
    li      t0, 0x00880070
    sw      t0, 0x1810(t3)
    ; poligono 215: (149,136) (138,140) (140,135) cor=(40,18,14)
    li      t0, 0x200E1228
    sw      t0, 0x1810(t3)
    li      t0, 0x00880095
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008A
    sw      t0, 0x1810(t3)
    li      t0, 0x0087008C
    sw      t0, 0x1810(t3)
    ; poligono 216: (143,141) (138,140) (149,136) cor=(62,45,37)
    li      t0, 0x20252D3E
    sw      t0, 0x1810(t3)
    li      t0, 0x008D008F
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008A
    sw      t0, 0x1810(t3)
    li      t0, 0x00880095
    sw      t0, 0x1810(t3)
    ; poligono 217: (138,140) (135,140) (140,135) cor=(43,24,24)
    li      t0, 0x2018182B
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008A
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0087
    sw      t0, 0x1810(t3)
    li      t0, 0x0087008C
    sw      t0, 0x1810(t3)
    ; poligono 218: (138,140) (137,159) (135,140) cor=(11,4,2)
    li      t0, 0x2002040B
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008A
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0089
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0087
    sw      t0, 0x1810(t3)
    ; poligono 219: (142,162) (138,140) (143,141) cor=(18,10,8)
    li      t0, 0x20080A12
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2008E
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008A
    sw      t0, 0x1810(t3)
    li      t0, 0x008D008F
    sw      t0, 0x1810(t3)
    ; poligono 220: (138,140) (142,162) (137,159) cor=(35,22,21)
    li      t0, 0x20151623
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008A
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2008E
    sw      t0, 0x1810(t3)
    li      t0, 0x009F0089
    sw      t0, 0x1810(t3)
    jr      ra
    nop


Frame0002:  ; manual_2
    ; poligono 0: (118,54) (105,56) (108,46) cor=(70,61,65)
    li      t0, 0x20413D46
    sw      t0, 0x1810(t3)
    li      t0, 0x00360076
    sw      t0, 0x1810(t3)
    li      t0, 0x00380069
    sw      t0, 0x1810(t3)
    li      t0, 0x002E006C
    sw      t0, 0x1810(t3)
    ; poligono 1: (172,136) (162,134) (175,82) cor=(39,17,11)
    li      t0, 0x200B1127
    sw      t0, 0x1810(t3)
    li      t0, 0x008800AC
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A2
    sw      t0, 0x1810(t3)
    li      t0, 0x005200AF
    sw      t0, 0x1810(t3)
    ; poligono 2: (107,105) (106,92) (123,81) cor=(68,53,47)
    li      t0, 0x202F3544
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006B
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    li      t0, 0x0051007B
    sw      t0, 0x1810(t3)
    ; poligono 3: (106,92) (107,105) (107,62) cor=(85,77,73)
    li      t0, 0x20494D55
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006B
    sw      t0, 0x1810(t3)
    li      t0, 0x003E006B
    sw      t0, 0x1810(t3)
    ; poligono 4: (107,105) (109,119) (107,62) cor=(84,74,73)
    li      t0, 0x20494A54
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006B
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006D
    sw      t0, 0x1810(t3)
    li      t0, 0x003E006B
    sw      t0, 0x1810(t3)
    ; poligono 5: (226,112) (223,126) (199,84) cor=(59,40,35)
    li      t0, 0x2023283B
    sw      t0, 0x1810(t3)
    li      t0, 0x007000E2
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00DF
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C7
    sw      t0, 0x1810(t3)
    ; poligono 6: (208,61) (209,40) (219,49) cor=(48,34,32)
    li      t0, 0x20202230
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x002800D1
    sw      t0, 0x1810(t3)
    li      t0, 0x003100DB
    sw      t0, 0x1810(t3)
    ; poligono 7: (202,83) (226,112) (199,84) cor=(54,38,30)
    li      t0, 0x201E2636
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CA
    sw      t0, 0x1810(t3)
    li      t0, 0x007000E2
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C7
    sw      t0, 0x1810(t3)
    ; poligono 8: (105,56) (111,57) (107,62) cor=(44,41,43)
    li      t0, 0x202B292C
    sw      t0, 0x1810(t3)
    li      t0, 0x00380069
    sw      t0, 0x1810(t3)
    li      t0, 0x0039006F
    sw      t0, 0x1810(t3)
    li      t0, 0x003E006B
    sw      t0, 0x1810(t3)
    ; poligono 9: (118,54) (111,57) (105,56) cor=(43,38,40)
    li      t0, 0x2028262B
    sw      t0, 0x1810(t3)
    li      t0, 0x00360076
    sw      t0, 0x1810(t3)
    li      t0, 0x0039006F
    sw      t0, 0x1810(t3)
    li      t0, 0x00380069
    sw      t0, 0x1810(t3)
    ; poligono 10: (176,30) (170,58) (157,29) cor=(55,41,34)
    li      t0, 0x20222937
    sw      t0, 0x1810(t3)
    li      t0, 0x001E00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00AA
    sw      t0, 0x1810(t3)
    li      t0, 0x001D009D
    sw      t0, 0x1810(t3)
    ; poligono 11: (106,92) (120,81) (123,81) cor=(42,34,32)
    li      t0, 0x2020222A
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    li      t0, 0x00510078
    sw      t0, 0x1810(t3)
    li      t0, 0x0051007B
    sw      t0, 0x1810(t3)
    ; poligono 12: (109,65) (106,92) (107,62) cor=(83,73,72)
    li      t0, 0x20484953
    sw      t0, 0x1810(t3)
    li      t0, 0x0041006D
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    li      t0, 0x003E006B
    sw      t0, 0x1810(t3)
    ; poligono 13: (109,119) (143,133) (113,134) cor=(37,23,21)
    li      t0, 0x20151725
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006D
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00860071
    sw      t0, 0x1810(t3)
    ; poligono 14: (226,60) (214,67) (219,49) cor=(37,31,26)
    li      t0, 0x201A1F25
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00E2
    sw      t0, 0x1810(t3)
    li      t0, 0x004300D6
    sw      t0, 0x1810(t3)
    li      t0, 0x003100DB
    sw      t0, 0x1810(t3)
    ; poligono 15: (214,67) (208,61) (219,49) cor=(46,34,31)
    li      t0, 0x201F222E
    sw      t0, 0x1810(t3)
    li      t0, 0x004300D6
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x003100DB
    sw      t0, 0x1810(t3)
    ; poligono 16: (229,71) (214,67) (226,60) cor=(28,22,17)
    li      t0, 0x2011161C
    sw      t0, 0x1810(t3)
    li      t0, 0x004700E5
    sw      t0, 0x1810(t3)
    li      t0, 0x004300D6
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00E2
    sw      t0, 0x1810(t3)
    ; poligono 17: (214,67) (229,71) (230,85) cor=(21,17,13)
    li      t0, 0x200D1115
    sw      t0, 0x1810(t3)
    li      t0, 0x004300D6
    sw      t0, 0x1810(t3)
    li      t0, 0x004700E5
    sw      t0, 0x1810(t3)
    li      t0, 0x005500E6
    sw      t0, 0x1810(t3)
    ; poligono 18: (209,40) (198,57) (193,34) cor=(51,41,33)
    li      t0, 0x20212933
    sw      t0, 0x1810(t3)
    li      t0, 0x002800D1
    sw      t0, 0x1810(t3)
    li      t0, 0x003900C6
    sw      t0, 0x1810(t3)
    li      t0, 0x002200C1
    sw      t0, 0x1810(t3)
    ; poligono 19: (208,61) (198,57) (209,40) cor=(56,42,35)
    li      t0, 0x20232A38
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x003900C6
    sw      t0, 0x1810(t3)
    li      t0, 0x002800D1
    sw      t0, 0x1810(t3)
    ; poligono 20: (198,57) (208,61) (204,65) cor=(26,21,19)
    li      t0, 0x2013151A
    sw      t0, 0x1810(t3)
    li      t0, 0x003900C6
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x004100CC
    sw      t0, 0x1810(t3)
    ; poligono 21: (228,99) (202,83) (230,85) cor=(52,41,37)
    li      t0, 0x20252934
    sw      t0, 0x1810(t3)
    li      t0, 0x006300E4
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CA
    sw      t0, 0x1810(t3)
    li      t0, 0x005500E6
    sw      t0, 0x1810(t3)
    ; poligono 22: (202,83) (228,99) (226,112) cor=(57,43,36)
    li      t0, 0x20242B39
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CA
    sw      t0, 0x1810(t3)
    li      t0, 0x006300E4
    sw      t0, 0x1810(t3)
    li      t0, 0x007000E2
    sw      t0, 0x1810(t3)
    ; poligono 23: (223,126) (196,85) (199,84) cor=(52,36,28)
    li      t0, 0x201C2434
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00DF
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C4
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C7
    sw      t0, 0x1810(t3)
    ; poligono 24: (196,85) (198,82) (199,84) cor=(24,10,3)
    li      t0, 0x20030A18
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C4
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C6
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C7
    sw      t0, 0x1810(t3)
    ; poligono 25: (217,142) (196,85) (223,126) cor=(58,42,36)
    li      t0, 0x20242A3A
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00D9
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C4
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00DF
    sw      t0, 0x1810(t3)
    ; poligono 26: (196,85) (217,142) (192,85) cor=(55,39,31)
    li      t0, 0x201F2737
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C4
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00D9
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C0
    sw      t0, 0x1810(t3)
    ; poligono 27: (168,140) (162,134) (172,136) cor=(37,18,13)
    li      t0, 0x200D1225
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00A8
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A2
    sw      t0, 0x1810(t3)
    li      t0, 0x008800AC
    sw      t0, 0x1810(t3)
    ; poligono 28: (152,174) (143,188) (135,182) cor=(40,24,18)
    li      t0, 0x20121828
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0098
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00B60087
    sw      t0, 0x1810(t3)
    ; poligono 29: (143,188) (152,174) (154,191) cor=(37,21,15)
    li      t0, 0x200F1525
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0098
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF009A
    sw      t0, 0x1810(t3)
    ; poligono 30: (140,80) (143,133) (109,119) cor=(51,27,24)
    li      t0, 0x20181B33
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008C
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008F
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006D
    sw      t0, 0x1810(t3)
    ; poligono 31: (162,134) (140,80) (175,82) cor=(56,40,34)
    li      t0, 0x20222838
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A2
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008C
    sw      t0, 0x1810(t3)
    li      t0, 0x005200AF
    sw      t0, 0x1810(t3)
    ; poligono 32: (143,133) (140,80) (162,134) cor=(59,34,31)
    li      t0, 0x201F223B
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008F
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008C
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A2
    sw      t0, 0x1810(t3)
    ; poligono 33: (139,29) (128,55) (125,32) cor=(38,27,24)
    li      t0, 0x20181B26
    sw      t0, 0x1810(t3)
    li      t0, 0x001D008B
    sw      t0, 0x1810(t3)
    li      t0, 0x00370080
    sw      t0, 0x1810(t3)
    li      t0, 0x0020007D
    sw      t0, 0x1810(t3)
    ; poligono 34: (128,55) (114,37) (125,32) cor=(48,37,36)
    li      t0, 0x20242530
    sw      t0, 0x1810(t3)
    li      t0, 0x00370080
    sw      t0, 0x1810(t3)
    li      t0, 0x00250072
    sw      t0, 0x1810(t3)
    li      t0, 0x0020007D
    sw      t0, 0x1810(t3)
    ; poligono 35: (114,37) (128,55) (108,46) cor=(67,56,55)
    li      t0, 0x20373843
    sw      t0, 0x1810(t3)
    li      t0, 0x00250072
    sw      t0, 0x1810(t3)
    li      t0, 0x00370080
    sw      t0, 0x1810(t3)
    li      t0, 0x002E006C
    sw      t0, 0x1810(t3)
    ; poligono 36: (128,55) (118,54) (108,46) cor=(63,55,53)
    li      t0, 0x2035373F
    sw      t0, 0x1810(t3)
    li      t0, 0x00370080
    sw      t0, 0x1810(t3)
    li      t0, 0x00360076
    sw      t0, 0x1810(t3)
    li      t0, 0x002E006C
    sw      t0, 0x1810(t3)
    ; poligono 37: (170,58) (141,57) (157,29) cor=(58,42,36)
    li      t0, 0x20242A3A
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00AA
    sw      t0, 0x1810(t3)
    li      t0, 0x0039008D
    sw      t0, 0x1810(t3)
    li      t0, 0x001D009D
    sw      t0, 0x1810(t3)
    ; poligono 38: (143,65) (141,57) (170,58) cor=(54,38,32)
    li      t0, 0x20202636
    sw      t0, 0x1810(t3)
    li      t0, 0x0041008F
    sw      t0, 0x1810(t3)
    li      t0, 0x0039008D
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00AA
    sw      t0, 0x1810(t3)
    ; poligono 39: (157,29) (141,57) (139,29) cor=(49,34,32)
    li      t0, 0x20202231
    sw      t0, 0x1810(t3)
    li      t0, 0x001D009D
    sw      t0, 0x1810(t3)
    li      t0, 0x0039008D
    sw      t0, 0x1810(t3)
    li      t0, 0x001D008B
    sw      t0, 0x1810(t3)
    ; poligono 40: (141,57) (128,55) (139,29) cor=(63,42,39)
    li      t0, 0x20272A3F
    sw      t0, 0x1810(t3)
    li      t0, 0x0039008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00370080
    sw      t0, 0x1810(t3)
    li      t0, 0x001D008B
    sw      t0, 0x1810(t3)
    ; poligono 41: (116,79) (118,80) (106,92) cor=(50,43,42)
    li      t0, 0x202A2B32
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0074
    sw      t0, 0x1810(t3)
    li      t0, 0x00500076
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    ; poligono 42: (118,80) (120,81) (106,92) cor=(44,36,34)
    li      t0, 0x2022242C
    sw      t0, 0x1810(t3)
    li      t0, 0x00500076
    sw      t0, 0x1810(t3)
    li      t0, 0x00510078
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    ; poligono 43: (111,57) (103,66) (107,62) cor=(48,43,41)
    li      t0, 0x20292B30
    sw      t0, 0x1810(t3)
    li      t0, 0x0039006F
    sw      t0, 0x1810(t3)
    li      t0, 0x00420067
    sw      t0, 0x1810(t3)
    li      t0, 0x003E006B
    sw      t0, 0x1810(t3)
    ; poligono 44: (103,66) (109,65) (107,62) cor=(62,55,53)
    li      t0, 0x2035373E
    sw      t0, 0x1810(t3)
    li      t0, 0x00420067
    sw      t0, 0x1810(t3)
    li      t0, 0x0041006D
    sw      t0, 0x1810(t3)
    li      t0, 0x003E006B
    sw      t0, 0x1810(t3)
    ; poligono 45: (202,83) (210,70) (230,85) cor=(48,32,26)
    li      t0, 0x201A2030
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CA
    sw      t0, 0x1810(t3)
    li      t0, 0x004600D2
    sw      t0, 0x1810(t3)
    li      t0, 0x005500E6
    sw      t0, 0x1810(t3)
    ; poligono 46: (210,70) (214,67) (230,85) cor=(42,33,29)
    li      t0, 0x201D212A
    sw      t0, 0x1810(t3)
    li      t0, 0x004600D2
    sw      t0, 0x1810(t3)
    li      t0, 0x004300D6
    sw      t0, 0x1810(t3)
    li      t0, 0x005500E6
    sw      t0, 0x1810(t3)
    ; poligono 47: (210,70) (202,83) (204,65) cor=(43,28,26)
    li      t0, 0x201A1C2B
    sw      t0, 0x1810(t3)
    li      t0, 0x004600D2
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CA
    sw      t0, 0x1810(t3)
    li      t0, 0x004100CC
    sw      t0, 0x1810(t3)
    ; poligono 48: (208,61) (210,70) (204,65) cor=(21,14,12)
    li      t0, 0x200C0E15
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x004600D2
    sw      t0, 0x1810(t3)
    li      t0, 0x004100CC
    sw      t0, 0x1810(t3)
    ; poligono 49: (214,67) (210,70) (208,61) cor=(26,20,15)
    li      t0, 0x200F141A
    sw      t0, 0x1810(t3)
    li      t0, 0x004300D6
    sw      t0, 0x1810(t3)
    li      t0, 0x004600D2
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D0
    sw      t0, 0x1810(t3)
    ; poligono 50: (198,57) (185,57) (193,34) cor=(55,41,34)
    li      t0, 0x20222937
    sw      t0, 0x1810(t3)
    li      t0, 0x003900C6
    sw      t0, 0x1810(t3)
    li      t0, 0x003900B9
    sw      t0, 0x1810(t3)
    li      t0, 0x002200C1
    sw      t0, 0x1810(t3)
    ; poligono 51: (185,57) (176,30) (193,34) cor=(58,44,36)
    li      t0, 0x20242C3A
    sw      t0, 0x1810(t3)
    li      t0, 0x003900B9
    sw      t0, 0x1810(t3)
    li      t0, 0x001E00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x002200C1
    sw      t0, 0x1810(t3)
    ; poligono 52: (176,30) (185,57) (170,58) cor=(57,41,35)
    li      t0, 0x20232939
    sw      t0, 0x1810(t3)
    li      t0, 0x001E00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x003900B9
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00AA
    sw      t0, 0x1810(t3)
    ; poligono 53: (185,57) (184,62) (170,58) cor=(21,18,14)
    li      t0, 0x200E1215
    sw      t0, 0x1810(t3)
    li      t0, 0x003900B9
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00AA
    sw      t0, 0x1810(t3)
    ; poligono 54: (196,62) (198,57) (204,65) cor=(18,11,9)
    li      t0, 0x20090B12
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x003900C6
    sw      t0, 0x1810(t3)
    li      t0, 0x004100CC
    sw      t0, 0x1810(t3)
    ; poligono 55: (184,62) (196,62) (189,81) cor=(37,25,20)
    li      t0, 0x20141925
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BD
    sw      t0, 0x1810(t3)
    ; poligono 56: (185,57) (196,62) (184,62) cor=(15,8,6)
    li      t0, 0x2006080F
    sw      t0, 0x1810(t3)
    li      t0, 0x003900B9
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00B8
    sw      t0, 0x1810(t3)
    ; poligono 57: (196,62) (185,57) (198,57) cor=(18,11,9)
    li      t0, 0x20090B12
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x003900B9
    sw      t0, 0x1810(t3)
    li      t0, 0x003900C6
    sw      t0, 0x1810(t3)
    ; poligono 58: (200,83) (202,83) (199,84) cor=(22,8,1)
    li      t0, 0x20010816
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C8
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CA
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C7
    sw      t0, 0x1810(t3)
    ; poligono 59: (198,82) (200,83) (199,84) cor=(22,8,1)
    li      t0, 0x20010816
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C6
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C8
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C7
    sw      t0, 0x1810(t3)
    ; poligono 60: (202,83) (200,83) (204,65) cor=(38,24,17)
    li      t0, 0x20111826
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CA
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C8
    sw      t0, 0x1810(t3)
    li      t0, 0x004100CC
    sw      t0, 0x1810(t3)
    ; poligono 61: (200,83) (198,82) (204,65) cor=(36,22,15)
    li      t0, 0x200F1624
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C8
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C6
    sw      t0, 0x1810(t3)
    li      t0, 0x004100CC
    sw      t0, 0x1810(t3)
    ; poligono 62: (178,83) (180,80) (182,84) cor=(15,7,3)
    li      t0, 0x2003070F
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B2
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B4
    sw      t0, 0x1810(t3)
    li      t0, 0x005400B6
    sw      t0, 0x1810(t3)
    ; poligono 63: (178,83) (172,136) (175,82) cor=(47,31,25)
    li      t0, 0x20191F2F
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B2
    sw      t0, 0x1810(t3)
    li      t0, 0x008800AC
    sw      t0, 0x1810(t3)
    li      t0, 0x005200AF
    sw      t0, 0x1810(t3)
    ; poligono 64: (178,83) (182,84) (172,136) cor=(47,31,25)
    li      t0, 0x20191F2F
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B2
    sw      t0, 0x1810(t3)
    li      t0, 0x005400B6
    sw      t0, 0x1810(t3)
    li      t0, 0x008800AC
    sw      t0, 0x1810(t3)
    ; poligono 65: (180,80) (185,80) (182,84) cor=(14,8,0)
    li      t0, 0x2000080E
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B4
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B9
    sw      t0, 0x1810(t3)
    li      t0, 0x005400B6
    sw      t0, 0x1810(t3)
    ; poligono 66: (185,80) (184,62) (189,81) cor=(36,22,15)
    li      t0, 0x200F1624
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B9
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BD
    sw      t0, 0x1810(t3)
    ; poligono 67: (185,80) (180,80) (184,62) cor=(35,21,14)
    li      t0, 0x200E1523
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B9
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B4
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00B8
    sw      t0, 0x1810(t3)
    ; poligono 68: (184,62) (168,66) (170,58) cor=(26,21,16)
    li      t0, 0x2010151A
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x004200A8
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00AA
    sw      t0, 0x1810(t3)
    ; poligono 69: (180,80) (168,66) (184,62) cor=(37,23,16)
    li      t0, 0x20101725
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B4
    sw      t0, 0x1810(t3)
    li      t0, 0x004200A8
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00B8
    sw      t0, 0x1810(t3)
    ; poligono 70: (140,80) (168,66) (175,82) cor=(44,29,23)
    li      t0, 0x20171D2C
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008C
    sw      t0, 0x1810(t3)
    li      t0, 0x004200A8
    sw      t0, 0x1810(t3)
    li      t0, 0x005200AF
    sw      t0, 0x1810(t3)
    ; poligono 71: (168,66) (143,65) (170,58) cor=(50,36,29)
    li      t0, 0x201D2432
    sw      t0, 0x1810(t3)
    li      t0, 0x004200A8
    sw      t0, 0x1810(t3)
    li      t0, 0x0041008F
    sw      t0, 0x1810(t3)
    li      t0, 0x003A00AA
    sw      t0, 0x1810(t3)
    ; poligono 72: (168,66) (140,80) (143,65) cor=(50,34,28)
    li      t0, 0x201C2232
    sw      t0, 0x1810(t3)
    li      t0, 0x004200A8
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008C
    sw      t0, 0x1810(t3)
    li      t0, 0x0041008F
    sw      t0, 0x1810(t3)
    ; poligono 73: (196,85) (194,81) (198,82) cor=(20,9,4)
    li      t0, 0x20040914
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C4
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C2
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C6
    sw      t0, 0x1810(t3)
    ; poligono 74: (196,62) (194,81) (189,81) cor=(37,22,16)
    li      t0, 0x20101625
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C2
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BD
    sw      t0, 0x1810(t3)
    ; poligono 75: (194,81) (192,85) (189,81) cor=(20,13,5)
    li      t0, 0x20050D14
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C2
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C0
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BD
    sw      t0, 0x1810(t3)
    ; poligono 76: (194,81) (196,85) (192,85) cor=(19,8,5)
    li      t0, 0x20050813
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C2
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C4
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C0
    sw      t0, 0x1810(t3)
    ; poligono 77: (198,82) (194,81) (204,65) cor=(37,22,17)
    li      t0, 0x20111625
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C6
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C2
    sw      t0, 0x1810(t3)
    li      t0, 0x004100CC
    sw      t0, 0x1810(t3)
    ; poligono 78: (194,81) (196,62) (204,65) cor=(40,25,23)
    li      t0, 0x20171928
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C2
    sw      t0, 0x1810(t3)
    li      t0, 0x003E00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x004100CC
    sw      t0, 0x1810(t3)
    ; poligono 79: (184,141) (187,85) (192,85) cor=(52,32,25)
    li      t0, 0x20192034
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x005500BB
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C0
    sw      t0, 0x1810(t3)
    ; poligono 80: (185,80) (187,85) (182,84) cor=(14,5,0)
    li      t0, 0x2000050E
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B9
    sw      t0, 0x1810(t3)
    li      t0, 0x005500BB
    sw      t0, 0x1810(t3)
    li      t0, 0x005400B6
    sw      t0, 0x1810(t3)
    ; poligono 81: (192,85) (187,85) (189,81) cor=(17,6,3)
    li      t0, 0x20030611
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C0
    sw      t0, 0x1810(t3)
    li      t0, 0x005500BB
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BD
    sw      t0, 0x1810(t3)
    ; poligono 82: (187,85) (185,80) (189,81) cor=(17,10,2)
    li      t0, 0x20020A11
    sw      t0, 0x1810(t3)
    li      t0, 0x005500BB
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B9
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BD
    sw      t0, 0x1810(t3)
    ; poligono 83: (193,174) (185,180) (183,153) cor=(53,33,26)
    li      t0, 0x201A2135
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00C1
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400B9
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B7
    sw      t0, 0x1810(t3)
    ; poligono 84: (186,145) (193,174) (183,153) cor=(51,29,22)
    li      t0, 0x20161D33
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BA
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00C1
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B7
    sw      t0, 0x1810(t3)
    ; poligono 85: (193,174) (186,145) (202,165) cor=(59,37,31)
    li      t0, 0x201F253B
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00C1
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BA
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500CA
    sw      t0, 0x1810(t3)
    ; poligono 86: (202,165) (186,145) (209,155) cor=(58,38,31)
    li      t0, 0x201F263A
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500CA
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BA
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00D1
    sw      t0, 0x1810(t3)
    ; poligono 87: (186,145) (217,142) (209,155) cor=(62,42,35)
    li      t0, 0x20232A3E
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BA
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00D9
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00D1
    sw      t0, 0x1810(t3)
    ; poligono 88: (217,142) (186,145) (192,85) cor=(57,37,30)
    li      t0, 0x201E2539
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00D9
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BA
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C0
    sw      t0, 0x1810(t3)
    ; poligono 89: (186,145) (184,141) (192,85) cor=(47,22,17)
    li      t0, 0x2011162F
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BA
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x005500C0
    sw      t0, 0x1810(t3)
    ; poligono 90: (173,157) (179,161) (172,168) cor=(33,14,11)
    li      t0, 0x200B0E21
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AC
    sw      t0, 0x1810(t3)
    ; poligono 91: (185,180) (179,161) (183,153) cor=(52,30,24)
    li      t0, 0x20181E34
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400B9
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100B3
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B7
    sw      t0, 0x1810(t3)
    ; poligono 92: (173,141) (168,140) (172,136) cor=(39,20,14)
    li      t0, 0x200E1427
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00A8
    sw      t0, 0x1810(t3)
    li      t0, 0x008800AC
    sw      t0, 0x1810(t3)
    ; poligono 93: (179,161) (177,153) (183,153) cor=(39,20,15)
    li      t0, 0x200F1427
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100B3
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B1
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B7
    sw      t0, 0x1810(t3)
    ; poligono 94: (177,153) (179,161) (173,157) cor=(22,13,7)
    li      t0, 0x20070D16
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B1
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100B3
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00AD
    sw      t0, 0x1810(t3)
    ; poligono 95: (173,141) (177,153) (173,157) cor=(7,4,2)
    li      t0, 0x20020407
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B1
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00AD
    sw      t0, 0x1810(t3)
    ; poligono 96: (177,187) (167,191) (172,168) cor=(49,29,22)
    li      t0, 0x20161D31
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00B1
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00A7
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AC
    sw      t0, 0x1810(t3)
    ; poligono 97: (177,187) (179,161) (185,180) cor=(50,30,23)
    li      t0, 0x20171E32
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00B1
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400B9
    sw      t0, 0x1810(t3)
    ; poligono 98: (179,161) (177,187) (172,168) cor=(52,32,25)
    li      t0, 0x20192034
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00BB00B1
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AC
    sw      t0, 0x1810(t3)
    ; poligono 99: (117,148) (127,142) (121,157) cor=(53,35,29)
    li      t0, 0x201D2335
    sw      t0, 0x1810(t3)
    li      t0, 0x00940075
    sw      t0, 0x1810(t3)
    li      t0, 0x008E007F
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0079
    sw      t0, 0x1810(t3)
    ; poligono 100: (120,81) (122,78) (123,81) cor=(27,20,18)
    li      t0, 0x2012141B
    sw      t0, 0x1810(t3)
    li      t0, 0x00510078
    sw      t0, 0x1810(t3)
    li      t0, 0x004E007A
    sw      t0, 0x1810(t3)
    li      t0, 0x0051007B
    sw      t0, 0x1810(t3)
    ; poligono 101: (122,78) (127,77) (123,81) cor=(28,21,19)
    li      t0, 0x2013151C
    sw      t0, 0x1810(t3)
    li      t0, 0x004E007A
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007F
    sw      t0, 0x1810(t3)
    li      t0, 0x0051007B
    sw      t0, 0x1810(t3)
    ; poligono 102: (107,105) (133,82) (109,119) cor=(75,54,50)
    li      t0, 0x2032364B
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006B
    sw      t0, 0x1810(t3)
    li      t0, 0x00520085
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006D
    sw      t0, 0x1810(t3)
    ; poligono 103: (178,83) (176,81) (180,80) cor=(14,8,1)
    li      t0, 0x2001080E
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B2
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B0
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B4
    sw      t0, 0x1810(t3)
    ; poligono 104: (168,66) (176,81) (175,82) cor=(32,16,10)
    li      t0, 0x200A1020
    sw      t0, 0x1810(t3)
    li      t0, 0x004200A8
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B0
    sw      t0, 0x1810(t3)
    li      t0, 0x005200AF
    sw      t0, 0x1810(t3)
    ; poligono 105: (176,81) (168,66) (180,80) cor=(33,17,11)
    li      t0, 0x200B1121
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B0
    sw      t0, 0x1810(t3)
    li      t0, 0x004200A8
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B4
    sw      t0, 0x1810(t3)
    ; poligono 106: (177,153) (182,146) (183,153) cor=(34,16,13)
    li      t0, 0x200D1022
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B1
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B6
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B7
    sw      t0, 0x1810(t3)
    ; poligono 107: (182,146) (186,145) (183,153) cor=(45,23,17)
    li      t0, 0x2011172D
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B6
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BA
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B7
    sw      t0, 0x1810(t3)
    ; poligono 108: (186,145) (182,146) (184,141) cor=(41,27,18)
    li      t0, 0x20121B29
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BA
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B6
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B8
    sw      t0, 0x1810(t3)
    ; poligono 109: (182,84) (179,139) (172,136) cor=(46,22,17)
    li      t0, 0x2011162E
    sw      t0, 0x1810(t3)
    li      t0, 0x005400B6
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x008800AC
    sw      t0, 0x1810(t3)
    ; poligono 110: (179,139) (173,141) (172,136) cor=(33,17,11)
    li      t0, 0x200B1121
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x008800AC
    sw      t0, 0x1810(t3)
    ; poligono 111: (179,139) (177,153) (173,141) cor=(19,4,3)
    li      t0, 0x20030413
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B1
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00AD
    sw      t0, 0x1810(t3)
    ; poligono 112: (182,146) (179,139) (184,141) cor=(39,21,17)
    li      t0, 0x20111527
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B6
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B8
    sw      t0, 0x1810(t3)
    ; poligono 113: (187,85) (179,139) (182,84) cor=(49,33,26)
    li      t0, 0x201A2131
    sw      t0, 0x1810(t3)
    li      t0, 0x005500BB
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x005400B6
    sw      t0, 0x1810(t3)
    ; poligono 114: (179,139) (187,85) (184,141) cor=(48,23,18)
    li      t0, 0x20121730
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x005500BB
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B8
    sw      t0, 0x1810(t3)
    ; poligono 115: (132,158) (126,167) (121,157) cor=(53,36,35)
    li      t0, 0x20232435
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0084
    sw      t0, 0x1810(t3)
    li      t0, 0x00A7007E
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0079
    sw      t0, 0x1810(t3)
    ; poligono 116: (132,158) (136,166) (126,167) cor=(62,45,46)
    li      t0, 0x202E2D3E
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0084
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60088
    sw      t0, 0x1810(t3)
    li      t0, 0x00A7007E
    sw      t0, 0x1810(t3)
    ; poligono 117: (152,135) (143,133) (162,134) cor=(38,17,13)
    li      t0, 0x200D1126
    sw      t0, 0x1810(t3)
    li      t0, 0x00870098
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008F
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A2
    sw      t0, 0x1810(t3)
    ; poligono 118: (168,140) (161,140) (162,134) cor=(44,23,19)
    li      t0, 0x2013172C
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00A8
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00A1
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A2
    sw      t0, 0x1810(t3)
    ; poligono 119: (129,138) (127,142) (117,148) cor=(39,30,26)
    li      t0, 0x201A1E27
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0081
    sw      t0, 0x1810(t3)
    li      t0, 0x008E007F
    sw      t0, 0x1810(t3)
    li      t0, 0x00940075
    sw      t0, 0x1810(t3)
    ; poligono 120: (117,78) (118,80) (116,79) cor=(42,35,33)
    li      t0, 0x2021232A
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0075
    sw      t0, 0x1810(t3)
    li      t0, 0x00500076
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0074
    sw      t0, 0x1810(t3)
    ; poligono 121: (122,78) (129,60) (127,77) cor=(42,28,26)
    li      t0, 0x201A1C2A
    sw      t0, 0x1810(t3)
    li      t0, 0x004E007A
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0081
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007F
    sw      t0, 0x1810(t3)
    ; poligono 122: (129,60) (141,57) (143,65) cor=(37,24,23)
    li      t0, 0x20171825
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0081
    sw      t0, 0x1810(t3)
    li      t0, 0x0039008D
    sw      t0, 0x1810(t3)
    li      t0, 0x0041008F
    sw      t0, 0x1810(t3)
    ; poligono 123: (141,57) (129,60) (128,55) cor=(32,22,21)
    li      t0, 0x20151620
    sw      t0, 0x1810(t3)
    li      t0, 0x0039008D
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0081
    sw      t0, 0x1810(t3)
    li      t0, 0x00370080
    sw      t0, 0x1810(t3)
    ; poligono 124: (127,77) (128,82) (123,81) cor=(25,16,12)
    li      t0, 0x200C1019
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007F
    sw      t0, 0x1810(t3)
    li      t0, 0x00520080
    sw      t0, 0x1810(t3)
    li      t0, 0x0051007B
    sw      t0, 0x1810(t3)
    ; poligono 125: (128,82) (107,105) (123,81) cor=(56,41,35)
    li      t0, 0x20232938
    sw      t0, 0x1810(t3)
    li      t0, 0x00520080
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006B
    sw      t0, 0x1810(t3)
    li      t0, 0x0051007B
    sw      t0, 0x1810(t3)
    ; poligono 126: (128,82) (133,82) (107,105) cor=(48,33,27)
    li      t0, 0x201B2130
    sw      t0, 0x1810(t3)
    li      t0, 0x00520080
    sw      t0, 0x1810(t3)
    li      t0, 0x00520085
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006B
    sw      t0, 0x1810(t3)
    ; poligono 127: (140,80) (138,79) (143,65) cor=(34,19,14)
    li      t0, 0x200E1322
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008C
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008A
    sw      t0, 0x1810(t3)
    li      t0, 0x0041008F
    sw      t0, 0x1810(t3)
    ; poligono 128: (138,79) (136,78) (143,65) cor=(34,19,17)
    li      t0, 0x20111322
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008A
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0088
    sw      t0, 0x1810(t3)
    li      t0, 0x0041008F
    sw      t0, 0x1810(t3)
    ; poligono 129: (136,78) (131,78) (143,65) cor=(35,20,18)
    li      t0, 0x20121423
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0088
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0083
    sw      t0, 0x1810(t3)
    li      t0, 0x0041008F
    sw      t0, 0x1810(t3)
    ; poligono 130: (131,78) (129,60) (143,65) cor=(40,29,26)
    li      t0, 0x201A1D28
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0083
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0081
    sw      t0, 0x1810(t3)
    li      t0, 0x0041008F
    sw      t0, 0x1810(t3)
    ; poligono 131: (129,60) (131,78) (127,77) cor=(42,27,25)
    li      t0, 0x20191B2A
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0081
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0083
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007F
    sw      t0, 0x1810(t3)
    ; poligono 132: (131,78) (136,78) (133,82) cor=(34,23,20)
    li      t0, 0x20141722
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0083
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0088
    sw      t0, 0x1810(t3)
    li      t0, 0x00520085
    sw      t0, 0x1810(t3)
    ; poligono 133: (131,78) (128,82) (127,77) cor=(28,17,14)
    li      t0, 0x200E111C
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0083
    sw      t0, 0x1810(t3)
    li      t0, 0x00520080
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007F
    sw      t0, 0x1810(t3)
    ; poligono 134: (128,82) (131,78) (133,82) cor=(28,17,14)
    li      t0, 0x200E111C
    sw      t0, 0x1810(t3)
    li      t0, 0x00520080
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0083
    sw      t0, 0x1810(t3)
    li      t0, 0x00520085
    sw      t0, 0x1810(t3)
    ; poligono 135: (176,83) (178,83) (175,82) cor=(19,11,7)
    li      t0, 0x20070B13
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B0
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B2
    sw      t0, 0x1810(t3)
    li      t0, 0x005200AF
    sw      t0, 0x1810(t3)
    ; poligono 136: (176,81) (176,83) (175,82) cor=(14,8,1)
    li      t0, 0x2001080E
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B0
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B0
    sw      t0, 0x1810(t3)
    li      t0, 0x005200AF
    sw      t0, 0x1810(t3)
    ; poligono 137: (176,83) (176,81) (178,83) cor=(14,8,1)
    li      t0, 0x2001080E
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B0
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B0
    sw      t0, 0x1810(t3)
    li      t0, 0x005300B2
    sw      t0, 0x1810(t3)
    ; poligono 138: (178,142) (182,146) (177,153) cor=(18,4,2)
    li      t0, 0x20020412
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00B2
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B6
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B1
    sw      t0, 0x1810(t3)
    ; poligono 139: (179,139) (178,142) (177,153) cor=(22,4,6)
    li      t0, 0x20060416
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00B2
    sw      t0, 0x1810(t3)
    li      t0, 0x009900B1
    sw      t0, 0x1810(t3)
    ; poligono 140: (178,142) (179,139) (182,146) cor=(39,21,17)
    li      t0, 0x20111527
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00B2
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x009200B6
    sw      t0, 0x1810(t3)
    ; poligono 141: (127,142) (129,150) (121,157) cor=(48,31,31)
    li      t0, 0x201F1F30
    sw      t0, 0x1810(t3)
    li      t0, 0x008E007F
    sw      t0, 0x1810(t3)
    li      t0, 0x00960081
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0079
    sw      t0, 0x1810(t3)
    ; poligono 142: (129,150) (132,158) (121,157) cor=(53,38,38)
    li      t0, 0x20262635
    sw      t0, 0x1810(t3)
    li      t0, 0x00960081
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0084
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0079
    sw      t0, 0x1810(t3)
    ; poligono 143: (132,142) (129,150) (127,142) cor=(36,23,23)
    li      t0, 0x20171724
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0084
    sw      t0, 0x1810(t3)
    li      t0, 0x00960081
    sw      t0, 0x1810(t3)
    li      t0, 0x008E007F
    sw      t0, 0x1810(t3)
    ; poligono 144: (143,171) (152,164) (152,174) cor=(40,18,14)
    li      t0, 0x200E1228
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40098
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0098
    sw      t0, 0x1810(t3)
    ; poligono 145: (130,175) (143,171) (135,182) cor=(57,43,36)
    li      t0, 0x20242B39
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF0082
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00B60087
    sw      t0, 0x1810(t3)
    ; poligono 146: (143,171) (152,174) (135,182) cor=(48,24,21)
    li      t0, 0x20151830
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0098
    sw      t0, 0x1810(t3)
    li      t0, 0x00B60087
    sw      t0, 0x1810(t3)
    ; poligono 147: (126,167) (143,171) (130,175) cor=(62,44,39)
    li      t0, 0x20272C3E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A7007E
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF0082
    sw      t0, 0x1810(t3)
    ; poligono 148: (136,166) (143,171) (126,167) cor=(57,38,35)
    li      t0, 0x20232639
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60088
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A7007E
    sw      t0, 0x1810(t3)
    ; poligono 149: (152,164) (161,164) (152,174) cor=(34,17,15)
    li      t0, 0x200F1122
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40098
    sw      t0, 0x1810(t3)
    li      t0, 0x00A400A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0098
    sw      t0, 0x1810(t3)
    ; poligono 150: (161,164) (161,140) (168,140) cor=(18,10,8)
    li      t0, 0x20080A12
    sw      t0, 0x1810(t3)
    li      t0, 0x00A400A1
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00A1
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00A8
    sw      t0, 0x1810(t3)
    ; poligono 151: (117,78) (119,78) (118,80) cor=(39,32,30)
    li      t0, 0x201E2027
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0075
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0077
    sw      t0, 0x1810(t3)
    li      t0, 0x00500076
    sw      t0, 0x1810(t3)
    ; poligono 152: (118,80) (119,78) (120,81) cor=(32,25,23)
    li      t0, 0x20171920
    sw      t0, 0x1810(t3)
    li      t0, 0x00500076
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0077
    sw      t0, 0x1810(t3)
    li      t0, 0x00510078
    sw      t0, 0x1810(t3)
    ; poligono 153: (119,78) (122,78) (120,81) cor=(35,28,26)
    li      t0, 0x201A1C23
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0077
    sw      t0, 0x1810(t3)
    li      t0, 0x004E007A
    sw      t0, 0x1810(t3)
    li      t0, 0x00510078
    sw      t0, 0x1810(t3)
    ; poligono 154: (119,78) (104,80) (122,78) cor=(41,34,32)
    li      t0, 0x20202229
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0077
    sw      t0, 0x1810(t3)
    li      t0, 0x00500068
    sw      t0, 0x1810(t3)
    li      t0, 0x004E007A
    sw      t0, 0x1810(t3)
    ; poligono 155: (104,80) (116,79) (106,92) cor=(77,68,62)
    li      t0, 0x203E444D
    sw      t0, 0x1810(t3)
    li      t0, 0x00500068
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0074
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    ; poligono 156: (109,65) (104,80) (106,92) cor=(81,73,71)
    li      t0, 0x20474951
    sw      t0, 0x1810(t3)
    li      t0, 0x0041006D
    sw      t0, 0x1810(t3)
    li      t0, 0x00500068
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    ; poligono 157: (104,80) (117,78) (116,79) cor=(48,40,37)
    li      t0, 0x20252830
    sw      t0, 0x1810(t3)
    li      t0, 0x00500068
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0075
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0074
    sw      t0, 0x1810(t3)
    ; poligono 158: (104,80) (119,78) (117,78) cor=(44,37,35)
    li      t0, 0x2023252C
    sw      t0, 0x1810(t3)
    li      t0, 0x00500068
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0077
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0075
    sw      t0, 0x1810(t3)
    ; poligono 159: (139,81) (138,79) (140,80) cor=(27,16,13)
    li      t0, 0x200D101B
    sw      t0, 0x1810(t3)
    li      t0, 0x0051008B
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008A
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008C
    sw      t0, 0x1810(t3)
    ; poligono 160: (136,78) (136,81) (133,82) cor=(30,19,16)
    li      t0, 0x2010131E
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0088
    sw      t0, 0x1810(t3)
    li      t0, 0x00510088
    sw      t0, 0x1810(t3)
    li      t0, 0x00520085
    sw      t0, 0x1810(t3)
    ; poligono 161: (138,79) (136,81) (136,78) cor=(27,16,13)
    li      t0, 0x200D101B
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008A
    sw      t0, 0x1810(t3)
    li      t0, 0x00510088
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0088
    sw      t0, 0x1810(t3)
    ; poligono 162: (139,81) (136,81) (138,79) cor=(27,16,13)
    li      t0, 0x200D101B
    sw      t0, 0x1810(t3)
    li      t0, 0x0051008B
    sw      t0, 0x1810(t3)
    li      t0, 0x00510088
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008A
    sw      t0, 0x1810(t3)
    ; poligono 163: (133,82) (136,81) (109,119) cor=(49,36,29)
    li      t0, 0x201D2431
    sw      t0, 0x1810(t3)
    li      t0, 0x00520085
    sw      t0, 0x1810(t3)
    li      t0, 0x00510088
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006D
    sw      t0, 0x1810(t3)
    ; poligono 164: (136,81) (140,80) (109,119) cor=(50,37,30)
    li      t0, 0x201E2532
    sw      t0, 0x1810(t3)
    li      t0, 0x00510088
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008C
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006D
    sw      t0, 0x1810(t3)
    ; poligono 165: (136,81) (139,81) (140,80) cor=(27,16,13)
    li      t0, 0x200D101B
    sw      t0, 0x1810(t3)
    li      t0, 0x00510088
    sw      t0, 0x1810(t3)
    li      t0, 0x0051008B
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008C
    sw      t0, 0x1810(t3)
    ; poligono 166: (138,138) (135,139) (143,133) cor=(36,19,20)
    li      t0, 0x20141324
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008A
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0087
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008F
    sw      t0, 0x1810(t3)
    ; poligono 167: (143,133) (135,134) (113,134) cor=(42,32,31)
    li      t0, 0x201F202A
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00860087
    sw      t0, 0x1810(t3)
    li      t0, 0x00860071
    sw      t0, 0x1810(t3)
    ; poligono 168: (135,139) (135,134) (143,133) cor=(39,17,20)
    li      t0, 0x20141127
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0087
    sw      t0, 0x1810(t3)
    li      t0, 0x00860087
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008F
    sw      t0, 0x1810(t3)
    ; poligono 169: (135,134) (135,139) (132,142) cor=(27,14,14)
    li      t0, 0x200E0E1B
    sw      t0, 0x1810(t3)
    li      t0, 0x00860087
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0087
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0084
    sw      t0, 0x1810(t3)
    ; poligono 170: (140,159) (132,158) (137,155) cor=(25,10,10)
    li      t0, 0x200A0A19
    sw      t0, 0x1810(t3)
    li      t0, 0x009F008C
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0084
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0089
    sw      t0, 0x1810(t3)
    ; poligono 171: (140,159) (136,166) (132,158) cor=(32,15,16)
    li      t0, 0x20100F20
    sw      t0, 0x1810(t3)
    li      t0, 0x009F008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60088
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0084
    sw      t0, 0x1810(t3)
    ; poligono 172: (138,138) (140,159) (137,155) cor=(16,9,7)
    li      t0, 0x20070910
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008A
    sw      t0, 0x1810(t3)
    li      t0, 0x009F008C
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0089
    sw      t0, 0x1810(t3)
    ; poligono 173: (145,162) (143,171) (136,166) cor=(33,16,14)
    li      t0, 0x200E1021
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20091
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60088
    sw      t0, 0x1810(t3)
    ; poligono 174: (140,159) (145,162) (136,166) cor=(28,13,11)
    li      t0, 0x200B0D1C
    sw      t0, 0x1810(t3)
    li      t0, 0x009F008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20091
    sw      t0, 0x1810(t3)
    li      t0, 0x00A60088
    sw      t0, 0x1810(t3)
    ; poligono 175: (143,171) (145,162) (152,164) cor=(30,15,13)
    li      t0, 0x200D0F1E
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20091
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40098
    sw      t0, 0x1810(t3)
    ; poligono 176: (145,162) (146,139) (152,164) cor=(30,16,14)
    li      t0, 0x200E101E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20091
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0092
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40098
    sw      t0, 0x1810(t3)
    ; poligono 177: (146,139) (153,140) (152,164) cor=(18,10,8)
    li      t0, 0x20080A12
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0092
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0099
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40098
    sw      t0, 0x1810(t3)
    ; poligono 178: (153,140) (146,139) (152,135) cor=(53,32,28)
    li      t0, 0x201C2035
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0099
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0092
    sw      t0, 0x1810(t3)
    li      t0, 0x00870098
    sw      t0, 0x1810(t3)
    ; poligono 179: (153,140) (152,135) (162,134) cor=(41,20,16)
    li      t0, 0x20101429
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0099
    sw      t0, 0x1810(t3)
    li      t0, 0x00870098
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A2
    sw      t0, 0x1810(t3)
    ; poligono 180: (161,140) (153,140) (162,134) cor=(49,28,24)
    li      t0, 0x20181C31
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00A1
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0099
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A2
    sw      t0, 0x1810(t3)
    ; poligono 181: (153,140) (161,164) (152,164) cor=(24,14,13)
    li      t0, 0x200D0E18
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0099
    sw      t0, 0x1810(t3)
    li      t0, 0x00A400A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40098
    sw      t0, 0x1810(t3)
    ; poligono 182: (161,164) (153,140) (161,140) cor=(17,9,7)
    li      t0, 0x20070911
    sw      t0, 0x1810(t3)
    li      t0, 0x00A400A1
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0099
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00A1
    sw      t0, 0x1810(t3)
    ; poligono 183: (161,164) (163,173) (152,174) cor=(39,17,13)
    li      t0, 0x200D1127
    sw      t0, 0x1810(t3)
    li      t0, 0x00A400A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0098
    sw      t0, 0x1810(t3)
    ; poligono 184: (152,174) (163,173) (154,191) cor=(42,20,14)
    li      t0, 0x200E142A
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE0098
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF009A
    sw      t0, 0x1810(t3)
    ; poligono 185: (163,173) (167,191) (154,191) cor=(47,27,20)
    li      t0, 0x20141B2F
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00A7
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF009A
    sw      t0, 0x1810(t3)
    ; poligono 186: (167,191) (163,173) (172,168) cor=(56,34,28)
    li      t0, 0x201C2238
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00A7
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AC
    sw      t0, 0x1810(t3)
    ; poligono 187: (168,161) (161,164) (168,140) cor=(27,19,17)
    li      t0, 0x2011131B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A8
    sw      t0, 0x1810(t3)
    li      t0, 0x00A400A1
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00A8
    sw      t0, 0x1810(t3)
    ; poligono 188: (168,161) (173,157) (172,168) cor=(28,11,11)
    li      t0, 0x200B0B1C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A8
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AC
    sw      t0, 0x1810(t3)
    ; poligono 189: (163,173) (168,161) (172,168) cor=(35,15,12)
    li      t0, 0x200C0F23
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A8
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AC
    sw      t0, 0x1810(t3)
    ; poligono 190: (168,161) (163,173) (161,164) cor=(30,15,13)
    li      t0, 0x200D0F1E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A8
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A400A1
    sw      t0, 0x1810(t3)
    ; poligono 191: (168,161) (173,141) (173,157) cor=(17,11,12)
    li      t0, 0x200C0B11
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A8
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00AD
    sw      t0, 0x1810(t3)
    ; poligono 192: (173,141) (168,161) (168,140) cor=(18,7,11)
    li      t0, 0x200B0712
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A8
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00A8
    sw      t0, 0x1810(t3)
    ; poligono 193: (103,66) (113,61) (109,65) cor=(66,59,57)
    li      t0, 0x20393B42
    sw      t0, 0x1810(t3)
    li      t0, 0x00420067
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0071
    sw      t0, 0x1810(t3)
    li      t0, 0x0041006D
    sw      t0, 0x1810(t3)
    ; poligono 194: (113,61) (111,57) (118,54) cor=(40,33,34)
    li      t0, 0x20222128
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0071
    sw      t0, 0x1810(t3)
    li      t0, 0x0039006F
    sw      t0, 0x1810(t3)
    li      t0, 0x00360076
    sw      t0, 0x1810(t3)
    ; poligono 195: (113,61) (103,66) (111,57) cor=(53,47,46)
    li      t0, 0x202E2F35
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0071
    sw      t0, 0x1810(t3)
    li      t0, 0x00420067
    sw      t0, 0x1810(t3)
    li      t0, 0x0039006F
    sw      t0, 0x1810(t3)
    ; poligono 196: (120,59) (129,60) (122,78) cor=(44,36,34)
    li      t0, 0x2022242C
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0078
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0081
    sw      t0, 0x1810(t3)
    li      t0, 0x004E007A
    sw      t0, 0x1810(t3)
    ; poligono 197: (104,80) (120,59) (122,78) cor=(65,54,51)
    li      t0, 0x20333641
    sw      t0, 0x1810(t3)
    li      t0, 0x00500068
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0078
    sw      t0, 0x1810(t3)
    li      t0, 0x004E007A
    sw      t0, 0x1810(t3)
    ; poligono 198: (120,59) (113,61) (118,54) cor=(35,28,29)
    li      t0, 0x201D1C23
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0078
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0071
    sw      t0, 0x1810(t3)
    li      t0, 0x00360076
    sw      t0, 0x1810(t3)
    ; poligono 199: (120,59) (104,80) (109,65) cor=(75,66,62)
    li      t0, 0x203E424B
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0078
    sw      t0, 0x1810(t3)
    li      t0, 0x00500068
    sw      t0, 0x1810(t3)
    li      t0, 0x0041006D
    sw      t0, 0x1810(t3)
    ; poligono 200: (113,61) (120,59) (109,65) cor=(50,42,40)
    li      t0, 0x20282A32
    sw      t0, 0x1810(t3)
    li      t0, 0x003D0071
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0078
    sw      t0, 0x1810(t3)
    li      t0, 0x0041006D
    sw      t0, 0x1810(t3)
    ; poligono 201: (128,55) (120,59) (118,54) cor=(33,26,27)
    li      t0, 0x201B1A21
    sw      t0, 0x1810(t3)
    li      t0, 0x00370080
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0078
    sw      t0, 0x1810(t3)
    li      t0, 0x00360076
    sw      t0, 0x1810(t3)
    ; poligono 202: (129,60) (120,59) (128,55) cor=(31,24,24)
    li      t0, 0x2018181F
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0081
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0078
    sw      t0, 0x1810(t3)
    li      t0, 0x00370080
    sw      t0, 0x1810(t3)
    ; poligono 203: (135,150) (129,150) (132,142) cor=(22,9,9)
    li      t0, 0x20090916
    sw      t0, 0x1810(t3)
    li      t0, 0x00960087
    sw      t0, 0x1810(t3)
    li      t0, 0x00960081
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0084
    sw      t0, 0x1810(t3)
    ; poligono 204: (135,139) (135,150) (132,142) cor=(13,5,3)
    li      t0, 0x2003050D
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0087
    sw      t0, 0x1810(t3)
    li      t0, 0x00960087
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0084
    sw      t0, 0x1810(t3)
    ; poligono 205: (132,158) (135,150) (137,155) cor=(24,9,9)
    li      t0, 0x20090918
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0084
    sw      t0, 0x1810(t3)
    li      t0, 0x00960087
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0089
    sw      t0, 0x1810(t3)
    ; poligono 206: (129,150) (135,150) (132,158) cor=(26,13,13)
    li      t0, 0x200D0D1A
    sw      t0, 0x1810(t3)
    li      t0, 0x00960081
    sw      t0, 0x1810(t3)
    li      t0, 0x00960087
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0084
    sw      t0, 0x1810(t3)
    ; poligono 207: (135,150) (138,138) (137,155) cor=(10,3,1)
    li      t0, 0x2001030A
    sw      t0, 0x1810(t3)
    li      t0, 0x00960087
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008A
    sw      t0, 0x1810(t3)
    li      t0, 0x009B0089
    sw      t0, 0x1810(t3)
    ; poligono 208: (135,150) (135,139) (138,138) cor=(9,3,0)
    li      t0, 0x20000309
    sw      t0, 0x1810(t3)
    li      t0, 0x00960087
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0087
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008A
    sw      t0, 0x1810(t3)
    ; poligono 209: (131,136) (135,134) (132,142) cor=(36,21,21)
    li      t0, 0x20151524
    sw      t0, 0x1810(t3)
    li      t0, 0x00880083
    sw      t0, 0x1810(t3)
    li      t0, 0x00860087
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0084
    sw      t0, 0x1810(t3)
    ; poligono 210: (129,138) (131,136) (127,142) cor=(47,33,33)
    li      t0, 0x2021212F
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0081
    sw      t0, 0x1810(t3)
    li      t0, 0x00880083
    sw      t0, 0x1810(t3)
    li      t0, 0x008E007F
    sw      t0, 0x1810(t3)
    ; poligono 211: (131,136) (132,142) (127,142) cor=(38,25,25)
    li      t0, 0x20191926
    sw      t0, 0x1810(t3)
    li      t0, 0x00880083
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0084
    sw      t0, 0x1810(t3)
    li      t0, 0x008E007F
    sw      t0, 0x1810(t3)
    ; poligono 212: (131,136) (129,138) (117,148) cor=(43,30,29)
    li      t0, 0x201D1E2B
    sw      t0, 0x1810(t3)
    li      t0, 0x00880083
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0081
    sw      t0, 0x1810(t3)
    li      t0, 0x00940075
    sw      t0, 0x1810(t3)
    ; poligono 213: (131,136) (117,148) (113,134) cor=(53,37,28)
    li      t0, 0x201C2535
    sw      t0, 0x1810(t3)
    li      t0, 0x00880083
    sw      t0, 0x1810(t3)
    li      t0, 0x00940075
    sw      t0, 0x1810(t3)
    li      t0, 0x00860071
    sw      t0, 0x1810(t3)
    ; poligono 214: (135,134) (131,136) (113,134) cor=(29,22,20)
    li      t0, 0x2014161D
    sw      t0, 0x1810(t3)
    li      t0, 0x00860087
    sw      t0, 0x1810(t3)
    li      t0, 0x00880083
    sw      t0, 0x1810(t3)
    li      t0, 0x00860071
    sw      t0, 0x1810(t3)
    ; poligono 215: (152,135) (141,138) (143,133) cor=(38,17,13)
    li      t0, 0x200D1126
    sw      t0, 0x1810(t3)
    li      t0, 0x00870098
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008D
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008F
    sw      t0, 0x1810(t3)
    ; poligono 216: (146,139) (141,138) (152,135) cor=(59,38,34)
    li      t0, 0x2022263B
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0092
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00870098
    sw      t0, 0x1810(t3)
    ; poligono 217: (141,138) (138,138) (143,133) cor=(41,20,16)
    li      t0, 0x20101429
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008D
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008A
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008F
    sw      t0, 0x1810(t3)
    ; poligono 218: (141,138) (140,159) (138,138) cor=(12,6,5)
    li      t0, 0x2005060C
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008D
    sw      t0, 0x1810(t3)
    li      t0, 0x009F008C
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008A
    sw      t0, 0x1810(t3)
    ; poligono 219: (145,162) (141,138) (146,139) cor=(17,8,7)
    li      t0, 0x20070811
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20091
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008D
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0092
    sw      t0, 0x1810(t3)
    ; poligono 220: (141,138) (145,162) (140,159) cor=(32,21,18)
    li      t0, 0x20121520
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20091
    sw      t0, 0x1810(t3)
    li      t0, 0x009F008C
    sw      t0, 0x1810(t3)
    jr      ra
    nop


Frame0003:  ; manual_3
    ; poligono 0: (121,53) (106,54) (110,44) cor=(67,59,57)
    li      t0, 0x20393B43
    sw      t0, 0x1810(t3)
    li      t0, 0x00350079
    sw      t0, 0x1810(t3)
    li      t0, 0x0036006A
    sw      t0, 0x1810(t3)
    li      t0, 0x002C006E
    sw      t0, 0x1810(t3)
    ; poligono 1: (176,136) (166,134) (178,81) cor=(41,16,11)
    li      t0, 0x200B1029
    sw      t0, 0x1810(t3)
    li      t0, 0x008800B0
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A6
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B2
    sw      t0, 0x1810(t3)
    ; poligono 2: (107,105) (106,92) (126,80) cor=(74,59,53)
    li      t0, 0x20353B4A
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006B
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007E
    sw      t0, 0x1810(t3)
    ; poligono 3: (106,92) (107,105) (109,61) cor=(90,81,76)
    li      t0, 0x204C515A
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006B
    sw      t0, 0x1810(t3)
    li      t0, 0x003D006D
    sw      t0, 0x1810(t3)
    ; poligono 4: (107,105) (109,119) (109,61) cor=(84,75,69)
    li      t0, 0x20454B54
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006B
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006D
    sw      t0, 0x1810(t3)
    li      t0, 0x003D006D
    sw      t0, 0x1810(t3)
    ; poligono 5: (228,111) (224,126) (203,83) cor=(58,44,35)
    li      t0, 0x20232C3A
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00E4
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00E0
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CB
    sw      t0, 0x1810(t3)
    ; poligono 6: (212,60) (213,39) (222,49) cor=(47,35,32)
    li      t0, 0x2020232F
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00D4
    sw      t0, 0x1810(t3)
    li      t0, 0x002700D5
    sw      t0, 0x1810(t3)
    li      t0, 0x003100DE
    sw      t0, 0x1810(t3)
    ; poligono 7: (206,82) (228,111) (203,83) cor=(54,40,30)
    li      t0, 0x201E2836
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CE
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00E4
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CB
    sw      t0, 0x1810(t3)
    ; poligono 8: (106,54) (113,56) (109,61) cor=(40,34,37)
    li      t0, 0x20252228
    sw      t0, 0x1810(t3)
    li      t0, 0x0036006A
    sw      t0, 0x1810(t3)
    li      t0, 0x00380071
    sw      t0, 0x1810(t3)
    li      t0, 0x003D006D
    sw      t0, 0x1810(t3)
    ; poligono 9: (121,53) (113,56) (106,54) cor=(45,40,37)
    li      t0, 0x2025282D
    sw      t0, 0x1810(t3)
    li      t0, 0x00350079
    sw      t0, 0x1810(t3)
    li      t0, 0x00380071
    sw      t0, 0x1810(t3)
    li      t0, 0x0036006A
    sw      t0, 0x1810(t3)
    ; poligono 10: (181,29) (175,56) (161,28) cor=(55,39,31)
    li      t0, 0x201F2737
    sw      t0, 0x1810(t3)
    li      t0, 0x001D00B5
    sw      t0, 0x1810(t3)
    li      t0, 0x003800AF
    sw      t0, 0x1810(t3)
    li      t0, 0x001C00A1
    sw      t0, 0x1810(t3)
    ; poligono 11: (106,92) (123,80) (126,80) cor=(40,34,29)
    li      t0, 0x201D2228
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007B
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007E
    sw      t0, 0x1810(t3)
    ; poligono 12: (111,64) (106,92) (109,61) cor=(77,69,71)
    li      t0, 0x2047454D
    sw      t0, 0x1810(t3)
    li      t0, 0x0040006F
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    li      t0, 0x003D006D
    sw      t0, 0x1810(t3)
    ; poligono 13: (109,119) (146,132) (113,134) cor=(44,28,28)
    li      t0, 0x201C1C2C
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006D
    sw      t0, 0x1810(t3)
    li      t0, 0x00840092
    sw      t0, 0x1810(t3)
    li      t0, 0x00860071
    sw      t0, 0x1810(t3)
    ; poligono 14: (228,60) (218,66) (222,49) cor=(31,23,19)
    li      t0, 0x2013171F
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00E4
    sw      t0, 0x1810(t3)
    li      t0, 0x004200DA
    sw      t0, 0x1810(t3)
    li      t0, 0x003100DE
    sw      t0, 0x1810(t3)
    ; poligono 15: (218,66) (212,60) (222,49) cor=(42,34,30)
    li      t0, 0x201E222A
    sw      t0, 0x1810(t3)
    li      t0, 0x004200DA
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00D4
    sw      t0, 0x1810(t3)
    li      t0, 0x003100DE
    sw      t0, 0x1810(t3)
    ; poligono 16: (231,71) (218,66) (228,60) cor=(20,18,14)
    li      t0, 0x200E1214
    sw      t0, 0x1810(t3)
    li      t0, 0x004700E7
    sw      t0, 0x1810(t3)
    li      t0, 0x004200DA
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00E4
    sw      t0, 0x1810(t3)
    ; poligono 17: (218,66) (231,71) (231,85) cor=(14,12,8)
    li      t0, 0x20080C0E
    sw      t0, 0x1810(t3)
    li      t0, 0x004200DA
    sw      t0, 0x1810(t3)
    li      t0, 0x004700E7
    sw      t0, 0x1810(t3)
    li      t0, 0x005500E7
    sw      t0, 0x1810(t3)
    ; poligono 18: (213,39) (202,56) (197,33) cor=(53,39,32)
    li      t0, 0x20202735
    sw      t0, 0x1810(t3)
    li      t0, 0x002700D5
    sw      t0, 0x1810(t3)
    li      t0, 0x003800CA
    sw      t0, 0x1810(t3)
    li      t0, 0x002100C5
    sw      t0, 0x1810(t3)
    ; poligono 19: (212,60) (202,56) (213,39) cor=(56,42,35)
    li      t0, 0x20232A38
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00D4
    sw      t0, 0x1810(t3)
    li      t0, 0x003800CA
    sw      t0, 0x1810(t3)
    li      t0, 0x002700D5
    sw      t0, 0x1810(t3)
    ; poligono 20: (202,56) (212,60) (208,64) cor=(21,14,12)
    li      t0, 0x200C0E15
    sw      t0, 0x1810(t3)
    li      t0, 0x003800CA
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00D4
    sw      t0, 0x1810(t3)
    li      t0, 0x004000D0
    sw      t0, 0x1810(t3)
    ; poligono 21: (230,98) (206,82) (231,85) cor=(54,40,33)
    li      t0, 0x20212836
    sw      t0, 0x1810(t3)
    li      t0, 0x006200E6
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CE
    sw      t0, 0x1810(t3)
    li      t0, 0x005500E7
    sw      t0, 0x1810(t3)
    ; poligono 22: (206,82) (230,98) (228,111) cor=(58,43,38)
    li      t0, 0x20262B3A
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CE
    sw      t0, 0x1810(t3)
    li      t0, 0x006200E6
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00E4
    sw      t0, 0x1810(t3)
    ; poligono 23: (224,126) (200,84) (203,83) cor=(56,36,29)
    li      t0, 0x201D2438
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00E0
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C8
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CB
    sw      t0, 0x1810(t3)
    ; poligono 24: (200,84) (202,81) (203,83) cor=(17,10,1)
    li      t0, 0x20010A11
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C8
    sw      t0, 0x1810(t3)
    li      t0, 0x005100CA
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CB
    sw      t0, 0x1810(t3)
    ; poligono 25: (218,141) (200,84) (224,126) cor=(60,43,36)
    li      t0, 0x20242B3C
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00DA
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C8
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00E0
    sw      t0, 0x1810(t3)
    ; poligono 26: (200,84) (218,141) (196,84) cor=(61,41,34)
    li      t0, 0x2022293D
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C8
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00DA
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C4
    sw      t0, 0x1810(t3)
    ; poligono 27: (171,139) (166,134) (176,136) cor=(35,19,13)
    li      t0, 0x200D1323
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00AB
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A6
    sw      t0, 0x1810(t3)
    li      t0, 0x008800B0
    sw      t0, 0x1810(t3)
    ; poligono 28: (155,173) (145,188) (137,182) cor=(40,25,19)
    li      t0, 0x20131928
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC0091
    sw      t0, 0x1810(t3)
    li      t0, 0x00B60089
    sw      t0, 0x1810(t3)
    ; poligono 29: (145,188) (155,173) (156,192) cor=(36,22,15)
    li      t0, 0x200F1624
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC0091
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00C0009C
    sw      t0, 0x1810(t3)
    ; poligono 30: (143,79) (146,132) (109,119) cor=(49,27,22)
    li      t0, 0x20161B31
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00840092
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006D
    sw      t0, 0x1810(t3)
    ; poligono 31: (166,134) (143,79) (178,81) cor=(59,41,36)
    li      t0, 0x2024293B
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A6
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B2
    sw      t0, 0x1810(t3)
    ; poligono 32: (146,132) (143,79) (166,134) cor=(57,35,28)
    li      t0, 0x201C2339
    sw      t0, 0x1810(t3)
    li      t0, 0x00840092
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A6
    sw      t0, 0x1810(t3)
    ; poligono 33: (143,28) (132,53) (129,30) cor=(35,27,25)
    li      t0, 0x20191B23
    sw      t0, 0x1810(t3)
    li      t0, 0x001C008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00350084
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0081
    sw      t0, 0x1810(t3)
    ; poligono 34: (132,53) (117,36) (129,30) cor=(47,37,35)
    li      t0, 0x2023252F
    sw      t0, 0x1810(t3)
    li      t0, 0x00350084
    sw      t0, 0x1810(t3)
    li      t0, 0x00240075
    sw      t0, 0x1810(t3)
    li      t0, 0x001E0081
    sw      t0, 0x1810(t3)
    ; poligono 35: (117,36) (132,53) (110,44) cor=(64,53,52)
    li      t0, 0x20343540
    sw      t0, 0x1810(t3)
    li      t0, 0x00240075
    sw      t0, 0x1810(t3)
    li      t0, 0x00350084
    sw      t0, 0x1810(t3)
    li      t0, 0x002C006E
    sw      t0, 0x1810(t3)
    ; poligono 36: (132,53) (121,53) (110,44) cor=(62,54,52)
    li      t0, 0x2034363E
    sw      t0, 0x1810(t3)
    li      t0, 0x00350084
    sw      t0, 0x1810(t3)
    li      t0, 0x00350079
    sw      t0, 0x1810(t3)
    li      t0, 0x002C006E
    sw      t0, 0x1810(t3)
    ; poligono 37: (175,56) (145,55) (161,28) cor=(59,43,37)
    li      t0, 0x20252B3B
    sw      t0, 0x1810(t3)
    li      t0, 0x003800AF
    sw      t0, 0x1810(t3)
    li      t0, 0x00370091
    sw      t0, 0x1810(t3)
    li      t0, 0x001C00A1
    sw      t0, 0x1810(t3)
    ; poligono 38: (147,64) (145,55) (175,56) cor=(54,38,32)
    li      t0, 0x20202636
    sw      t0, 0x1810(t3)
    li      t0, 0x00400093
    sw      t0, 0x1810(t3)
    li      t0, 0x00370091
    sw      t0, 0x1810(t3)
    li      t0, 0x003800AF
    sw      t0, 0x1810(t3)
    ; poligono 39: (161,28) (145,55) (143,28) cor=(48,33,31)
    li      t0, 0x201F2130
    sw      t0, 0x1810(t3)
    li      t0, 0x001C00A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00370091
    sw      t0, 0x1810(t3)
    li      t0, 0x001C008F
    sw      t0, 0x1810(t3)
    ; poligono 40: (145,55) (132,53) (143,28) cor=(57,42,37)
    li      t0, 0x20252A39
    sw      t0, 0x1810(t3)
    li      t0, 0x00370091
    sw      t0, 0x1810(t3)
    li      t0, 0x00350084
    sw      t0, 0x1810(t3)
    li      t0, 0x001C008F
    sw      t0, 0x1810(t3)
    ; poligono 41: (118,78) (120,79) (106,92) cor=(55,49,44)
    li      t0, 0x202C3137
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0076
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0078
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    ; poligono 42: (120,79) (123,80) (106,92) cor=(46,40,35)
    li      t0, 0x2023282E
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0078
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007B
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    ; poligono 43: (113,56) (104,65) (109,61) cor=(48,42,44)
    li      t0, 0x202C2A30
    sw      t0, 0x1810(t3)
    li      t0, 0x00380071
    sw      t0, 0x1810(t3)
    li      t0, 0x00410068
    sw      t0, 0x1810(t3)
    li      t0, 0x003D006D
    sw      t0, 0x1810(t3)
    ; poligono 44: (104,65) (111,64) (109,61) cor=(53,46,47)
    li      t0, 0x202F2E35
    sw      t0, 0x1810(t3)
    li      t0, 0x00410068
    sw      t0, 0x1810(t3)
    li      t0, 0x0040006F
    sw      t0, 0x1810(t3)
    li      t0, 0x003D006D
    sw      t0, 0x1810(t3)
    ; poligono 45: (206,82) (214,69) (231,85) cor=(47,35,28)
    li      t0, 0x201C232F
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CE
    sw      t0, 0x1810(t3)
    li      t0, 0x004500D6
    sw      t0, 0x1810(t3)
    li      t0, 0x005500E7
    sw      t0, 0x1810(t3)
    ; poligono 46: (214,69) (218,66) (231,85) cor=(42,37,32)
    li      t0, 0x2020252A
    sw      t0, 0x1810(t3)
    li      t0, 0x004500D6
    sw      t0, 0x1810(t3)
    li      t0, 0x004200DA
    sw      t0, 0x1810(t3)
    li      t0, 0x005500E7
    sw      t0, 0x1810(t3)
    ; poligono 47: (214,69) (206,82) (208,64) cor=(42,28,21)
    li      t0, 0x20151C2A
    sw      t0, 0x1810(t3)
    li      t0, 0x004500D6
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CE
    sw      t0, 0x1810(t3)
    li      t0, 0x004000D0
    sw      t0, 0x1810(t3)
    ; poligono 48: (212,60) (214,69) (208,64) cor=(26,18,14)
    li      t0, 0x200E121A
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00D4
    sw      t0, 0x1810(t3)
    li      t0, 0x004500D6
    sw      t0, 0x1810(t3)
    li      t0, 0x004000D0
    sw      t0, 0x1810(t3)
    ; poligono 49: (218,66) (214,69) (212,60) cor=(29,21,17)
    li      t0, 0x2011151D
    sw      t0, 0x1810(t3)
    li      t0, 0x004200DA
    sw      t0, 0x1810(t3)
    li      t0, 0x004500D6
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00D4
    sw      t0, 0x1810(t3)
    ; poligono 50: (202,56) (189,55) (197,33) cor=(54,40,31)
    li      t0, 0x201F2836
    sw      t0, 0x1810(t3)
    li      t0, 0x003800CA
    sw      t0, 0x1810(t3)
    li      t0, 0x003700BD
    sw      t0, 0x1810(t3)
    li      t0, 0x002100C5
    sw      t0, 0x1810(t3)
    ; poligono 51: (189,55) (181,29) (197,33) cor=(58,44,35)
    li      t0, 0x20232C3A
    sw      t0, 0x1810(t3)
    li      t0, 0x003700BD
    sw      t0, 0x1810(t3)
    li      t0, 0x001D00B5
    sw      t0, 0x1810(t3)
    li      t0, 0x002100C5
    sw      t0, 0x1810(t3)
    ; poligono 52: (181,29) (189,55) (175,56) cor=(58,43,36)
    li      t0, 0x20242B3A
    sw      t0, 0x1810(t3)
    li      t0, 0x001D00B5
    sw      t0, 0x1810(t3)
    li      t0, 0x003700BD
    sw      t0, 0x1810(t3)
    li      t0, 0x003800AF
    sw      t0, 0x1810(t3)
    ; poligono 53: (189,55) (188,61) (175,56) cor=(23,16,14)
    li      t0, 0x200E1017
    sw      t0, 0x1810(t3)
    li      t0, 0x003700BD
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00BC
    sw      t0, 0x1810(t3)
    li      t0, 0x003800AF
    sw      t0, 0x1810(t3)
    ; poligono 54: (200,61) (202,56) (208,64) cor=(19,12,10)
    li      t0, 0x200A0C13
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x003800CA
    sw      t0, 0x1810(t3)
    li      t0, 0x004000D0
    sw      t0, 0x1810(t3)
    ; poligono 55: (188,61) (200,61) (193,80) cor=(37,25,19)
    li      t0, 0x20131925
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00BC
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C1
    sw      t0, 0x1810(t3)
    ; poligono 56: (189,55) (200,61) (188,61) cor=(15,8,6)
    li      t0, 0x2006080F
    sw      t0, 0x1810(t3)
    li      t0, 0x003700BD
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00BC
    sw      t0, 0x1810(t3)
    ; poligono 57: (200,61) (189,55) (202,56) cor=(15,8,6)
    li      t0, 0x2006080F
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x003700BD
    sw      t0, 0x1810(t3)
    li      t0, 0x003800CA
    sw      t0, 0x1810(t3)
    ; poligono 58: (204,82) (206,82) (203,83) cor=(17,10,1)
    li      t0, 0x20010A11
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CC
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CE
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CB
    sw      t0, 0x1810(t3)
    ; poligono 59: (202,81) (204,82) (203,83) cor=(20,8,1)
    li      t0, 0x20010814
    sw      t0, 0x1810(t3)
    li      t0, 0x005100CA
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CC
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CB
    sw      t0, 0x1810(t3)
    ; poligono 60: (206,82) (204,82) (208,64) cor=(38,24,17)
    li      t0, 0x20111826
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CE
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CC
    sw      t0, 0x1810(t3)
    li      t0, 0x004000D0
    sw      t0, 0x1810(t3)
    ; poligono 61: (204,82) (202,81) (208,64) cor=(34,20,13)
    li      t0, 0x200D1422
    sw      t0, 0x1810(t3)
    li      t0, 0x005200CC
    sw      t0, 0x1810(t3)
    li      t0, 0x005100CA
    sw      t0, 0x1810(t3)
    li      t0, 0x004000D0
    sw      t0, 0x1810(t3)
    ; poligono 62: (182,82) (183,79) (186,83) cor=(11,5,1)
    li      t0, 0x2001050B
    sw      t0, 0x1810(t3)
    li      t0, 0x005200B6
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x005300BA
    sw      t0, 0x1810(t3)
    ; poligono 63: (182,82) (176,136) (178,81) cor=(48,32,26)
    li      t0, 0x201A2030
    sw      t0, 0x1810(t3)
    li      t0, 0x005200B6
    sw      t0, 0x1810(t3)
    li      t0, 0x008800B0
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B2
    sw      t0, 0x1810(t3)
    ; poligono 64: (182,82) (186,83) (176,136) cor=(50,34,28)
    li      t0, 0x201C2232
    sw      t0, 0x1810(t3)
    li      t0, 0x005200B6
    sw      t0, 0x1810(t3)
    li      t0, 0x005300BA
    sw      t0, 0x1810(t3)
    li      t0, 0x008800B0
    sw      t0, 0x1810(t3)
    ; poligono 65: (183,79) (188,79) (186,83) cor=(12,4,1)
    li      t0, 0x2001040C
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BC
    sw      t0, 0x1810(t3)
    li      t0, 0x005300BA
    sw      t0, 0x1810(t3)
    ; poligono 66: (188,79) (188,61) (193,80) cor=(37,23,16)
    li      t0, 0x20101725
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BC
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00BC
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C1
    sw      t0, 0x1810(t3)
    ; poligono 67: (188,79) (183,79) (188,61) cor=(35,21,14)
    li      t0, 0x200E1523
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BC
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00BC
    sw      t0, 0x1810(t3)
    ; poligono 68: (188,61) (173,65) (175,56) cor=(28,21,21)
    li      t0, 0x2015151C
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00BC
    sw      t0, 0x1810(t3)
    li      t0, 0x004100AD
    sw      t0, 0x1810(t3)
    li      t0, 0x003800AF
    sw      t0, 0x1810(t3)
    ; poligono 69: (183,79) (173,65) (188,61) cor=(34,22,17)
    li      t0, 0x20111622
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x004100AD
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00BC
    sw      t0, 0x1810(t3)
    ; poligono 70: (143,79) (173,65) (178,81) cor=(42,26,20)
    li      t0, 0x20141A2A
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x004100AD
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B2
    sw      t0, 0x1810(t3)
    ; poligono 71: (173,65) (147,64) (175,56) cor=(49,34,28)
    li      t0, 0x201C2231
    sw      t0, 0x1810(t3)
    li      t0, 0x004100AD
    sw      t0, 0x1810(t3)
    li      t0, 0x00400093
    sw      t0, 0x1810(t3)
    li      t0, 0x003800AF
    sw      t0, 0x1810(t3)
    ; poligono 72: (173,65) (143,79) (147,64) cor=(49,34,28)
    li      t0, 0x201C2231
    sw      t0, 0x1810(t3)
    li      t0, 0x004100AD
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00400093
    sw      t0, 0x1810(t3)
    ; poligono 73: (200,84) (198,81) (202,81) cor=(20,8,1)
    li      t0, 0x20010814
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C8
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C6
    sw      t0, 0x1810(t3)
    li      t0, 0x005100CA
    sw      t0, 0x1810(t3)
    ; poligono 74: (200,61) (198,81) (193,80) cor=(36,22,15)
    li      t0, 0x200F1624
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C6
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C1
    sw      t0, 0x1810(t3)
    ; poligono 75: (198,81) (196,84) (193,80) cor=(22,13,9)
    li      t0, 0x20090D16
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C6
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C4
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C1
    sw      t0, 0x1810(t3)
    ; poligono 76: (198,81) (200,84) (196,84) cor=(16,9,0)
    li      t0, 0x20000910
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C6
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C8
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C4
    sw      t0, 0x1810(t3)
    ; poligono 77: (202,81) (198,81) (208,64) cor=(39,25,18)
    li      t0, 0x20121927
    sw      t0, 0x1810(t3)
    li      t0, 0x005100CA
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C6
    sw      t0, 0x1810(t3)
    li      t0, 0x004000D0
    sw      t0, 0x1810(t3)
    ; poligono 78: (198,81) (200,61) (208,64) cor=(40,26,22)
    li      t0, 0x20161A28
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C6
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x004000D0
    sw      t0, 0x1810(t3)
    ; poligono 79: (186,141) (191,84) (196,84) cor=(52,35,27)
    li      t0, 0x201B2334
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00BA
    sw      t0, 0x1810(t3)
    li      t0, 0x005400BF
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C4
    sw      t0, 0x1810(t3)
    ; poligono 80: (188,79) (191,84) (186,83) cor=(13,7,3)
    li      t0, 0x2003070D
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BC
    sw      t0, 0x1810(t3)
    li      t0, 0x005400BF
    sw      t0, 0x1810(t3)
    li      t0, 0x005300BA
    sw      t0, 0x1810(t3)
    ; poligono 81: (196,84) (191,84) (193,80) cor=(13,8,3)
    li      t0, 0x2003080D
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C4
    sw      t0, 0x1810(t3)
    li      t0, 0x005400BF
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C1
    sw      t0, 0x1810(t3)
    ; poligono 82: (191,84) (188,79) (193,80) cor=(16,8,5)
    li      t0, 0x20050810
    sw      t0, 0x1810(t3)
    li      t0, 0x005400BF
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BC
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C1
    sw      t0, 0x1810(t3)
    ; poligono 83: (195,173) (187,180) (186,153) cor=(54,34,27)
    li      t0, 0x201B2236
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00C3
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400BB
    sw      t0, 0x1810(t3)
    li      t0, 0x009900BA
    sw      t0, 0x1810(t3)
    ; poligono 84: (189,145) (195,173) (186,153) cor=(50,30,23)
    li      t0, 0x20171E32
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BD
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00C3
    sw      t0, 0x1810(t3)
    li      t0, 0x009900BA
    sw      t0, 0x1810(t3)
    ; poligono 85: (195,173) (189,145) (204,164) cor=(60,38,33)
    li      t0, 0x2021263C
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00C3
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BD
    sw      t0, 0x1810(t3)
    li      t0, 0x00A400CC
    sw      t0, 0x1810(t3)
    ; poligono 86: (204,164) (189,145) (211,155) cor=(55,39,31)
    li      t0, 0x201F2737
    sw      t0, 0x1810(t3)
    li      t0, 0x00A400CC
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BD
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00D3
    sw      t0, 0x1810(t3)
    ; poligono 87: (189,145) (218,141) (211,155) cor=(60,40,33)
    li      t0, 0x2021283C
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BD
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00DA
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00D3
    sw      t0, 0x1810(t3)
    ; poligono 88: (218,141) (189,145) (196,84) cor=(59,37,31)
    li      t0, 0x201F253B
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00DA
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BD
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C4
    sw      t0, 0x1810(t3)
    ; poligono 89: (189,145) (186,141) (196,84) cor=(48,23,18)
    li      t0, 0x20121730
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BD
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00BA
    sw      t0, 0x1810(t3)
    li      t0, 0x005400C4
    sw      t0, 0x1810(t3)
    ; poligono 90: (176,156) (181,160) (175,168) cor=(33,14,8)
    li      t0, 0x20080E21
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000B5
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AF
    sw      t0, 0x1810(t3)
    ; poligono 91: (187,180) (181,160) (186,153) cor=(51,29,23)
    li      t0, 0x20171D33
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400BB
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000B5
    sw      t0, 0x1810(t3)
    li      t0, 0x009900BA
    sw      t0, 0x1810(t3)
    ; poligono 92: (176,140) (171,139) (176,136) cor=(36,20,14)
    li      t0, 0x200E1424
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00AB
    sw      t0, 0x1810(t3)
    li      t0, 0x008800B0
    sw      t0, 0x1810(t3)
    ; poligono 93: (181,160) (180,152) (186,153) cor=(42,23,18)
    li      t0, 0x2012172A
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000B5
    sw      t0, 0x1810(t3)
    li      t0, 0x009800B4
    sw      t0, 0x1810(t3)
    li      t0, 0x009900BA
    sw      t0, 0x1810(t3)
    ; poligono 94: (180,152) (181,160) (176,156) cor=(23,9,7)
    li      t0, 0x20070917
    sw      t0, 0x1810(t3)
    li      t0, 0x009800B4
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000B5
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B0
    sw      t0, 0x1810(t3)
    ; poligono 95: (176,140) (180,152) (176,156) cor=(10,3,1)
    li      t0, 0x2001030A
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x009800B4
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B0
    sw      t0, 0x1810(t3)
    ; poligono 96: (179,186) (169,191) (175,168) cor=(50,30,23)
    li      t0, 0x20171E32
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00A9
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AF
    sw      t0, 0x1810(t3)
    ; poligono 97: (179,186) (181,160) (187,180) cor=(48,28,21)
    li      t0, 0x20151C30
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000B5
    sw      t0, 0x1810(t3)
    li      t0, 0x00B400BB
    sw      t0, 0x1810(t3)
    ; poligono 98: (181,160) (179,186) (175,168) cor=(56,36,29)
    li      t0, 0x201D2438
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000B5
    sw      t0, 0x1810(t3)
    li      t0, 0x00BA00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AF
    sw      t0, 0x1810(t3)
    ; poligono 99: (117,147) (130,141) (122,157) cor=(61,40,36)
    li      t0, 0x2024283D
    sw      t0, 0x1810(t3)
    li      t0, 0x00930075
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0082
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007A
    sw      t0, 0x1810(t3)
    ; poligono 100: (123,80) (124,77) (126,80) cor=(25,18,16)
    li      t0, 0x20101219
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007B
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007C
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007E
    sw      t0, 0x1810(t3)
    ; poligono 101: (124,77) (129,76) (126,80) cor=(31,20,17)
    li      t0, 0x2011141F
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007C
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0081
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007E
    sw      t0, 0x1810(t3)
    ; poligono 102: (107,105) (135,81) (109,119) cor=(78,57,53)
    li      t0, 0x2035394E
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006B
    sw      t0, 0x1810(t3)
    li      t0, 0x00510087
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006D
    sw      t0, 0x1810(t3)
    ; poligono 103: (182,82) (180,80) (183,79) cor=(17,8,4)
    li      t0, 0x20040811
    sw      t0, 0x1810(t3)
    li      t0, 0x005200B6
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B4
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B7
    sw      t0, 0x1810(t3)
    ; poligono 104: (173,65) (180,80) (178,81) cor=(31,16,11)
    li      t0, 0x200B101F
    sw      t0, 0x1810(t3)
    li      t0, 0x004100AD
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B4
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B2
    sw      t0, 0x1810(t3)
    ; poligono 105: (180,80) (173,65) (183,79) cor=(30,15,10)
    li      t0, 0x200A0F1E
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B4
    sw      t0, 0x1810(t3)
    li      t0, 0x004100AD
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B7
    sw      t0, 0x1810(t3)
    ; poligono 106: (180,152) (184,145) (186,153) cor=(33,13,6)
    li      t0, 0x20060D21
    sw      t0, 0x1810(t3)
    li      t0, 0x009800B4
    sw      t0, 0x1810(t3)
    li      t0, 0x009100B8
    sw      t0, 0x1810(t3)
    li      t0, 0x009900BA
    sw      t0, 0x1810(t3)
    ; poligono 107: (184,145) (189,145) (186,153) cor=(45,25,18)
    li      t0, 0x2012192D
    sw      t0, 0x1810(t3)
    li      t0, 0x009100B8
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BD
    sw      t0, 0x1810(t3)
    li      t0, 0x009900BA
    sw      t0, 0x1810(t3)
    ; poligono 108: (189,145) (184,145) (186,141) cor=(42,27,21)
    li      t0, 0x20151B2A
    sw      t0, 0x1810(t3)
    li      t0, 0x009100BD
    sw      t0, 0x1810(t3)
    li      t0, 0x009100B8
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00BA
    sw      t0, 0x1810(t3)
    ; poligono 109: (186,83) (182,138) (176,136) cor=(49,24,21)
    li      t0, 0x20151831
    sw      t0, 0x1810(t3)
    li      t0, 0x005300BA
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x008800B0
    sw      t0, 0x1810(t3)
    ; poligono 110: (182,138) (176,140) (176,136) cor=(38,22,16)
    li      t0, 0x20101626
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x008800B0
    sw      t0, 0x1810(t3)
    ; poligono 111: (182,138) (180,152) (176,140) cor=(14,6,3)
    li      t0, 0x2003060E
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x009800B4
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B0
    sw      t0, 0x1810(t3)
    ; poligono 112: (184,145) (182,138) (186,141) cor=(35,26,18)
    li      t0, 0x20121A23
    sw      t0, 0x1810(t3)
    li      t0, 0x009100B8
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00BA
    sw      t0, 0x1810(t3)
    ; poligono 113: (191,84) (182,138) (186,83) cor=(49,33,25)
    li      t0, 0x20192131
    sw      t0, 0x1810(t3)
    li      t0, 0x005400BF
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x005300BA
    sw      t0, 0x1810(t3)
    ; poligono 114: (182,138) (191,84) (186,141) cor=(47,22,17)
    li      t0, 0x2011162F
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x005400BF
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00BA
    sw      t0, 0x1810(t3)
    ; poligono 115: (134,157) (127,167) (122,157) cor=(53,38,36)
    li      t0, 0x20242635
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0086
    sw      t0, 0x1810(t3)
    li      t0, 0x00A7007F
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007A
    sw      t0, 0x1810(t3)
    ; poligono 116: (134,157) (138,165) (127,167) cor=(62,47,45)
    li      t0, 0x202D2F3E
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0086
    sw      t0, 0x1810(t3)
    li      t0, 0x00A5008A
    sw      t0, 0x1810(t3)
    li      t0, 0x00A7007F
    sw      t0, 0x1810(t3)
    ; poligono 117: (156,134) (146,132) (166,134) cor=(38,14,9)
    li      t0, 0x20090E26
    sw      t0, 0x1810(t3)
    li      t0, 0x0086009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00840092
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A6
    sw      t0, 0x1810(t3)
    ; poligono 118: (171,139) (164,139) (166,134) cor=(49,33,25)
    li      t0, 0x20192131
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00AB
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00A4
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A6
    sw      t0, 0x1810(t3)
    ; poligono 119: (131,137) (130,141) (117,147) cor=(43,30,25)
    li      t0, 0x20191E2B
    sw      t0, 0x1810(t3)
    li      t0, 0x00890083
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0082
    sw      t0, 0x1810(t3)
    li      t0, 0x00930075
    sw      t0, 0x1810(t3)
    ; poligono 120: (119,77) (120,79) (118,78) cor=(35,28,26)
    li      t0, 0x201A1C23
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0077
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0078
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0076
    sw      t0, 0x1810(t3)
    ; poligono 121: (124,77) (133,58) (129,76) cor=(43,28,26)
    li      t0, 0x201A1C2B
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007C
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0085
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0081
    sw      t0, 0x1810(t3)
    ; poligono 122: (133,58) (145,55) (147,64) cor=(32,23,19)
    li      t0, 0x20131720
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0085
    sw      t0, 0x1810(t3)
    li      t0, 0x00370091
    sw      t0, 0x1810(t3)
    li      t0, 0x00400093
    sw      t0, 0x1810(t3)
    ; poligono 123: (145,55) (133,58) (132,53) cor=(32,24,22)
    li      t0, 0x20161820
    sw      t0, 0x1810(t3)
    li      t0, 0x00370091
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0085
    sw      t0, 0x1810(t3)
    li      t0, 0x00350084
    sw      t0, 0x1810(t3)
    ; poligono 124: (129,76) (131,81) (126,80) cor=(24,13,10)
    li      t0, 0x200A0D18
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0081
    sw      t0, 0x1810(t3)
    li      t0, 0x00510083
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007E
    sw      t0, 0x1810(t3)
    ; poligono 125: (131,81) (107,105) (126,80) cor=(56,40,39)
    li      t0, 0x20272838
    sw      t0, 0x1810(t3)
    li      t0, 0x00510083
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006B
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007E
    sw      t0, 0x1810(t3)
    ; poligono 126: (131,81) (135,81) (107,105) cor=(52,37,34)
    li      t0, 0x20222534
    sw      t0, 0x1810(t3)
    li      t0, 0x00510083
    sw      t0, 0x1810(t3)
    li      t0, 0x00510087
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006B
    sw      t0, 0x1810(t3)
    ; poligono 127: (143,79) (141,78) (147,64) cor=(35,21,14)
    li      t0, 0x200E1523
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00400093
    sw      t0, 0x1810(t3)
    ; poligono 128: (141,78) (138,77) (147,64) cor=(34,20,13)
    li      t0, 0x200D1422
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008D
    sw      t0, 0x1810(t3)
    li      t0, 0x004D008A
    sw      t0, 0x1810(t3)
    li      t0, 0x00400093
    sw      t0, 0x1810(t3)
    ; poligono 129: (138,77) (134,77) (147,64) cor=(34,19,16)
    li      t0, 0x20101322
    sw      t0, 0x1810(t3)
    li      t0, 0x004D008A
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0086
    sw      t0, 0x1810(t3)
    li      t0, 0x00400093
    sw      t0, 0x1810(t3)
    ; poligono 130: (134,77) (133,58) (147,64) cor=(37,26,23)
    li      t0, 0x20171A25
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0086
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0085
    sw      t0, 0x1810(t3)
    li      t0, 0x00400093
    sw      t0, 0x1810(t3)
    ; poligono 131: (133,58) (134,77) (129,76) cor=(43,28,26)
    li      t0, 0x201A1C2B
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0085
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0086
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0081
    sw      t0, 0x1810(t3)
    ; poligono 132: (134,77) (138,77) (135,81) cor=(26,15,12)
    li      t0, 0x200C0F1A
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0086
    sw      t0, 0x1810(t3)
    li      t0, 0x004D008A
    sw      t0, 0x1810(t3)
    li      t0, 0x00510087
    sw      t0, 0x1810(t3)
    ; poligono 133: (134,77) (131,81) (129,76) cor=(26,15,12)
    li      t0, 0x200C0F1A
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0086
    sw      t0, 0x1810(t3)
    li      t0, 0x00510083
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0081
    sw      t0, 0x1810(t3)
    ; poligono 134: (131,81) (134,77) (135,81) cor=(26,15,12)
    li      t0, 0x200C0F1A
    sw      t0, 0x1810(t3)
    li      t0, 0x00510083
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0086
    sw      t0, 0x1810(t3)
    li      t0, 0x00510087
    sw      t0, 0x1810(t3)
    ; poligono 135: (179,81) (182,82) (178,81) cor=(16,8,4)
    li      t0, 0x20040810
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B3
    sw      t0, 0x1810(t3)
    li      t0, 0x005200B6
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B2
    sw      t0, 0x1810(t3)
    ; poligono 136: (180,80) (179,81) (178,81) cor=(16,8,4)
    li      t0, 0x20040810
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B4
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B3
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B2
    sw      t0, 0x1810(t3)
    ; poligono 137: (179,81) (180,80) (182,82) cor=(16,8,4)
    li      t0, 0x20040810
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B3
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B4
    sw      t0, 0x1810(t3)
    li      t0, 0x005200B6
    sw      t0, 0x1810(t3)
    ; poligono 138: (181,141) (184,145) (180,152) cor=(13,4,0)
    li      t0, 0x2000040D
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B5
    sw      t0, 0x1810(t3)
    li      t0, 0x009100B8
    sw      t0, 0x1810(t3)
    li      t0, 0x009800B4
    sw      t0, 0x1810(t3)
    ; poligono 139: (182,138) (181,141) (180,152) cor=(21,13,10)
    li      t0, 0x200A0D15
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B5
    sw      t0, 0x1810(t3)
    li      t0, 0x009800B4
    sw      t0, 0x1810(t3)
    ; poligono 140: (181,141) (182,138) (184,145) cor=(32,24,15)
    li      t0, 0x200F1820
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00B5
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x009100B8
    sw      t0, 0x1810(t3)
    ; poligono 141: (130,141) (131,149) (122,157) cor=(48,31,32)
    li      t0, 0x20201F30
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0082
    sw      t0, 0x1810(t3)
    li      t0, 0x00950083
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007A
    sw      t0, 0x1810(t3)
    ; poligono 142: (131,149) (134,157) (122,157) cor=(52,37,35)
    li      t0, 0x20232534
    sw      t0, 0x1810(t3)
    li      t0, 0x00950083
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0086
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007A
    sw      t0, 0x1810(t3)
    ; poligono 143: (135,142) (131,149) (130,141) cor=(32,22,21)
    li      t0, 0x20151620
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0087
    sw      t0, 0x1810(t3)
    li      t0, 0x00950083
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0082
    sw      t0, 0x1810(t3)
    ; poligono 144: (145,171) (155,164) (155,173) cor=(40,18,14)
    li      t0, 0x200E1228
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0091
    sw      t0, 0x1810(t3)
    li      t0, 0x00A4009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009B
    sw      t0, 0x1810(t3)
    ; poligono 145: (132,175) (145,171) (137,182) cor=(55,39,33)
    li      t0, 0x20212737
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF0084
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0091
    sw      t0, 0x1810(t3)
    li      t0, 0x00B60089
    sw      t0, 0x1810(t3)
    ; poligono 146: (145,171) (155,173) (137,182) cor=(43,27,21)
    li      t0, 0x20151B2B
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0091
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00B60089
    sw      t0, 0x1810(t3)
    ; poligono 147: (127,167) (145,171) (132,175) cor=(57,41,35)
    li      t0, 0x20232939
    sw      t0, 0x1810(t3)
    li      t0, 0x00A7007F
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0091
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF0084
    sw      t0, 0x1810(t3)
    ; poligono 148: (138,165) (145,171) (127,167) cor=(62,46,41)
    li      t0, 0x20292E3E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A5008A
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0091
    sw      t0, 0x1810(t3)
    li      t0, 0x00A7007F
    sw      t0, 0x1810(t3)
    ; poligono 149: (155,164) (164,163) (155,173) cor=(36,19,17)
    li      t0, 0x20111324
    sw      t0, 0x1810(t3)
    li      t0, 0x00A4009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A4
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009B
    sw      t0, 0x1810(t3)
    ; poligono 150: (164,163) (164,139) (171,139) cor=(19,12,10)
    li      t0, 0x200A0C13
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A4
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00A4
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00AB
    sw      t0, 0x1810(t3)
    ; poligono 151: (119,77) (121,77) (120,79) cor=(34,27,25)
    li      t0, 0x20191B22
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0077
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0079
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0078
    sw      t0, 0x1810(t3)
    ; poligono 152: (120,79) (121,77) (123,80) cor=(26,19,17)
    li      t0, 0x2011131A
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0078
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0079
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007B
    sw      t0, 0x1810(t3)
    ; poligono 153: (121,77) (124,77) (123,80) cor=(31,24,22)
    li      t0, 0x2016181F
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0079
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007C
    sw      t0, 0x1810(t3)
    li      t0, 0x0050007B
    sw      t0, 0x1810(t3)
    ; poligono 154: (121,77) (105,79) (124,77) cor=(37,30,28)
    li      t0, 0x201C1E25
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0079
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0069
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007C
    sw      t0, 0x1810(t3)
    ; poligono 155: (105,79) (118,78) (106,92) cor=(77,68,64)
    li      t0, 0x2040444D
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0069
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0076
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    ; poligono 156: (111,64) (105,79) (106,92) cor=(77,70,71)
    li      t0, 0x2047464D
    sw      t0, 0x1810(t3)
    li      t0, 0x0040006F
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0069
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006A
    sw      t0, 0x1810(t3)
    ; poligono 157: (105,79) (119,77) (118,78) cor=(46,39,37)
    li      t0, 0x2025272E
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0069
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0077
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0076
    sw      t0, 0x1810(t3)
    ; poligono 158: (105,79) (121,77) (119,77) cor=(41,34,32)
    li      t0, 0x20202229
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0069
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0079
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0077
    sw      t0, 0x1810(t3)
    ; poligono 159: (142,79) (141,78) (143,79) cor=(30,16,9)
    li      t0, 0x2009101E
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008E
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008D
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008F
    sw      t0, 0x1810(t3)
    ; poligono 160: (138,77) (139,80) (135,81) cor=(26,15,12)
    li      t0, 0x200C0F1A
    sw      t0, 0x1810(t3)
    li      t0, 0x004D008A
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008B
    sw      t0, 0x1810(t3)
    li      t0, 0x00510087
    sw      t0, 0x1810(t3)
    ; poligono 161: (141,78) (139,80) (138,77) cor=(26,15,11)
    li      t0, 0x200B0F1A
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008D
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008B
    sw      t0, 0x1810(t3)
    li      t0, 0x004D008A
    sw      t0, 0x1810(t3)
    ; poligono 162: (142,79) (139,80) (141,78) cor=(30,16,9)
    li      t0, 0x2009101E
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008E
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008B
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008D
    sw      t0, 0x1810(t3)
    ; poligono 163: (135,81) (139,80) (109,119) cor=(54,38,32)
    li      t0, 0x20202636
    sw      t0, 0x1810(t3)
    li      t0, 0x00510087
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008B
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006D
    sw      t0, 0x1810(t3)
    ; poligono 164: (139,80) (143,79) (109,119) cor=(53,37,31)
    li      t0, 0x201F2535
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008B
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006D
    sw      t0, 0x1810(t3)
    ; poligono 165: (139,80) (142,79) (143,79) cor=(30,16,9)
    li      t0, 0x2009101E
    sw      t0, 0x1810(t3)
    li      t0, 0x0050008B
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008E
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008F
    sw      t0, 0x1810(t3)
    ; poligono 166: (141,138) (137,139) (146,132) cor=(35,20,14)
    li      t0, 0x200E1423
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008D
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x00840092
    sw      t0, 0x1810(t3)
    ; poligono 167: (146,132) (138,133) (113,134) cor=(42,25,24)
    li      t0, 0x2018192A
    sw      t0, 0x1810(t3)
    li      t0, 0x00840092
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008A
    sw      t0, 0x1810(t3)
    li      t0, 0x00860071
    sw      t0, 0x1810(t3)
    ; poligono 168: (137,139) (138,133) (146,132) cor=(35,14,11)
    li      t0, 0x200B0E23
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008A
    sw      t0, 0x1810(t3)
    li      t0, 0x00840092
    sw      t0, 0x1810(t3)
    ; poligono 169: (138,133) (137,139) (135,142) cor=(25,14,11)
    li      t0, 0x200B0E19
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008A
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0087
    sw      t0, 0x1810(t3)
    ; poligono 170: (143,159) (134,157) (139,154) cor=(24,9,7)
    li      t0, 0x20070918
    sw      t0, 0x1810(t3)
    li      t0, 0x009F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0086
    sw      t0, 0x1810(t3)
    li      t0, 0x009A008B
    sw      t0, 0x1810(t3)
    ; poligono 171: (143,159) (138,165) (134,157) cor=(33,18,16)
    li      t0, 0x20101221
    sw      t0, 0x1810(t3)
    li      t0, 0x009F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A5008A
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0086
    sw      t0, 0x1810(t3)
    ; poligono 172: (141,138) (143,159) (139,154) cor=(17,9,7)
    li      t0, 0x20070911
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008D
    sw      t0, 0x1810(t3)
    li      t0, 0x009F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x009A008B
    sw      t0, 0x1810(t3)
    ; poligono 173: (148,162) (145,171) (138,165) cor=(33,15,14)
    li      t0, 0x200E0F21
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20094
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0091
    sw      t0, 0x1810(t3)
    li      t0, 0x00A5008A
    sw      t0, 0x1810(t3)
    ; poligono 174: (143,159) (148,162) (138,165) cor=(26,16,13)
    li      t0, 0x200D101A
    sw      t0, 0x1810(t3)
    li      t0, 0x009F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20094
    sw      t0, 0x1810(t3)
    li      t0, 0x00A5008A
    sw      t0, 0x1810(t3)
    ; poligono 175: (145,171) (148,162) (155,164) cor=(33,15,14)
    li      t0, 0x200E0F21
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0091
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20094
    sw      t0, 0x1810(t3)
    li      t0, 0x00A4009B
    sw      t0, 0x1810(t3)
    ; poligono 176: (148,162) (149,138) (155,164) cor=(31,16,14)
    li      t0, 0x200E101F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20094
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0095
    sw      t0, 0x1810(t3)
    li      t0, 0x00A4009B
    sw      t0, 0x1810(t3)
    ; poligono 177: (149,138) (156,139) (155,164) cor=(18,10,8)
    li      t0, 0x20080A12
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0095
    sw      t0, 0x1810(t3)
    li      t0, 0x008B009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A4009B
    sw      t0, 0x1810(t3)
    ; poligono 178: (156,139) (149,138) (156,134) cor=(57,41,35)
    li      t0, 0x20232939
    sw      t0, 0x1810(t3)
    li      t0, 0x008B009C
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0095
    sw      t0, 0x1810(t3)
    li      t0, 0x0086009C
    sw      t0, 0x1810(t3)
    ; poligono 179: (156,139) (156,134) (166,134) cor=(45,26,19)
    li      t0, 0x20131A2D
    sw      t0, 0x1810(t3)
    li      t0, 0x008B009C
    sw      t0, 0x1810(t3)
    li      t0, 0x0086009C
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A6
    sw      t0, 0x1810(t3)
    ; poligono 180: (164,139) (156,139) (166,134) cor=(56,40,32)
    li      t0, 0x20202838
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00A4
    sw      t0, 0x1810(t3)
    li      t0, 0x008B009C
    sw      t0, 0x1810(t3)
    li      t0, 0x008600A6
    sw      t0, 0x1810(t3)
    ; poligono 181: (156,139) (164,163) (155,164) cor=(23,15,11)
    li      t0, 0x200B0F17
    sw      t0, 0x1810(t3)
    li      t0, 0x008B009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A4
    sw      t0, 0x1810(t3)
    li      t0, 0x00A4009B
    sw      t0, 0x1810(t3)
    ; poligono 182: (164,163) (156,139) (164,139) cor=(17,10,8)
    li      t0, 0x20080A11
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A4
    sw      t0, 0x1810(t3)
    li      t0, 0x008B009C
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00A4
    sw      t0, 0x1810(t3)
    ; poligono 183: (164,163) (166,172) (155,173) cor=(37,15,11)
    li      t0, 0x200B0F25
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A4
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009B
    sw      t0, 0x1810(t3)
    ; poligono 184: (155,173) (166,172) (156,192) cor=(40,23,15)
    li      t0, 0x200F1728
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00C0009C
    sw      t0, 0x1810(t3)
    ; poligono 185: (166,172) (169,191) (156,192) cor=(42,26,18)
    li      t0, 0x20121A2A
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00A9
    sw      t0, 0x1810(t3)
    li      t0, 0x00C0009C
    sw      t0, 0x1810(t3)
    ; poligono 186: (169,191) (166,172) (175,168) cor=(55,35,28)
    li      t0, 0x201C2337
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF00A9
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AF
    sw      t0, 0x1810(t3)
    ; poligono 187: (171,160) (164,163) (171,139) cor=(28,20,16)
    li      t0, 0x2010141C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000AB
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A4
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00AB
    sw      t0, 0x1810(t3)
    ; poligono 188: (171,160) (176,156) (175,168) cor=(28,12,8)
    li      t0, 0x20080C1C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000AB
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AF
    sw      t0, 0x1810(t3)
    ; poligono 189: (166,172) (171,160) (175,168) cor=(30,15,13)
    li      t0, 0x200D0F1E
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000AB
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800AF
    sw      t0, 0x1810(t3)
    ; poligono 190: (171,160) (166,172) (164,163) cor=(31,16,14)
    li      t0, 0x200E101F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000AB
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A4
    sw      t0, 0x1810(t3)
    ; poligono 191: (171,160) (176,140) (176,156) cor=(15,10,6)
    li      t0, 0x20060A0F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000AB
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B0
    sw      t0, 0x1810(t3)
    ; poligono 192: (176,140) (171,160) (171,139) cor=(14,7,5)
    li      t0, 0x2005070E
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000AB
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00AB
    sw      t0, 0x1810(t3)
    ; poligono 193: (104,65) (116,60) (111,64) cor=(61,52,54)
    li      t0, 0x2036343D
    sw      t0, 0x1810(t3)
    li      t0, 0x00410068
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0074
    sw      t0, 0x1810(t3)
    li      t0, 0x0040006F
    sw      t0, 0x1810(t3)
    ; poligono 194: (116,60) (113,56) (121,53) cor=(39,32,30)
    li      t0, 0x201E2027
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0074
    sw      t0, 0x1810(t3)
    li      t0, 0x00380071
    sw      t0, 0x1810(t3)
    li      t0, 0x00350079
    sw      t0, 0x1810(t3)
    ; poligono 195: (116,60) (104,65) (113,56) cor=(52,46,48)
    li      t0, 0x20302E34
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0074
    sw      t0, 0x1810(t3)
    li      t0, 0x00410068
    sw      t0, 0x1810(t3)
    li      t0, 0x00380071
    sw      t0, 0x1810(t3)
    ; poligono 196: (123,58) (133,58) (124,77) cor=(45,34,31)
    li      t0, 0x201F222D
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007B
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0085
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007C
    sw      t0, 0x1810(t3)
    ; poligono 197: (105,79) (123,58) (124,77) cor=(59,51,49)
    li      t0, 0x2031333B
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0069
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007B
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007C
    sw      t0, 0x1810(t3)
    ; poligono 198: (123,58) (116,60) (121,53) cor=(32,25,23)
    li      t0, 0x20171920
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007B
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0074
    sw      t0, 0x1810(t3)
    li      t0, 0x00350079
    sw      t0, 0x1810(t3)
    ; poligono 199: (123,58) (105,79) (111,64) cor=(74,58,59)
    li      t0, 0x203B3A4A
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007B
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0069
    sw      t0, 0x1810(t3)
    li      t0, 0x0040006F
    sw      t0, 0x1810(t3)
    ; poligono 200: (116,60) (123,58) (111,64) cor=(51,44,42)
    li      t0, 0x202A2C33
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0074
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007B
    sw      t0, 0x1810(t3)
    li      t0, 0x0040006F
    sw      t0, 0x1810(t3)
    ; poligono 201: (132,53) (123,58) (121,53) cor=(30,25,22)
    li      t0, 0x2016191E
    sw      t0, 0x1810(t3)
    li      t0, 0x00350084
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007B
    sw      t0, 0x1810(t3)
    li      t0, 0x00350079
    sw      t0, 0x1810(t3)
    ; poligono 202: (133,58) (123,58) (132,53) cor=(31,23,21)
    li      t0, 0x2015171F
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0085
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007B
    sw      t0, 0x1810(t3)
    li      t0, 0x00350084
    sw      t0, 0x1810(t3)
    ; poligono 203: (137,150) (131,149) (135,142) cor=(20,10,9)
    li      t0, 0x20090A14
    sw      t0, 0x1810(t3)
    li      t0, 0x00960089
    sw      t0, 0x1810(t3)
    li      t0, 0x00950083
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0087
    sw      t0, 0x1810(t3)
    ; poligono 204: (137,139) (137,150) (135,142) cor=(8,2,3)
    li      t0, 0x20030208
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x00960089
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0087
    sw      t0, 0x1810(t3)
    ; poligono 205: (134,157) (137,150) (139,154) cor=(16,3,1)
    li      t0, 0x20010310
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0086
    sw      t0, 0x1810(t3)
    li      t0, 0x00960089
    sw      t0, 0x1810(t3)
    li      t0, 0x009A008B
    sw      t0, 0x1810(t3)
    ; poligono 206: (131,149) (137,150) (134,157) cor=(33,23,22)
    li      t0, 0x20161721
    sw      t0, 0x1810(t3)
    li      t0, 0x00950083
    sw      t0, 0x1810(t3)
    li      t0, 0x00960089
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0086
    sw      t0, 0x1810(t3)
    ; poligono 207: (137,150) (141,138) (139,154) cor=(10,3,1)
    li      t0, 0x2001030A
    sw      t0, 0x1810(t3)
    li      t0, 0x00960089
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008D
    sw      t0, 0x1810(t3)
    li      t0, 0x009A008B
    sw      t0, 0x1810(t3)
    ; poligono 208: (137,150) (137,139) (141,138) cor=(8,2,4)
    li      t0, 0x20040208
    sw      t0, 0x1810(t3)
    li      t0, 0x00960089
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008D
    sw      t0, 0x1810(t3)
    ; poligono 209: (134,135) (138,133) (135,142) cor=(38,24,22)
    li      t0, 0x20161826
    sw      t0, 0x1810(t3)
    li      t0, 0x00870086
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008A
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0087
    sw      t0, 0x1810(t3)
    ; poligono 210: (131,137) (134,135) (130,141) cor=(43,32,29)
    li      t0, 0x201D202B
    sw      t0, 0x1810(t3)
    li      t0, 0x00890083
    sw      t0, 0x1810(t3)
    li      t0, 0x00870086
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0082
    sw      t0, 0x1810(t3)
    ; poligono 211: (134,135) (135,142) (130,141) cor=(40,30,29)
    li      t0, 0x201D1E28
    sw      t0, 0x1810(t3)
    li      t0, 0x00870086
    sw      t0, 0x1810(t3)
    li      t0, 0x008E0087
    sw      t0, 0x1810(t3)
    li      t0, 0x008D0082
    sw      t0, 0x1810(t3)
    ; poligono 212: (134,135) (131,137) (117,147) cor=(40,28,23)
    li      t0, 0x20171C28
    sw      t0, 0x1810(t3)
    li      t0, 0x00870086
    sw      t0, 0x1810(t3)
    li      t0, 0x00890083
    sw      t0, 0x1810(t3)
    li      t0, 0x00930075
    sw      t0, 0x1810(t3)
    ; poligono 213: (134,135) (117,147) (113,134) cor=(57,41,33)
    li      t0, 0x20212939
    sw      t0, 0x1810(t3)
    li      t0, 0x00870086
    sw      t0, 0x1810(t3)
    li      t0, 0x00930075
    sw      t0, 0x1810(t3)
    li      t0, 0x00860071
    sw      t0, 0x1810(t3)
    ; poligono 214: (138,133) (134,135) (113,134) cor=(31,20,17)
    li      t0, 0x2011141F
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008A
    sw      t0, 0x1810(t3)
    li      t0, 0x00870086
    sw      t0, 0x1810(t3)
    li      t0, 0x00860071
    sw      t0, 0x1810(t3)
    ; poligono 215: (156,134) (144,138) (146,132) cor=(41,22,17)
    li      t0, 0x20111629
    sw      t0, 0x1810(t3)
    li      t0, 0x0086009C
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0090
    sw      t0, 0x1810(t3)
    li      t0, 0x00840092
    sw      t0, 0x1810(t3)
    ; poligono 216: (149,138) (144,138) (156,134) cor=(60,45,39)
    li      t0, 0x20272D3C
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0095
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0090
    sw      t0, 0x1810(t3)
    li      t0, 0x0086009C
    sw      t0, 0x1810(t3)
    ; poligono 217: (144,138) (141,138) (146,132) cor=(40,22,17)
    li      t0, 0x20111628
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0090
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00840092
    sw      t0, 0x1810(t3)
    ; poligono 218: (144,138) (143,159) (141,138) cor=(13,5,3)
    li      t0, 0x2003050D
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0090
    sw      t0, 0x1810(t3)
    li      t0, 0x009F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x008A008D
    sw      t0, 0x1810(t3)
    ; poligono 219: (148,162) (144,138) (149,138) cor=(17,9,7)
    li      t0, 0x20070911
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20094
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0090
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0095
    sw      t0, 0x1810(t3)
    ; poligono 220: (144,138) (148,162) (143,159) cor=(28,18,16)
    li      t0, 0x2010121C
    sw      t0, 0x1810(t3)
    li      t0, 0x008A0090
    sw      t0, 0x1810(t3)
    li      t0, 0x00A20094
    sw      t0, 0x1810(t3)
    li      t0, 0x009F008F
    sw      t0, 0x1810(t3)
    jr      ra
    nop


Frame0004:  ; manual_4
    ; poligono 0: (125,52) (109,54) (113,43) cor=(65,55,57)
    li      t0, 0x20393741
    sw      t0, 0x1810(t3)
    li      t0, 0x0034007D
    sw      t0, 0x1810(t3)
    li      t0, 0x0036006D
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0071
    sw      t0, 0x1810(t3)
    ; poligono 1: (180,134) (169,132) (182,80) cor=(38,16,10)
    li      t0, 0x200A1026
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B4
    sw      t0, 0x1810(t3)
    li      t0, 0x008400A9
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B6
    sw      t0, 0x1810(t3)
    ; poligono 2: (108,104) (108,91) (129,79) cor=(71,55,49)
    li      t0, 0x20313747
    sw      t0, 0x1810(t3)
    li      t0, 0x0068006C
    sw      t0, 0x1810(t3)
    li      t0, 0x005B006C
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0081
    sw      t0, 0x1810(t3)
    ; poligono 3: (108,91) (108,104) (112,60) cor=(86,76,70)
    li      t0, 0x20464C56
    sw      t0, 0x1810(t3)
    li      t0, 0x005B006C
    sw      t0, 0x1810(t3)
    li      t0, 0x0068006C
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0070
    sw      t0, 0x1810(t3)
    ; poligono 4: (108,104) (110,118) (112,60) cor=(86,75,72)
    li      t0, 0x20484B56
    sw      t0, 0x1810(t3)
    li      t0, 0x0068006C
    sw      t0, 0x1810(t3)
    li      t0, 0x0076006E
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0070
    sw      t0, 0x1810(t3)
    ; poligono 5: (229,112) (226,127) (206,83) cor=(63,47,39)
    li      t0, 0x20272F3F
    sw      t0, 0x1810(t3)
    li      t0, 0x007000E5
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00E2
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CE
    sw      t0, 0x1810(t3)
    ; poligono 6: (216,59) (216,39) (226,49) cor=(47,37,29)
    li      t0, 0x201D252F
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00D8
    sw      t0, 0x1810(t3)
    li      t0, 0x002700D8
    sw      t0, 0x1810(t3)
    li      t0, 0x003100E2
    sw      t0, 0x1810(t3)
    ; poligono 7: (209,82) (229,112) (206,83) cor=(56,42,34)
    li      t0, 0x20222A38
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D1
    sw      t0, 0x1810(t3)
    li      t0, 0x007000E5
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CE
    sw      t0, 0x1810(t3)
    ; poligono 8: (109,54) (117,54) (112,60) cor=(51,44,42)
    li      t0, 0x202A2C33
    sw      t0, 0x1810(t3)
    li      t0, 0x0036006D
    sw      t0, 0x1810(t3)
    li      t0, 0x00360075
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0070
    sw      t0, 0x1810(t3)
    ; poligono 9: (125,52) (117,54) (109,54) cor=(39,36,36)
    li      t0, 0x20242427
    sw      t0, 0x1810(t3)
    li      t0, 0x0034007D
    sw      t0, 0x1810(t3)
    li      t0, 0x00360075
    sw      t0, 0x1810(t3)
    li      t0, 0x0036006D
    sw      t0, 0x1810(t3)
    ; poligono 10: (185,29) (179,56) (166,27) cor=(57,41,35)
    li      t0, 0x20232939
    sw      t0, 0x1810(t3)
    li      t0, 0x001D00B9
    sw      t0, 0x1810(t3)
    li      t0, 0x003800B3
    sw      t0, 0x1810(t3)
    li      t0, 0x001B00A6
    sw      t0, 0x1810(t3)
    ; poligono 11: (108,91) (126,78) (129,79) cor=(47,35,30)
    li      t0, 0x201E232F
    sw      t0, 0x1810(t3)
    li      t0, 0x005B006C
    sw      t0, 0x1810(t3)
    li      t0, 0x004E007E
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0081
    sw      t0, 0x1810(t3)
    ; poligono 12: (115,63) (108,91) (112,60) cor=(74,64,63)
    li      t0, 0x203F404A
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0073
    sw      t0, 0x1810(t3)
    li      t0, 0x005B006C
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0070
    sw      t0, 0x1810(t3)
    ; poligono 13: (110,118) (150,130) (114,134) cor=(47,31,25)
    li      t0, 0x20191F2F
    sw      t0, 0x1810(t3)
    li      t0, 0x0076006E
    sw      t0, 0x1810(t3)
    li      t0, 0x00820096
    sw      t0, 0x1810(t3)
    li      t0, 0x00860072
    sw      t0, 0x1810(t3)
    ; poligono 14: (231,60) (221,66) (226,49) cor=(31,24,22)
    li      t0, 0x2016181F
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00E7
    sw      t0, 0x1810(t3)
    li      t0, 0x004200DD
    sw      t0, 0x1810(t3)
    li      t0, 0x003100E2
    sw      t0, 0x1810(t3)
    ; poligono 15: (221,66) (216,59) (226,49) cor=(47,38,34)
    li      t0, 0x2022262F
    sw      t0, 0x1810(t3)
    li      t0, 0x004200DD
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00D8
    sw      t0, 0x1810(t3)
    li      t0, 0x003100E2
    sw      t0, 0x1810(t3)
    ; poligono 16: (233,71) (221,66) (231,60) cor=(18,11,9)
    li      t0, 0x20090B12
    sw      t0, 0x1810(t3)
    li      t0, 0x004700E9
    sw      t0, 0x1810(t3)
    li      t0, 0x004200DD
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00E7
    sw      t0, 0x1810(t3)
    ; poligono 17: (221,66) (233,71) (234,86) cor=(11,9,5)
    li      t0, 0x2005090B
    sw      t0, 0x1810(t3)
    li      t0, 0x004200DD
    sw      t0, 0x1810(t3)
    li      t0, 0x004700E9
    sw      t0, 0x1810(t3)
    li      t0, 0x005600EA
    sw      t0, 0x1810(t3)
    ; poligono 18: (216,39) (206,56) (201,32) cor=(54,40,31)
    li      t0, 0x201F2836
    sw      t0, 0x1810(t3)
    li      t0, 0x002700D8
    sw      t0, 0x1810(t3)
    li      t0, 0x003800CE
    sw      t0, 0x1810(t3)
    li      t0, 0x002000C9
    sw      t0, 0x1810(t3)
    ; poligono 19: (216,59) (206,56) (216,39) cor=(56,46,38)
    li      t0, 0x20262E38
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00D8
    sw      t0, 0x1810(t3)
    li      t0, 0x003800CE
    sw      t0, 0x1810(t3)
    li      t0, 0x002700D8
    sw      t0, 0x1810(t3)
    ; poligono 20: (206,56) (216,59) (212,63) cor=(21,16,11)
    li      t0, 0x200B1015
    sw      t0, 0x1810(t3)
    li      t0, 0x003800CE
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00D8
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D4
    sw      t0, 0x1810(t3)
    ; poligono 21: (232,99) (209,82) (234,86) cor=(50,44,40)
    li      t0, 0x20282C32
    sw      t0, 0x1810(t3)
    li      t0, 0x006300E8
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D1
    sw      t0, 0x1810(t3)
    li      t0, 0x005600EA
    sw      t0, 0x1810(t3)
    ; poligono 22: (209,82) (232,99) (229,112) cor=(59,45,36)
    li      t0, 0x20242D3B
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D1
    sw      t0, 0x1810(t3)
    li      t0, 0x006300E8
    sw      t0, 0x1810(t3)
    li      t0, 0x007000E5
    sw      t0, 0x1810(t3)
    ; poligono 23: (226,127) (203,83) (206,83) cor=(57,43,34)
    li      t0, 0x20222B39
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00E2
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CB
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CE
    sw      t0, 0x1810(t3)
    ; poligono 24: (203,83) (205,81) (206,83) cor=(12,6,0)
    li      t0, 0x2000060C
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CB
    sw      t0, 0x1810(t3)
    li      t0, 0x005100CD
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CE
    sw      t0, 0x1810(t3)
    ; poligono 25: (220,142) (203,83) (226,127) cor=(61,42,36)
    li      t0, 0x20242A3D
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00DC
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CB
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00E2
    sw      t0, 0x1810(t3)
    ; poligono 26: (203,83) (220,142) (200,83) cor=(60,43,35)
    li      t0, 0x20232B3C
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CB
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00DC
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C8
    sw      t0, 0x1810(t3)
    ; poligono 27: (174,138) (169,132) (180,134) cor=(36,17,12)
    li      t0, 0x200C1124
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AE
    sw      t0, 0x1810(t3)
    li      t0, 0x008400A9
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B4
    sw      t0, 0x1810(t3)
    ; poligono 28: (158,173) (147,190) (138,184) cor=(41,26,23)
    li      t0, 0x20171A29
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE0093
    sw      t0, 0x1810(t3)
    li      t0, 0x00B8008A
    sw      t0, 0x1810(t3)
    ; poligono 29: (147,190) (158,173) (159,193) cor=(38,22,17)
    li      t0, 0x20111626
    sw      t0, 0x1810(t3)
    li      t0, 0x00BE0093
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00C1009F
    sw      t0, 0x1810(t3)
    ; poligono 30: (146,78) (150,130) (110,118) cor=(52,30,26)
    li      t0, 0x201A1E34
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0092
    sw      t0, 0x1810(t3)
    li      t0, 0x00820096
    sw      t0, 0x1810(t3)
    li      t0, 0x0076006E
    sw      t0, 0x1810(t3)
    ; poligono 31: (169,132) (146,78) (182,80) cor=(61,40,36)
    li      t0, 0x2024283D
    sw      t0, 0x1810(t3)
    li      t0, 0x008400A9
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0092
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B6
    sw      t0, 0x1810(t3)
    ; poligono 32: (150,130) (146,78) (169,132) cor=(62,37,34)
    li      t0, 0x2022253E
    sw      t0, 0x1810(t3)
    li      t0, 0x00820096
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0092
    sw      t0, 0x1810(t3)
    li      t0, 0x008400A9
    sw      t0, 0x1810(t3)
    ; poligono 33: (148,27) (136,52) (133,29) cor=(38,27,25)
    li      t0, 0x20191B26
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0094
    sw      t0, 0x1810(t3)
    li      t0, 0x00340088
    sw      t0, 0x1810(t3)
    li      t0, 0x001D0085
    sw      t0, 0x1810(t3)
    ; poligono 34: (136,52) (120,35) (133,29) cor=(56,40,41)
    li      t0, 0x20292838
    sw      t0, 0x1810(t3)
    li      t0, 0x00340088
    sw      t0, 0x1810(t3)
    li      t0, 0x00230078
    sw      t0, 0x1810(t3)
    li      t0, 0x001D0085
    sw      t0, 0x1810(t3)
    ; poligono 35: (120,35) (136,52) (113,43) cor=(63,55,53)
    li      t0, 0x2035373F
    sw      t0, 0x1810(t3)
    li      t0, 0x00230078
    sw      t0, 0x1810(t3)
    li      t0, 0x00340088
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0071
    sw      t0, 0x1810(t3)
    ; poligono 36: (136,52) (125,52) (113,43) cor=(58,48,50)
    li      t0, 0x2032303A
    sw      t0, 0x1810(t3)
    li      t0, 0x00340088
    sw      t0, 0x1810(t3)
    li      t0, 0x0034007D
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0071
    sw      t0, 0x1810(t3)
    ; poligono 37: (179,56) (149,54) (166,27) cor=(56,40,34)
    li      t0, 0x20222838
    sw      t0, 0x1810(t3)
    li      t0, 0x003800B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00360095
    sw      t0, 0x1810(t3)
    li      t0, 0x001B00A6
    sw      t0, 0x1810(t3)
    ; poligono 38: (151,63) (149,54) (179,56) cor=(56,35,31)
    li      t0, 0x201F2338
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0097
    sw      t0, 0x1810(t3)
    li      t0, 0x00360095
    sw      t0, 0x1810(t3)
    li      t0, 0x003800B3
    sw      t0, 0x1810(t3)
    ; poligono 39: (166,27) (149,54) (148,27) cor=(49,33,28)
    li      t0, 0x201C2131
    sw      t0, 0x1810(t3)
    li      t0, 0x001B00A6
    sw      t0, 0x1810(t3)
    li      t0, 0x00360095
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0094
    sw      t0, 0x1810(t3)
    ; poligono 40: (149,54) (136,52) (148,27) cor=(55,41,34)
    li      t0, 0x20222937
    sw      t0, 0x1810(t3)
    li      t0, 0x00360095
    sw      t0, 0x1810(t3)
    li      t0, 0x00340088
    sw      t0, 0x1810(t3)
    li      t0, 0x001B0094
    sw      t0, 0x1810(t3)
    ; poligono 41: (121,76) (123,77) (108,91) cor=(52,44,40)
    li      t0, 0x20282C34
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0079
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007B
    sw      t0, 0x1810(t3)
    li      t0, 0x005B006C
    sw      t0, 0x1810(t3)
    ; poligono 42: (123,77) (126,78) (108,91) cor=(42,34,30)
    li      t0, 0x201E222A
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007B
    sw      t0, 0x1810(t3)
    li      t0, 0x004E007E
    sw      t0, 0x1810(t3)
    li      t0, 0x005B006C
    sw      t0, 0x1810(t3)
    ; poligono 43: (117,54) (107,65) (112,60) cor=(50,44,43)
    li      t0, 0x202B2C32
    sw      t0, 0x1810(t3)
    li      t0, 0x00360075
    sw      t0, 0x1810(t3)
    li      t0, 0x0041006B
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0070
    sw      t0, 0x1810(t3)
    ; poligono 44: (107,65) (115,63) (112,60) cor=(50,46,45)
    li      t0, 0x202D2E32
    sw      t0, 0x1810(t3)
    li      t0, 0x0041006B
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0073
    sw      t0, 0x1810(t3)
    li      t0, 0x003C0070
    sw      t0, 0x1810(t3)
    ; poligono 45: (209,82) (218,68) (234,86) cor=(48,38,30)
    li      t0, 0x201E2630
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D1
    sw      t0, 0x1810(t3)
    li      t0, 0x004400DA
    sw      t0, 0x1810(t3)
    li      t0, 0x005600EA
    sw      t0, 0x1810(t3)
    ; poligono 46: (218,68) (221,66) (234,86) cor=(42,37,32)
    li      t0, 0x2020252A
    sw      t0, 0x1810(t3)
    li      t0, 0x004400DA
    sw      t0, 0x1810(t3)
    li      t0, 0x004200DD
    sw      t0, 0x1810(t3)
    li      t0, 0x005600EA
    sw      t0, 0x1810(t3)
    ; poligono 47: (218,68) (209,82) (212,63) cor=(44,27,26)
    li      t0, 0x201A1B2C
    sw      t0, 0x1810(t3)
    li      t0, 0x004400DA
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D1
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D4
    sw      t0, 0x1810(t3)
    ; poligono 48: (216,59) (218,68) (212,63) cor=(24,17,15)
    li      t0, 0x200F1118
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00D8
    sw      t0, 0x1810(t3)
    li      t0, 0x004400DA
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D4
    sw      t0, 0x1810(t3)
    ; poligono 49: (221,66) (218,68) (216,59) cor=(27,20,18)
    li      t0, 0x2012141B
    sw      t0, 0x1810(t3)
    li      t0, 0x004200DD
    sw      t0, 0x1810(t3)
    li      t0, 0x004400DA
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00D8
    sw      t0, 0x1810(t3)
    ; poligono 50: (206,56) (194,55) (201,32) cor=(57,43,34)
    li      t0, 0x20222B39
    sw      t0, 0x1810(t3)
    li      t0, 0x003800CE
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C2
    sw      t0, 0x1810(t3)
    li      t0, 0x002000C9
    sw      t0, 0x1810(t3)
    ; poligono 51: (194,55) (185,29) (201,32) cor=(58,42,34)
    li      t0, 0x20222A3A
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C2
    sw      t0, 0x1810(t3)
    li      t0, 0x001D00B9
    sw      t0, 0x1810(t3)
    li      t0, 0x002000C9
    sw      t0, 0x1810(t3)
    ; poligono 52: (185,29) (194,55) (179,56) cor=(58,42,34)
    li      t0, 0x20222A3A
    sw      t0, 0x1810(t3)
    li      t0, 0x001D00B9
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C2
    sw      t0, 0x1810(t3)
    li      t0, 0x003800B3
    sw      t0, 0x1810(t3)
    ; poligono 53: (194,55) (192,60) (179,56) cor=(21,14,12)
    li      t0, 0x200C0E15
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C2
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C0
    sw      t0, 0x1810(t3)
    li      t0, 0x003800B3
    sw      t0, 0x1810(t3)
    ; poligono 54: (204,61) (206,56) (212,63) cor=(19,12,10)
    li      t0, 0x200A0C13
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00CC
    sw      t0, 0x1810(t3)
    li      t0, 0x003800CE
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D4
    sw      t0, 0x1810(t3)
    ; poligono 55: (192,60) (204,61) (197,79) cor=(38,25,20)
    li      t0, 0x20141926
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C0
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00CC
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00C5
    sw      t0, 0x1810(t3)
    ; poligono 56: (194,55) (204,61) (192,60) cor=(16,9,7)
    li      t0, 0x20070910
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C2
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00CC
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C0
    sw      t0, 0x1810(t3)
    ; poligono 57: (204,61) (194,55) (206,56) cor=(16,9,7)
    li      t0, 0x20070910
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00CC
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C2
    sw      t0, 0x1810(t3)
    li      t0, 0x003800CE
    sw      t0, 0x1810(t3)
    ; poligono 58: (207,81) (209,82) (206,83) cor=(16,10,1)
    li      t0, 0x20010A10
    sw      t0, 0x1810(t3)
    li      t0, 0x005100CF
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D1
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CE
    sw      t0, 0x1810(t3)
    ; poligono 59: (205,81) (207,81) (206,83) cor=(18,11,2)
    li      t0, 0x20020B12
    sw      t0, 0x1810(t3)
    li      t0, 0x005100CD
    sw      t0, 0x1810(t3)
    li      t0, 0x005100CF
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CE
    sw      t0, 0x1810(t3)
    ; poligono 60: (209,82) (207,81) (212,63) cor=(40,24,18)
    li      t0, 0x20121828
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D1
    sw      t0, 0x1810(t3)
    li      t0, 0x005100CF
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D4
    sw      t0, 0x1810(t3)
    ; poligono 61: (207,81) (205,81) (212,63) cor=(38,23,17)
    li      t0, 0x20111726
    sw      t0, 0x1810(t3)
    li      t0, 0x005100CF
    sw      t0, 0x1810(t3)
    li      t0, 0x005100CD
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D4
    sw      t0, 0x1810(t3)
    ; poligono 62: (185,81) (187,78) (190,82) cor=(13,8,5)
    li      t0, 0x2005080D
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B9
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00BB
    sw      t0, 0x1810(t3)
    li      t0, 0x005200BE
    sw      t0, 0x1810(t3)
    ; poligono 63: (185,81) (180,134) (182,80) cor=(48,32,26)
    li      t0, 0x201A2030
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B9
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B4
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B6
    sw      t0, 0x1810(t3)
    ; poligono 64: (185,81) (190,82) (180,134) cor=(48,32,26)
    li      t0, 0x201A2030
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B9
    sw      t0, 0x1810(t3)
    li      t0, 0x005200BE
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B4
    sw      t0, 0x1810(t3)
    ; poligono 65: (187,78) (192,78) (190,82) cor=(15,7,4)
    li      t0, 0x2004070F
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00BB
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C0
    sw      t0, 0x1810(t3)
    li      t0, 0x005200BE
    sw      t0, 0x1810(t3)
    ; poligono 66: (192,78) (192,60) (197,79) cor=(37,23,16)
    li      t0, 0x20101725
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C0
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C0
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00C5
    sw      t0, 0x1810(t3)
    ; poligono 67: (192,78) (187,78) (192,60) cor=(36,22,15)
    li      t0, 0x200F1624
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C0
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00BB
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C0
    sw      t0, 0x1810(t3)
    ; poligono 68: (192,60) (177,64) (179,56) cor=(26,19,16)
    li      t0, 0x2010131A
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C0
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B1
    sw      t0, 0x1810(t3)
    li      t0, 0x003800B3
    sw      t0, 0x1810(t3)
    ; poligono 69: (187,78) (177,64) (192,60) cor=(35,18,16)
    li      t0, 0x20101223
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00BB
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B1
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C0
    sw      t0, 0x1810(t3)
    ; poligono 70: (146,78) (177,64) (182,80) cor=(40,25,19)
    li      t0, 0x20131928
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0092
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B1
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B6
    sw      t0, 0x1810(t3)
    ; poligono 71: (177,64) (151,63) (179,56) cor=(48,31,28)
    li      t0, 0x201C1F30
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B1
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0097
    sw      t0, 0x1810(t3)
    li      t0, 0x003800B3
    sw      t0, 0x1810(t3)
    ; poligono 72: (177,64) (146,78) (151,63) cor=(46,30,24)
    li      t0, 0x20181E2E
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B1
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0092
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0097
    sw      t0, 0x1810(t3)
    ; poligono 73: (203,83) (201,80) (205,81) cor=(21,14,5)
    li      t0, 0x20050E15
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CB
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C9
    sw      t0, 0x1810(t3)
    li      t0, 0x005100CD
    sw      t0, 0x1810(t3)
    ; poligono 74: (204,61) (201,80) (197,79) cor=(36,22,15)
    li      t0, 0x200F1624
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00CC
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C9
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00C5
    sw      t0, 0x1810(t3)
    ; poligono 75: (201,80) (200,83) (197,79) cor=(22,13,5)
    li      t0, 0x20050D16
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C9
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C8
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00C5
    sw      t0, 0x1810(t3)
    ; poligono 76: (201,80) (203,83) (200,83) cor=(17,11,3)
    li      t0, 0x20030B11
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C9
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CB
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C8
    sw      t0, 0x1810(t3)
    ; poligono 77: (205,81) (201,80) (212,63) cor=(36,21,15)
    li      t0, 0x200F1524
    sw      t0, 0x1810(t3)
    li      t0, 0x005100CD
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C9
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D4
    sw      t0, 0x1810(t3)
    ; poligono 78: (201,80) (204,61) (212,63) cor=(42,26,20)
    li      t0, 0x20141A2A
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C9
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00CC
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D4
    sw      t0, 0x1810(t3)
    ; poligono 79: (190,139) (194,83) (200,83) cor=(52,36,30)
    li      t0, 0x201E2434
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C2
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C8
    sw      t0, 0x1810(t3)
    ; poligono 80: (192,78) (194,83) (190,82) cor=(12,7,4)
    li      t0, 0x2004070C
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C0
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C2
    sw      t0, 0x1810(t3)
    li      t0, 0x005200BE
    sw      t0, 0x1810(t3)
    ; poligono 81: (200,83) (194,83) (197,79) cor=(12,6,1)
    li      t0, 0x2001060C
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C8
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C2
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00C5
    sw      t0, 0x1810(t3)
    ; poligono 82: (194,83) (192,78) (197,79) cor=(16,8,5)
    li      t0, 0x20050810
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C2
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C0
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00C5
    sw      t0, 0x1810(t3)
    ; poligono 83: (198,174) (190,181) (189,152) cor=(54,34,27)
    li      t0, 0x201B2236
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00C6
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500BE
    sw      t0, 0x1810(t3)
    li      t0, 0x009800BD
    sw      t0, 0x1810(t3)
    ; poligono 84: (192,144) (198,174) (189,152) cor=(53,29,24)
    li      t0, 0x20181D35
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C0
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00C6
    sw      t0, 0x1810(t3)
    li      t0, 0x009800BD
    sw      t0, 0x1810(t3)
    ; poligono 85: (198,174) (192,144) (206,165) cor=(56,40,32)
    li      t0, 0x20202838
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00C6
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C0
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500CE
    sw      t0, 0x1810(t3)
    ; poligono 86: (206,165) (192,144) (213,156) cor=(56,36,29)
    li      t0, 0x201D2438
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500CE
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C0
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00D5
    sw      t0, 0x1810(t3)
    ; poligono 87: (192,144) (220,142) (213,156) cor=(60,40,33)
    li      t0, 0x2021283C
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C0
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00DC
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00D5
    sw      t0, 0x1810(t3)
    ; poligono 88: (220,142) (192,144) (200,83) cor=(59,37,31)
    li      t0, 0x201F253B
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00DC
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C0
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C8
    sw      t0, 0x1810(t3)
    ; poligono 89: (192,144) (190,139) (200,83) cor=(47,22,17)
    li      t0, 0x2011162F
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C0
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C8
    sw      t0, 0x1810(t3)
    ; poligono 90: (179,156) (185,159) (178,167) cor=(30,21,21)
    li      t0, 0x2015151E
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B9
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700B2
    sw      t0, 0x1810(t3)
    ; poligono 91: (190,181) (185,159) (189,152) cor=(50,30,23)
    li      t0, 0x20171E32
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500BE
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B9
    sw      t0, 0x1810(t3)
    li      t0, 0x009800BD
    sw      t0, 0x1810(t3)
    ; poligono 92: (179,138) (174,138) (180,134) cor=(40,19,15)
    li      t0, 0x200F1328
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AE
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B4
    sw      t0, 0x1810(t3)
    ; poligono 93: (185,159) (183,151) (189,152) cor=(37,21,13)
    li      t0, 0x200D1525
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B9
    sw      t0, 0x1810(t3)
    li      t0, 0x009700B7
    sw      t0, 0x1810(t3)
    li      t0, 0x009800BD
    sw      t0, 0x1810(t3)
    ; poligono 94: (183,151) (185,159) (179,156) cor=(17,7,4)
    li      t0, 0x20040711
    sw      t0, 0x1810(t3)
    li      t0, 0x009700B7
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B9
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B3
    sw      t0, 0x1810(t3)
    ; poligono 95: (179,138) (183,151) (179,156) cor=(10,3,1)
    li      t0, 0x2001030A
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x009700B7
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B3
    sw      t0, 0x1810(t3)
    ; poligono 96: (182,188) (172,192) (178,167) cor=(51,31,24)
    li      t0, 0x20181F33
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000AC
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700B2
    sw      t0, 0x1810(t3)
    ; poligono 97: (182,188) (185,159) (190,181) cor=(50,30,23)
    li      t0, 0x20171E32
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B9
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500BE
    sw      t0, 0x1810(t3)
    ; poligono 98: (185,159) (182,188) (178,167) cor=(56,35,31)
    li      t0, 0x201F2338
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B9
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00B6
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700B2
    sw      t0, 0x1810(t3)
    ; poligono 99: (118,148) (133,140) (123,158) cor=(60,44,38)
    li      t0, 0x20262C3C
    sw      t0, 0x1810(t3)
    li      t0, 0x00940076
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0085
    sw      t0, 0x1810(t3)
    li      t0, 0x009E007B
    sw      t0, 0x1810(t3)
    ; poligono 100: (126,78) (128,75) (129,79) cor=(24,19,16)
    li      t0, 0x20101318
    sw      t0, 0x1810(t3)
    li      t0, 0x004E007E
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0080
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0081
    sw      t0, 0x1810(t3)
    ; poligono 101: (128,75) (133,75) (129,79) cor=(26,20,17)
    li      t0, 0x2011141A
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0080
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0085
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0081
    sw      t0, 0x1810(t3)
    ; poligono 102: (108,104) (139,79) (110,118) cor=(78,57,53)
    li      t0, 0x2035394E
    sw      t0, 0x1810(t3)
    li      t0, 0x0068006C
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008B
    sw      t0, 0x1810(t3)
    li      t0, 0x0076006E
    sw      t0, 0x1810(t3)
    ; poligono 103: (185,81) (183,79) (187,78) cor=(15,6,1)
    li      t0, 0x2001060F
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B9
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00BB
    sw      t0, 0x1810(t3)
    ; poligono 104: (177,64) (183,79) (182,80) cor=(31,17,10)
    li      t0, 0x200A111F
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B1
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B6
    sw      t0, 0x1810(t3)
    ; poligono 105: (183,79) (177,64) (187,78) cor=(27,13,6)
    li      t0, 0x20060D1B
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B1
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00BB
    sw      t0, 0x1810(t3)
    ; poligono 106: (183,151) (187,144) (189,152) cor=(29,12,11)
    li      t0, 0x200B0C1D
    sw      t0, 0x1810(t3)
    li      t0, 0x009700B7
    sw      t0, 0x1810(t3)
    li      t0, 0x009000BB
    sw      t0, 0x1810(t3)
    li      t0, 0x009800BD
    sw      t0, 0x1810(t3)
    ; poligono 107: (187,144) (192,144) (189,152) cor=(45,26,22)
    li      t0, 0x20161A2D
    sw      t0, 0x1810(t3)
    li      t0, 0x009000BB
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C0
    sw      t0, 0x1810(t3)
    li      t0, 0x009800BD
    sw      t0, 0x1810(t3)
    ; poligono 108: (192,144) (187,144) (190,139) cor=(43,25,21)
    li      t0, 0x2015192B
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C0
    sw      t0, 0x1810(t3)
    li      t0, 0x009000BB
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00BE
    sw      t0, 0x1810(t3)
    ; poligono 109: (190,82) (185,137) (180,134) cor=(45,23,17)
    li      t0, 0x2011172D
    sw      t0, 0x1810(t3)
    li      t0, 0x005200BE
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B9
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B4
    sw      t0, 0x1810(t3)
    ; poligono 110: (185,137) (179,138) (180,134) cor=(40,20,15)
    li      t0, 0x200F1428
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B9
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B4
    sw      t0, 0x1810(t3)
    ; poligono 111: (185,137) (183,151) (179,138) cor=(16,5,4)
    li      t0, 0x20040510
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B9
    sw      t0, 0x1810(t3)
    li      t0, 0x009700B7
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B3
    sw      t0, 0x1810(t3)
    ; poligono 112: (187,144) (185,137) (190,139) cor=(38,23,20)
    li      t0, 0x20141726
    sw      t0, 0x1810(t3)
    li      t0, 0x009000BB
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B9
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00BE
    sw      t0, 0x1810(t3)
    ; poligono 113: (194,83) (185,137) (190,82) cor=(51,35,29)
    li      t0, 0x201D2333
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C2
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B9
    sw      t0, 0x1810(t3)
    li      t0, 0x005200BE
    sw      t0, 0x1810(t3)
    ; poligono 114: (185,137) (194,83) (190,139) cor=(45,20,15)
    li      t0, 0x200F142D
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B9
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C2
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00BE
    sw      t0, 0x1810(t3)
    ; poligono 115: (137,156) (128,168) (123,158) cor=(46,31,25)
    li      t0, 0x20191F2E
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0089
    sw      t0, 0x1810(t3)
    li      t0, 0x00A80080
    sw      t0, 0x1810(t3)
    li      t0, 0x009E007B
    sw      t0, 0x1810(t3)
    ; poligono 116: (137,156) (141,164) (128,168) cor=(62,48,41)
    li      t0, 0x2029303E
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0089
    sw      t0, 0x1810(t3)
    li      t0, 0x00A4008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A80080
    sw      t0, 0x1810(t3)
    ; poligono 117: (159,132) (150,130) (169,132) cor=(40,15,13)
    li      t0, 0x200D0F28
    sw      t0, 0x1810(t3)
    li      t0, 0x0084009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00820096
    sw      t0, 0x1810(t3)
    li      t0, 0x008400A9
    sw      t0, 0x1810(t3)
    ; poligono 118: (174,138) (168,137) (169,132) cor=(47,28,23)
    li      t0, 0x20171C2F
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AE
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A8
    sw      t0, 0x1810(t3)
    li      t0, 0x008400A9
    sw      t0, 0x1810(t3)
    ; poligono 119: (134,135) (133,140) (118,148) cor=(43,27,21)
    li      t0, 0x20151B2B
    sw      t0, 0x1810(t3)
    li      t0, 0x00870086
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0085
    sw      t0, 0x1810(t3)
    li      t0, 0x00940076
    sw      t0, 0x1810(t3)
    ; poligono 120: (123,76) (123,77) (121,76) cor=(31,24,22)
    li      t0, 0x2016181F
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007B
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007B
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0079
    sw      t0, 0x1810(t3)
    ; poligono 121: (128,75) (137,57) (133,75) cor=(42,31,28)
    li      t0, 0x201C1F2A
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0080
    sw      t0, 0x1810(t3)
    li      t0, 0x00390089
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0085
    sw      t0, 0x1810(t3)
    ; poligono 122: (137,57) (149,54) (151,63) cor=(34,22,19)
    li      t0, 0x20131622
    sw      t0, 0x1810(t3)
    li      t0, 0x00390089
    sw      t0, 0x1810(t3)
    li      t0, 0x00360095
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0097
    sw      t0, 0x1810(t3)
    ; poligono 123: (149,54) (137,57) (136,52) cor=(32,23,19)
    li      t0, 0x20131720
    sw      t0, 0x1810(t3)
    li      t0, 0x00360095
    sw      t0, 0x1810(t3)
    li      t0, 0x00390089
    sw      t0, 0x1810(t3)
    li      t0, 0x00340088
    sw      t0, 0x1810(t3)
    ; poligono 124: (133,75) (134,79) (129,79) cor=(22,12,11)
    li      t0, 0x200B0C16
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0085
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0086
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0081
    sw      t0, 0x1810(t3)
    ; poligono 125: (134,79) (108,104) (129,79) cor=(55,41,34)
    li      t0, 0x20222937
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0086
    sw      t0, 0x1810(t3)
    li      t0, 0x0068006C
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0081
    sw      t0, 0x1810(t3)
    ; poligono 126: (134,79) (139,79) (108,104) cor=(50,35,33)
    li      t0, 0x20212332
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0086
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008B
    sw      t0, 0x1810(t3)
    li      t0, 0x0068006C
    sw      t0, 0x1810(t3)
    ; poligono 127: (146,78) (145,77) (151,63) cor=(35,21,14)
    li      t0, 0x200E1523
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0092
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0091
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0097
    sw      t0, 0x1810(t3)
    ; poligono 128: (145,77) (142,76) (151,63) cor=(34,20,13)
    li      t0, 0x200D1422
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0091
    sw      t0, 0x1810(t3)
    li      t0, 0x004C008E
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0097
    sw      t0, 0x1810(t3)
    ; poligono 129: (142,76) (137,75) (151,63) cor=(32,18,11)
    li      t0, 0x200B1220
    sw      t0, 0x1810(t3)
    li      t0, 0x004C008E
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0097
    sw      t0, 0x1810(t3)
    ; poligono 130: (137,75) (137,57) (151,63) cor=(38,23,21)
    li      t0, 0x20151726
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x00390089
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0097
    sw      t0, 0x1810(t3)
    ; poligono 131: (137,57) (137,75) (133,75) cor=(38,27,24)
    li      t0, 0x20181B26
    sw      t0, 0x1810(t3)
    li      t0, 0x00390089
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0085
    sw      t0, 0x1810(t3)
    ; poligono 132: (137,75) (142,76) (139,79) cor=(30,15,13)
    li      t0, 0x200D0F1E
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x004C008E
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008B
    sw      t0, 0x1810(t3)
    ; poligono 133: (137,75) (134,79) (133,75) cor=(25,14,13)
    li      t0, 0x200D0E19
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0086
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0085
    sw      t0, 0x1810(t3)
    ; poligono 134: (134,79) (137,75) (139,79) cor=(26,13,13)
    li      t0, 0x200D0D1A
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0086
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0089
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008B
    sw      t0, 0x1810(t3)
    ; poligono 135: (183,80) (185,81) (182,80) cor=(18,10,7)
    li      t0, 0x20070A12
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B7
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B9
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B6
    sw      t0, 0x1810(t3)
    ; poligono 136: (183,79) (183,80) (182,80) cor=(19,11,7)
    li      t0, 0x20070B13
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B7
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B6
    sw      t0, 0x1810(t3)
    ; poligono 137: (183,80) (183,79) (185,81) cor=(16,8,5)
    li      t0, 0x20050810
    sw      t0, 0x1810(t3)
    li      t0, 0x005000B7
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x005100B9
    sw      t0, 0x1810(t3)
    ; poligono 138: (184,140) (187,144) (183,151) cor=(17,4,4)
    li      t0, 0x20040411
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x009000BB
    sw      t0, 0x1810(t3)
    li      t0, 0x009700B7
    sw      t0, 0x1810(t3)
    ; poligono 139: (185,137) (184,140) (183,151) cor=(20,7,7)
    li      t0, 0x20070714
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B9
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x009700B7
    sw      t0, 0x1810(t3)
    ; poligono 140: (184,140) (185,137) (187,144) cor=(35,22,21)
    li      t0, 0x20151623
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B9
    sw      t0, 0x1810(t3)
    li      t0, 0x009000BB
    sw      t0, 0x1810(t3)
    ; poligono 141: (133,140) (135,148) (123,158) cor=(47,31,25)
    li      t0, 0x20191F2F
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0085
    sw      t0, 0x1810(t3)
    li      t0, 0x00940087
    sw      t0, 0x1810(t3)
    li      t0, 0x009E007B
    sw      t0, 0x1810(t3)
    ; poligono 142: (135,148) (137,156) (123,158) cor=(53,37,33)
    li      t0, 0x20212535
    sw      t0, 0x1810(t3)
    li      t0, 0x00940087
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0089
    sw      t0, 0x1810(t3)
    li      t0, 0x009E007B
    sw      t0, 0x1810(t3)
    ; poligono 143: (138,140) (135,148) (133,140) cor=(32,23,20)
    li      t0, 0x20141720
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008A
    sw      t0, 0x1810(t3)
    li      t0, 0x00940087
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0085
    sw      t0, 0x1810(t3)
    ; poligono 144: (148,170) (159,163) (158,173) cor=(38,19,14)
    li      t0, 0x200E1326
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0094
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009E
    sw      t0, 0x1810(t3)
    ; poligono 145: (133,176) (148,170) (138,184) cor=(54,38,32)
    li      t0, 0x20202636
    sw      t0, 0x1810(t3)
    li      t0, 0x00B00085
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0094
    sw      t0, 0x1810(t3)
    li      t0, 0x00B8008A
    sw      t0, 0x1810(t3)
    ; poligono 146: (148,170) (158,173) (138,184) cor=(46,30,24)
    li      t0, 0x20181E2E
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0094
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00B8008A
    sw      t0, 0x1810(t3)
    ; poligono 147: (128,168) (148,170) (133,176) cor=(56,39,39)
    li      t0, 0x20272738
    sw      t0, 0x1810(t3)
    li      t0, 0x00A80080
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0094
    sw      t0, 0x1810(t3)
    li      t0, 0x00B00085
    sw      t0, 0x1810(t3)
    ; poligono 148: (141,164) (148,170) (128,168) cor=(63,46,45)
    li      t0, 0x202D2E3F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A4008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0094
    sw      t0, 0x1810(t3)
    li      t0, 0x00A80080
    sw      t0, 0x1810(t3)
    ; poligono 149: (159,163) (167,162) (158,173) cor=(35,18,17)
    li      t0, 0x20111223
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200A7
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009E
    sw      t0, 0x1810(t3)
    ; poligono 150: (167,162) (168,137) (174,138) cor=(15,11,8)
    li      t0, 0x20080B0F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200A7
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A8
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AE
    sw      t0, 0x1810(t3)
    ; poligono 151: (123,76) (125,76) (123,77) cor=(32,25,23)
    li      t0, 0x20171920
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007B
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007D
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007B
    sw      t0, 0x1810(t3)
    ; poligono 152: (123,77) (125,76) (126,78) cor=(33,26,24)
    li      t0, 0x20181A21
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007B
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007D
    sw      t0, 0x1810(t3)
    li      t0, 0x004E007E
    sw      t0, 0x1810(t3)
    ; poligono 153: (125,76) (128,75) (126,78) cor=(30,25,22)
    li      t0, 0x2016191E
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007D
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0080
    sw      t0, 0x1810(t3)
    li      t0, 0x004E007E
    sw      t0, 0x1810(t3)
    ; poligono 154: (125,76) (107,78) (128,75) cor=(34,27,25)
    li      t0, 0x20191B22
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007D
    sw      t0, 0x1810(t3)
    li      t0, 0x004E006B
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0080
    sw      t0, 0x1810(t3)
    ; poligono 155: (107,78) (121,76) (108,91) cor=(76,68,65)
    li      t0, 0x2041444C
    sw      t0, 0x1810(t3)
    li      t0, 0x004E006B
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0079
    sw      t0, 0x1810(t3)
    li      t0, 0x005B006C
    sw      t0, 0x1810(t3)
    ; poligono 156: (115,63) (107,78) (108,91) cor=(70,62,64)
    li      t0, 0x20403E46
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0073
    sw      t0, 0x1810(t3)
    li      t0, 0x004E006B
    sw      t0, 0x1810(t3)
    li      t0, 0x005B006C
    sw      t0, 0x1810(t3)
    ; poligono 157: (107,78) (123,76) (121,76) cor=(46,39,37)
    li      t0, 0x2025272E
    sw      t0, 0x1810(t3)
    li      t0, 0x004E006B
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007B
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0079
    sw      t0, 0x1810(t3)
    ; poligono 158: (107,78) (125,76) (123,76) cor=(38,31,29)
    li      t0, 0x201D1F26
    sw      t0, 0x1810(t3)
    li      t0, 0x004E006B
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007D
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007B
    sw      t0, 0x1810(t3)
    ; poligono 159: (145,78) (145,77) (146,78) cor=(29,15,8)
    li      t0, 0x20080F1D
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0091
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0091
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0092
    sw      t0, 0x1810(t3)
    ; poligono 160: (142,76) (143,78) (139,79) cor=(29,15,8)
    li      t0, 0x20080F1D
    sw      t0, 0x1810(t3)
    li      t0, 0x004C008E
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008F
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008B
    sw      t0, 0x1810(t3)
    ; poligono 161: (145,77) (143,78) (142,76) cor=(28,14,7)
    li      t0, 0x20070E1C
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0091
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008F
    sw      t0, 0x1810(t3)
    li      t0, 0x004C008E
    sw      t0, 0x1810(t3)
    ; poligono 162: (145,78) (143,78) (145,77) cor=(29,15,8)
    li      t0, 0x20080F1D
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0091
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008F
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0091
    sw      t0, 0x1810(t3)
    ; poligono 163: (139,79) (143,78) (110,118) cor=(53,37,31)
    li      t0, 0x201F2535
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008B
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008F
    sw      t0, 0x1810(t3)
    li      t0, 0x0076006E
    sw      t0, 0x1810(t3)
    ; poligono 164: (143,78) (146,78) (110,118) cor=(54,38,32)
    li      t0, 0x20202636
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008F
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0092
    sw      t0, 0x1810(t3)
    li      t0, 0x0076006E
    sw      t0, 0x1810(t3)
    ; poligono 165: (143,78) (145,78) (146,78) cor=(30,16,9)
    li      t0, 0x2009101E
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008F
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0091
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0092
    sw      t0, 0x1810(t3)
    ; poligono 166: (144,136) (140,137) (150,130) cor=(34,17,15)
    li      t0, 0x200F1122
    sw      t0, 0x1810(t3)
    li      t0, 0x00880090
    sw      t0, 0x1810(t3)
    li      t0, 0x0089008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00820096
    sw      t0, 0x1810(t3)
    ; poligono 167: (150,130) (141,131) (114,134) cor=(35,23,20)
    li      t0, 0x20141723
    sw      t0, 0x1810(t3)
    li      t0, 0x00820096
    sw      t0, 0x1810(t3)
    li      t0, 0x0083008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00860072
    sw      t0, 0x1810(t3)
    ; poligono 168: (140,137) (141,131) (150,130) cor=(39,19,18)
    li      t0, 0x20121327
    sw      t0, 0x1810(t3)
    li      t0, 0x0089008C
    sw      t0, 0x1810(t3)
    li      t0, 0x0083008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00820096
    sw      t0, 0x1810(t3)
    ; poligono 169: (141,131) (140,137) (138,140) cor=(34,20,18)
    li      t0, 0x20121422
    sw      t0, 0x1810(t3)
    li      t0, 0x0083008D
    sw      t0, 0x1810(t3)
    li      t0, 0x0089008C
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008A
    sw      t0, 0x1810(t3)
    ; poligono 170: (146,158) (137,156) (143,153) cor=(25,10,10)
    li      t0, 0x200A0A19
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0092
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0089
    sw      t0, 0x1810(t3)
    li      t0, 0x0099008F
    sw      t0, 0x1810(t3)
    ; poligono 171: (146,158) (141,164) (137,156) cor=(36,22,21)
    li      t0, 0x20151624
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0092
    sw      t0, 0x1810(t3)
    li      t0, 0x00A4008D
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0089
    sw      t0, 0x1810(t3)
    ; poligono 172: (144,136) (146,158) (143,153) cor=(16,8,6)
    li      t0, 0x20060810
    sw      t0, 0x1810(t3)
    li      t0, 0x00880090
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0092
    sw      t0, 0x1810(t3)
    li      t0, 0x0099008F
    sw      t0, 0x1810(t3)
    ; poligono 173: (151,161) (148,170) (141,164) cor=(34,14,14)
    li      t0, 0x200E0E22
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10097
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0094
    sw      t0, 0x1810(t3)
    li      t0, 0x00A4008D
    sw      t0, 0x1810(t3)
    ; poligono 174: (146,158) (151,161) (141,164) cor=(29,16,14)
    li      t0, 0x200E101D
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0092
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10097
    sw      t0, 0x1810(t3)
    li      t0, 0x00A4008D
    sw      t0, 0x1810(t3)
    ; poligono 175: (148,170) (151,161) (159,163) cor=(34,14,14)
    li      t0, 0x200E0E22
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA0094
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10097
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3009F
    sw      t0, 0x1810(t3)
    ; poligono 176: (151,161) (153,136) (159,163) cor=(26,13,13)
    li      t0, 0x200D0D1A
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10097
    sw      t0, 0x1810(t3)
    li      t0, 0x00880099
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3009F
    sw      t0, 0x1810(t3)
    ; poligono 177: (153,136) (160,137) (159,163) cor=(15,9,8)
    li      t0, 0x2008090F
    sw      t0, 0x1810(t3)
    li      t0, 0x00880099
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A0
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3009F
    sw      t0, 0x1810(t3)
    ; poligono 178: (160,137) (153,136) (159,132) cor=(53,32,28)
    li      t0, 0x201C2035
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A0
    sw      t0, 0x1810(t3)
    li      t0, 0x00880099
    sw      t0, 0x1810(t3)
    li      t0, 0x0084009F
    sw      t0, 0x1810(t3)
    ; poligono 179: (160,137) (159,132) (169,132) cor=(40,16,16)
    li      t0, 0x20101028
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A0
    sw      t0, 0x1810(t3)
    li      t0, 0x0084009F
    sw      t0, 0x1810(t3)
    li      t0, 0x008400A9
    sw      t0, 0x1810(t3)
    ; poligono 180: (168,137) (160,137) (169,132) cor=(47,26,22)
    li      t0, 0x20161A2F
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A8
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A0
    sw      t0, 0x1810(t3)
    li      t0, 0x008400A9
    sw      t0, 0x1810(t3)
    ; poligono 181: (160,137) (167,162) (159,163) cor=(28,13,13)
    li      t0, 0x200D0D1C
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A0
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200A7
    sw      t0, 0x1810(t3)
    li      t0, 0x00A3009F
    sw      t0, 0x1810(t3)
    ; poligono 182: (167,162) (160,137) (168,137) cor=(17,11,10)
    li      t0, 0x200A0B11
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200A7
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A0
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A8
    sw      t0, 0x1810(t3)
    ; poligono 183: (167,162) (169,172) (158,173) cor=(37,18,13)
    li      t0, 0x200D1225
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200A7
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A9
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009E
    sw      t0, 0x1810(t3)
    ; poligono 184: (158,173) (169,172) (159,193) cor=(39,21,16)
    li      t0, 0x20101527
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A9
    sw      t0, 0x1810(t3)
    li      t0, 0x00C1009F
    sw      t0, 0x1810(t3)
    ; poligono 185: (169,172) (172,192) (159,193) cor=(43,27,21)
    li      t0, 0x20151B2B
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A9
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000AC
    sw      t0, 0x1810(t3)
    li      t0, 0x00C1009F
    sw      t0, 0x1810(t3)
    ; poligono 186: (172,192) (169,172) (178,167) cor=(54,34,27)
    li      t0, 0x201B2236
    sw      t0, 0x1810(t3)
    li      t0, 0x00C000AC
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A9
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700B2
    sw      t0, 0x1810(t3)
    ; poligono 187: (174,160) (167,162) (174,138) cor=(26,18,16)
    li      t0, 0x2010121A
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200A7
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AE
    sw      t0, 0x1810(t3)
    ; poligono 188: (174,160) (179,156) (178,167) cor=(21,12,12)
    li      t0, 0x200C0C15
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000AE
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700B2
    sw      t0, 0x1810(t3)
    ; poligono 189: (169,172) (174,160) (178,167) cor=(32,14,10)
    li      t0, 0x200A0E20
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A9
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700B2
    sw      t0, 0x1810(t3)
    ; poligono 190: (174,160) (169,172) (167,162) cor=(32,18,15)
    li      t0, 0x200F1220
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00A9
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200A7
    sw      t0, 0x1810(t3)
    ; poligono 191: (174,160) (179,138) (179,156) cor=(17,10,8)
    li      t0, 0x20080A11
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000AE
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B3
    sw      t0, 0x1810(t3)
    ; poligono 192: (179,138) (174,160) (174,138) cor=(8,4,1)
    li      t0, 0x20010408
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000AE
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AE
    sw      t0, 0x1810(t3)
    ; poligono 193: (107,65) (120,58) (115,63) cor=(56,49,47)
    li      t0, 0x202F3138
    sw      t0, 0x1810(t3)
    li      t0, 0x0041006B
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0078
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0073
    sw      t0, 0x1810(t3)
    ; poligono 194: (120,58) (117,54) (125,52) cor=(34,29,26)
    li      t0, 0x201A1D22
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0078
    sw      t0, 0x1810(t3)
    li      t0, 0x00360075
    sw      t0, 0x1810(t3)
    li      t0, 0x0034007D
    sw      t0, 0x1810(t3)
    ; poligono 195: (120,58) (107,65) (117,54) cor=(51,44,42)
    li      t0, 0x202A2C33
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0078
    sw      t0, 0x1810(t3)
    li      t0, 0x0041006B
    sw      t0, 0x1810(t3)
    li      t0, 0x00360075
    sw      t0, 0x1810(t3)
    ; poligono 196: (127,57) (137,57) (128,75) cor=(43,32,29)
    li      t0, 0x201D202B
    sw      t0, 0x1810(t3)
    li      t0, 0x0039007F
    sw      t0, 0x1810(t3)
    li      t0, 0x00390089
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0080
    sw      t0, 0x1810(t3)
    ; poligono 197: (107,78) (127,57) (128,75) cor=(59,48,47)
    li      t0, 0x202F303B
    sw      t0, 0x1810(t3)
    li      t0, 0x004E006B
    sw      t0, 0x1810(t3)
    li      t0, 0x0039007F
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0080
    sw      t0, 0x1810(t3)
    ; poligono 198: (127,57) (120,58) (125,52) cor=(31,24,22)
    li      t0, 0x2016181F
    sw      t0, 0x1810(t3)
    li      t0, 0x0039007F
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0078
    sw      t0, 0x1810(t3)
    li      t0, 0x0034007D
    sw      t0, 0x1810(t3)
    ; poligono 199: (127,57) (107,78) (115,63) cor=(64,50,50)
    li      t0, 0x20323240
    sw      t0, 0x1810(t3)
    li      t0, 0x0039007F
    sw      t0, 0x1810(t3)
    li      t0, 0x004E006B
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0073
    sw      t0, 0x1810(t3)
    ; poligono 200: (120,58) (127,57) (115,63) cor=(44,37,35)
    li      t0, 0x2023252C
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0078
    sw      t0, 0x1810(t3)
    li      t0, 0x0039007F
    sw      t0, 0x1810(t3)
    li      t0, 0x003F0073
    sw      t0, 0x1810(t3)
    ; poligono 201: (136,52) (127,57) (125,52) cor=(28,24,21)
    li      t0, 0x2015181C
    sw      t0, 0x1810(t3)
    li      t0, 0x00340088
    sw      t0, 0x1810(t3)
    li      t0, 0x0039007F
    sw      t0, 0x1810(t3)
    li      t0, 0x0034007D
    sw      t0, 0x1810(t3)
    ; poligono 202: (137,57) (127,57) (136,52) cor=(29,22,20)
    li      t0, 0x2014161D
    sw      t0, 0x1810(t3)
    li      t0, 0x00390089
    sw      t0, 0x1810(t3)
    li      t0, 0x0039007F
    sw      t0, 0x1810(t3)
    li      t0, 0x00340088
    sw      t0, 0x1810(t3)
    ; poligono 203: (140,149) (135,148) (138,140) cor=(13,5,4)
    li      t0, 0x2004050D
    sw      t0, 0x1810(t3)
    li      t0, 0x0095008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00940087
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008A
    sw      t0, 0x1810(t3)
    ; poligono 204: (140,137) (140,149) (138,140) cor=(9,2,1)
    li      t0, 0x20010209
    sw      t0, 0x1810(t3)
    li      t0, 0x0089008C
    sw      t0, 0x1810(t3)
    li      t0, 0x0095008C
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008A
    sw      t0, 0x1810(t3)
    ; poligono 205: (137,156) (140,149) (143,153) cor=(18,8,7)
    li      t0, 0x20070812
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0089
    sw      t0, 0x1810(t3)
    li      t0, 0x0095008C
    sw      t0, 0x1810(t3)
    li      t0, 0x0099008F
    sw      t0, 0x1810(t3)
    ; poligono 206: (135,148) (140,149) (137,156) cor=(26,16,16)
    li      t0, 0x2010101A
    sw      t0, 0x1810(t3)
    li      t0, 0x00940087
    sw      t0, 0x1810(t3)
    li      t0, 0x0095008C
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0089
    sw      t0, 0x1810(t3)
    ; poligono 207: (140,149) (144,136) (143,153) cor=(12,5,3)
    li      t0, 0x2003050C
    sw      t0, 0x1810(t3)
    li      t0, 0x0095008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00880090
    sw      t0, 0x1810(t3)
    li      t0, 0x0099008F
    sw      t0, 0x1810(t3)
    ; poligono 208: (140,149) (140,137) (144,136) cor=(10,3,1)
    li      t0, 0x2001030A
    sw      t0, 0x1810(t3)
    li      t0, 0x0095008C
    sw      t0, 0x1810(t3)
    li      t0, 0x0089008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00880090
    sw      t0, 0x1810(t3)
    ; poligono 209: (137,133) (141,131) (138,140) cor=(43,26,25)
    li      t0, 0x20191A2B
    sw      t0, 0x1810(t3)
    li      t0, 0x00850089
    sw      t0, 0x1810(t3)
    li      t0, 0x0083008D
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008A
    sw      t0, 0x1810(t3)
    ; poligono 210: (134,135) (137,133) (133,140) cor=(45,31,29)
    li      t0, 0x201D1F2D
    sw      t0, 0x1810(t3)
    li      t0, 0x00870086
    sw      t0, 0x1810(t3)
    li      t0, 0x00850089
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0085
    sw      t0, 0x1810(t3)
    ; poligono 211: (137,133) (138,140) (133,140) cor=(38,27,24)
    li      t0, 0x20181B26
    sw      t0, 0x1810(t3)
    li      t0, 0x00850089
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008A
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0085
    sw      t0, 0x1810(t3)
    ; poligono 212: (137,133) (134,135) (118,148) cor=(40,23,21)
    li      t0, 0x20151728
    sw      t0, 0x1810(t3)
    li      t0, 0x00850089
    sw      t0, 0x1810(t3)
    li      t0, 0x00870086
    sw      t0, 0x1810(t3)
    li      t0, 0x00940076
    sw      t0, 0x1810(t3)
    ; poligono 213: (137,133) (118,148) (114,134) cor=(63,44,36)
    li      t0, 0x20242C3F
    sw      t0, 0x1810(t3)
    li      t0, 0x00850089
    sw      t0, 0x1810(t3)
    li      t0, 0x00940076
    sw      t0, 0x1810(t3)
    li      t0, 0x00860072
    sw      t0, 0x1810(t3)
    ; poligono 214: (141,131) (137,133) (114,134) cor=(35,24,21)
    li      t0, 0x20151823
    sw      t0, 0x1810(t3)
    li      t0, 0x0083008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00850089
    sw      t0, 0x1810(t3)
    li      t0, 0x00860072
    sw      t0, 0x1810(t3)
    ; poligono 215: (159,132) (147,136) (150,130) cor=(34,15,8)
    li      t0, 0x20080F22
    sw      t0, 0x1810(t3)
    li      t0, 0x0084009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00880093
    sw      t0, 0x1810(t3)
    li      t0, 0x00820096
    sw      t0, 0x1810(t3)
    ; poligono 216: (153,136) (147,136) (159,132) cor=(54,38,29)
    li      t0, 0x201D2636
    sw      t0, 0x1810(t3)
    li      t0, 0x00880099
    sw      t0, 0x1810(t3)
    li      t0, 0x00880093
    sw      t0, 0x1810(t3)
    li      t0, 0x0084009F
    sw      t0, 0x1810(t3)
    ; poligono 217: (147,136) (144,136) (150,130) cor=(33,17,12)
    li      t0, 0x200C1121
    sw      t0, 0x1810(t3)
    li      t0, 0x00880093
    sw      t0, 0x1810(t3)
    li      t0, 0x00880090
    sw      t0, 0x1810(t3)
    li      t0, 0x00820096
    sw      t0, 0x1810(t3)
    ; poligono 218: (147,136) (146,158) (144,136) cor=(10,3,1)
    li      t0, 0x2001030A
    sw      t0, 0x1810(t3)
    li      t0, 0x00880093
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0092
    sw      t0, 0x1810(t3)
    li      t0, 0x00880090
    sw      t0, 0x1810(t3)
    ; poligono 219: (151,161) (147,136) (153,136) cor=(15,8,6)
    li      t0, 0x2006080F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10097
    sw      t0, 0x1810(t3)
    li      t0, 0x00880093
    sw      t0, 0x1810(t3)
    li      t0, 0x00880099
    sw      t0, 0x1810(t3)
    ; poligono 220: (147,136) (151,161) (146,158) cor=(28,20,18)
    li      t0, 0x2012141C
    sw      t0, 0x1810(t3)
    li      t0, 0x00880093
    sw      t0, 0x1810(t3)
    li      t0, 0x00A10097
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0092
    sw      t0, 0x1810(t3)
    jr      ra
    nop


Frame0005:  ; manual_5
    ; poligono 0: (129,51) (111,53) (116,43) cor=(66,59,57)
    li      t0, 0x20393B42
    sw      t0, 0x1810(t3)
    li      t0, 0x00330081
    sw      t0, 0x1810(t3)
    li      t0, 0x0035006F
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0074
    sw      t0, 0x1810(t3)
    ; poligono 1: (184,134) (174,131) (186,80) cor=(41,19,13)
    li      t0, 0x200D1329
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B8
    sw      t0, 0x1810(t3)
    li      t0, 0x008300AE
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BA
    sw      t0, 0x1810(t3)
    ; poligono 2: (110,105) (109,92) (132,79) cor=(72,56,50)
    li      t0, 0x20323848
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006E
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006D
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0084
    sw      t0, 0x1810(t3)
    ; poligono 3: (109,92) (110,105) (116,59) cor=(83,69,67)
    li      t0, 0x20434553
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006D
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006E
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0074
    sw      t0, 0x1810(t3)
    ; poligono 4: (110,105) (111,119) (116,59) cor=(86,71,66)
    li      t0, 0x20424756
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006E
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006F
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0074
    sw      t0, 0x1810(t3)
    ; poligono 5: (231,113) (227,127) (210,83) cor=(64,48,42)
    li      t0, 0x202A3040
    sw      t0, 0x1810(t3)
    li      t0, 0x007100E7
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00E3
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    ; poligono 6: (220,59) (220,39) (229,49) cor=(45,34,31)
    li      t0, 0x201F222D
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00DC
    sw      t0, 0x1810(t3)
    li      t0, 0x002700DC
    sw      t0, 0x1810(t3)
    li      t0, 0x003100E5
    sw      t0, 0x1810(t3)
    ; poligono 7: (213,82) (231,113) (210,83) cor=(56,42,35)
    li      t0, 0x20232A38
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D5
    sw      t0, 0x1810(t3)
    li      t0, 0x007100E7
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    ; poligono 8: (111,53) (121,54) (116,59) cor=(49,42,40)
    li      t0, 0x20282A31
    sw      t0, 0x1810(t3)
    li      t0, 0x0035006F
    sw      t0, 0x1810(t3)
    li      t0, 0x00360079
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0074
    sw      t0, 0x1810(t3)
    ; poligono 9: (129,51) (121,54) (111,53) cor=(42,35,33)
    li      t0, 0x2021232A
    sw      t0, 0x1810(t3)
    li      t0, 0x00330081
    sw      t0, 0x1810(t3)
    li      t0, 0x00360079
    sw      t0, 0x1810(t3)
    li      t0, 0x0035006F
    sw      t0, 0x1810(t3)
    ; poligono 10: (190,28) (184,55) (171,27) cor=(58,42,36)
    li      t0, 0x20242A3A
    sw      t0, 0x1810(t3)
    li      t0, 0x001C00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x003700B8
    sw      t0, 0x1810(t3)
    li      t0, 0x001B00AB
    sw      t0, 0x1810(t3)
    ; poligono 11: (109,92) (129,78) (132,79) cor=(48,36,34)
    li      t0, 0x20222430
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006D
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0081
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0084
    sw      t0, 0x1810(t3)
    ; poligono 12: (118,62) (109,92) (116,59) cor=(67,59,57)
    li      t0, 0x20393B43
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0076
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006D
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0074
    sw      t0, 0x1810(t3)
    ; poligono 13: (111,119) (154,130) (115,135) cor=(46,31,29)
    li      t0, 0x201D1F2E
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006F
    sw      t0, 0x1810(t3)
    li      t0, 0x0082009A
    sw      t0, 0x1810(t3)
    li      t0, 0x00870073
    sw      t0, 0x1810(t3)
    ; poligono 14: (234,60) (225,66) (229,49) cor=(23,15,11)
    li      t0, 0x200B0F17
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00EA
    sw      t0, 0x1810(t3)
    li      t0, 0x004200E1
    sw      t0, 0x1810(t3)
    li      t0, 0x003100E5
    sw      t0, 0x1810(t3)
    ; poligono 15: (225,66) (220,59) (229,49) cor=(42,31,26)
    li      t0, 0x201A1F2A
    sw      t0, 0x1810(t3)
    li      t0, 0x004200E1
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00DC
    sw      t0, 0x1810(t3)
    li      t0, 0x003100E5
    sw      t0, 0x1810(t3)
    ; poligono 16: (236,72) (225,66) (234,60) cor=(13,6,4)
    li      t0, 0x2004060D
    sw      t0, 0x1810(t3)
    li      t0, 0x004800EC
    sw      t0, 0x1810(t3)
    li      t0, 0x004200E1
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00EA
    sw      t0, 0x1810(t3)
    ; poligono 17: (225,66) (236,72) (235,86) cor=(12,5,4)
    li      t0, 0x2004050C
    sw      t0, 0x1810(t3)
    li      t0, 0x004200E1
    sw      t0, 0x1810(t3)
    li      t0, 0x004800EC
    sw      t0, 0x1810(t3)
    li      t0, 0x005600EB
    sw      t0, 0x1810(t3)
    ; poligono 18: (220,39) (211,55) (206,32) cor=(51,41,33)
    li      t0, 0x20212933
    sw      t0, 0x1810(t3)
    li      t0, 0x002700DC
    sw      t0, 0x1810(t3)
    li      t0, 0x003700D3
    sw      t0, 0x1810(t3)
    li      t0, 0x002000CE
    sw      t0, 0x1810(t3)
    ; poligono 19: (220,59) (211,55) (220,39) cor=(56,45,42)
    li      t0, 0x202A2D38
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00DC
    sw      t0, 0x1810(t3)
    li      t0, 0x003700D3
    sw      t0, 0x1810(t3)
    li      t0, 0x002700DC
    sw      t0, 0x1810(t3)
    ; poligono 20: (211,55) (220,59) (216,63) cor=(28,20,16)
    li      t0, 0x2010141C
    sw      t0, 0x1810(t3)
    li      t0, 0x003700D3
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00DC
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D8
    sw      t0, 0x1810(t3)
    ; poligono 21: (233,100) (213,82) (235,86) cor=(57,46,41)
    li      t0, 0x20292E39
    sw      t0, 0x1810(t3)
    li      t0, 0x006400E9
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D5
    sw      t0, 0x1810(t3)
    li      t0, 0x005600EB
    sw      t0, 0x1810(t3)
    ; poligono 22: (213,82) (233,100) (231,113) cor=(55,44,43)
    li      t0, 0x202B2C37
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D5
    sw      t0, 0x1810(t3)
    li      t0, 0x006400E9
    sw      t0, 0x1810(t3)
    li      t0, 0x007100E7
    sw      t0, 0x1810(t3)
    ; poligono 23: (227,127) (208,83) (210,83) cor=(60,44,38)
    li      t0, 0x20262C3C
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00E3
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D0
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    ; poligono 24: (208,83) (209,80) (210,83) cor=(13,8,2)
    li      t0, 0x2002080D
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D0
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D1
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    ; poligono 25: (221,143) (208,83) (227,127) cor=(62,43,38)
    li      t0, 0x20262B3E
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00DD
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D0
    sw      t0, 0x1810(t3)
    li      t0, 0x007F00E3
    sw      t0, 0x1810(t3)
    ; poligono 26: (208,83) (221,143) (204,84) cor=(61,43,38)
    li      t0, 0x20262B3D
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D0
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00DD
    sw      t0, 0x1810(t3)
    li      t0, 0x005400CC
    sw      t0, 0x1810(t3)
    ; poligono 27: (178,137) (174,131) (184,134) cor=(38,16,10)
    li      t0, 0x200A1026
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B2
    sw      t0, 0x1810(t3)
    li      t0, 0x008300AE
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B8
    sw      t0, 0x1810(t3)
    ; poligono 28: (162,174) (149,192) (141,185) cor=(42,27,25)
    li      t0, 0x20191B2A
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00A2
    sw      t0, 0x1810(t3)
    li      t0, 0x00C00095
    sw      t0, 0x1810(t3)
    li      t0, 0x00B9008D
    sw      t0, 0x1810(t3)
    ; poligono 29: (149,192) (162,174) (161,195) cor=(33,19,12)
    li      t0, 0x200C1321
    sw      t0, 0x1810(t3)
    li      t0, 0x00C00095
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00A2
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300A1
    sw      t0, 0x1810(t3)
    ; poligono 30: (150,78) (154,130) (111,119) cor=(48,26,20)
    li      t0, 0x20141A30
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0096
    sw      t0, 0x1810(t3)
    li      t0, 0x0082009A
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006F
    sw      t0, 0x1810(t3)
    ; poligono 31: (174,131) (150,78) (186,80) cor=(61,43,41)
    li      t0, 0x20292B3D
    sw      t0, 0x1810(t3)
    li      t0, 0x008300AE
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0096
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BA
    sw      t0, 0x1810(t3)
    ; poligono 32: (154,130) (150,78) (174,131) cor=(62,37,32)
    li      t0, 0x2020253E
    sw      t0, 0x1810(t3)
    li      t0, 0x0082009A
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0096
    sw      t0, 0x1810(t3)
    li      t0, 0x008300AE
    sw      t0, 0x1810(t3)
    ; poligono 33: (152,26) (140,52) (137,29) cor=(40,25,23)
    li      t0, 0x20171928
    sw      t0, 0x1810(t3)
    li      t0, 0x001A0098
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008C
    sw      t0, 0x1810(t3)
    li      t0, 0x001D0089
    sw      t0, 0x1810(t3)
    ; poligono 34: (140,52) (124,34) (137,29) cor=(50,42,40)
    li      t0, 0x20282A32
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008C
    sw      t0, 0x1810(t3)
    li      t0, 0x0022007C
    sw      t0, 0x1810(t3)
    li      t0, 0x001D0089
    sw      t0, 0x1810(t3)
    ; poligono 35: (124,34) (140,52) (116,43) cor=(65,50,48)
    li      t0, 0x20303241
    sw      t0, 0x1810(t3)
    li      t0, 0x0022007C
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008C
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0074
    sw      t0, 0x1810(t3)
    ; poligono 36: (140,52) (129,51) (116,43) cor=(58,48,47)
    li      t0, 0x202F303A
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00330081
    sw      t0, 0x1810(t3)
    li      t0, 0x002B0074
    sw      t0, 0x1810(t3)
    ; poligono 37: (184,55) (154,54) (171,27) cor=(56,40,34)
    li      t0, 0x20222838
    sw      t0, 0x1810(t3)
    li      t0, 0x003700B8
    sw      t0, 0x1810(t3)
    li      t0, 0x0036009A
    sw      t0, 0x1810(t3)
    li      t0, 0x001B00AB
    sw      t0, 0x1810(t3)
    ; poligono 38: (155,62) (154,54) (184,55) cor=(51,35,29)
    li      t0, 0x201D2333
    sw      t0, 0x1810(t3)
    li      t0, 0x003E009B
    sw      t0, 0x1810(t3)
    li      t0, 0x0036009A
    sw      t0, 0x1810(t3)
    li      t0, 0x003700B8
    sw      t0, 0x1810(t3)
    ; poligono 39: (171,27) (154,54) (152,26) cor=(48,32,26)
    li      t0, 0x201A2030
    sw      t0, 0x1810(t3)
    li      t0, 0x001B00AB
    sw      t0, 0x1810(t3)
    li      t0, 0x0036009A
    sw      t0, 0x1810(t3)
    li      t0, 0x001A0098
    sw      t0, 0x1810(t3)
    ; poligono 40: (154,54) (140,52) (152,26) cor=(56,40,34)
    li      t0, 0x20222838
    sw      t0, 0x1810(t3)
    li      t0, 0x0036009A
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008C
    sw      t0, 0x1810(t3)
    li      t0, 0x001A0098
    sw      t0, 0x1810(t3)
    ; poligono 41: (124,76) (127,77) (109,92) cor=(56,47,43)
    li      t0, 0x202B2F38
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007C
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007F
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006D
    sw      t0, 0x1810(t3)
    ; poligono 42: (127,77) (129,78) (109,92) cor=(47,39,36)
    li      t0, 0x2024272F
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007F
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0081
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006D
    sw      t0, 0x1810(t3)
    ; poligono 43: (121,54) (109,65) (116,59) cor=(50,43,41)
    li      t0, 0x20292B32
    sw      t0, 0x1810(t3)
    li      t0, 0x00360079
    sw      t0, 0x1810(t3)
    li      t0, 0x0041006D
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0074
    sw      t0, 0x1810(t3)
    ; poligono 44: (109,65) (118,62) (116,59) cor=(54,47,46)
    li      t0, 0x202E2F36
    sw      t0, 0x1810(t3)
    li      t0, 0x0041006D
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0076
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0074
    sw      t0, 0x1810(t3)
    ; poligono 45: (213,82) (222,68) (235,86) cor=(54,40,33)
    li      t0, 0x20212836
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D5
    sw      t0, 0x1810(t3)
    li      t0, 0x004400DE
    sw      t0, 0x1810(t3)
    li      t0, 0x005600EB
    sw      t0, 0x1810(t3)
    ; poligono 46: (222,68) (225,66) (235,86) cor=(38,32,25)
    li      t0, 0x20192026
    sw      t0, 0x1810(t3)
    li      t0, 0x004400DE
    sw      t0, 0x1810(t3)
    li      t0, 0x004200E1
    sw      t0, 0x1810(t3)
    li      t0, 0x005600EB
    sw      t0, 0x1810(t3)
    ; poligono 47: (222,68) (213,82) (216,63) cor=(43,31,24)
    li      t0, 0x20181F2B
    sw      t0, 0x1810(t3)
    li      t0, 0x004400DE
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D5
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D8
    sw      t0, 0x1810(t3)
    ; poligono 48: (220,59) (222,68) (216,63) cor=(27,19,15)
    li      t0, 0x200F131B
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00DC
    sw      t0, 0x1810(t3)
    li      t0, 0x004400DE
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D8
    sw      t0, 0x1810(t3)
    ; poligono 49: (225,66) (222,68) (220,59) cor=(31,23,19)
    li      t0, 0x2013171F
    sw      t0, 0x1810(t3)
    li      t0, 0x004200E1
    sw      t0, 0x1810(t3)
    li      t0, 0x004400DE
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00DC
    sw      t0, 0x1810(t3)
    ; poligono 50: (211,55) (198,55) (206,32) cor=(59,43,36)
    li      t0, 0x20242B3B
    sw      t0, 0x1810(t3)
    li      t0, 0x003700D3
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C6
    sw      t0, 0x1810(t3)
    li      t0, 0x002000CE
    sw      t0, 0x1810(t3)
    ; poligono 51: (198,55) (190,28) (206,32) cor=(58,44,35)
    li      t0, 0x20232C3A
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C6
    sw      t0, 0x1810(t3)
    li      t0, 0x001C00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x002000CE
    sw      t0, 0x1810(t3)
    ; poligono 52: (190,28) (198,55) (184,55) cor=(57,41,35)
    li      t0, 0x20232939
    sw      t0, 0x1810(t3)
    li      t0, 0x001C00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C6
    sw      t0, 0x1810(t3)
    li      t0, 0x003700B8
    sw      t0, 0x1810(t3)
    ; poligono 53: (198,55) (197,60) (184,55) cor=(21,14,12)
    li      t0, 0x200C0E15
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C6
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C5
    sw      t0, 0x1810(t3)
    li      t0, 0x003700B8
    sw      t0, 0x1810(t3)
    ; poligono 54: (208,60) (211,55) (216,63) cor=(17,12,7)
    li      t0, 0x20070C11
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x003700D3
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D8
    sw      t0, 0x1810(t3)
    ; poligono 55: (197,60) (208,60) (201,78) cor=(38,25,20)
    li      t0, 0x20141926
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C5
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C9
    sw      t0, 0x1810(t3)
    ; poligono 56: (198,55) (208,60) (197,60) cor=(17,10,8)
    li      t0, 0x20080A11
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C6
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C5
    sw      t0, 0x1810(t3)
    ; poligono 57: (208,60) (198,55) (211,55) cor=(16,9,7)
    li      t0, 0x20070910
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C6
    sw      t0, 0x1810(t3)
    li      t0, 0x003700D3
    sw      t0, 0x1810(t3)
    ; poligono 58: (211,81) (213,82) (210,83) cor=(27,12,8)
    li      t0, 0x20080C1B
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D3
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D5
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    ; poligono 59: (209,80) (211,81) (210,83) cor=(17,9,4)
    li      t0, 0x20040911
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D1
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D3
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    ; poligono 60: (213,82) (211,81) (216,63) cor=(39,24,18)
    li      t0, 0x20121827
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D5
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D3
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D8
    sw      t0, 0x1810(t3)
    ; poligono 61: (211,81) (209,80) (216,63) cor=(41,25,19)
    li      t0, 0x20131929
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D3
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D1
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D8
    sw      t0, 0x1810(t3)
    ; poligono 62: (190,81) (191,78) (194,83) cor=(13,8,5)
    li      t0, 0x2005080D
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BE
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C2
    sw      t0, 0x1810(t3)
    ; poligono 63: (190,81) (184,134) (186,80) cor=(47,31,25)
    li      t0, 0x20191F2F
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BE
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B8
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BA
    sw      t0, 0x1810(t3)
    ; poligono 64: (190,81) (194,83) (184,134) cor=(50,32,27)
    li      t0, 0x201B2032
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BE
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C2
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B8
    sw      t0, 0x1810(t3)
    ; poligono 65: (191,78) (196,78) (194,83) cor=(13,4,0)
    li      t0, 0x2000040D
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C2
    sw      t0, 0x1810(t3)
    ; poligono 66: (196,78) (197,60) (201,78) cor=(34,20,13)
    li      t0, 0x200D1422
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C5
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C9
    sw      t0, 0x1810(t3)
    ; poligono 67: (196,78) (191,78) (197,60) cor=(35,21,14)
    li      t0, 0x200E1523
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C5
    sw      t0, 0x1810(t3)
    ; poligono 68: (197,60) (182,64) (184,55) cor=(28,21,19)
    li      t0, 0x2013151C
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C5
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B6
    sw      t0, 0x1810(t3)
    li      t0, 0x003700B8
    sw      t0, 0x1810(t3)
    ; poligono 69: (191,78) (182,64) (197,60) cor=(36,21,15)
    li      t0, 0x200F1524
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B6
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C5
    sw      t0, 0x1810(t3)
    ; poligono 70: (150,78) (182,64) (186,80) cor=(42,28,21)
    li      t0, 0x20151C2A
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0096
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B6
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BA
    sw      t0, 0x1810(t3)
    ; poligono 71: (182,64) (155,62) (184,55) cor=(49,34,31)
    li      t0, 0x201F2231
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B6
    sw      t0, 0x1810(t3)
    li      t0, 0x003E009B
    sw      t0, 0x1810(t3)
    li      t0, 0x003700B8
    sw      t0, 0x1810(t3)
    ; poligono 72: (182,64) (150,78) (155,62) cor=(44,28,22)
    li      t0, 0x20161C2C
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B6
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0096
    sw      t0, 0x1810(t3)
    li      t0, 0x003E009B
    sw      t0, 0x1810(t3)
    ; poligono 73: (208,83) (205,79) (209,80) cor=(15,10,5)
    li      t0, 0x20050A0F
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D0
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00CD
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D1
    sw      t0, 0x1810(t3)
    ; poligono 74: (208,60) (205,79) (201,78) cor=(36,22,15)
    li      t0, 0x200F1624
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00CD
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C9
    sw      t0, 0x1810(t3)
    ; poligono 75: (205,79) (204,84) (201,78) cor=(17,9,5)
    li      t0, 0x20050911
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00CD
    sw      t0, 0x1810(t3)
    li      t0, 0x005400CC
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C9
    sw      t0, 0x1810(t3)
    ; poligono 76: (205,79) (208,83) (204,84) cor=(13,8,2)
    li      t0, 0x2002080D
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00CD
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D0
    sw      t0, 0x1810(t3)
    li      t0, 0x005400CC
    sw      t0, 0x1810(t3)
    ; poligono 77: (209,80) (205,79) (216,63) cor=(38,23,17)
    li      t0, 0x20111726
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D1
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00CD
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D8
    sw      t0, 0x1810(t3)
    ; poligono 78: (205,79) (208,60) (216,63) cor=(40,25,20)
    li      t0, 0x20141928
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00CD
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00D8
    sw      t0, 0x1810(t3)
    ; poligono 79: (194,139) (199,83) (204,84) cor=(55,34,30)
    li      t0, 0x201E2237
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C7
    sw      t0, 0x1810(t3)
    li      t0, 0x005400CC
    sw      t0, 0x1810(t3)
    ; poligono 80: (196,78) (199,83) (194,83) cor=(14,9,6)
    li      t0, 0x2006090E
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C7
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C2
    sw      t0, 0x1810(t3)
    ; poligono 81: (204,84) (199,83) (201,78) cor=(13,8,2)
    li      t0, 0x2002080D
    sw      t0, 0x1810(t3)
    li      t0, 0x005400CC
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C7
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C9
    sw      t0, 0x1810(t3)
    ; poligono 82: (199,83) (196,78) (201,78) cor=(14,6,2)
    li      t0, 0x2002060E
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C7
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C9
    sw      t0, 0x1810(t3)
    ; poligono 83: (200,176) (193,183) (193,152) cor=(54,34,27)
    li      t0, 0x201B2236
    sw      t0, 0x1810(t3)
    li      t0, 0x00B000C8
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700C1
    sw      t0, 0x1810(t3)
    li      t0, 0x009800C1
    sw      t0, 0x1810(t3)
    ; poligono 84: (196,144) (200,176) (193,152) cor=(49,27,20)
    li      t0, 0x20141B31
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C4
    sw      t0, 0x1810(t3)
    li      t0, 0x00B000C8
    sw      t0, 0x1810(t3)
    li      t0, 0x009800C1
    sw      t0, 0x1810(t3)
    ; poligono 85: (200,176) (196,144) (208,166) cor=(59,37,30)
    li      t0, 0x201E253B
    sw      t0, 0x1810(t3)
    li      t0, 0x00B000C8
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C4
    sw      t0, 0x1810(t3)
    li      t0, 0x00A600D0
    sw      t0, 0x1810(t3)
    ; poligono 86: (208,166) (196,144) (214,157) cor=(54,38,30)
    li      t0, 0x201E2636
    sw      t0, 0x1810(t3)
    li      t0, 0x00A600D0
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C4
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00D6
    sw      t0, 0x1810(t3)
    ; poligono 87: (196,144) (221,143) (214,157) cor=(60,40,37)
    li      t0, 0x2025283C
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C4
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00DD
    sw      t0, 0x1810(t3)
    li      t0, 0x009D00D6
    sw      t0, 0x1810(t3)
    ; poligono 88: (221,143) (196,144) (204,84) cor=(61,39,33)
    li      t0, 0x2021273D
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00DD
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C4
    sw      t0, 0x1810(t3)
    li      t0, 0x005400CC
    sw      t0, 0x1810(t3)
    ; poligono 89: (196,144) (194,139) (204,84) cor=(45,23,17)
    li      t0, 0x2011172D
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C4
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x005400CC
    sw      t0, 0x1810(t3)
    ; poligono 90: (183,156) (188,160) (182,168) cor=(43,21,15)
    li      t0, 0x200F152B
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000BC
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800B6
    sw      t0, 0x1810(t3)
    ; poligono 91: (193,183) (188,160) (193,152) cor=(50,28,22)
    li      t0, 0x20161C32
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700C1
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000BC
    sw      t0, 0x1810(t3)
    li      t0, 0x009800C1
    sw      t0, 0x1810(t3)
    ; poligono 92: (183,138) (178,137) (184,134) cor=(39,20,14)
    li      t0, 0x200E1427
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B2
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B8
    sw      t0, 0x1810(t3)
    ; poligono 93: (188,160) (186,152) (193,152) cor=(38,21,18)
    li      t0, 0x20121526
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000BC
    sw      t0, 0x1810(t3)
    li      t0, 0x009800BA
    sw      t0, 0x1810(t3)
    li      t0, 0x009800C1
    sw      t0, 0x1810(t3)
    ; poligono 94: (186,152) (188,160) (183,156) cor=(30,16,14)
    li      t0, 0x200E101E
    sw      t0, 0x1810(t3)
    li      t0, 0x009800BA
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000BC
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B7
    sw      t0, 0x1810(t3)
    ; poligono 95: (183,138) (186,152) (183,156) cor=(10,4,1)
    li      t0, 0x2001040A
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x009800BA
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B7
    sw      t0, 0x1810(t3)
    ; poligono 96: (184,189) (174,194) (182,168) cor=(50,34,26)
    li      t0, 0x201A2232
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800B6
    sw      t0, 0x1810(t3)
    ; poligono 97: (184,189) (188,160) (193,183) cor=(50,34,26)
    li      t0, 0x201A2232
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000BC
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700C1
    sw      t0, 0x1810(t3)
    ; poligono 98: (188,160) (184,189) (182,168) cor=(55,35,28)
    li      t0, 0x201C2337
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000BC
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00B8
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800B6
    sw      t0, 0x1810(t3)
    ; poligono 99: (120,149) (136,140) (125,159) cor=(60,43,34)
    li      t0, 0x20222B3C
    sw      t0, 0x1810(t3)
    li      t0, 0x00950078
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0088
    sw      t0, 0x1810(t3)
    li      t0, 0x009F007D
    sw      t0, 0x1810(t3)
    ; poligono 100: (129,78) (131,74) (132,79) cor=(23,17,14)
    li      t0, 0x200E1117
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0081
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0083
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0084
    sw      t0, 0x1810(t3)
    ; poligono 101: (131,74) (136,74) (132,79) cor=(24,19,15)
    li      t0, 0x200F1318
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0083
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0088
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0084
    sw      t0, 0x1810(t3)
    ; poligono 102: (110,105) (142,79) (111,119) cor=(80,59,55)
    li      t0, 0x20373B50
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006E
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008E
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006F
    sw      t0, 0x1810(t3)
    ; poligono 103: (190,81) (187,79) (191,78) cor=(13,4,0)
    li      t0, 0x2000040D
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BE
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BB
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00BF
    sw      t0, 0x1810(t3)
    ; poligono 104: (182,64) (187,79) (186,80) cor=(28,14,7)
    li      t0, 0x20070E1C
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B6
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BB
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BA
    sw      t0, 0x1810(t3)
    ; poligono 105: (187,79) (182,64) (191,78) cor=(26,12,5)
    li      t0, 0x20050C1A
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BB
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B6
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00BF
    sw      t0, 0x1810(t3)
    ; poligono 106: (186,152) (191,144) (193,152) cor=(31,16,11)
    li      t0, 0x200B101F
    sw      t0, 0x1810(t3)
    li      t0, 0x009800BA
    sw      t0, 0x1810(t3)
    li      t0, 0x009000BF
    sw      t0, 0x1810(t3)
    li      t0, 0x009800C1
    sw      t0, 0x1810(t3)
    ; poligono 107: (191,144) (196,144) (193,152) cor=(49,27,20)
    li      t0, 0x20141B31
    sw      t0, 0x1810(t3)
    li      t0, 0x009000BF
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C4
    sw      t0, 0x1810(t3)
    li      t0, 0x009800C1
    sw      t0, 0x1810(t3)
    ; poligono 108: (196,144) (191,144) (194,139) cor=(47,25,18)
    li      t0, 0x2012192F
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C4
    sw      t0, 0x1810(t3)
    li      t0, 0x009000BF
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00C2
    sw      t0, 0x1810(t3)
    ; poligono 109: (194,83) (189,137) (184,134) cor=(47,23,18)
    li      t0, 0x2012172F
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C2
    sw      t0, 0x1810(t3)
    li      t0, 0x008900BD
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B8
    sw      t0, 0x1810(t3)
    ; poligono 110: (189,137) (183,138) (184,134) cor=(39,18,14)
    li      t0, 0x200E1227
    sw      t0, 0x1810(t3)
    li      t0, 0x008900BD
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x008600B8
    sw      t0, 0x1810(t3)
    ; poligono 111: (189,137) (186,152) (183,138) cor=(13,4,0)
    li      t0, 0x2000040D
    sw      t0, 0x1810(t3)
    li      t0, 0x008900BD
    sw      t0, 0x1810(t3)
    li      t0, 0x009800BA
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B7
    sw      t0, 0x1810(t3)
    ; poligono 112: (191,144) (189,137) (194,139) cor=(41,25,18)
    li      t0, 0x20121929
    sw      t0, 0x1810(t3)
    li      t0, 0x009000BF
    sw      t0, 0x1810(t3)
    li      t0, 0x008900BD
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00C2
    sw      t0, 0x1810(t3)
    ; poligono 113: (199,83) (189,137) (194,83) cor=(51,32,27)
    li      t0, 0x201B2033
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C7
    sw      t0, 0x1810(t3)
    li      t0, 0x008900BD
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C2
    sw      t0, 0x1810(t3)
    ; poligono 114: (189,137) (199,83) (194,139) cor=(48,22,17)
    li      t0, 0x20111630
    sw      t0, 0x1810(t3)
    li      t0, 0x008900BD
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C7
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00C2
    sw      t0, 0x1810(t3)
    ; poligono 115: (140,157) (130,169) (125,159) cor=(52,35,34)
    li      t0, 0x20222334
    sw      t0, 0x1810(t3)
    li      t0, 0x009D008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90082
    sw      t0, 0x1810(t3)
    li      t0, 0x009F007D
    sw      t0, 0x1810(t3)
    ; poligono 116: (140,157) (145,165) (130,169) cor=(62,45,44)
    li      t0, 0x202C2D3E
    sw      t0, 0x1810(t3)
    li      t0, 0x009D008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A50091
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90082
    sw      t0, 0x1810(t3)
    ; poligono 117: (164,131) (154,130) (174,131) cor=(40,15,12)
    li      t0, 0x200C0F28
    sw      t0, 0x1810(t3)
    li      t0, 0x008300A4
    sw      t0, 0x1810(t3)
    li      t0, 0x0082009A
    sw      t0, 0x1810(t3)
    li      t0, 0x008300AE
    sw      t0, 0x1810(t3)
    ; poligono 118: (178,137) (172,137) (174,131) cor=(46,25,19)
    li      t0, 0x2013192E
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B2
    sw      t0, 0x1810(t3)
    li      t0, 0x008900AC
    sw      t0, 0x1810(t3)
    li      t0, 0x008300AE
    sw      t0, 0x1810(t3)
    ; poligono 119: (138,135) (136,140) (120,149) cor=(43,28,26)
    li      t0, 0x201A1C2B
    sw      t0, 0x1810(t3)
    li      t0, 0x0087008A
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0088
    sw      t0, 0x1810(t3)
    li      t0, 0x00950078
    sw      t0, 0x1810(t3)
    ; poligono 120: (126,76) (127,77) (124,76) cor=(28,23,20)
    li      t0, 0x2014171C
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007E
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007F
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007C
    sw      t0, 0x1810(t3)
    ; poligono 121: (131,74) (141,57) (136,74) cor=(39,30,26)
    li      t0, 0x201A1E27
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0083
    sw      t0, 0x1810(t3)
    li      t0, 0x0039008D
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0088
    sw      t0, 0x1810(t3)
    ; poligono 122: (141,57) (154,54) (155,62) cor=(36,20,21)
    li      t0, 0x20151424
    sw      t0, 0x1810(t3)
    li      t0, 0x0039008D
    sw      t0, 0x1810(t3)
    li      t0, 0x0036009A
    sw      t0, 0x1810(t3)
    li      t0, 0x003E009B
    sw      t0, 0x1810(t3)
    ; poligono 123: (154,54) (141,57) (140,52) cor=(30,20,17)
    li      t0, 0x2011141E
    sw      t0, 0x1810(t3)
    li      t0, 0x0036009A
    sw      t0, 0x1810(t3)
    li      t0, 0x0039008D
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008C
    sw      t0, 0x1810(t3)
    ; poligono 124: (136,74) (138,79) (132,79) cor=(19,13,10)
    li      t0, 0x200A0D13
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0088
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008A
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0084
    sw      t0, 0x1810(t3)
    ; poligono 125: (138,79) (110,105) (132,79) cor=(52,37,35)
    li      t0, 0x20232534
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008A
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006E
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0084
    sw      t0, 0x1810(t3)
    ; poligono 126: (138,79) (142,79) (110,105) cor=(48,33,31)
    li      t0, 0x201F2130
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008A
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008E
    sw      t0, 0x1810(t3)
    li      t0, 0x0069006E
    sw      t0, 0x1810(t3)
    ; poligono 127: (150,78) (149,77) (155,62) cor=(34,20,13)
    li      t0, 0x200D1422
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0096
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0095
    sw      t0, 0x1810(t3)
    li      t0, 0x003E009B
    sw      t0, 0x1810(t3)
    ; poligono 128: (149,77) (146,75) (155,62) cor=(33,19,12)
    li      t0, 0x200C1321
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0095
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0092
    sw      t0, 0x1810(t3)
    li      t0, 0x003E009B
    sw      t0, 0x1810(t3)
    ; poligono 129: (146,75) (141,75) (155,62) cor=(32,18,11)
    li      t0, 0x200B1220
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0092
    sw      t0, 0x1810(t3)
    li      t0, 0x004B008D
    sw      t0, 0x1810(t3)
    li      t0, 0x003E009B
    sw      t0, 0x1810(t3)
    ; poligono 130: (141,75) (141,57) (155,62) cor=(38,23,21)
    li      t0, 0x20151726
    sw      t0, 0x1810(t3)
    li      t0, 0x004B008D
    sw      t0, 0x1810(t3)
    li      t0, 0x0039008D
    sw      t0, 0x1810(t3)
    li      t0, 0x003E009B
    sw      t0, 0x1810(t3)
    ; poligono 131: (141,57) (141,75) (136,74) cor=(37,26,22)
    li      t0, 0x20161A25
    sw      t0, 0x1810(t3)
    li      t0, 0x0039008D
    sw      t0, 0x1810(t3)
    li      t0, 0x004B008D
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0088
    sw      t0, 0x1810(t3)
    ; poligono 132: (141,75) (146,75) (142,79) cor=(29,14,12)
    li      t0, 0x200C0E1D
    sw      t0, 0x1810(t3)
    li      t0, 0x004B008D
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0092
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008E
    sw      t0, 0x1810(t3)
    ; poligono 133: (141,75) (138,79) (136,74) cor=(22,17,13)
    li      t0, 0x200D1116
    sw      t0, 0x1810(t3)
    li      t0, 0x004B008D
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008A
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0088
    sw      t0, 0x1810(t3)
    ; poligono 134: (138,79) (141,75) (142,79) cor=(27,15,12)
    li      t0, 0x200C0F1B
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008A
    sw      t0, 0x1810(t3)
    li      t0, 0x004B008D
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008E
    sw      t0, 0x1810(t3)
    ; poligono 135: (187,81) (190,81) (186,80) cor=(17,12,9)
    li      t0, 0x20090C11
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BB
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BE
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BA
    sw      t0, 0x1810(t3)
    ; poligono 136: (187,79) (187,81) (186,80) cor=(17,9,6)
    li      t0, 0x20060911
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BB
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BB
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BA
    sw      t0, 0x1810(t3)
    ; poligono 137: (187,81) (187,79) (190,81) cor=(17,9,6)
    li      t0, 0x20060911
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BB
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BB
    sw      t0, 0x1810(t3)
    li      t0, 0x005100BE
    sw      t0, 0x1810(t3)
    ; poligono 138: (188,140) (191,144) (186,152) cor=(17,8,2)
    li      t0, 0x20020811
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00BC
    sw      t0, 0x1810(t3)
    li      t0, 0x009000BF
    sw      t0, 0x1810(t3)
    li      t0, 0x009800BA
    sw      t0, 0x1810(t3)
    ; poligono 139: (189,137) (188,140) (186,152) cor=(19,8,3)
    li      t0, 0x20030813
    sw      t0, 0x1810(t3)
    li      t0, 0x008900BD
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00BC
    sw      t0, 0x1810(t3)
    li      t0, 0x009800BA
    sw      t0, 0x1810(t3)
    ; poligono 140: (188,140) (189,137) (191,144) cor=(36,22,17)
    li      t0, 0x20111624
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00BC
    sw      t0, 0x1810(t3)
    li      t0, 0x008900BD
    sw      t0, 0x1810(t3)
    li      t0, 0x009000BF
    sw      t0, 0x1810(t3)
    ; poligono 141: (136,140) (138,148) (125,159) cor=(44,31,25)
    li      t0, 0x20191F2C
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0088
    sw      t0, 0x1810(t3)
    li      t0, 0x0094008A
    sw      t0, 0x1810(t3)
    li      t0, 0x009F007D
    sw      t0, 0x1810(t3)
    ; poligono 142: (138,148) (140,157) (125,159) cor=(52,37,33)
    li      t0, 0x20212534
    sw      t0, 0x1810(t3)
    li      t0, 0x0094008A
    sw      t0, 0x1810(t3)
    li      t0, 0x009D008C
    sw      t0, 0x1810(t3)
    li      t0, 0x009F007D
    sw      t0, 0x1810(t3)
    ; poligono 143: (141,141) (138,148) (136,140) cor=(21,12,8)
    li      t0, 0x20080C15
    sw      t0, 0x1810(t3)
    li      t0, 0x008D008D
    sw      t0, 0x1810(t3)
    li      t0, 0x0094008A
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0088
    sw      t0, 0x1810(t3)
    ; poligono 144: (152,171) (163,163) (162,174) cor=(42,20,16)
    li      t0, 0x2010142A
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0098
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00A2
    sw      t0, 0x1810(t3)
    ; poligono 145: (135,177) (152,171) (141,185) cor=(54,38,32)
    li      t0, 0x20202636
    sw      t0, 0x1810(t3)
    li      t0, 0x00B10087
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0098
    sw      t0, 0x1810(t3)
    li      t0, 0x00B9008D
    sw      t0, 0x1810(t3)
    ; poligono 146: (152,171) (162,174) (141,185) cor=(44,28,22)
    li      t0, 0x20161C2C
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0098
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00A2
    sw      t0, 0x1810(t3)
    li      t0, 0x00B9008D
    sw      t0, 0x1810(t3)
    ; poligono 147: (130,169) (152,171) (135,177) cor=(54,40,33)
    li      t0, 0x20212836
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90082
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0098
    sw      t0, 0x1810(t3)
    li      t0, 0x00B10087
    sw      t0, 0x1810(t3)
    ; poligono 148: (145,165) (152,171) (130,169) cor=(60,44,38)
    li      t0, 0x20262C3C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A50091
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0098
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90082
    sw      t0, 0x1810(t3)
    ; poligono 149: (163,163) (171,163) (162,174) cor=(38,17,16)
    li      t0, 0x20101126
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300AB
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00A2
    sw      t0, 0x1810(t3)
    ; poligono 150: (171,163) (172,137) (178,137) cor=(19,12,10)
    li      t0, 0x200A0C13
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300AB
    sw      t0, 0x1810(t3)
    li      t0, 0x008900AC
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B2
    sw      t0, 0x1810(t3)
    ; poligono 151: (126,76) (128,75) (127,77) cor=(31,26,22)
    li      t0, 0x20161A1F
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007E
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0080
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007F
    sw      t0, 0x1810(t3)
    ; poligono 152: (127,77) (128,75) (129,78) cor=(27,22,19)
    li      t0, 0x2013161B
    sw      t0, 0x1810(t3)
    li      t0, 0x004D007F
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0080
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0081
    sw      t0, 0x1810(t3)
    ; poligono 153: (128,75) (131,74) (129,78) cor=(28,23,19)
    li      t0, 0x2013171C
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0080
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0083
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0081
    sw      t0, 0x1810(t3)
    ; poligono 154: (128,75) (108,79) (131,74) cor=(32,26,25)
    li      t0, 0x20191A20
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0080
    sw      t0, 0x1810(t3)
    li      t0, 0x004F006C
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0083
    sw      t0, 0x1810(t3)
    ; poligono 155: (108,79) (124,76) (109,92) cor=(74,61,55)
    li      t0, 0x20373D4A
    sw      t0, 0x1810(t3)
    li      t0, 0x004F006C
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007C
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006D
    sw      t0, 0x1810(t3)
    ; poligono 156: (118,62) (108,79) (109,92) cor=(75,63,57)
    li      t0, 0x20393F4B
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0076
    sw      t0, 0x1810(t3)
    li      t0, 0x004F006C
    sw      t0, 0x1810(t3)
    li      t0, 0x005C006D
    sw      t0, 0x1810(t3)
    ; poligono 157: (108,79) (126,76) (124,76) cor=(42,34,30)
    li      t0, 0x201E222A
    sw      t0, 0x1810(t3)
    li      t0, 0x004F006C
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007E
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007C
    sw      t0, 0x1810(t3)
    ; poligono 158: (108,79) (128,75) (126,76) cor=(38,31,28)
    li      t0, 0x201C1F26
    sw      t0, 0x1810(t3)
    li      t0, 0x004F006C
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0080
    sw      t0, 0x1810(t3)
    li      t0, 0x004C007E
    sw      t0, 0x1810(t3)
    ; poligono 159: (149,78) (149,77) (150,78) cor=(28,13,11)
    li      t0, 0x200B0D1C
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0095
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0095
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0096
    sw      t0, 0x1810(t3)
    ; poligono 160: (146,75) (146,79) (142,79) cor=(27,12,10)
    li      t0, 0x200A0C1B
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0092
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0092
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008E
    sw      t0, 0x1810(t3)
    ; poligono 161: (149,77) (146,79) (146,75) cor=(27,12,10)
    li      t0, 0x200A0C1B
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0095
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0092
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0092
    sw      t0, 0x1810(t3)
    ; poligono 162: (149,78) (146,79) (149,77) cor=(27,12,10)
    li      t0, 0x200A0C1B
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0095
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0092
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0095
    sw      t0, 0x1810(t3)
    ; poligono 163: (142,79) (146,79) (111,119) cor=(59,38,34)
    li      t0, 0x2022263B
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008E
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0092
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006F
    sw      t0, 0x1810(t3)
    ; poligono 164: (146,79) (150,78) (111,119) cor=(54,33,29)
    li      t0, 0x201D2136
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0092
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0096
    sw      t0, 0x1810(t3)
    li      t0, 0x0077006F
    sw      t0, 0x1810(t3)
    ; poligono 165: (146,79) (149,78) (150,78) cor=(29,14,12)
    li      t0, 0x200C0E1D
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0092
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0095
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0096
    sw      t0, 0x1810(t3)
    ; poligono 166: (147,136) (144,137) (154,130) cor=(33,18,12)
    li      t0, 0x200C1221
    sw      t0, 0x1810(t3)
    li      t0, 0x00880093
    sw      t0, 0x1810(t3)
    li      t0, 0x00890090
    sw      t0, 0x1810(t3)
    li      t0, 0x0082009A
    sw      t0, 0x1810(t3)
    ; poligono 167: (154,130) (145,131) (115,135) cor=(43,28,26)
    li      t0, 0x201A1C2B
    sw      t0, 0x1810(t3)
    li      t0, 0x0082009A
    sw      t0, 0x1810(t3)
    li      t0, 0x00830091
    sw      t0, 0x1810(t3)
    li      t0, 0x00870073
    sw      t0, 0x1810(t3)
    ; poligono 168: (144,137) (145,131) (154,130) cor=(39,21,16)
    li      t0, 0x20101527
    sw      t0, 0x1810(t3)
    li      t0, 0x00890090
    sw      t0, 0x1810(t3)
    li      t0, 0x00830091
    sw      t0, 0x1810(t3)
    li      t0, 0x0082009A
    sw      t0, 0x1810(t3)
    ; poligono 169: (145,131) (144,137) (141,141) cor=(17,6,2)
    li      t0, 0x20020611
    sw      t0, 0x1810(t3)
    li      t0, 0x00830091
    sw      t0, 0x1810(t3)
    li      t0, 0x00890090
    sw      t0, 0x1810(t3)
    li      t0, 0x008D008D
    sw      t0, 0x1810(t3)
    ; poligono 170: (150,158) (140,157) (146,153) cor=(28,13,13)
    li      t0, 0x200D0D1C
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0096
    sw      t0, 0x1810(t3)
    li      t0, 0x009D008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00990092
    sw      t0, 0x1810(t3)
    ; poligono 171: (150,158) (145,165) (140,157) cor=(33,17,17)
    li      t0, 0x20111121
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0096
    sw      t0, 0x1810(t3)
    li      t0, 0x00A50091
    sw      t0, 0x1810(t3)
    li      t0, 0x009D008C
    sw      t0, 0x1810(t3)
    ; poligono 172: (147,136) (150,158) (146,153) cor=(17,9,7)
    li      t0, 0x20070911
    sw      t0, 0x1810(t3)
    li      t0, 0x00880093
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0096
    sw      t0, 0x1810(t3)
    li      t0, 0x00990092
    sw      t0, 0x1810(t3)
    ; poligono 173: (155,162) (152,171) (145,165) cor=(36,14,15)
    li      t0, 0x200F0E24
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0098
    sw      t0, 0x1810(t3)
    li      t0, 0x00A50091
    sw      t0, 0x1810(t3)
    ; poligono 174: (150,158) (155,162) (145,165) cor=(27,15,12)
    li      t0, 0x200C0F1B
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0096
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A50091
    sw      t0, 0x1810(t3)
    ; poligono 175: (152,171) (155,162) (163,163) cor=(34,14,14)
    li      t0, 0x200E0E22
    sw      t0, 0x1810(t3)
    li      t0, 0x00AB0098
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A3
    sw      t0, 0x1810(t3)
    ; poligono 176: (155,162) (157,136) (163,163) cor=(27,14,12)
    li      t0, 0x200C0E1B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2009B
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A3
    sw      t0, 0x1810(t3)
    ; poligono 177: (157,136) (164,137) (163,163) cor=(15,6,7)
    li      t0, 0x2007060F
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009D
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A4
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A3
    sw      t0, 0x1810(t3)
    ; poligono 178: (164,137) (157,136) (164,131) cor=(59,40,33)
    li      t0, 0x2021283B
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A4
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009D
    sw      t0, 0x1810(t3)
    li      t0, 0x008300A4
    sw      t0, 0x1810(t3)
    ; poligono 179: (164,137) (164,131) (174,131) cor=(41,19,13)
    li      t0, 0x200D1329
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A4
    sw      t0, 0x1810(t3)
    li      t0, 0x008300A4
    sw      t0, 0x1810(t3)
    li      t0, 0x008300AE
    sw      t0, 0x1810(t3)
    ; poligono 180: (172,137) (164,137) (174,131) cor=(53,32,26)
    li      t0, 0x201A2035
    sw      t0, 0x1810(t3)
    li      t0, 0x008900AC
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A4
    sw      t0, 0x1810(t3)
    li      t0, 0x008300AE
    sw      t0, 0x1810(t3)
    ; poligono 181: (164,137) (171,163) (163,163) cor=(28,13,11)
    li      t0, 0x200B0D1C
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A4
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300AB
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A3
    sw      t0, 0x1810(t3)
    ; poligono 182: (171,163) (164,137) (172,137) cor=(15,8,6)
    li      t0, 0x2006080F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300AB
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A4
    sw      t0, 0x1810(t3)
    li      t0, 0x008900AC
    sw      t0, 0x1810(t3)
    ; poligono 183: (171,163) (173,172) (162,174) cor=(44,19,16)
    li      t0, 0x2010132C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300AB
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00A2
    sw      t0, 0x1810(t3)
    ; poligono 184: (162,174) (173,172) (161,195) cor=(34,21,14)
    li      t0, 0x200E1522
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00A2
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300A1
    sw      t0, 0x1810(t3)
    ; poligono 185: (173,172) (174,194) (161,195) cor=(39,23,15)
    li      t0, 0x200F1727
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300A1
    sw      t0, 0x1810(t3)
    ; poligono 186: (174,194) (173,172) (182,168) cor=(51,31,24)
    li      t0, 0x20181F33
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800B6
    sw      t0, 0x1810(t3)
    ; poligono 187: (178,160) (171,163) (178,137) cor=(26,16,15)
    li      t0, 0x200F101A
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000B2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300AB
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B2
    sw      t0, 0x1810(t3)
    ; poligono 188: (178,160) (183,156) (182,168) cor=(28,11,10)
    li      t0, 0x200A0B1C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000B2
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800B6
    sw      t0, 0x1810(t3)
    ; poligono 189: (173,172) (178,160) (182,168) cor=(40,16,16)
    li      t0, 0x20101028
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000B2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A800B6
    sw      t0, 0x1810(t3)
    ; poligono 190: (178,160) (173,172) (171,163) cor=(33,16,15)
    li      t0, 0x200F1021
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000B2
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00AD
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300AB
    sw      t0, 0x1810(t3)
    ; poligono 191: (178,160) (183,138) (183,156) cor=(14,8,5)
    li      t0, 0x2005080E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000B2
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x009C00B7
    sw      t0, 0x1810(t3)
    ; poligono 192: (183,138) (178,160) (178,137) cor=(10,3,1)
    li      t0, 0x2001030A
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x00A000B2
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B2
    sw      t0, 0x1810(t3)
    ; poligono 193: (109,65) (123,58) (118,62) cor=(61,53,50)
    li      t0, 0x2032353D
    sw      t0, 0x1810(t3)
    li      t0, 0x0041006D
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007B
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0076
    sw      t0, 0x1810(t3)
    ; poligono 194: (123,58) (121,54) (129,51) cor=(29,22,20)
    li      t0, 0x2014161D
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007B
    sw      t0, 0x1810(t3)
    li      t0, 0x00360079
    sw      t0, 0x1810(t3)
    li      t0, 0x00330081
    sw      t0, 0x1810(t3)
    ; poligono 195: (123,58) (109,65) (121,54) cor=(49,42,40)
    li      t0, 0x20282A31
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007B
    sw      t0, 0x1810(t3)
    li      t0, 0x0041006D
    sw      t0, 0x1810(t3)
    li      t0, 0x00360079
    sw      t0, 0x1810(t3)
    ; poligono 196: (131,56) (141,57) (131,74) cor=(41,30,27)
    li      t0, 0x201B1E29
    sw      t0, 0x1810(t3)
    li      t0, 0x00380083
    sw      t0, 0x1810(t3)
    li      t0, 0x0039008D
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0083
    sw      t0, 0x1810(t3)
    ; poligono 197: (108,79) (131,56) (131,74) cor=(51,43,41)
    li      t0, 0x20292B33
    sw      t0, 0x1810(t3)
    li      t0, 0x004F006C
    sw      t0, 0x1810(t3)
    li      t0, 0x00380083
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0083
    sw      t0, 0x1810(t3)
    ; poligono 198: (131,56) (123,58) (129,51) cor=(30,25,22)
    li      t0, 0x2016191E
    sw      t0, 0x1810(t3)
    li      t0, 0x00380083
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007B
    sw      t0, 0x1810(t3)
    li      t0, 0x00330081
    sw      t0, 0x1810(t3)
    ; poligono 199: (131,56) (108,79) (118,62) cor=(63,51,46)
    li      t0, 0x202E333F
    sw      t0, 0x1810(t3)
    li      t0, 0x00380083
    sw      t0, 0x1810(t3)
    li      t0, 0x004F006C
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0076
    sw      t0, 0x1810(t3)
    ; poligono 200: (123,58) (131,56) (118,62) cor=(39,32,30)
    li      t0, 0x201E2027
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007B
    sw      t0, 0x1810(t3)
    li      t0, 0x00380083
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0076
    sw      t0, 0x1810(t3)
    ; poligono 201: (140,52) (131,56) (129,51) cor=(23,21,17)
    li      t0, 0x20111517
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00380083
    sw      t0, 0x1810(t3)
    li      t0, 0x00330081
    sw      t0, 0x1810(t3)
    ; poligono 202: (141,57) (131,56) (140,52) cor=(27,22,19)
    li      t0, 0x2013161B
    sw      t0, 0x1810(t3)
    li      t0, 0x0039008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00380083
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008C
    sw      t0, 0x1810(t3)
    ; poligono 203: (144,149) (138,148) (141,141) cor=(12,6,3)
    li      t0, 0x2003060C
    sw      t0, 0x1810(t3)
    li      t0, 0x00950090
    sw      t0, 0x1810(t3)
    li      t0, 0x0094008A
    sw      t0, 0x1810(t3)
    li      t0, 0x008D008D
    sw      t0, 0x1810(t3)
    ; poligono 204: (144,137) (144,149) (141,141) cor=(10,3,1)
    li      t0, 0x2001030A
    sw      t0, 0x1810(t3)
    li      t0, 0x00890090
    sw      t0, 0x1810(t3)
    li      t0, 0x00950090
    sw      t0, 0x1810(t3)
    li      t0, 0x008D008D
    sw      t0, 0x1810(t3)
    ; poligono 205: (140,157) (144,149) (146,153) cor=(22,9,9)
    li      t0, 0x20090916
    sw      t0, 0x1810(t3)
    li      t0, 0x009D008C
    sw      t0, 0x1810(t3)
    li      t0, 0x00950090
    sw      t0, 0x1810(t3)
    li      t0, 0x00990092
    sw      t0, 0x1810(t3)
    ; poligono 206: (138,148) (144,149) (140,157) cor=(31,20,19)
    li      t0, 0x2013141F
    sw      t0, 0x1810(t3)
    li      t0, 0x0094008A
    sw      t0, 0x1810(t3)
    li      t0, 0x00950090
    sw      t0, 0x1810(t3)
    li      t0, 0x009D008C
    sw      t0, 0x1810(t3)
    ; poligono 207: (144,149) (147,136) (146,153) cor=(10,5,2)
    li      t0, 0x2002050A
    sw      t0, 0x1810(t3)
    li      t0, 0x00950090
    sw      t0, 0x1810(t3)
    li      t0, 0x00880093
    sw      t0, 0x1810(t3)
    li      t0, 0x00990092
    sw      t0, 0x1810(t3)
    ; poligono 208: (144,149) (144,137) (147,136) cor=(9,2,0)
    li      t0, 0x20000209
    sw      t0, 0x1810(t3)
    li      t0, 0x00950090
    sw      t0, 0x1810(t3)
    li      t0, 0x00890090
    sw      t0, 0x1810(t3)
    li      t0, 0x00880093
    sw      t0, 0x1810(t3)
    ; poligono 209: (141,133) (145,131) (141,141) cor=(32,19,13)
    li      t0, 0x200D1320
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00830091
    sw      t0, 0x1810(t3)
    li      t0, 0x008D008D
    sw      t0, 0x1810(t3)
    ; poligono 210: (138,135) (141,133) (136,140) cor=(43,28,26)
    li      t0, 0x201A1C2B
    sw      t0, 0x1810(t3)
    li      t0, 0x0087008A
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008D
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0088
    sw      t0, 0x1810(t3)
    ; poligono 211: (141,133) (141,141) (136,140) cor=(35,22,20)
    li      t0, 0x20141623
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008D
    sw      t0, 0x1810(t3)
    li      t0, 0x008D008D
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0088
    sw      t0, 0x1810(t3)
    ; poligono 212: (141,133) (138,135) (120,149) cor=(44,30,28)
    li      t0, 0x201C1E2C
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008D
    sw      t0, 0x1810(t3)
    li      t0, 0x0087008A
    sw      t0, 0x1810(t3)
    li      t0, 0x00950078
    sw      t0, 0x1810(t3)
    ; poligono 213: (141,133) (120,149) (115,135) cor=(63,45,42)
    li      t0, 0x202A2D3F
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00950078
    sw      t0, 0x1810(t3)
    li      t0, 0x00870073
    sw      t0, 0x1810(t3)
    ; poligono 214: (145,131) (141,133) (115,135) cor=(34,19,17)
    li      t0, 0x20111322
    sw      t0, 0x1810(t3)
    li      t0, 0x00830091
    sw      t0, 0x1810(t3)
    li      t0, 0x0085008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00870073
    sw      t0, 0x1810(t3)
    ; poligono 215: (164,131) (151,136) (154,130) cor=(39,16,11)
    li      t0, 0x200B1027
    sw      t0, 0x1810(t3)
    li      t0, 0x008300A4
    sw      t0, 0x1810(t3)
    li      t0, 0x00880097
    sw      t0, 0x1810(t3)
    li      t0, 0x0082009A
    sw      t0, 0x1810(t3)
    ; poligono 216: (157,136) (151,136) (164,131) cor=(57,37,30)
    li      t0, 0x201E2539
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009D
    sw      t0, 0x1810(t3)
    li      t0, 0x00880097
    sw      t0, 0x1810(t3)
    li      t0, 0x008300A4
    sw      t0, 0x1810(t3)
    ; poligono 217: (151,136) (147,136) (154,130) cor=(44,29,23)
    li      t0, 0x20171D2C
    sw      t0, 0x1810(t3)
    li      t0, 0x00880097
    sw      t0, 0x1810(t3)
    li      t0, 0x00880093
    sw      t0, 0x1810(t3)
    li      t0, 0x0082009A
    sw      t0, 0x1810(t3)
    ; poligono 218: (151,136) (150,158) (147,136) cor=(10,3,1)
    li      t0, 0x2001030A
    sw      t0, 0x1810(t3)
    li      t0, 0x00880097
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0096
    sw      t0, 0x1810(t3)
    li      t0, 0x00880093
    sw      t0, 0x1810(t3)
    ; poligono 219: (155,162) (151,136) (157,136) cor=(17,8,9)
    li      t0, 0x20090811
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00880097
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009D
    sw      t0, 0x1810(t3)
    ; poligono 220: (151,136) (155,162) (150,158) cor=(30,17,17)
    li      t0, 0x2011111E
    sw      t0, 0x1810(t3)
    li      t0, 0x00880097
    sw      t0, 0x1810(t3)
    li      t0, 0x00A2009B
    sw      t0, 0x1810(t3)
    li      t0, 0x009E0096
    sw      t0, 0x1810(t3)
    jr      ra
    nop


Frame0006:  ; manual_6
    ; poligono 0: (132,51) (113,52) (118,42) cor=(60,53,51)
    li      t0, 0x2033353C
    sw      t0, 0x1810(t3)
    li      t0, 0x00330084
    sw      t0, 0x1810(t3)
    li      t0, 0x00340071
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0076
    sw      t0, 0x1810(t3)
    ; poligono 1: (187,134) (177,132) (189,80) cor=(41,19,13)
    li      t0, 0x200D1329
    sw      t0, 0x1810(t3)
    li      t0, 0x008600BB
    sw      t0, 0x1810(t3)
    li      t0, 0x008400B1
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BD
    sw      t0, 0x1810(t3)
    ; poligono 2: (111,103) (111,90) (135,78) cor=(69,53,47)
    li      t0, 0x202F3545
    sw      t0, 0x1810(t3)
    li      t0, 0x0067006F
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0087
    sw      t0, 0x1810(t3)
    ; poligono 3: (111,90) (111,103) (118,59) cor=(79,64,62)
    li      t0, 0x203E404F
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    li      t0, 0x0067006F
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0076
    sw      t0, 0x1810(t3)
    ; poligono 4: (111,103) (113,118) (118,59) cor=(86,70,64)
    li      t0, 0x20404656
    sw      t0, 0x1810(t3)
    li      t0, 0x0067006F
    sw      t0, 0x1810(t3)
    li      t0, 0x00760071
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0076
    sw      t0, 0x1810(t3)
    ; poligono 5: (233,111) (230,126) (213,82) cor=(61,46,41)
    li      t0, 0x20292E3D
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00E9
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00E6
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D5
    sw      t0, 0x1810(t3)
    ; poligono 6: (223,59) (223,38) (232,48) cor=(46,36,30)
    li      t0, 0x201E242E
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00DF
    sw      t0, 0x1810(t3)
    li      t0, 0x002600DF
    sw      t0, 0x1810(t3)
    li      t0, 0x003000E8
    sw      t0, 0x1810(t3)
    ; poligono 7: (216,81) (233,111) (213,82) cor=(56,40,32)
    li      t0, 0x20202838
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D8
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00E9
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D5
    sw      t0, 0x1810(t3)
    ; poligono 8: (113,52) (123,54) (118,59) cor=(51,44,42)
    li      t0, 0x202A2C33
    sw      t0, 0x1810(t3)
    li      t0, 0x00340071
    sw      t0, 0x1810(t3)
    li      t0, 0x0036007B
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0076
    sw      t0, 0x1810(t3)
    ; poligono 9: (132,51) (123,54) (113,52) cor=(39,32,30)
    li      t0, 0x201E2027
    sw      t0, 0x1810(t3)
    li      t0, 0x00330084
    sw      t0, 0x1810(t3)
    li      t0, 0x0036007B
    sw      t0, 0x1810(t3)
    li      t0, 0x00340071
    sw      t0, 0x1810(t3)
    ; poligono 10: (193,28) (187,56) (174,26) cor=(60,44,38)
    li      t0, 0x20262C3C
    sw      t0, 0x1810(t3)
    li      t0, 0x001C00C1
    sw      t0, 0x1810(t3)
    li      t0, 0x003800BB
    sw      t0, 0x1810(t3)
    li      t0, 0x001A00AE
    sw      t0, 0x1810(t3)
    ; poligono 11: (111,90) (132,78) (135,78) cor=(45,31,30)
    li      t0, 0x201E1F2D
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0084
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0087
    sw      t0, 0x1810(t3)
    ; poligono 12: (121,62) (111,90) (118,59) cor=(69,61,57)
    li      t0, 0x20393D45
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0079
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0076
    sw      t0, 0x1810(t3)
    ; poligono 13: (113,118) (157,131) (117,134) cor=(54,37,28)
    li      t0, 0x201C2536
    sw      t0, 0x1810(t3)
    li      t0, 0x00760071
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009D
    sw      t0, 0x1810(t3)
    li      t0, 0x00860075
    sw      t0, 0x1810(t3)
    ; poligono 14: (236,59) (228,65) (232,48) cor=(17,10,9)
    li      t0, 0x20090A11
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00EC
    sw      t0, 0x1810(t3)
    li      t0, 0x004100E4
    sw      t0, 0x1810(t3)
    li      t0, 0x003000E8
    sw      t0, 0x1810(t3)
    ; poligono 15: (228,65) (223,59) (232,48) cor=(41,35,28)
    li      t0, 0x201C2329
    sw      t0, 0x1810(t3)
    li      t0, 0x004100E4
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00DF
    sw      t0, 0x1810(t3)
    li      t0, 0x003000E8
    sw      t0, 0x1810(t3)
    ; poligono 16: (238,71) (228,65) (236,59) cor=(9,7,3)
    li      t0, 0x20030709
    sw      t0, 0x1810(t3)
    li      t0, 0x004700EE
    sw      t0, 0x1810(t3)
    li      t0, 0x004100E4
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00EC
    sw      t0, 0x1810(t3)
    ; poligono 17: (228,65) (238,71) (238,85) cor=(9,7,3)
    li      t0, 0x20030709
    sw      t0, 0x1810(t3)
    li      t0, 0x004100E4
    sw      t0, 0x1810(t3)
    li      t0, 0x004700EE
    sw      t0, 0x1810(t3)
    li      t0, 0x005500EE
    sw      t0, 0x1810(t3)
    ; poligono 18: (223,38) (214,56) (209,32) cor=(57,43,36)
    li      t0, 0x20242B39
    sw      t0, 0x1810(t3)
    li      t0, 0x002600DF
    sw      t0, 0x1810(t3)
    li      t0, 0x003800D6
    sw      t0, 0x1810(t3)
    li      t0, 0x002000D1
    sw      t0, 0x1810(t3)
    ; poligono 19: (223,59) (214,56) (223,38) cor=(57,47,39)
    li      t0, 0x20272F39
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00DF
    sw      t0, 0x1810(t3)
    li      t0, 0x003800D6
    sw      t0, 0x1810(t3)
    li      t0, 0x002600DF
    sw      t0, 0x1810(t3)
    ; poligono 20: (214,56) (223,59) (219,63) cor=(26,19,17)
    li      t0, 0x2011131A
    sw      t0, 0x1810(t3)
    li      t0, 0x003800D6
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00DF
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00DB
    sw      t0, 0x1810(t3)
    ; poligono 21: (235,98) (216,81) (238,85) cor=(45,37,33)
    li      t0, 0x2021252D
    sw      t0, 0x1810(t3)
    li      t0, 0x006200EB
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D8
    sw      t0, 0x1810(t3)
    li      t0, 0x005500EE
    sw      t0, 0x1810(t3)
    ; poligono 22: (216,81) (235,98) (233,111) cor=(62,47,43)
    li      t0, 0x202B2F3E
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D8
    sw      t0, 0x1810(t3)
    li      t0, 0x006200EB
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00E9
    sw      t0, 0x1810(t3)
    ; poligono 23: (230,126) (210,83) (213,82) cor=(59,43,35)
    li      t0, 0x20232B3B
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00E6
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D5
    sw      t0, 0x1810(t3)
    ; poligono 24: (210,83) (212,80) (213,82) cor=(15,8,0)
    li      t0, 0x2000080F
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D4
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D5
    sw      t0, 0x1810(t3)
    ; poligono 25: (224,142) (210,83) (230,126) cor=(63,43,36)
    li      t0, 0x20242B3F
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00E0
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    li      t0, 0x007E00E6
    sw      t0, 0x1810(t3)
    ; poligono 26: (210,83) (224,142) (207,83) cor=(61,45,37)
    li      t0, 0x20252D3D
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00E0
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CF
    sw      t0, 0x1810(t3)
    ; poligono 27: (181,138) (177,132) (187,134) cor=(44,22,17)
    li      t0, 0x2011162C
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B5
    sw      t0, 0x1810(t3)
    li      t0, 0x008400B1
    sw      t0, 0x1810(t3)
    li      t0, 0x008600BB
    sw      t0, 0x1810(t3)
    ; poligono 28: (165,173) (152,192) (143,185) cor=(43,28,26)
    li      t0, 0x201A1C2B
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00C00098
    sw      t0, 0x1810(t3)
    li      t0, 0x00B9008F
    sw      t0, 0x1810(t3)
    ; poligono 29: (152,192) (165,173) (164,195) cor=(35,18,17)
    li      t0, 0x20111223
    sw      t0, 0x1810(t3)
    li      t0, 0x00C00098
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300A4
    sw      t0, 0x1810(t3)
    ; poligono 30: (153,77) (157,131) (113,118) cor=(49,27,23)
    li      t0, 0x20171B31
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0099
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009D
    sw      t0, 0x1810(t3)
    li      t0, 0x00760071
    sw      t0, 0x1810(t3)
    ; poligono 31: (177,132) (153,77) (189,80) cor=(64,42,38)
    li      t0, 0x20262A40
    sw      t0, 0x1810(t3)
    li      t0, 0x008400B1
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0099
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BD
    sw      t0, 0x1810(t3)
    ; poligono 32: (157,131) (153,77) (177,132) cor=(64,36,34)
    li      t0, 0x20222440
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009D
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0099
    sw      t0, 0x1810(t3)
    li      t0, 0x008400B1
    sw      t0, 0x1810(t3)
    ; poligono 33: (155,26) (143,52) (140,28) cor=(42,27,25)
    li      t0, 0x20191B2A
    sw      t0, 0x1810(t3)
    li      t0, 0x001A009B
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008F
    sw      t0, 0x1810(t3)
    li      t0, 0x001C008C
    sw      t0, 0x1810(t3)
    ; poligono 34: (143,52) (126,33) (140,28) cor=(52,44,42)
    li      t0, 0x202A2C34
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008F
    sw      t0, 0x1810(t3)
    li      t0, 0x0021007E
    sw      t0, 0x1810(t3)
    li      t0, 0x001C008C
    sw      t0, 0x1810(t3)
    ; poligono 35: (126,33) (143,52) (118,42) cor=(62,51,48)
    li      t0, 0x2030333E
    sw      t0, 0x1810(t3)
    li      t0, 0x0021007E
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008F
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0076
    sw      t0, 0x1810(t3)
    ; poligono 36: (143,52) (132,51) (118,42) cor=(51,44,42)
    li      t0, 0x202A2C33
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00330084
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0076
    sw      t0, 0x1810(t3)
    ; poligono 37: (187,56) (157,54) (174,26) cor=(55,39,33)
    li      t0, 0x20212737
    sw      t0, 0x1810(t3)
    li      t0, 0x003800BB
    sw      t0, 0x1810(t3)
    li      t0, 0x0036009D
    sw      t0, 0x1810(t3)
    li      t0, 0x001A00AE
    sw      t0, 0x1810(t3)
    ; poligono 38: (158,63) (157,54) (187,56) cor=(48,32,26)
    li      t0, 0x201A2030
    sw      t0, 0x1810(t3)
    li      t0, 0x003F009E
    sw      t0, 0x1810(t3)
    li      t0, 0x0036009D
    sw      t0, 0x1810(t3)
    li      t0, 0x003800BB
    sw      t0, 0x1810(t3)
    ; poligono 39: (174,26) (157,54) (155,26) cor=(48,32,26)
    li      t0, 0x201A2030
    sw      t0, 0x1810(t3)
    li      t0, 0x001A00AE
    sw      t0, 0x1810(t3)
    li      t0, 0x0036009D
    sw      t0, 0x1810(t3)
    li      t0, 0x001A009B
    sw      t0, 0x1810(t3)
    ; poligono 40: (157,54) (143,52) (155,26) cor=(56,42,35)
    li      t0, 0x20232A38
    sw      t0, 0x1810(t3)
    li      t0, 0x0036009D
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008F
    sw      t0, 0x1810(t3)
    li      t0, 0x001A009B
    sw      t0, 0x1810(t3)
    ; poligono 41: (127,75) (129,77) (111,90) cor=(56,40,39)
    li      t0, 0x20272838
    sw      t0, 0x1810(t3)
    li      t0, 0x004B007F
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0081
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    ; poligono 42: (129,77) (132,78) (111,90) cor=(52,36,35)
    li      t0, 0x20232434
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0081
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0084
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    ; poligono 43: (123,54) (110,63) (118,59) cor=(45,38,36)
    li      t0, 0x2024262D
    sw      t0, 0x1810(t3)
    li      t0, 0x0036007B
    sw      t0, 0x1810(t3)
    li      t0, 0x003F006E
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0076
    sw      t0, 0x1810(t3)
    ; poligono 44: (110,63) (121,62) (118,59) cor=(56,49,47)
    li      t0, 0x202F3138
    sw      t0, 0x1810(t3)
    li      t0, 0x003F006E
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0079
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0076
    sw      t0, 0x1810(t3)
    ; poligono 45: (216,81) (225,68) (238,85) cor=(51,41,35)
    li      t0, 0x20232933
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D8
    sw      t0, 0x1810(t3)
    li      t0, 0x004400E1
    sw      t0, 0x1810(t3)
    li      t0, 0x005500EE
    sw      t0, 0x1810(t3)
    ; poligono 46: (225,68) (228,65) (238,85) cor=(24,17,15)
    li      t0, 0x200F1118
    sw      t0, 0x1810(t3)
    li      t0, 0x004400E1
    sw      t0, 0x1810(t3)
    li      t0, 0x004100E4
    sw      t0, 0x1810(t3)
    li      t0, 0x005500EE
    sw      t0, 0x1810(t3)
    ; poligono 47: (225,68) (216,81) (219,63) cor=(47,33,26)
    li      t0, 0x201A212F
    sw      t0, 0x1810(t3)
    li      t0, 0x004400E1
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D8
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00DB
    sw      t0, 0x1810(t3)
    ; poligono 48: (223,59) (225,68) (219,63) cor=(27,20,18)
    li      t0, 0x2012141B
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00DF
    sw      t0, 0x1810(t3)
    li      t0, 0x004400E1
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00DB
    sw      t0, 0x1810(t3)
    ; poligono 49: (228,65) (225,68) (223,59) cor=(31,27,23)
    li      t0, 0x20171B1F
    sw      t0, 0x1810(t3)
    li      t0, 0x004100E4
    sw      t0, 0x1810(t3)
    li      t0, 0x004400E1
    sw      t0, 0x1810(t3)
    li      t0, 0x003B00DF
    sw      t0, 0x1810(t3)
    ; poligono 50: (214,56) (201,55) (209,32) cor=(58,43,38)
    li      t0, 0x20262B3A
    sw      t0, 0x1810(t3)
    li      t0, 0x003800D6
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C9
    sw      t0, 0x1810(t3)
    li      t0, 0x002000D1
    sw      t0, 0x1810(t3)
    ; poligono 51: (201,55) (193,28) (209,32) cor=(59,45,38)
    li      t0, 0x20262D3B
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C9
    sw      t0, 0x1810(t3)
    li      t0, 0x001C00C1
    sw      t0, 0x1810(t3)
    li      t0, 0x002000D1
    sw      t0, 0x1810(t3)
    ; poligono 52: (193,28) (201,55) (187,56) cor=(57,41,37)
    li      t0, 0x20252939
    sw      t0, 0x1810(t3)
    li      t0, 0x001C00C1
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C9
    sw      t0, 0x1810(t3)
    li      t0, 0x003800BB
    sw      t0, 0x1810(t3)
    ; poligono 53: (201,55) (200,60) (187,56) cor=(22,16,18)
    li      t0, 0x20121016
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C9
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x003800BB
    sw      t0, 0x1810(t3)
    ; poligono 54: (211,61) (214,56) (219,63) cor=(20,13,11)
    li      t0, 0x200B0D14
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D3
    sw      t0, 0x1810(t3)
    li      t0, 0x003800D6
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00DB
    sw      t0, 0x1810(t3)
    ; poligono 55: (200,60) (211,61) (203,78) cor=(40,27,22)
    li      t0, 0x20161B28
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D3
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CB
    sw      t0, 0x1810(t3)
    ; poligono 56: (201,55) (211,61) (200,60) cor=(16,9,7)
    li      t0, 0x20070910
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C9
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D3
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C8
    sw      t0, 0x1810(t3)
    ; poligono 57: (211,61) (201,55) (214,56) cor=(15,8,6)
    li      t0, 0x2006080F
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D3
    sw      t0, 0x1810(t3)
    li      t0, 0x003700C9
    sw      t0, 0x1810(t3)
    li      t0, 0x003800D6
    sw      t0, 0x1810(t3)
    ; poligono 58: (214,81) (216,81) (213,82) cor=(19,12,3)
    li      t0, 0x20030C13
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D6
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D8
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D5
    sw      t0, 0x1810(t3)
    ; poligono 59: (212,80) (214,81) (213,82) cor=(16,9,0)
    li      t0, 0x20000910
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D4
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D6
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D5
    sw      t0, 0x1810(t3)
    ; poligono 60: (216,81) (214,81) (219,63) cor=(44,29,23)
    li      t0, 0x20171D2C
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D8
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D6
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00DB
    sw      t0, 0x1810(t3)
    ; poligono 61: (214,81) (212,80) (219,63) cor=(43,28,22)
    li      t0, 0x20161C2B
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D6
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D4
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00DB
    sw      t0, 0x1810(t3)
    ; poligono 62: (192,81) (194,78) (197,82) cor=(12,4,0)
    li      t0, 0x2000040C
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C0
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C5
    sw      t0, 0x1810(t3)
    ; poligono 63: (192,81) (187,134) (189,80) cor=(47,35,28)
    li      t0, 0x201C232F
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C0
    sw      t0, 0x1810(t3)
    li      t0, 0x008600BB
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BD
    sw      t0, 0x1810(t3)
    ; poligono 64: (192,81) (197,82) (187,134) cor=(46,33,26)
    li      t0, 0x201A212E
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C0
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C5
    sw      t0, 0x1810(t3)
    li      t0, 0x008600BB
    sw      t0, 0x1810(t3)
    ; poligono 65: (194,78) (199,77) (197,82) cor=(16,7,2)
    li      t0, 0x20020710
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C7
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C5
    sw      t0, 0x1810(t3)
    ; poligono 66: (199,77) (200,60) (203,78) cor=(37,23,16)
    li      t0, 0x20101725
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C7
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CB
    sw      t0, 0x1810(t3)
    ; poligono 67: (199,77) (194,78) (200,60) cor=(36,22,15)
    li      t0, 0x200F1624
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C7
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C8
    sw      t0, 0x1810(t3)
    ; poligono 68: (200,60) (185,64) (187,56) cor=(30,21,22)
    li      t0, 0x2016151E
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C8
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B9
    sw      t0, 0x1810(t3)
    li      t0, 0x003800BB
    sw      t0, 0x1810(t3)
    ; poligono 69: (194,78) (185,64) (200,60) cor=(36,20,19)
    li      t0, 0x20131424
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B9
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00C8
    sw      t0, 0x1810(t3)
    ; poligono 70: (153,77) (185,64) (189,80) cor=(43,29,22)
    li      t0, 0x20161D2B
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0099
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B9
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BD
    sw      t0, 0x1810(t3)
    ; poligono 71: (185,64) (158,63) (187,56) cor=(47,31,25)
    li      t0, 0x20191F2F
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B9
    sw      t0, 0x1810(t3)
    li      t0, 0x003F009E
    sw      t0, 0x1810(t3)
    li      t0, 0x003800BB
    sw      t0, 0x1810(t3)
    ; poligono 72: (185,64) (153,77) (158,63) cor=(45,29,23)
    li      t0, 0x20171D2D
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B9
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0099
    sw      t0, 0x1810(t3)
    li      t0, 0x003F009E
    sw      t0, 0x1810(t3)
    ; poligono 73: (210,83) (208,79) (212,80) cor=(20,12,8)
    li      t0, 0x20080C14
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D4
    sw      t0, 0x1810(t3)
    ; poligono 74: (211,61) (208,79) (203,78) cor=(37,23,16)
    li      t0, 0x20101725
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D3
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CB
    sw      t0, 0x1810(t3)
    ; poligono 75: (208,79) (207,83) (203,78) cor=(19,11,8)
    li      t0, 0x20080B13
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CF
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CB
    sw      t0, 0x1810(t3)
    ; poligono 76: (208,79) (210,83) (207,83) cor=(14,9,6)
    li      t0, 0x2006090E
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CF
    sw      t0, 0x1810(t3)
    ; poligono 77: (212,80) (208,79) (219,63) cor=(40,26,19)
    li      t0, 0x20131A28
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D4
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00DB
    sw      t0, 0x1810(t3)
    ; poligono 78: (208,79) (211,61) (219,63) cor=(40,28,21)
    li      t0, 0x20151C28
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00D0
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D3
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00DB
    sw      t0, 0x1810(t3)
    ; poligono 79: (196,139) (201,83) (207,83) cor=(53,33,26)
    li      t0, 0x201A2135
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C9
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CF
    sw      t0, 0x1810(t3)
    ; poligono 80: (199,77) (201,83) (197,82) cor=(12,7,4)
    li      t0, 0x2004070C
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C7
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C9
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C5
    sw      t0, 0x1810(t3)
    ; poligono 81: (207,83) (201,83) (203,78) cor=(12,7,4)
    li      t0, 0x2004070C
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CF
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C9
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CB
    sw      t0, 0x1810(t3)
    ; poligono 82: (201,83) (199,77) (203,78) cor=(17,8,3)
    li      t0, 0x20030811
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C9
    sw      t0, 0x1810(t3)
    li      t0, 0x004D00C7
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CB
    sw      t0, 0x1810(t3)
    ; poligono 83: (203,175) (196,183) (195,151) cor=(50,34,26)
    li      t0, 0x201A2232
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00CB
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700C4
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C3
    sw      t0, 0x1810(t3)
    ; poligono 84: (198,144) (203,175) (195,151) cor=(50,30,23)
    li      t0, 0x20171E32
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C6
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00CB
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C3
    sw      t0, 0x1810(t3)
    ; poligono 85: (203,175) (198,144) (211,165) cor=(57,40,37)
    li      t0, 0x20252839
    sw      t0, 0x1810(t3)
    li      t0, 0x00AF00CB
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C6
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500D3
    sw      t0, 0x1810(t3)
    ; poligono 86: (211,165) (198,144) (217,155) cor=(59,39,32)
    li      t0, 0x2020273B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A500D3
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C6
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00D9
    sw      t0, 0x1810(t3)
    ; poligono 87: (198,144) (224,142) (217,155) cor=(61,40,34)
    li      t0, 0x2022283D
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C6
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00E0
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00D9
    sw      t0, 0x1810(t3)
    ; poligono 88: (224,142) (198,144) (207,83) cor=(61,39,33)
    li      t0, 0x2021273D
    sw      t0, 0x1810(t3)
    li      t0, 0x008E00E0
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C6
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CF
    sw      t0, 0x1810(t3)
    ; poligono 89: (198,144) (196,139) (207,83) cor=(44,22,16)
    li      t0, 0x2010162C
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C6
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CF
    sw      t0, 0x1810(t3)
    ; poligono 90: (185,155) (191,159) (184,167) cor=(43,22,18)
    li      t0, 0x2012162B
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00B9
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700B8
    sw      t0, 0x1810(t3)
    ; poligono 91: (196,183) (191,159) (195,151) cor=(51,31,24)
    li      t0, 0x20181F33
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700C4
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C3
    sw      t0, 0x1810(t3)
    ; poligono 92: (186,139) (181,138) (187,134) cor=(44,25,20)
    li      t0, 0x2014192C
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00BA
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B5
    sw      t0, 0x1810(t3)
    li      t0, 0x008600BB
    sw      t0, 0x1810(t3)
    ; poligono 93: (191,159) (189,151) (195,151) cor=(37,21,14)
    li      t0, 0x200E1525
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x009700BD
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C3
    sw      t0, 0x1810(t3)
    ; poligono 94: (189,151) (191,159) (185,155) cor=(26,9,6)
    li      t0, 0x2006091A
    sw      t0, 0x1810(t3)
    li      t0, 0x009700BD
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00B9
    sw      t0, 0x1810(t3)
    ; poligono 95: (186,139) (189,151) (185,155) cor=(8,3,0)
    li      t0, 0x20000308
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00BA
    sw      t0, 0x1810(t3)
    li      t0, 0x009700BD
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00B9
    sw      t0, 0x1810(t3)
    ; poligono 96: (187,189) (177,194) (184,167) cor=(51,35,28)
    li      t0, 0x201C2333
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00BB
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200B1
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700B8
    sw      t0, 0x1810(t3)
    ; poligono 97: (187,189) (191,159) (196,183) cor=(52,36,28)
    li      t0, 0x201C2434
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00BB
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x00B700C4
    sw      t0, 0x1810(t3)
    ; poligono 98: (191,159) (187,189) (184,167) cor=(57,37,30)
    li      t0, 0x201E2539
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00BF
    sw      t0, 0x1810(t3)
    li      t0, 0x00BD00BB
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700B8
    sw      t0, 0x1810(t3)
    ; poligono 99: (122,148) (139,140) (126,158) cor=(64,44,36)
    li      t0, 0x20242C40
    sw      t0, 0x1810(t3)
    li      t0, 0x0094007A
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008B
    sw      t0, 0x1810(t3)
    li      t0, 0x009E007E
    sw      t0, 0x1810(t3)
    ; poligono 100: (132,78) (134,74) (135,78) cor=(20,15,12)
    li      t0, 0x200C0F14
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0084
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0086
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0087
    sw      t0, 0x1810(t3)
    ; poligono 101: (134,74) (139,74) (135,78) cor=(27,21,16)
    li      t0, 0x2010151B
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0086
    sw      t0, 0x1810(t3)
    li      t0, 0x004A008B
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0087
    sw      t0, 0x1810(t3)
    ; poligono 102: (111,103) (145,79) (113,118) cor=(75,54,50)
    li      t0, 0x2032364B
    sw      t0, 0x1810(t3)
    li      t0, 0x0067006F
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0091
    sw      t0, 0x1810(t3)
    li      t0, 0x00760071
    sw      t0, 0x1810(t3)
    ; poligono 103: (192,81) (190,79) (194,78) cor=(12,3,0)
    li      t0, 0x2000030C
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C0
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C2
    sw      t0, 0x1810(t3)
    ; poligono 104: (185,64) (190,79) (189,80) cor=(28,14,7)
    li      t0, 0x20070E1C
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B9
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BD
    sw      t0, 0x1810(t3)
    ; poligono 105: (190,79) (185,64) (194,78) cor=(28,14,7)
    li      t0, 0x20070E1C
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x004000B9
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C2
    sw      t0, 0x1810(t3)
    ; poligono 106: (189,151) (193,144) (195,151) cor=(31,13,8)
    li      t0, 0x20080D1F
    sw      t0, 0x1810(t3)
    li      t0, 0x009700BD
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C1
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C3
    sw      t0, 0x1810(t3)
    ; poligono 107: (193,144) (198,144) (195,151) cor=(41,22,16)
    li      t0, 0x20101629
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C1
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C6
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C3
    sw      t0, 0x1810(t3)
    ; poligono 108: (198,144) (193,144) (196,139) cor=(43,26,18)
    li      t0, 0x20121A2B
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C6
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C1
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00C4
    sw      t0, 0x1810(t3)
    ; poligono 109: (197,82) (192,137) (187,134) cor=(44,22,16)
    li      t0, 0x2010162C
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C5
    sw      t0, 0x1810(t3)
    li      t0, 0x008900C0
    sw      t0, 0x1810(t3)
    li      t0, 0x008600BB
    sw      t0, 0x1810(t3)
    ; poligono 110: (192,137) (186,139) (187,134) cor=(33,15,10)
    li      t0, 0x200A0F21
    sw      t0, 0x1810(t3)
    li      t0, 0x008900C0
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00BA
    sw      t0, 0x1810(t3)
    li      t0, 0x008600BB
    sw      t0, 0x1810(t3)
    ; poligono 111: (192,137) (189,151) (186,139) cor=(9,0,0)
    li      t0, 0x20000009
    sw      t0, 0x1810(t3)
    li      t0, 0x008900C0
    sw      t0, 0x1810(t3)
    li      t0, 0x009700BD
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00BA
    sw      t0, 0x1810(t3)
    ; poligono 112: (193,144) (192,137) (196,139) cor=(38,22,16)
    li      t0, 0x20101626
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C1
    sw      t0, 0x1810(t3)
    li      t0, 0x008900C0
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00C4
    sw      t0, 0x1810(t3)
    ; poligono 113: (201,83) (192,137) (197,82) cor=(52,33,27)
    li      t0, 0x201B2134
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C9
    sw      t0, 0x1810(t3)
    li      t0, 0x008900C0
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C5
    sw      t0, 0x1810(t3)
    ; poligono 114: (192,137) (201,83) (196,139) cor=(44,22,16)
    li      t0, 0x2010162C
    sw      t0, 0x1810(t3)
    li      t0, 0x008900C0
    sw      t0, 0x1810(t3)
    li      t0, 0x005300C9
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00C4
    sw      t0, 0x1810(t3)
    ; poligono 115: (143,156) (132,169) (126,158) cor=(53,39,32)
    li      t0, 0x20202735
    sw      t0, 0x1810(t3)
    li      t0, 0x009C008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90084
    sw      t0, 0x1810(t3)
    li      t0, 0x009E007E
    sw      t0, 0x1810(t3)
    ; poligono 116: (143,156) (148,164) (132,169) cor=(58,41,40)
    li      t0, 0x2028293A
    sw      t0, 0x1810(t3)
    li      t0, 0x009C008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40094
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90084
    sw      t0, 0x1810(t3)
    ; poligono 117: (167,132) (157,131) (177,132) cor=(37,16,14)
    li      t0, 0x200E1025
    sw      t0, 0x1810(t3)
    li      t0, 0x008400A7
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009D
    sw      t0, 0x1810(t3)
    li      t0, 0x008400B1
    sw      t0, 0x1810(t3)
    ; poligono 118: (181,138) (175,138) (177,132) cor=(54,35,28)
    li      t0, 0x201C2336
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B5
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AF
    sw      t0, 0x1810(t3)
    li      t0, 0x008400B1
    sw      t0, 0x1810(t3)
    ; poligono 119: (141,136) (139,140) (122,148) cor=(43,27,23)
    li      t0, 0x20171B2B
    sw      t0, 0x1810(t3)
    li      t0, 0x0088008D
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008B
    sw      t0, 0x1810(t3)
    li      t0, 0x0094007A
    sw      t0, 0x1810(t3)
    ; poligono 120: (129,75) (129,77) (127,75) cor=(25,20,16)
    li      t0, 0x20101419
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0081
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0081
    sw      t0, 0x1810(t3)
    li      t0, 0x004B007F
    sw      t0, 0x1810(t3)
    ; poligono 121: (134,74) (144,57) (139,74) cor=(38,27,24)
    li      t0, 0x20181B26
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0086
    sw      t0, 0x1810(t3)
    li      t0, 0x00390090
    sw      t0, 0x1810(t3)
    li      t0, 0x004A008B
    sw      t0, 0x1810(t3)
    ; poligono 122: (144,57) (157,54) (158,63) cor=(33,18,16)
    li      t0, 0x20101221
    sw      t0, 0x1810(t3)
    li      t0, 0x00390090
    sw      t0, 0x1810(t3)
    li      t0, 0x0036009D
    sw      t0, 0x1810(t3)
    li      t0, 0x003F009E
    sw      t0, 0x1810(t3)
    ; poligono 123: (157,54) (144,57) (143,52) cor=(30,20,18)
    li      t0, 0x2012141E
    sw      t0, 0x1810(t3)
    li      t0, 0x0036009D
    sw      t0, 0x1810(t3)
    li      t0, 0x00390090
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008F
    sw      t0, 0x1810(t3)
    ; poligono 124: (139,74) (140,79) (135,78) cor=(18,13,10)
    li      t0, 0x200A0D12
    sw      t0, 0x1810(t3)
    li      t0, 0x004A008B
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008C
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0087
    sw      t0, 0x1810(t3)
    ; poligono 125: (140,79) (111,103) (135,78) cor=(51,36,34)
    li      t0, 0x20222433
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008C
    sw      t0, 0x1810(t3)
    li      t0, 0x0067006F
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0087
    sw      t0, 0x1810(t3)
    ; poligono 126: (140,79) (145,79) (111,103) cor=(47,32,30)
    li      t0, 0x201E202F
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008C
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0091
    sw      t0, 0x1810(t3)
    li      t0, 0x0067006F
    sw      t0, 0x1810(t3)
    ; poligono 127: (153,77) (152,76) (158,63) cor=(31,18,12)
    li      t0, 0x200C121F
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0099
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0098
    sw      t0, 0x1810(t3)
    li      t0, 0x003F009E
    sw      t0, 0x1810(t3)
    ; poligono 128: (152,76) (148,75) (158,63) cor=(28,17,14)
    li      t0, 0x200E111C
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0098
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0094
    sw      t0, 0x1810(t3)
    li      t0, 0x003F009E
    sw      t0, 0x1810(t3)
    ; poligono 129: (148,75) (144,74) (158,63) cor=(28,17,14)
    li      t0, 0x200E111C
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0094
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0090
    sw      t0, 0x1810(t3)
    li      t0, 0x003F009E
    sw      t0, 0x1810(t3)
    ; poligono 130: (144,74) (144,57) (158,63) cor=(35,24,21)
    li      t0, 0x20151823
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0090
    sw      t0, 0x1810(t3)
    li      t0, 0x00390090
    sw      t0, 0x1810(t3)
    li      t0, 0x003F009E
    sw      t0, 0x1810(t3)
    ; poligono 131: (144,57) (144,74) (139,74) cor=(38,27,24)
    li      t0, 0x20181B26
    sw      t0, 0x1810(t3)
    li      t0, 0x00390090
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0090
    sw      t0, 0x1810(t3)
    li      t0, 0x004A008B
    sw      t0, 0x1810(t3)
    ; poligono 132: (144,74) (148,75) (145,79) cor=(25,14,11)
    li      t0, 0x200B0E19
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0090
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0094
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0091
    sw      t0, 0x1810(t3)
    ; poligono 133: (144,74) (140,79) (139,74) cor=(25,14,11)
    li      t0, 0x200B0E19
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0090
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008C
    sw      t0, 0x1810(t3)
    li      t0, 0x004A008B
    sw      t0, 0x1810(t3)
    ; poligono 134: (140,79) (144,74) (145,79) cor=(23,12,9)
    li      t0, 0x20090C17
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008C
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0090
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0091
    sw      t0, 0x1810(t3)
    ; poligono 135: (190,80) (192,81) (189,80) cor=(17,9,5)
    li      t0, 0x20050911
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BE
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C0
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BD
    sw      t0, 0x1810(t3)
    ; poligono 136: (190,79) (190,80) (189,80) cor=(16,7,3)
    li      t0, 0x20030710
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BE
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BD
    sw      t0, 0x1810(t3)
    ; poligono 137: (190,80) (190,79) (192,81) cor=(17,9,5)
    li      t0, 0x20050911
    sw      t0, 0x1810(t3)
    li      t0, 0x005000BE
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C0
    sw      t0, 0x1810(t3)
    ; poligono 138: (190,140) (193,144) (189,151) cor=(14,2,0)
    li      t0, 0x2000020E
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C1
    sw      t0, 0x1810(t3)
    li      t0, 0x009700BD
    sw      t0, 0x1810(t3)
    ; poligono 139: (192,137) (190,140) (189,151) cor=(18,6,1)
    li      t0, 0x20010612
    sw      t0, 0x1810(t3)
    li      t0, 0x008900C0
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x009700BD
    sw      t0, 0x1810(t3)
    ; poligono 140: (190,140) (192,137) (193,144) cor=(28,15,9)
    li      t0, 0x20090F1C
    sw      t0, 0x1810(t3)
    li      t0, 0x008C00BE
    sw      t0, 0x1810(t3)
    li      t0, 0x008900C0
    sw      t0, 0x1810(t3)
    li      t0, 0x009000C1
    sw      t0, 0x1810(t3)
    ; poligono 141: (139,140) (141,148) (126,158) cor=(45,31,29)
    li      t0, 0x201D1F2D
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008B
    sw      t0, 0x1810(t3)
    li      t0, 0x0094008D
    sw      t0, 0x1810(t3)
    li      t0, 0x009E007E
    sw      t0, 0x1810(t3)
    ; poligono 142: (141,148) (143,156) (126,158) cor=(50,35,34)
    li      t0, 0x20222332
    sw      t0, 0x1810(t3)
    li      t0, 0x0094008D
    sw      t0, 0x1810(t3)
    li      t0, 0x009C008F
    sw      t0, 0x1810(t3)
    li      t0, 0x009E007E
    sw      t0, 0x1810(t3)
    ; poligono 143: (144,140) (141,148) (139,140) cor=(22,15,13)
    li      t0, 0x200D0F16
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0090
    sw      t0, 0x1810(t3)
    li      t0, 0x0094008D
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008B
    sw      t0, 0x1810(t3)
    ; poligono 144: (155,170) (165,162) (165,173) cor=(44,19,16)
    li      t0, 0x2010132C
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A5
    sw      t0, 0x1810(t3)
    ; poligono 145: (137,177) (155,170) (143,185) cor=(53,37,31)
    li      t0, 0x201F2535
    sw      t0, 0x1810(t3)
    li      t0, 0x00B10089
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00B9008F
    sw      t0, 0x1810(t3)
    ; poligono 146: (155,170) (165,173) (143,185) cor=(45,26,21)
    li      t0, 0x20151A2D
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00B9008F
    sw      t0, 0x1810(t3)
    ; poligono 147: (132,169) (155,170) (137,177) cor=(52,40,33)
    li      t0, 0x20212834
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90084
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00B10089
    sw      t0, 0x1810(t3)
    ; poligono 148: (148,164) (155,170) (132,169) cor=(55,40,35)
    li      t0, 0x20232837
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40094
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A90084
    sw      t0, 0x1810(t3)
    ; poligono 149: (165,162) (174,162) (165,173) cor=(38,18,17)
    li      t0, 0x20111226
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A5
    sw      t0, 0x1810(t3)
    ; poligono 150: (174,162) (175,138) (181,138) cor=(12,7,6)
    li      t0, 0x2006070C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200AE
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AF
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B5
    sw      t0, 0x1810(t3)
    ; poligono 151: (129,75) (131,75) (129,77) cor=(24,19,15)
    li      t0, 0x200F1318
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0081
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0083
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0081
    sw      t0, 0x1810(t3)
    ; poligono 152: (129,77) (131,75) (132,78) cor=(23,18,15)
    li      t0, 0x200F1217
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0081
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0083
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0084
    sw      t0, 0x1810(t3)
    ; poligono 153: (131,75) (134,74) (132,78) cor=(25,20,16)
    li      t0, 0x20101419
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0083
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0086
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0084
    sw      t0, 0x1810(t3)
    ; poligono 154: (131,75) (110,77) (134,74) cor=(36,28,24)
    li      t0, 0x20181C24
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0083
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006E
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0086
    sw      t0, 0x1810(t3)
    ; poligono 155: (110,77) (127,75) (111,90) cor=(76,60,59)
    li      t0, 0x203B3C4C
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006E
    sw      t0, 0x1810(t3)
    li      t0, 0x004B007F
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    ; poligono 156: (121,62) (110,77) (111,90) cor=(66,60,55)
    li      t0, 0x20373C42
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0079
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006E
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    ; poligono 157: (110,77) (129,75) (127,75) cor=(39,33,28)
    li      t0, 0x201C2127
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006E
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0081
    sw      t0, 0x1810(t3)
    li      t0, 0x004B007F
    sw      t0, 0x1810(t3)
    ; poligono 158: (110,77) (131,75) (129,75) cor=(35,29,24)
    li      t0, 0x20181D23
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006E
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0083
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0081
    sw      t0, 0x1810(t3)
    ; poligono 159: (152,77) (152,76) (153,77) cor=(24,13,10)
    li      t0, 0x200A0D18
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0098
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0098
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0099
    sw      t0, 0x1810(t3)
    ; poligono 160: (148,75) (149,78) (145,79) cor=(23,12,9)
    li      t0, 0x20090C17
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0094
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0095
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0091
    sw      t0, 0x1810(t3)
    ; poligono 161: (152,76) (149,78) (148,75) cor=(21,10,7)
    li      t0, 0x20070A15
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0098
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0095
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0094
    sw      t0, 0x1810(t3)
    ; poligono 162: (152,77) (149,78) (152,76) cor=(23,12,9)
    li      t0, 0x20090C17
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0098
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0095
    sw      t0, 0x1810(t3)
    li      t0, 0x004C0098
    sw      t0, 0x1810(t3)
    ; poligono 163: (145,79) (149,78) (113,118) cor=(51,35,29)
    li      t0, 0x201D2333
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0091
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0095
    sw      t0, 0x1810(t3)
    li      t0, 0x00760071
    sw      t0, 0x1810(t3)
    ; poligono 164: (149,78) (153,77) (113,118) cor=(47,31,25)
    li      t0, 0x20191F2F
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0095
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0099
    sw      t0, 0x1810(t3)
    li      t0, 0x00760071
    sw      t0, 0x1810(t3)
    ; poligono 165: (149,78) (152,77) (153,77) cor=(24,13,10)
    li      t0, 0x200A0D18
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0095
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0098
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0099
    sw      t0, 0x1810(t3)
    ; poligono 166: (150,136) (147,137) (157,131) cor=(44,31,25)
    li      t0, 0x20191F2C
    sw      t0, 0x1810(t3)
    li      t0, 0x00880096
    sw      t0, 0x1810(t3)
    li      t0, 0x00890093
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009D
    sw      t0, 0x1810(t3)
    ; poligono 167: (157,131) (149,131) (117,134) cor=(45,29,22)
    li      t0, 0x20161D2D
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009D
    sw      t0, 0x1810(t3)
    li      t0, 0x00830095
    sw      t0, 0x1810(t3)
    li      t0, 0x00860075
    sw      t0, 0x1810(t3)
    ; poligono 168: (147,137) (149,131) (157,131) cor=(37,21,14)
    li      t0, 0x200E1525
    sw      t0, 0x1810(t3)
    li      t0, 0x00890093
    sw      t0, 0x1810(t3)
    li      t0, 0x00830095
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009D
    sw      t0, 0x1810(t3)
    ; poligono 169: (149,131) (147,137) (144,140) cor=(12,2,0)
    li      t0, 0x2000020C
    sw      t0, 0x1810(t3)
    li      t0, 0x00830095
    sw      t0, 0x1810(t3)
    li      t0, 0x00890093
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0090
    sw      t0, 0x1810(t3)
    ; poligono 170: (153,157) (143,156) (149,153) cor=(27,12,10)
    li      t0, 0x200A0C1B
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0099
    sw      t0, 0x1810(t3)
    li      t0, 0x009C008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00990095
    sw      t0, 0x1810(t3)
    ; poligono 171: (153,157) (148,164) (143,156) cor=(35,20,18)
    li      t0, 0x20121423
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0099
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40094
    sw      t0, 0x1810(t3)
    li      t0, 0x009C008F
    sw      t0, 0x1810(t3)
    ; poligono 172: (150,136) (153,157) (149,153) cor=(18,10,8)
    li      t0, 0x20080A12
    sw      t0, 0x1810(t3)
    li      t0, 0x00880096
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0099
    sw      t0, 0x1810(t3)
    li      t0, 0x00990095
    sw      t0, 0x1810(t3)
    ; poligono 173: (158,161) (155,170) (148,164) cor=(35,18,17)
    li      t0, 0x20111223
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40094
    sw      t0, 0x1810(t3)
    ; poligono 174: (153,157) (158,161) (148,164) cor=(31,14,13)
    li      t0, 0x200D0E1F
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0099
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40094
    sw      t0, 0x1810(t3)
    ; poligono 175: (155,170) (158,161) (165,162) cor=(33,15,14)
    li      t0, 0x200E0F21
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200A5
    sw      t0, 0x1810(t3)
    ; poligono 176: (158,161) (160,137) (165,162) cor=(27,13,11)
    li      t0, 0x200B0D1B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009E
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A0
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200A5
    sw      t0, 0x1810(t3)
    ; poligono 177: (160,137) (167,137) (165,162) cor=(14,6,4)
    li      t0, 0x2004060E
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A0
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A7
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200A5
    sw      t0, 0x1810(t3)
    ; poligono 178: (167,137) (160,137) (167,132) cor=(65,45,44)
    li      t0, 0x202C2D41
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A7
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A0
    sw      t0, 0x1810(t3)
    li      t0, 0x008400A7
    sw      t0, 0x1810(t3)
    ; poligono 179: (167,137) (167,132) (177,132) cor=(53,31,25)
    li      t0, 0x20191F35
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A7
    sw      t0, 0x1810(t3)
    li      t0, 0x008400A7
    sw      t0, 0x1810(t3)
    li      t0, 0x008400B1
    sw      t0, 0x1810(t3)
    ; poligono 180: (175,138) (167,137) (177,132) cor=(64,45,38)
    li      t0, 0x20262D40
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AF
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A7
    sw      t0, 0x1810(t3)
    li      t0, 0x008400B1
    sw      t0, 0x1810(t3)
    ; poligono 181: (167,137) (174,162) (165,162) cor=(28,12,12)
    li      t0, 0x200C0C1C
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A7
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200A5
    sw      t0, 0x1810(t3)
    ; poligono 182: (174,162) (167,137) (175,138) cor=(16,11,10)
    li      t0, 0x200A0B10
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200AE
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A7
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00AF
    sw      t0, 0x1810(t3)
    ; poligono 183: (174,162) (176,172) (165,173) cor=(45,18,16)
    li      t0, 0x2010122D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200AE
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A5
    sw      t0, 0x1810(t3)
    ; poligono 184: (165,173) (176,172) (164,195) cor=(39,19,13)
    li      t0, 0x200D1327
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A5
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300A4
    sw      t0, 0x1810(t3)
    ; poligono 185: (176,172) (177,194) (164,195) cor=(40,24,18)
    li      t0, 0x20121828
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200B1
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300A4
    sw      t0, 0x1810(t3)
    ; poligono 186: (177,194) (176,172) (184,167) cor=(53,33,26)
    li      t0, 0x201A2135
    sw      t0, 0x1810(t3)
    li      t0, 0x00C200B1
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700B8
    sw      t0, 0x1810(t3)
    ; poligono 187: (180,159) (174,162) (181,138) cor=(27,16,15)
    li      t0, 0x200F101B
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B4
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200AE
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B5
    sw      t0, 0x1810(t3)
    ; poligono 188: (180,159) (185,155) (184,167) cor=(31,13,8)
    li      t0, 0x20080D1F
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B4
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00B9
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700B8
    sw      t0, 0x1810(t3)
    ; poligono 189: (176,172) (180,159) (184,167) cor=(37,18,13)
    li      t0, 0x200D1225
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B4
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700B8
    sw      t0, 0x1810(t3)
    ; poligono 190: (180,159) (176,172) (174,162) cor=(33,15,10)
    li      t0, 0x200A0F21
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B4
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00B0
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200AE
    sw      t0, 0x1810(t3)
    ; poligono 191: (180,159) (186,139) (185,155) cor=(13,10,8)
    li      t0, 0x20080A0D
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B4
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00BA
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00B9
    sw      t0, 0x1810(t3)
    ; poligono 192: (186,139) (180,159) (181,138) cor=(8,2,2)
    li      t0, 0x20020208
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00BA
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B4
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00B5
    sw      t0, 0x1810(t3)
    ; poligono 193: (110,63) (126,58) (121,62) cor=(58,50,48)
    li      t0, 0x2030323A
    sw      t0, 0x1810(t3)
    li      t0, 0x003F006E
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007E
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0079
    sw      t0, 0x1810(t3)
    ; poligono 194: (126,58) (123,54) (132,51) cor=(30,23,21)
    li      t0, 0x2015171E
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007E
    sw      t0, 0x1810(t3)
    li      t0, 0x0036007B
    sw      t0, 0x1810(t3)
    li      t0, 0x00330084
    sw      t0, 0x1810(t3)
    ; poligono 195: (126,58) (110,63) (123,54) cor=(49,42,40)
    li      t0, 0x20282A31
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007E
    sw      t0, 0x1810(t3)
    li      t0, 0x003F006E
    sw      t0, 0x1810(t3)
    li      t0, 0x0036007B
    sw      t0, 0x1810(t3)
    ; poligono 196: (133,56) (144,57) (134,74) cor=(41,30,27)
    li      t0, 0x201B1E29
    sw      t0, 0x1810(t3)
    li      t0, 0x00380085
    sw      t0, 0x1810(t3)
    li      t0, 0x00390090
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0086
    sw      t0, 0x1810(t3)
    ; poligono 197: (110,77) (133,56) (134,74) cor=(52,38,36)
    li      t0, 0x20242634
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006E
    sw      t0, 0x1810(t3)
    li      t0, 0x00380085
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0086
    sw      t0, 0x1810(t3)
    ; poligono 198: (133,56) (126,58) (132,51) cor=(29,22,20)
    li      t0, 0x2014161D
    sw      t0, 0x1810(t3)
    li      t0, 0x00380085
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007E
    sw      t0, 0x1810(t3)
    li      t0, 0x00330084
    sw      t0, 0x1810(t3)
    ; poligono 199: (133,56) (110,77) (121,62) cor=(62,51,50)
    li      t0, 0x2032333E
    sw      t0, 0x1810(t3)
    li      t0, 0x00380085
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006E
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0079
    sw      t0, 0x1810(t3)
    ; poligono 200: (126,58) (133,56) (121,62) cor=(46,39,37)
    li      t0, 0x2025272E
    sw      t0, 0x1810(t3)
    li      t0, 0x003A007E
    sw      t0, 0x1810(t3)
    li      t0, 0x00380085
    sw      t0, 0x1810(t3)
    li      t0, 0x003E0079
    sw      t0, 0x1810(t3)
    ; poligono 201: (143,52) (133,56) (132,51) cor=(27,20,18)
    li      t0, 0x2012141B
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00380085
    sw      t0, 0x1810(t3)
    li      t0, 0x00330084
    sw      t0, 0x1810(t3)
    ; poligono 202: (144,57) (133,56) (143,52) cor=(26,21,18)
    li      t0, 0x2012151A
    sw      t0, 0x1810(t3)
    li      t0, 0x00390090
    sw      t0, 0x1810(t3)
    li      t0, 0x00380085
    sw      t0, 0x1810(t3)
    li      t0, 0x0034008F
    sw      t0, 0x1810(t3)
    ; poligono 203: (147,148) (141,148) (144,140) cor=(12,5,3)
    li      t0, 0x2003050C
    sw      t0, 0x1810(t3)
    li      t0, 0x00940093
    sw      t0, 0x1810(t3)
    li      t0, 0x0094008D
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0090
    sw      t0, 0x1810(t3)
    ; poligono 204: (147,137) (147,148) (144,140) cor=(10,3,1)
    li      t0, 0x2001030A
    sw      t0, 0x1810(t3)
    li      t0, 0x00890093
    sw      t0, 0x1810(t3)
    li      t0, 0x00940093
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0090
    sw      t0, 0x1810(t3)
    ; poligono 205: (143,156) (147,148) (149,153) cor=(22,12,10)
    li      t0, 0x200A0C16
    sw      t0, 0x1810(t3)
    li      t0, 0x009C008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00940093
    sw      t0, 0x1810(t3)
    li      t0, 0x00990095
    sw      t0, 0x1810(t3)
    ; poligono 206: (141,148) (147,148) (143,156) cor=(29,21,19)
    li      t0, 0x2013151D
    sw      t0, 0x1810(t3)
    li      t0, 0x0094008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00940093
    sw      t0, 0x1810(t3)
    li      t0, 0x009C008F
    sw      t0, 0x1810(t3)
    ; poligono 207: (147,148) (150,136) (149,153) cor=(12,5,3)
    li      t0, 0x2003050C
    sw      t0, 0x1810(t3)
    li      t0, 0x00940093
    sw      t0, 0x1810(t3)
    li      t0, 0x00880096
    sw      t0, 0x1810(t3)
    li      t0, 0x00990095
    sw      t0, 0x1810(t3)
    ; poligono 208: (147,148) (147,137) (150,136) cor=(9,2,0)
    li      t0, 0x20000209
    sw      t0, 0x1810(t3)
    li      t0, 0x00940093
    sw      t0, 0x1810(t3)
    li      t0, 0x00890093
    sw      t0, 0x1810(t3)
    li      t0, 0x00880096
    sw      t0, 0x1810(t3)
    ; poligono 209: (144,133) (149,131) (144,140) cor=(24,11,5)
    li      t0, 0x20050B18
    sw      t0, 0x1810(t3)
    li      t0, 0x00850090
    sw      t0, 0x1810(t3)
    li      t0, 0x00830095
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0090
    sw      t0, 0x1810(t3)
    ; poligono 210: (141,136) (144,133) (139,140) cor=(39,28,24)
    li      t0, 0x20181C27
    sw      t0, 0x1810(t3)
    li      t0, 0x0088008D
    sw      t0, 0x1810(t3)
    li      t0, 0x00850090
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008B
    sw      t0, 0x1810(t3)
    ; poligono 211: (144,133) (144,140) (139,140) cor=(19,11,9)
    li      t0, 0x20090B13
    sw      t0, 0x1810(t3)
    li      t0, 0x00850090
    sw      t0, 0x1810(t3)
    li      t0, 0x008C0090
    sw      t0, 0x1810(t3)
    li      t0, 0x008C008B
    sw      t0, 0x1810(t3)
    ; poligono 212: (144,133) (141,136) (122,148) cor=(42,28,26)
    li      t0, 0x201A1C2A
    sw      t0, 0x1810(t3)
    li      t0, 0x00850090
    sw      t0, 0x1810(t3)
    li      t0, 0x0088008D
    sw      t0, 0x1810(t3)
    li      t0, 0x0094007A
    sw      t0, 0x1810(t3)
    ; poligono 213: (144,133) (122,148) (117,134) cor=(62,42,34)
    li      t0, 0x20222A3E
    sw      t0, 0x1810(t3)
    li      t0, 0x00850090
    sw      t0, 0x1810(t3)
    li      t0, 0x0094007A
    sw      t0, 0x1810(t3)
    li      t0, 0x00860075
    sw      t0, 0x1810(t3)
    ; poligono 214: (149,131) (144,133) (117,134) cor=(37,24,23)
    li      t0, 0x20171825
    sw      t0, 0x1810(t3)
    li      t0, 0x00830095
    sw      t0, 0x1810(t3)
    li      t0, 0x00850090
    sw      t0, 0x1810(t3)
    li      t0, 0x00860075
    sw      t0, 0x1810(t3)
    ; poligono 215: (167,132) (154,136) (157,131) cor=(48,31,25)
    li      t0, 0x20191F30
    sw      t0, 0x1810(t3)
    li      t0, 0x008400A7
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009A
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009D
    sw      t0, 0x1810(t3)
    ; poligono 216: (160,137) (154,136) (167,132) cor=(58,42,37)
    li      t0, 0x20252A3A
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A0
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009A
    sw      t0, 0x1810(t3)
    li      t0, 0x008400A7
    sw      t0, 0x1810(t3)
    ; poligono 217: (154,136) (150,136) (157,131) cor=(48,35,26)
    li      t0, 0x201A2330
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009A
    sw      t0, 0x1810(t3)
    li      t0, 0x00880096
    sw      t0, 0x1810(t3)
    li      t0, 0x0083009D
    sw      t0, 0x1810(t3)
    ; poligono 218: (154,136) (153,157) (150,136) cor=(14,7,5)
    li      t0, 0x2005070E
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009A
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0099
    sw      t0, 0x1810(t3)
    li      t0, 0x00880096
    sw      t0, 0x1810(t3)
    ; poligono 219: (158,161) (154,136) (160,137) cor=(15,7,5)
    li      t0, 0x2005070F
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009E
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009A
    sw      t0, 0x1810(t3)
    li      t0, 0x008900A0
    sw      t0, 0x1810(t3)
    ; poligono 220: (154,136) (158,161) (153,157) cor=(32,19,19)
    li      t0, 0x20131320
    sw      t0, 0x1810(t3)
    li      t0, 0x0088009A
    sw      t0, 0x1810(t3)
    li      t0, 0x00A1009E
    sw      t0, 0x1810(t3)
    li      t0, 0x009D0099
    sw      t0, 0x1810(t3)
    jr      ra
    nop


Frame0007:  ; manual_7
    ; poligono 0: (135,51) (114,52) (120,42) cor=(62,51,54)
    li      t0, 0x2036333E
    sw      t0, 0x1810(t3)
    li      t0, 0x00330087
    sw      t0, 0x1810(t3)
    li      t0, 0x00340072
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0078
    sw      t0, 0x1810(t3)
    ; poligono 1: (190,133) (181,131) (192,80) cor=(43,21,17)
    li      t0, 0x2011152B
    sw      t0, 0x1810(t3)
    li      t0, 0x008500BE
    sw      t0, 0x1810(t3)
    li      t0, 0x008300B5
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C0
    sw      t0, 0x1810(t3)
    ; poligono 2: (111,103) (111,90) (138,78) cor=(71,56,50)
    li      t0, 0x20323847
    sw      t0, 0x1810(t3)
    li      t0, 0x0067006F
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008A
    sw      t0, 0x1810(t3)
    ; poligono 3: (111,90) (111,103) (120,59) cor=(75,61,54)
    li      t0, 0x20363D4B
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    li      t0, 0x0067006F
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0078
    sw      t0, 0x1810(t3)
    ; poligono 4: (111,103) (113,117) (120,59) cor=(81,71,63)
    li      t0, 0x203F4751
    sw      t0, 0x1810(t3)
    li      t0, 0x0067006F
    sw      t0, 0x1810(t3)
    li      t0, 0x00750071
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0078
    sw      t0, 0x1810(t3)
    ; poligono 5: (234,111) (231,125) (216,82) cor=(62,50,45)
    li      t0, 0x202D323E
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00EA
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00E7
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D8
    sw      t0, 0x1810(t3)
    ; poligono 6: (226,60) (226,39) (234,49) cor=(47,39,30)
    li      t0, 0x201E272F
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00E2
    sw      t0, 0x1810(t3)
    li      t0, 0x002700E2
    sw      t0, 0x1810(t3)
    li      t0, 0x003100EA
    sw      t0, 0x1810(t3)
    ; poligono 7: (218,81) (234,111) (216,82) cor=(57,41,35)
    li      t0, 0x20232939
    sw      t0, 0x1810(t3)
    li      t0, 0x005100DA
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00EA
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D8
    sw      t0, 0x1810(t3)
    ; poligono 8: (114,52) (126,54) (120,59) cor=(50,43,44)
    li      t0, 0x202C2B32
    sw      t0, 0x1810(t3)
    li      t0, 0x00340072
    sw      t0, 0x1810(t3)
    li      t0, 0x0036007E
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0078
    sw      t0, 0x1810(t3)
    ; poligono 9: (135,51) (126,54) (114,52) cor=(47,37,38)
    li      t0, 0x2026252F
    sw      t0, 0x1810(t3)
    li      t0, 0x00330087
    sw      t0, 0x1810(t3)
    li      t0, 0x0036007E
    sw      t0, 0x1810(t3)
    li      t0, 0x00340072
    sw      t0, 0x1810(t3)
    ; poligono 10: (197,29) (191,56) (178,27) cor=(63,47,41)
    li      t0, 0x20292F3F
    sw      t0, 0x1810(t3)
    li      t0, 0x001D00C5
    sw      t0, 0x1810(t3)
    li      t0, 0x003800BF
    sw      t0, 0x1810(t3)
    li      t0, 0x001B00B2
    sw      t0, 0x1810(t3)
    ; poligono 11: (111,90) (134,77) (138,78) cor=(48,35,33)
    li      t0, 0x20212330
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0086
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008A
    sw      t0, 0x1810(t3)
    ; poligono 12: (123,62) (111,90) (120,59) cor=(67,57,56)
    li      t0, 0x20383943
    sw      t0, 0x1810(t3)
    li      t0, 0x003E007B
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0078
    sw      t0, 0x1810(t3)
    ; poligono 13: (113,117) (161,130) (117,133) cor=(56,37,31)
    li      t0, 0x201F2538
    sw      t0, 0x1810(t3)
    li      t0, 0x00750071
    sw      t0, 0x1810(t3)
    li      t0, 0x008200A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00850075
    sw      t0, 0x1810(t3)
    ; poligono 14: (238,60) (231,66) (234,49) cor=(20,13,11)
    li      t0, 0x200B0D14
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00EE
    sw      t0, 0x1810(t3)
    li      t0, 0x004200E7
    sw      t0, 0x1810(t3)
    li      t0, 0x003100EA
    sw      t0, 0x1810(t3)
    ; poligono 15: (231,66) (226,60) (234,49) cor=(40,33,31)
    li      t0, 0x201F2128
    sw      t0, 0x1810(t3)
    li      t0, 0x004200E7
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00E2
    sw      t0, 0x1810(t3)
    li      t0, 0x003100EA
    sw      t0, 0x1810(t3)
    ; poligono 16: (239,71) (231,66) (238,60) cor=(14,7,5)
    li      t0, 0x2005070E
    sw      t0, 0x1810(t3)
    li      t0, 0x004700EF
    sw      t0, 0x1810(t3)
    li      t0, 0x004200E7
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00EE
    sw      t0, 0x1810(t3)
    ; poligono 17: (231,66) (239,71) (238,85) cor=(11,8,9)
    li      t0, 0x2009080B
    sw      t0, 0x1810(t3)
    li      t0, 0x004200E7
    sw      t0, 0x1810(t3)
    li      t0, 0x004700EF
    sw      t0, 0x1810(t3)
    li      t0, 0x005500EE
    sw      t0, 0x1810(t3)
    ; poligono 18: (226,39) (217,56) (212,32) cor=(58,44,35)
    li      t0, 0x20232C3A
    sw      t0, 0x1810(t3)
    li      t0, 0x002700E2
    sw      t0, 0x1810(t3)
    li      t0, 0x003800D9
    sw      t0, 0x1810(t3)
    li      t0, 0x002000D4
    sw      t0, 0x1810(t3)
    ; poligono 19: (226,60) (217,56) (226,39) cor=(61,49,42)
    li      t0, 0x202A313D
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00E2
    sw      t0, 0x1810(t3)
    li      t0, 0x003800D9
    sw      t0, 0x1810(t3)
    li      t0, 0x002700E2
    sw      t0, 0x1810(t3)
    ; poligono 20: (217,56) (226,60) (222,64) cor=(24,17,15)
    li      t0, 0x200F1118
    sw      t0, 0x1810(t3)
    li      t0, 0x003800D9
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00E2
    sw      t0, 0x1810(t3)
    li      t0, 0x004000DE
    sw      t0, 0x1810(t3)
    ; poligono 21: (236,98) (218,81) (238,85) cor=(46,39,37)
    li      t0, 0x2025272E
    sw      t0, 0x1810(t3)
    li      t0, 0x006200EC
    sw      t0, 0x1810(t3)
    li      t0, 0x005100DA
    sw      t0, 0x1810(t3)
    li      t0, 0x005500EE
    sw      t0, 0x1810(t3)
    ; poligono 22: (218,81) (236,98) (234,111) cor=(62,49,44)
    li      t0, 0x202C313E
    sw      t0, 0x1810(t3)
    li      t0, 0x005100DA
    sw      t0, 0x1810(t3)
    li      t0, 0x006200EC
    sw      t0, 0x1810(t3)
    li      t0, 0x006F00EA
    sw      t0, 0x1810(t3)
    ; poligono 23: (231,125) (213,83) (216,82) cor=(59,43,36)
    li      t0, 0x20242B3B
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00E7
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D5
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D8
    sw      t0, 0x1810(t3)
    ; poligono 24: (213,83) (215,80) (216,82) cor=(17,9,7)
    li      t0, 0x20070911
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D5
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D7
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D8
    sw      t0, 0x1810(t3)
    ; poligono 25: (225,141) (213,83) (231,125) cor=(65,45,38)
    li      t0, 0x20262D41
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00E1
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D5
    sw      t0, 0x1810(t3)
    li      t0, 0x007D00E7
    sw      t0, 0x1810(t3)
    ; poligono 26: (213,83) (225,141) (210,83) cor=(62,46,38)
    li      t0, 0x20262E3E
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D5
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00E1
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    ; poligono 27: (184,137) (181,131) (190,133) cor=(41,19,12)
    li      t0, 0x200C1329
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B8
    sw      t0, 0x1810(t3)
    li      t0, 0x008300B5
    sw      t0, 0x1810(t3)
    li      t0, 0x008500BE
    sw      t0, 0x1810(t3)
    ; poligono 28: (168,173) (154,191) (145,185) cor=(44,30,23)
    li      t0, 0x20171E2C
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A8
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF009A
    sw      t0, 0x1810(t3)
    li      t0, 0x00B90091
    sw      t0, 0x1810(t3)
    ; poligono 29: (154,191) (168,173) (166,195) cor=(34,20,13)
    li      t0, 0x200D1422
    sw      t0, 0x1810(t3)
    li      t0, 0x00BF009A
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A8
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300A6
    sw      t0, 0x1810(t3)
    ; poligono 30: (156,77) (161,130) (113,117) cor=(52,30,26)
    li      t0, 0x201A1E34
    sw      t0, 0x1810(t3)
    li      t0, 0x004D009C
    sw      t0, 0x1810(t3)
    li      t0, 0x008200A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00750071
    sw      t0, 0x1810(t3)
    ; poligono 31: (181,131) (156,77) (192,80) cor=(58,40,35)
    li      t0, 0x2023283A
    sw      t0, 0x1810(t3)
    li      t0, 0x008300B5
    sw      t0, 0x1810(t3)
    li      t0, 0x004D009C
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C0
    sw      t0, 0x1810(t3)
    ; poligono 32: (161,130) (156,77) (181,131) cor=(64,38,40)
    li      t0, 0x20282640
    sw      t0, 0x1810(t3)
    li      t0, 0x008200A1
    sw      t0, 0x1810(t3)
    li      t0, 0x004D009C
    sw      t0, 0x1810(t3)
    li      t0, 0x008300B5
    sw      t0, 0x1810(t3)
    ; poligono 33: (159,26) (147,52) (143,28) cor=(36,28,24)
    li      t0, 0x20181C24
    sw      t0, 0x1810(t3)
    li      t0, 0x001A009F
    sw      t0, 0x1810(t3)
    li      t0, 0x00340093
    sw      t0, 0x1810(t3)
    li      t0, 0x001C008F
    sw      t0, 0x1810(t3)
    ; poligono 34: (147,52) (129,34) (143,28) cor=(52,41,39)
    li      t0, 0x20272934
    sw      t0, 0x1810(t3)
    li      t0, 0x00340093
    sw      t0, 0x1810(t3)
    li      t0, 0x00220081
    sw      t0, 0x1810(t3)
    li      t0, 0x001C008F
    sw      t0, 0x1810(t3)
    ; poligono 35: (129,34) (147,52) (120,42) cor=(63,52,49)
    li      t0, 0x2031343F
    sw      t0, 0x1810(t3)
    li      t0, 0x00220081
    sw      t0, 0x1810(t3)
    li      t0, 0x00340093
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0078
    sw      t0, 0x1810(t3)
    ; poligono 36: (147,52) (135,51) (120,42) cor=(52,45,43)
    li      t0, 0x202B2D34
    sw      t0, 0x1810(t3)
    li      t0, 0x00340093
    sw      t0, 0x1810(t3)
    li      t0, 0x00330087
    sw      t0, 0x1810(t3)
    li      t0, 0x002A0078
    sw      t0, 0x1810(t3)
    ; poligono 37: (191,56) (161,54) (178,27) cor=(56,40,34)
    li      t0, 0x20222838
    sw      t0, 0x1810(t3)
    li      t0, 0x003800BF
    sw      t0, 0x1810(t3)
    li      t0, 0x003600A1
    sw      t0, 0x1810(t3)
    li      t0, 0x001B00B2
    sw      t0, 0x1810(t3)
    ; poligono 38: (162,63) (161,54) (191,56) cor=(50,34,28)
    li      t0, 0x201C2232
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00A2
    sw      t0, 0x1810(t3)
    li      t0, 0x003600A1
    sw      t0, 0x1810(t3)
    li      t0, 0x003800BF
    sw      t0, 0x1810(t3)
    ; poligono 39: (178,27) (161,54) (159,26) cor=(46,32,25)
    li      t0, 0x2019202E
    sw      t0, 0x1810(t3)
    li      t0, 0x001B00B2
    sw      t0, 0x1810(t3)
    li      t0, 0x003600A1
    sw      t0, 0x1810(t3)
    li      t0, 0x001A009F
    sw      t0, 0x1810(t3)
    ; poligono 40: (161,54) (147,52) (159,26) cor=(58,42,36)
    li      t0, 0x20242A3A
    sw      t0, 0x1810(t3)
    li      t0, 0x003600A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00340093
    sw      t0, 0x1810(t3)
    li      t0, 0x001A009F
    sw      t0, 0x1810(t3)
    ; poligono 41: (129,75) (132,77) (111,90) cor=(57,43,41)
    li      t0, 0x20292B39
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0081
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0084
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    ; poligono 42: (132,77) (134,77) (111,90) cor=(51,38,37)
    li      t0, 0x20252633
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0084
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0086
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    ; poligono 43: (126,54) (111,63) (120,59) cor=(44,37,38)
    li      t0, 0x2026252C
    sw      t0, 0x1810(t3)
    li      t0, 0x0036007E
    sw      t0, 0x1810(t3)
    li      t0, 0x003F006F
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0078
    sw      t0, 0x1810(t3)
    ; poligono 44: (111,63) (123,62) (120,59) cor=(53,45,43)
    li      t0, 0x202B2D35
    sw      t0, 0x1810(t3)
    li      t0, 0x003F006F
    sw      t0, 0x1810(t3)
    li      t0, 0x003E007B
    sw      t0, 0x1810(t3)
    li      t0, 0x003B0078
    sw      t0, 0x1810(t3)
    ; poligono 45: (218,81) (227,68) (238,85) cor=(46,37,29)
    li      t0, 0x201D252E
    sw      t0, 0x1810(t3)
    li      t0, 0x005100DA
    sw      t0, 0x1810(t3)
    li      t0, 0x004400E3
    sw      t0, 0x1810(t3)
    li      t0, 0x005500EE
    sw      t0, 0x1810(t3)
    ; poligono 46: (227,68) (231,66) (238,85) cor=(21,16,14)
    li      t0, 0x200E1015
    sw      t0, 0x1810(t3)
    li      t0, 0x004400E3
    sw      t0, 0x1810(t3)
    li      t0, 0x004200E7
    sw      t0, 0x1810(t3)
    li      t0, 0x005500EE
    sw      t0, 0x1810(t3)
    ; poligono 47: (227,68) (218,81) (222,64) cor=(47,33,24)
    li      t0, 0x2018212F
    sw      t0, 0x1810(t3)
    li      t0, 0x004400E3
    sw      t0, 0x1810(t3)
    li      t0, 0x005100DA
    sw      t0, 0x1810(t3)
    li      t0, 0x004000DE
    sw      t0, 0x1810(t3)
    ; poligono 48: (226,60) (227,68) (222,64) cor=(26,19,18)
    li      t0, 0x2012131A
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00E2
    sw      t0, 0x1810(t3)
    li      t0, 0x004400E3
    sw      t0, 0x1810(t3)
    li      t0, 0x004000DE
    sw      t0, 0x1810(t3)
    ; poligono 49: (231,66) (227,68) (226,60) cor=(30,23,21)
    li      t0, 0x2015171E
    sw      t0, 0x1810(t3)
    li      t0, 0x004200E7
    sw      t0, 0x1810(t3)
    li      t0, 0x004400E3
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00E2
    sw      t0, 0x1810(t3)
    ; poligono 50: (217,56) (205,55) (212,32) cor=(63,44,31)
    li      t0, 0x201F2C3F
    sw      t0, 0x1810(t3)
    li      t0, 0x003800D9
    sw      t0, 0x1810(t3)
    li      t0, 0x003700CD
    sw      t0, 0x1810(t3)
    li      t0, 0x002000D4
    sw      t0, 0x1810(t3)
    ; poligono 51: (205,55) (197,29) (212,32) cor=(61,45,37)
    li      t0, 0x20252D3D
    sw      t0, 0x1810(t3)
    li      t0, 0x003700CD
    sw      t0, 0x1810(t3)
    li      t0, 0x001D00C5
    sw      t0, 0x1810(t3)
    li      t0, 0x002000D4
    sw      t0, 0x1810(t3)
    ; poligono 52: (197,29) (205,55) (191,56) cor=(54,40,31)
    li      t0, 0x201F2836
    sw      t0, 0x1810(t3)
    li      t0, 0x001D00C5
    sw      t0, 0x1810(t3)
    li      t0, 0x003700CD
    sw      t0, 0x1810(t3)
    li      t0, 0x003800BF
    sw      t0, 0x1810(t3)
    ; poligono 53: (205,55) (204,60) (191,56) cor=(21,14,12)
    li      t0, 0x200C0E15
    sw      t0, 0x1810(t3)
    li      t0, 0x003700CD
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00CC
    sw      t0, 0x1810(t3)
    li      t0, 0x003800BF
    sw      t0, 0x1810(t3)
    ; poligono 54: (215,61) (217,56) (222,64) cor=(20,13,11)
    li      t0, 0x200B0D14
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D7
    sw      t0, 0x1810(t3)
    li      t0, 0x003800D9
    sw      t0, 0x1810(t3)
    li      t0, 0x004000DE
    sw      t0, 0x1810(t3)
    ; poligono 55: (204,60) (215,61) (207,78) cor=(38,27,24)
    li      t0, 0x20181B26
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00CC
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D7
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CF
    sw      t0, 0x1810(t3)
    ; poligono 56: (205,55) (215,61) (204,60) cor=(16,9,7)
    li      t0, 0x20070910
    sw      t0, 0x1810(t3)
    li      t0, 0x003700CD
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D7
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00CC
    sw      t0, 0x1810(t3)
    ; poligono 57: (215,61) (205,55) (217,56) cor=(16,9,7)
    li      t0, 0x20070910
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D7
    sw      t0, 0x1810(t3)
    li      t0, 0x003700CD
    sw      t0, 0x1810(t3)
    li      t0, 0x003800D9
    sw      t0, 0x1810(t3)
    ; poligono 58: (217,81) (218,81) (216,82) cor=(20,12,10)
    li      t0, 0x200A0C14
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D9
    sw      t0, 0x1810(t3)
    li      t0, 0x005100DA
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D8
    sw      t0, 0x1810(t3)
    ; poligono 59: (215,80) (217,81) (216,82) cor=(20,12,10)
    li      t0, 0x200A0C14
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D7
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D9
    sw      t0, 0x1810(t3)
    li      t0, 0x005200D8
    sw      t0, 0x1810(t3)
    ; poligono 60: (218,81) (217,81) (222,64) cor=(43,29,20)
    li      t0, 0x20141D2B
    sw      t0, 0x1810(t3)
    li      t0, 0x005100DA
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D9
    sw      t0, 0x1810(t3)
    li      t0, 0x004000DE
    sw      t0, 0x1810(t3)
    ; poligono 61: (217,81) (215,80) (222,64) cor=(43,29,20)
    li      t0, 0x20141D2B
    sw      t0, 0x1810(t3)
    li      t0, 0x005100D9
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D7
    sw      t0, 0x1810(t3)
    li      t0, 0x004000DE
    sw      t0, 0x1810(t3)
    ; poligono 62: (195,81) (197,78) (200,82) cor=(11,3,0)
    li      t0, 0x2000030B
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C3
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C5
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C8
    sw      t0, 0x1810(t3)
    ; poligono 63: (195,81) (190,133) (192,80) cor=(48,32,26)
    li      t0, 0x201A2030
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C3
    sw      t0, 0x1810(t3)
    li      t0, 0x008500BE
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C0
    sw      t0, 0x1810(t3)
    ; poligono 64: (195,81) (200,82) (190,133) cor=(49,33,27)
    li      t0, 0x201B2131
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C3
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C8
    sw      t0, 0x1810(t3)
    li      t0, 0x008500BE
    sw      t0, 0x1810(t3)
    ; poligono 65: (197,78) (202,78) (200,82) cor=(14,5,0)
    li      t0, 0x2000050E
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C5
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CA
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C8
    sw      t0, 0x1810(t3)
    ; poligono 66: (202,78) (204,60) (207,78) cor=(36,22,15)
    li      t0, 0x200F1624
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CA
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00CC
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CF
    sw      t0, 0x1810(t3)
    ; poligono 67: (202,78) (197,78) (204,60) cor=(34,20,13)
    li      t0, 0x200D1422
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CA
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C5
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00CC
    sw      t0, 0x1810(t3)
    ; poligono 68: (204,60) (188,64) (191,56) cor=(28,21,20)
    li      t0, 0x2014151C
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00CC
    sw      t0, 0x1810(t3)
    li      t0, 0x004000BC
    sw      t0, 0x1810(t3)
    li      t0, 0x003800BF
    sw      t0, 0x1810(t3)
    ; poligono 69: (197,78) (188,64) (204,60) cor=(30,21,14)
    li      t0, 0x200E151E
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C5
    sw      t0, 0x1810(t3)
    li      t0, 0x004000BC
    sw      t0, 0x1810(t3)
    li      t0, 0x003C00CC
    sw      t0, 0x1810(t3)
    ; poligono 70: (156,77) (188,64) (192,80) cor=(44,28,22)
    li      t0, 0x20161C2C
    sw      t0, 0x1810(t3)
    li      t0, 0x004D009C
    sw      t0, 0x1810(t3)
    li      t0, 0x004000BC
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C0
    sw      t0, 0x1810(t3)
    ; poligono 71: (188,64) (162,63) (191,56) cor=(47,31,25)
    li      t0, 0x20191F2F
    sw      t0, 0x1810(t3)
    li      t0, 0x004000BC
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00A2
    sw      t0, 0x1810(t3)
    li      t0, 0x003800BF
    sw      t0, 0x1810(t3)
    ; poligono 72: (188,64) (156,77) (162,63) cor=(45,29,23)
    li      t0, 0x20171D2D
    sw      t0, 0x1810(t3)
    li      t0, 0x004000BC
    sw      t0, 0x1810(t3)
    li      t0, 0x004D009C
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00A2
    sw      t0, 0x1810(t3)
    ; poligono 73: (213,83) (211,79) (215,80) cor=(18,10,8)
    li      t0, 0x20080A12
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D5
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00D3
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D7
    sw      t0, 0x1810(t3)
    ; poligono 74: (215,61) (211,79) (207,78) cor=(37,23,15)
    li      t0, 0x200F1725
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D7
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00D3
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CF
    sw      t0, 0x1810(t3)
    ; poligono 75: (211,79) (210,83) (207,78) cor=(19,11,8)
    li      t0, 0x20080B13
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00D3
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CF
    sw      t0, 0x1810(t3)
    ; poligono 76: (211,79) (213,83) (210,83) cor=(15,7,5)
    li      t0, 0x2005070F
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00D3
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D5
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    ; poligono 77: (215,80) (211,79) (222,64) cor=(38,24,15)
    li      t0, 0x200F1826
    sw      t0, 0x1810(t3)
    li      t0, 0x005000D7
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00D3
    sw      t0, 0x1810(t3)
    li      t0, 0x004000DE
    sw      t0, 0x1810(t3)
    ; poligono 78: (211,79) (215,61) (222,64) cor=(39,27,18)
    li      t0, 0x20121B27
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00D3
    sw      t0, 0x1810(t3)
    li      t0, 0x003D00D7
    sw      t0, 0x1810(t3)
    li      t0, 0x004000DE
    sw      t0, 0x1810(t3)
    ; poligono 79: (199,138) (204,83) (210,83) cor=(51,35,27)
    li      t0, 0x201B2333
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00C7
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CC
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    ; poligono 80: (202,78) (204,83) (200,82) cor=(11,6,3)
    li      t0, 0x2003060B
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CA
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CC
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C8
    sw      t0, 0x1810(t3)
    ; poligono 81: (210,83) (204,83) (207,78) cor=(14,9,6)
    li      t0, 0x2006090E
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CC
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CF
    sw      t0, 0x1810(t3)
    ; poligono 82: (204,83) (202,78) (207,78) cor=(17,8,3)
    li      t0, 0x20030811
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CC
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CA
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00CF
    sw      t0, 0x1810(t3)
    ; poligono 83: (204,174) (197,181) (198,151) cor=(51,35,27)
    li      t0, 0x201B2333
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00CC
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500C5
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C6
    sw      t0, 0x1810(t3)
    ; poligono 84: (201,143) (204,174) (198,151) cor=(51,31,24)
    li      t0, 0x20181F33
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00CC
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C6
    sw      t0, 0x1810(t3)
    ; poligono 85: (204,174) (201,143) (212,164) cor=(58,38,30)
    li      t0, 0x201E263A
    sw      t0, 0x1810(t3)
    li      t0, 0x00AE00CC
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x00A400D4
    sw      t0, 0x1810(t3)
    ; poligono 86: (212,164) (201,143) (218,154) cor=(61,42,37)
    li      t0, 0x20252A3D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A400D4
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x009A00DA
    sw      t0, 0x1810(t3)
    ; poligono 87: (201,143) (225,141) (218,154) cor=(57,41,33)
    li      t0, 0x20212939
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00E1
    sw      t0, 0x1810(t3)
    li      t0, 0x009A00DA
    sw      t0, 0x1810(t3)
    ; poligono 88: (225,141) (201,143) (210,83) cor=(59,34,29)
    li      t0, 0x201D223B
    sw      t0, 0x1810(t3)
    li      t0, 0x008D00E1
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    ; poligono 89: (201,143) (199,138) (210,83) cor=(45,20,15)
    li      t0, 0x200F142D
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00C7
    sw      t0, 0x1810(t3)
    li      t0, 0x005300D2
    sw      t0, 0x1810(t3)
    ; poligono 90: (188,155) (194,159) (187,167) cor=(37,22,16)
    li      t0, 0x20101625
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00BC
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700BB
    sw      t0, 0x1810(t3)
    ; poligono 91: (197,181) (194,159) (198,151) cor=(53,33,26)
    li      t0, 0x201A2135
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500C5
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C6
    sw      t0, 0x1810(t3)
    ; poligono 92: (189,138) (184,137) (190,133) cor=(39,20,15)
    li      t0, 0x200F1427
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00BD
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B8
    sw      t0, 0x1810(t3)
    li      t0, 0x008500BE
    sw      t0, 0x1810(t3)
    ; poligono 93: (194,159) (192,151) (198,151) cor=(38,22,15)
    li      t0, 0x200F1626
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C0
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C6
    sw      t0, 0x1810(t3)
    ; poligono 94: (192,151) (194,159) (188,155) cor=(27,11,4)
    li      t0, 0x20040B1B
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C0
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00BC
    sw      t0, 0x1810(t3)
    ; poligono 95: (189,138) (192,151) (188,155) cor=(10,0,0)
    li      t0, 0x2000000A
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00BD
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C0
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00BC
    sw      t0, 0x1810(t3)
    ; poligono 96: (189,188) (179,193) (187,167) cor=(52,36,28)
    li      t0, 0x201C2434
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00BD
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700BB
    sw      t0, 0x1810(t3)
    ; poligono 97: (189,188) (194,159) (197,181) cor=(51,35,27)
    li      t0, 0x201B2333
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00BD
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x00B500C5
    sw      t0, 0x1810(t3)
    ; poligono 98: (194,159) (189,188) (187,167) cor=(57,37,30)
    li      t0, 0x201E2539
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x00BC00BD
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700BB
    sw      t0, 0x1810(t3)
    ; poligono 99: (122,147) (141,139) (127,157) cor=(62,46,38)
    li      t0, 0x20262E3E
    sw      t0, 0x1810(t3)
    li      t0, 0x0093007A
    sw      t0, 0x1810(t3)
    li      t0, 0x008B008D
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007F
    sw      t0, 0x1810(t3)
    ; poligono 100: (134,77) (137,74) (138,78) cor=(21,16,13)
    li      t0, 0x200D1015
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0086
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0089
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008A
    sw      t0, 0x1810(t3)
    ; poligono 101: (137,74) (142,74) (138,78) cor=(19,14,10)
    li      t0, 0x200A0E13
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0089
    sw      t0, 0x1810(t3)
    li      t0, 0x004A008E
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008A
    sw      t0, 0x1810(t3)
    ; poligono 102: (111,103) (148,79) (113,117) cor=(79,57,53)
    li      t0, 0x2035394F
    sw      t0, 0x1810(t3)
    li      t0, 0x0067006F
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0094
    sw      t0, 0x1810(t3)
    li      t0, 0x00750071
    sw      t0, 0x1810(t3)
    ; poligono 103: (195,81) (194,79) (197,78) cor=(16,5,2)
    li      t0, 0x20020510
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C3
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C5
    sw      t0, 0x1810(t3)
    ; poligono 104: (188,64) (194,79) (192,80) cor=(29,15,8)
    li      t0, 0x20080F1D
    sw      t0, 0x1810(t3)
    li      t0, 0x004000BC
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C0
    sw      t0, 0x1810(t3)
    ; poligono 105: (194,79) (188,64) (197,78) cor=(28,14,7)
    li      t0, 0x20070E1C
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x004000BC
    sw      t0, 0x1810(t3)
    li      t0, 0x004E00C5
    sw      t0, 0x1810(t3)
    ; poligono 106: (192,151) (196,143) (198,151) cor=(29,15,15)
    li      t0, 0x200F0F1D
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C0
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C6
    sw      t0, 0x1810(t3)
    ; poligono 107: (196,143) (201,143) (198,151) cor=(43,23,16)
    li      t0, 0x2010172B
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C6
    sw      t0, 0x1810(t3)
    ; poligono 108: (201,143) (196,143) (199,138) cor=(43,23,16)
    li      t0, 0x2010172B
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00C9
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00C7
    sw      t0, 0x1810(t3)
    ; poligono 109: (200,82) (195,136) (190,133) cor=(46,24,20)
    li      t0, 0x2014182E
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C8
    sw      t0, 0x1810(t3)
    li      t0, 0x008800C3
    sw      t0, 0x1810(t3)
    li      t0, 0x008500BE
    sw      t0, 0x1810(t3)
    ; poligono 110: (195,136) (189,138) (190,133) cor=(39,19,18)
    li      t0, 0x20121327
    sw      t0, 0x1810(t3)
    li      t0, 0x008800C3
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00BD
    sw      t0, 0x1810(t3)
    li      t0, 0x008500BE
    sw      t0, 0x1810(t3)
    ; poligono 111: (195,136) (192,151) (189,138) cor=(15,5,4)
    li      t0, 0x2004050F
    sw      t0, 0x1810(t3)
    li      t0, 0x008800C3
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C0
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00BD
    sw      t0, 0x1810(t3)
    ; poligono 112: (196,143) (195,136) (199,138) cor=(39,21,16)
    li      t0, 0x20101527
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x008800C3
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00C7
    sw      t0, 0x1810(t3)
    ; poligono 113: (204,83) (195,136) (200,82) cor=(53,37,29)
    li      t0, 0x201D2535
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CC
    sw      t0, 0x1810(t3)
    li      t0, 0x008800C3
    sw      t0, 0x1810(t3)
    li      t0, 0x005200C8
    sw      t0, 0x1810(t3)
    ; poligono 114: (195,136) (204,83) (199,138) cor=(48,23,18)
    li      t0, 0x20121730
    sw      t0, 0x1810(t3)
    li      t0, 0x008800C3
    sw      t0, 0x1810(t3)
    li      t0, 0x005300CC
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00C7
    sw      t0, 0x1810(t3)
    ; poligono 115: (146,156) (133,168) (127,157) cor=(57,42,36)
    li      t0, 0x20242A39
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0092
    sw      t0, 0x1810(t3)
    li      t0, 0x00A80085
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007F
    sw      t0, 0x1810(t3)
    ; poligono 116: (146,156) (150,164) (133,168) cor=(56,39,38)
    li      t0, 0x20262738
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0092
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40096
    sw      t0, 0x1810(t3)
    li      t0, 0x00A80085
    sw      t0, 0x1810(t3)
    ; poligono 117: (171,132) (161,130) (181,131) cor=(40,13,11)
    li      t0, 0x200B0D28
    sw      t0, 0x1810(t3)
    li      t0, 0x008400AB
    sw      t0, 0x1810(t3)
    li      t0, 0x008200A1
    sw      t0, 0x1810(t3)
    li      t0, 0x008300B5
    sw      t0, 0x1810(t3)
    ; poligono 118: (184,137) (178,137) (181,131) cor=(50,30,23)
    li      t0, 0x20171E32
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B8
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B2
    sw      t0, 0x1810(t3)
    li      t0, 0x008300B5
    sw      t0, 0x1810(t3)
    ; poligono 119: (143,134) (141,139) (122,147) cor=(44,29,26)
    li      t0, 0x201A1D2C
    sw      t0, 0x1810(t3)
    li      t0, 0x0086008F
    sw      t0, 0x1810(t3)
    li      t0, 0x008B008D
    sw      t0, 0x1810(t3)
    li      t0, 0x0093007A
    sw      t0, 0x1810(t3)
    ; poligono 120: (131,75) (132,77) (129,75) cor=(24,19,15)
    li      t0, 0x200F1318
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0083
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0084
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0081
    sw      t0, 0x1810(t3)
    ; poligono 121: (137,74) (147,57) (142,74) cor=(39,28,25)
    li      t0, 0x20191C27
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0089
    sw      t0, 0x1810(t3)
    li      t0, 0x00390093
    sw      t0, 0x1810(t3)
    li      t0, 0x004A008E
    sw      t0, 0x1810(t3)
    ; poligono 122: (147,57) (161,54) (162,63) cor=(33,20,18)
    li      t0, 0x20121421
    sw      t0, 0x1810(t3)
    li      t0, 0x00390093
    sw      t0, 0x1810(t3)
    li      t0, 0x003600A1
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00A2
    sw      t0, 0x1810(t3)
    ; poligono 123: (161,54) (147,57) (147,52) cor=(28,21,19)
    li      t0, 0x2013151C
    sw      t0, 0x1810(t3)
    li      t0, 0x003600A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00390093
    sw      t0, 0x1810(t3)
    li      t0, 0x00340093
    sw      t0, 0x1810(t3)
    ; poligono 124: (142,74) (143,79) (138,78) cor=(23,12,9)
    li      t0, 0x20090C17
    sw      t0, 0x1810(t3)
    li      t0, 0x004A008E
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008A
    sw      t0, 0x1810(t3)
    ; poligono 125: (143,79) (111,103) (138,78) cor=(51,37,30)
    li      t0, 0x201E2533
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x0067006F
    sw      t0, 0x1810(t3)
    li      t0, 0x004E008A
    sw      t0, 0x1810(t3)
    ; poligono 126: (143,79) (148,79) (111,103) cor=(48,34,27)
    li      t0, 0x201B2230
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0094
    sw      t0, 0x1810(t3)
    li      t0, 0x0067006F
    sw      t0, 0x1810(t3)
    ; poligono 127: (156,77) (155,76) (162,63) cor=(32,18,11)
    li      t0, 0x200B1220
    sw      t0, 0x1810(t3)
    li      t0, 0x004D009C
    sw      t0, 0x1810(t3)
    li      t0, 0x004C009B
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00A2
    sw      t0, 0x1810(t3)
    ; poligono 128: (155,76) (151,75) (162,63) cor=(31,17,10)
    li      t0, 0x200A111F
    sw      t0, 0x1810(t3)
    li      t0, 0x004C009B
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0097
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00A2
    sw      t0, 0x1810(t3)
    ; poligono 129: (151,75) (146,74) (162,63) cor=(28,17,13)
    li      t0, 0x200D111C
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0097
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0092
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00A2
    sw      t0, 0x1810(t3)
    ; poligono 130: (146,74) (147,57) (162,63) cor=(36,21,19)
    li      t0, 0x20131524
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0092
    sw      t0, 0x1810(t3)
    li      t0, 0x00390093
    sw      t0, 0x1810(t3)
    li      t0, 0x003F00A2
    sw      t0, 0x1810(t3)
    ; poligono 131: (147,57) (146,74) (142,74) cor=(37,26,23)
    li      t0, 0x20171A25
    sw      t0, 0x1810(t3)
    li      t0, 0x00390093
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0092
    sw      t0, 0x1810(t3)
    li      t0, 0x004A008E
    sw      t0, 0x1810(t3)
    ; poligono 132: (146,74) (151,75) (148,79) cor=(23,12,9)
    li      t0, 0x20090C17
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0092
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0097
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0094
    sw      t0, 0x1810(t3)
    ; poligono 133: (146,74) (143,79) (142,74) cor=(24,13,10)
    li      t0, 0x200A0D18
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0092
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x004A008E
    sw      t0, 0x1810(t3)
    ; poligono 134: (143,79) (146,74) (148,79) cor=(24,13,10)
    li      t0, 0x200A0D18
    sw      t0, 0x1810(t3)
    li      t0, 0x004F008F
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0092
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0094
    sw      t0, 0x1810(t3)
    ; poligono 135: (193,80) (195,81) (192,80) cor=(20,9,6)
    li      t0, 0x20060914
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C1
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C3
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C0
    sw      t0, 0x1810(t3)
    ; poligono 136: (194,79) (193,80) (192,80) cor=(19,8,5)
    li      t0, 0x20050813
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C1
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C0
    sw      t0, 0x1810(t3)
    ; poligono 137: (193,80) (194,79) (195,81) cor=(18,7,4)
    li      t0, 0x20040712
    sw      t0, 0x1810(t3)
    li      t0, 0x005000C1
    sw      t0, 0x1810(t3)
    li      t0, 0x004F00C2
    sw      t0, 0x1810(t3)
    li      t0, 0x005100C3
    sw      t0, 0x1810(t3)
    ; poligono 138: (193,139) (196,143) (192,151) cor=(16,3,3)
    li      t0, 0x20030310
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00C1
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00C4
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C0
    sw      t0, 0x1810(t3)
    ; poligono 139: (195,136) (193,139) (192,151) cor=(18,5,5)
    li      t0, 0x20050512
    sw      t0, 0x1810(t3)
    li      t0, 0x008800C3
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00C1
    sw      t0, 0x1810(t3)
    li      t0, 0x009700C0
    sw      t0, 0x1810(t3)
    ; poligono 140: (193,139) (195,136) (196,143) cor=(33,16,17)
    li      t0, 0x20111021
    sw      t0, 0x1810(t3)
    li      t0, 0x008B00C1
    sw      t0, 0x1810(t3)
    li      t0, 0x008800C3
    sw      t0, 0x1810(t3)
    li      t0, 0x008F00C4
    sw      t0, 0x1810(t3)
    ; poligono 141: (141,139) (143,147) (127,157) cor=(44,28,20)
    li      t0, 0x20141C2C
    sw      t0, 0x1810(t3)
    li      t0, 0x008B008D
    sw      t0, 0x1810(t3)
    li      t0, 0x0093008F
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007F
    sw      t0, 0x1810(t3)
    ; poligono 142: (143,147) (146,156) (127,157) cor=(49,33,25)
    li      t0, 0x20192131
    sw      t0, 0x1810(t3)
    li      t0, 0x0093008F
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0092
    sw      t0, 0x1810(t3)
    li      t0, 0x009D007F
    sw      t0, 0x1810(t3)
    ; poligono 143: (146,139) (143,147) (141,139) cor=(28,21,19)
    li      t0, 0x2013151C
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0092
    sw      t0, 0x1810(t3)
    li      t0, 0x0093008F
    sw      t0, 0x1810(t3)
    li      t0, 0x008B008D
    sw      t0, 0x1810(t3)
    ; poligono 144: (158,170) (169,163) (168,173) cor=(46,19,17)
    li      t0, 0x2011132E
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A9
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A8
    sw      t0, 0x1810(t3)
    ; poligono 145: (139,177) (158,170) (145,185) cor=(52,38,31)
    li      t0, 0x201F2634
    sw      t0, 0x1810(t3)
    li      t0, 0x00B1008B
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00B90091
    sw      t0, 0x1810(t3)
    ; poligono 146: (158,170) (168,173) (145,185) cor=(45,28,27)
    li      t0, 0x201B1C2D
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A8
    sw      t0, 0x1810(t3)
    li      t0, 0x00B90091
    sw      t0, 0x1810(t3)
    ; poligono 147: (133,168) (158,170) (139,177) cor=(54,38,32)
    li      t0, 0x20202636
    sw      t0, 0x1810(t3)
    li      t0, 0x00A80085
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00B1008B
    sw      t0, 0x1810(t3)
    ; poligono 148: (150,164) (158,170) (133,168) cor=(56,40,35)
    li      t0, 0x20232838
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40096
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A80085
    sw      t0, 0x1810(t3)
    ; poligono 149: (169,163) (177,162) (168,173) cor=(40,20,20)
    li      t0, 0x20141428
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A9
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200B1
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A8
    sw      t0, 0x1810(t3)
    ; poligono 150: (177,162) (178,137) (184,137) cor=(17,12,11)
    li      t0, 0x200B0C11
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200B1
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B2
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B8
    sw      t0, 0x1810(t3)
    ; poligono 151: (131,75) (133,75) (132,77) cor=(24,19,15)
    li      t0, 0x200F1318
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0083
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0085
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0084
    sw      t0, 0x1810(t3)
    ; poligono 152: (132,77) (133,75) (134,77) cor=(23,18,15)
    li      t0, 0x200F1217
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0084
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0085
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0086
    sw      t0, 0x1810(t3)
    ; poligono 153: (133,75) (137,74) (134,77) cor=(23,18,14)
    li      t0, 0x200E1217
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0085
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0089
    sw      t0, 0x1810(t3)
    li      t0, 0x004D0086
    sw      t0, 0x1810(t3)
    ; poligono 154: (133,75) (110,77) (137,74) cor=(33,27,22)
    li      t0, 0x20161B21
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0085
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006E
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0089
    sw      t0, 0x1810(t3)
    ; poligono 155: (110,77) (129,75) (111,90) cor=(72,58,56)
    li      t0, 0x20383A48
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006E
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0081
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    ; poligono 156: (123,62) (110,77) (111,90) cor=(60,54,49)
    li      t0, 0x2031363C
    sw      t0, 0x1810(t3)
    li      t0, 0x003E007B
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006E
    sw      t0, 0x1810(t3)
    li      t0, 0x005A006F
    sw      t0, 0x1810(t3)
    ; poligono 157: (110,77) (131,75) (129,75) cor=(45,37,33)
    li      t0, 0x2021252D
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006E
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0083
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0081
    sw      t0, 0x1810(t3)
    ; poligono 158: (110,77) (133,75) (131,75) cor=(37,29,25)
    li      t0, 0x20191D25
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006E
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0085
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0083
    sw      t0, 0x1810(t3)
    ; poligono 159: (155,77) (155,76) (156,77) cor=(26,12,5)
    li      t0, 0x20050C1A
    sw      t0, 0x1810(t3)
    li      t0, 0x004D009B
    sw      t0, 0x1810(t3)
    li      t0, 0x004C009B
    sw      t0, 0x1810(t3)
    li      t0, 0x004D009C
    sw      t0, 0x1810(t3)
    ; poligono 160: (151,75) (152,78) (148,79) cor=(23,12,9)
    li      t0, 0x20090C17
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0097
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0098
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0094
    sw      t0, 0x1810(t3)
    ; poligono 161: (155,76) (152,78) (151,75) cor=(22,11,8)
    li      t0, 0x20080B16
    sw      t0, 0x1810(t3)
    li      t0, 0x004C009B
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0098
    sw      t0, 0x1810(t3)
    li      t0, 0x004B0097
    sw      t0, 0x1810(t3)
    ; poligono 162: (155,77) (152,78) (155,76) cor=(22,11,7)
    li      t0, 0x20070B16
    sw      t0, 0x1810(t3)
    li      t0, 0x004D009B
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0098
    sw      t0, 0x1810(t3)
    li      t0, 0x004C009B
    sw      t0, 0x1810(t3)
    ; poligono 163: (148,79) (152,78) (113,117) cor=(53,32,28)
    li      t0, 0x201C2035
    sw      t0, 0x1810(t3)
    li      t0, 0x004F0094
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0098
    sw      t0, 0x1810(t3)
    li      t0, 0x00750071
    sw      t0, 0x1810(t3)
    ; poligono 164: (152,78) (156,77) (113,117) cor=(49,31,26)
    li      t0, 0x201A1F31
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0098
    sw      t0, 0x1810(t3)
    li      t0, 0x004D009C
    sw      t0, 0x1810(t3)
    li      t0, 0x00750071
    sw      t0, 0x1810(t3)
    ; poligono 165: (152,78) (155,77) (156,77) cor=(25,12,6)
    li      t0, 0x20060C19
    sw      t0, 0x1810(t3)
    li      t0, 0x004E0098
    sw      t0, 0x1810(t3)
    li      t0, 0x004D009B
    sw      t0, 0x1810(t3)
    li      t0, 0x004D009C
    sw      t0, 0x1810(t3)
    ; poligono 166: (153,135) (149,136) (161,130) cor=(44,26,25)
    li      t0, 0x20191A2C
    sw      t0, 0x1810(t3)
    li      t0, 0x00870099
    sw      t0, 0x1810(t3)
    li      t0, 0x00880095
    sw      t0, 0x1810(t3)
    li      t0, 0x008200A1
    sw      t0, 0x1810(t3)
    ; poligono 167: (161,130) (152,131) (117,133) cor=(37,25,22)
    li      t0, 0x20161925
    sw      t0, 0x1810(t3)
    li      t0, 0x008200A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00830098
    sw      t0, 0x1810(t3)
    li      t0, 0x00850075
    sw      t0, 0x1810(t3)
    ; poligono 168: (149,136) (152,131) (161,130) cor=(38,15,16)
    li      t0, 0x20100F26
    sw      t0, 0x1810(t3)
    li      t0, 0x00880095
    sw      t0, 0x1810(t3)
    li      t0, 0x00830098
    sw      t0, 0x1810(t3)
    li      t0, 0x008200A1
    sw      t0, 0x1810(t3)
    ; poligono 169: (152,131) (149,136) (146,139) cor=(23,8,6)
    li      t0, 0x20060817
    sw      t0, 0x1810(t3)
    li      t0, 0x00830098
    sw      t0, 0x1810(t3)
    li      t0, 0x00880095
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0092
    sw      t0, 0x1810(t3)
    ; poligono 170: (155,157) (146,156) (151,152) cor=(30,13,12)
    li      t0, 0x200C0D1E
    sw      t0, 0x1810(t3)
    li      t0, 0x009D009B
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0092
    sw      t0, 0x1810(t3)
    li      t0, 0x00980097
    sw      t0, 0x1810(t3)
    ; poligono 171: (155,157) (150,164) (146,156) cor=(37,20,19)
    li      t0, 0x20131425
    sw      t0, 0x1810(t3)
    li      t0, 0x009D009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40096
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0092
    sw      t0, 0x1810(t3)
    ; poligono 172: (153,135) (155,157) (151,152) cor=(16,11,8)
    li      t0, 0x20080B10
    sw      t0, 0x1810(t3)
    li      t0, 0x00870099
    sw      t0, 0x1810(t3)
    li      t0, 0x009D009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00980097
    sw      t0, 0x1810(t3)
    ; poligono 173: (161,161) (158,170) (150,164) cor=(38,18,18)
    li      t0, 0x20121226
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40096
    sw      t0, 0x1810(t3)
    ; poligono 174: (155,157) (161,161) (150,164) cor=(29,16,14)
    li      t0, 0x200E101D
    sw      t0, 0x1810(t3)
    li      t0, 0x009D009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00A40096
    sw      t0, 0x1810(t3)
    ; poligono 175: (158,170) (161,161) (169,163) cor=(31,13,12)
    li      t0, 0x200C0D1F
    sw      t0, 0x1810(t3)
    li      t0, 0x00AA009E
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A1
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A9
    sw      t0, 0x1810(t3)
    ; poligono 176: (161,161) (163,136) (169,163) cor=(24,14,13)
    li      t0, 0x200D0E18
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A1
    sw      t0, 0x1810(t3)
    li      t0, 0x008800A3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A9
    sw      t0, 0x1810(t3)
    ; poligono 177: (163,136) (170,137) (169,163) cor=(9,1,0)
    li      t0, 0x20000109
    sw      t0, 0x1810(t3)
    li      t0, 0x008800A3
    sw      t0, 0x1810(t3)
    li      t0, 0x008900AA
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A9
    sw      t0, 0x1810(t3)
    ; poligono 178: (170,137) (163,136) (171,132) cor=(63,48,37)
    li      t0, 0x2025303F
    sw      t0, 0x1810(t3)
    li      t0, 0x008900AA
    sw      t0, 0x1810(t3)
    li      t0, 0x008800A3
    sw      t0, 0x1810(t3)
    li      t0, 0x008400AB
    sw      t0, 0x1810(t3)
    ; poligono 179: (170,137) (171,132) (181,131) cor=(44,20,17)
    li      t0, 0x2011142C
    sw      t0, 0x1810(t3)
    li      t0, 0x008900AA
    sw      t0, 0x1810(t3)
    li      t0, 0x008400AB
    sw      t0, 0x1810(t3)
    li      t0, 0x008300B5
    sw      t0, 0x1810(t3)
    ; poligono 180: (178,137) (170,137) (181,131) cor=(57,37,30)
    li      t0, 0x201E2539
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B2
    sw      t0, 0x1810(t3)
    li      t0, 0x008900AA
    sw      t0, 0x1810(t3)
    li      t0, 0x008300B5
    sw      t0, 0x1810(t3)
    ; poligono 181: (170,137) (177,162) (169,163) cor=(26,15,14)
    li      t0, 0x200E0F1A
    sw      t0, 0x1810(t3)
    li      t0, 0x008900AA
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200B1
    sw      t0, 0x1810(t3)
    li      t0, 0x00A300A9
    sw      t0, 0x1810(t3)
    ; poligono 182: (177,162) (170,137) (178,137) cor=(13,8,7)
    li      t0, 0x2007080D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200B1
    sw      t0, 0x1810(t3)
    li      t0, 0x008900AA
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B2
    sw      t0, 0x1810(t3)
    ; poligono 183: (177,162) (179,172) (168,173) cor=(44,22,18)
    li      t0, 0x2012162C
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200B1
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A8
    sw      t0, 0x1810(t3)
    ; poligono 184: (168,173) (179,172) (166,195) cor=(38,22,14)
    li      t0, 0x200E1626
    sw      t0, 0x1810(t3)
    li      t0, 0x00AD00A8
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300A6
    sw      t0, 0x1810(t3)
    ; poligono 185: (179,172) (179,193) (166,195) cor=(37,21,15)
    li      t0, 0x200F1525
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00C300A6
    sw      t0, 0x1810(t3)
    ; poligono 186: (179,193) (179,172) (187,167) cor=(50,34,26)
    li      t0, 0x201A2232
    sw      t0, 0x1810(t3)
    li      t0, 0x00C100B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700BB
    sw      t0, 0x1810(t3)
    ; poligono 187: (183,159) (177,162) (184,137) cor=(27,16,15)
    li      t0, 0x200F101B
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200B1
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B8
    sw      t0, 0x1810(t3)
    ; poligono 188: (183,159) (188,155) (187,167) cor=(33,15,10)
    li      t0, 0x200A0F21
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00BC
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700BB
    sw      t0, 0x1810(t3)
    ; poligono 189: (179,172) (183,159) (187,167) cor=(40,20,13)
    li      t0, 0x200D1428
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x00A700BB
    sw      t0, 0x1810(t3)
    ; poligono 190: (183,159) (179,172) (177,162) cor=(34,16,15)
    li      t0, 0x200F1022
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x00AC00B3
    sw      t0, 0x1810(t3)
    li      t0, 0x00A200B1
    sw      t0, 0x1810(t3)
    ; poligono 191: (183,159) (189,138) (188,155) cor=(14,7,5)
    li      t0, 0x2005070E
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00BD
    sw      t0, 0x1810(t3)
    li      t0, 0x009B00BC
    sw      t0, 0x1810(t3)
    ; poligono 192: (189,138) (183,159) (184,137) cor=(10,4,1)
    li      t0, 0x2001040A
    sw      t0, 0x1810(t3)
    li      t0, 0x008A00BD
    sw      t0, 0x1810(t3)
    li      t0, 0x009F00B7
    sw      t0, 0x1810(t3)
    li      t0, 0x008900B8
    sw      t0, 0x1810(t3)
    ; poligono 193: (111,63) (128,58) (123,62) cor=(53,44,45)
    li      t0, 0x202D2C35
    sw      t0, 0x1810(t3)
    li      t0, 0x003F006F
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0080
    sw      t0, 0x1810(t3)
    li      t0, 0x003E007B
    sw      t0, 0x1810(t3)
    ; poligono 194: (128,58) (126,54) (135,51) cor=(29,27,23)
    li      t0, 0x20171B1D
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0080
    sw      t0, 0x1810(t3)
    li      t0, 0x0036007E
    sw      t0, 0x1810(t3)
    li      t0, 0x00330087
    sw      t0, 0x1810(t3)
    ; poligono 195: (128,58) (111,63) (126,54) cor=(44,37,38)
    li      t0, 0x2026252C
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0080
    sw      t0, 0x1810(t3)
    li      t0, 0x003F006F
    sw      t0, 0x1810(t3)
    li      t0, 0x0036007E
    sw      t0, 0x1810(t3)
    ; poligono 196: (137,56) (147,57) (137,74) cor=(44,29,27)
    li      t0, 0x201B1D2C
    sw      t0, 0x1810(t3)
    li      t0, 0x00380089
    sw      t0, 0x1810(t3)
    li      t0, 0x00390093
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0089
    sw      t0, 0x1810(t3)
    ; poligono 197: (110,77) (137,56) (137,74) cor=(56,39,38)
    li      t0, 0x20262738
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006E
    sw      t0, 0x1810(t3)
    li      t0, 0x00380089
    sw      t0, 0x1810(t3)
    li      t0, 0x004A0089
    sw      t0, 0x1810(t3)
    ; poligono 198: (137,56) (128,58) (135,51) cor=(25,24,20)
    li      t0, 0x20141819
    sw      t0, 0x1810(t3)
    li      t0, 0x00380089
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0080
    sw      t0, 0x1810(t3)
    li      t0, 0x00330087
    sw      t0, 0x1810(t3)
    ; poligono 199: (137,56) (110,77) (123,62) cor=(64,51,51)
    li      t0, 0x20333340
    sw      t0, 0x1810(t3)
    li      t0, 0x00380089
    sw      t0, 0x1810(t3)
    li      t0, 0x004D006E
    sw      t0, 0x1810(t3)
    li      t0, 0x003E007B
    sw      t0, 0x1810(t3)
    ; poligono 200: (128,58) (137,56) (123,62) cor=(46,38,36)
    li      t0, 0x2024262E
    sw      t0, 0x1810(t3)
    li      t0, 0x003A0080
    sw      t0, 0x1810(t3)
    li      t0, 0x00380089
    sw      t0, 0x1810(t3)
    li      t0, 0x003E007B
    sw      t0, 0x1810(t3)
    ; poligono 201: (147,52) (137,56) (135,51) cor=(24,19,16)
    li      t0, 0x20101318
    sw      t0, 0x1810(t3)
    li      t0, 0x00340093
    sw      t0, 0x1810(t3)
    li      t0, 0x00380089
    sw      t0, 0x1810(t3)
    li      t0, 0x00330087
    sw      t0, 0x1810(t3)
    ; poligono 202: (147,57) (137,56) (147,52) cor=(26,18,16)
    li      t0, 0x2010121A
    sw      t0, 0x1810(t3)
    li      t0, 0x00390093
    sw      t0, 0x1810(t3)
    li      t0, 0x00380089
    sw      t0, 0x1810(t3)
    li      t0, 0x00340093
    sw      t0, 0x1810(t3)
    ; poligono 203: (149,148) (143,147) (146,139) cor=(15,8,6)
    li      t0, 0x2006080F
    sw      t0, 0x1810(t3)
    li      t0, 0x00940095
    sw      t0, 0x1810(t3)
    li      t0, 0x0093008F
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0092
    sw      t0, 0x1810(t3)
    ; poligono 204: (149,136) (149,148) (146,139) cor=(9,2,0)
    li      t0, 0x20000209
    sw      t0, 0x1810(t3)
    li      t0, 0x00880095
    sw      t0, 0x1810(t3)
    li      t0, 0x00940095
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0092
    sw      t0, 0x1810(t3)
    ; poligono 205: (146,156) (149,148) (151,152) cor=(29,15,15)
    li      t0, 0x200F0F1D
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0092
    sw      t0, 0x1810(t3)
    li      t0, 0x00940095
    sw      t0, 0x1810(t3)
    li      t0, 0x00980097
    sw      t0, 0x1810(t3)
    ; poligono 206: (143,147) (149,148) (146,156) cor=(33,20,20)
    li      t0, 0x20141421
    sw      t0, 0x1810(t3)
    li      t0, 0x0093008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00940095
    sw      t0, 0x1810(t3)
    li      t0, 0x009C0092
    sw      t0, 0x1810(t3)
    ; poligono 207: (149,148) (153,135) (151,152) cor=(11,4,2)
    li      t0, 0x2002040B
    sw      t0, 0x1810(t3)
    li      t0, 0x00940095
    sw      t0, 0x1810(t3)
    li      t0, 0x00870099
    sw      t0, 0x1810(t3)
    li      t0, 0x00980097
    sw      t0, 0x1810(t3)
    ; poligono 208: (149,148) (149,136) (153,135) cor=(7,2,0)
    li      t0, 0x20000207
    sw      t0, 0x1810(t3)
    li      t0, 0x00940095
    sw      t0, 0x1810(t3)
    li      t0, 0x00880095
    sw      t0, 0x1810(t3)
    li      t0, 0x00870099
    sw      t0, 0x1810(t3)
    ; poligono 209: (147,132) (152,131) (146,139) cor=(31,14,13)
    li      t0, 0x200D0E1F
    sw      t0, 0x1810(t3)
    li      t0, 0x00840093
    sw      t0, 0x1810(t3)
    li      t0, 0x00830098
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0092
    sw      t0, 0x1810(t3)
    ; poligono 210: (143,134) (147,132) (141,139) cor=(40,28,25)
    li      t0, 0x20191C28
    sw      t0, 0x1810(t3)
    li      t0, 0x0086008F
    sw      t0, 0x1810(t3)
    li      t0, 0x00840093
    sw      t0, 0x1810(t3)
    li      t0, 0x008B008D
    sw      t0, 0x1810(t3)
    ; poligono 211: (147,132) (146,139) (141,139) cor=(30,19,16)
    li      t0, 0x2010131E
    sw      t0, 0x1810(t3)
    li      t0, 0x00840093
    sw      t0, 0x1810(t3)
    li      t0, 0x008B0092
    sw      t0, 0x1810(t3)
    li      t0, 0x008B008D
    sw      t0, 0x1810(t3)
    ; poligono 212: (147,132) (143,134) (122,147) cor=(42,30,23)
    li      t0, 0x20171E2A
    sw      t0, 0x1810(t3)
    li      t0, 0x00840093
    sw      t0, 0x1810(t3)
    li      t0, 0x0086008F
    sw      t0, 0x1810(t3)
    li      t0, 0x0093007A
    sw      t0, 0x1810(t3)
    ; poligono 213: (147,132) (122,147) (117,133) cor=(66,45,41)
    li      t0, 0x20292D42
    sw      t0, 0x1810(t3)
    li      t0, 0x00840093
    sw      t0, 0x1810(t3)
    li      t0, 0x0093007A
    sw      t0, 0x1810(t3)
    li      t0, 0x00850075
    sw      t0, 0x1810(t3)
    ; poligono 214: (152,131) (147,132) (117,133) cor=(35,23,18)
    li      t0, 0x20121723
    sw      t0, 0x1810(t3)
    li      t0, 0x00830098
    sw      t0, 0x1810(t3)
    li      t0, 0x00840093
    sw      t0, 0x1810(t3)
    li      t0, 0x00850075
    sw      t0, 0x1810(t3)
    ; poligono 215: (171,132) (157,135) (161,130) cor=(40,21,14)
    li      t0, 0x200E1528
    sw      t0, 0x1810(t3)
    li      t0, 0x008400AB
    sw      t0, 0x1810(t3)
    li      t0, 0x0087009D
    sw      t0, 0x1810(t3)
    li      t0, 0x008200A1
    sw      t0, 0x1810(t3)
    ; poligono 216: (163,136) (157,135) (171,132) cor=(58,42,33)
    li      t0, 0x20212A3A
    sw      t0, 0x1810(t3)
    li      t0, 0x008800A3
    sw      t0, 0x1810(t3)
    li      t0, 0x0087009D
    sw      t0, 0x1810(t3)
    li      t0, 0x008400AB
    sw      t0, 0x1810(t3)
    ; poligono 217: (157,135) (153,135) (161,130) cor=(46,28,25)
    li      t0, 0x20191C2E
    sw      t0, 0x1810(t3)
    li      t0, 0x0087009D
    sw      t0, 0x1810(t3)
    li      t0, 0x00870099
    sw      t0, 0x1810(t3)
    li      t0, 0x008200A1
    sw      t0, 0x1810(t3)
    ; poligono 218: (157,135) (155,157) (153,135) cor=(15,7,5)
    li      t0, 0x2005070F
    sw      t0, 0x1810(t3)
    li      t0, 0x0087009D
    sw      t0, 0x1810(t3)
    li      t0, 0x009D009B
    sw      t0, 0x1810(t3)
    li      t0, 0x00870099
    sw      t0, 0x1810(t3)
    ; poligono 219: (161,161) (157,135) (163,136) cor=(18,10,8)
    li      t0, 0x20080A12
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A1
    sw      t0, 0x1810(t3)
    li      t0, 0x0087009D
    sw      t0, 0x1810(t3)
    li      t0, 0x008800A3
    sw      t0, 0x1810(t3)
    ; poligono 220: (157,135) (161,161) (155,157) cor=(27,19,17)
    li      t0, 0x2011131B
    sw      t0, 0x1810(t3)
    li      t0, 0x0087009D
    sw      t0, 0x1810(t3)
    li      t0, 0x00A100A1
    sw      t0, 0x1810(t3)
    li      t0, 0x009D009B
    sw      t0, 0x1810(t3)
    jr      ra
    nop


; ============================================================
; Fim (nunca deveria ser alcancado)
; ============================================================
InfLoop:
    j       InfLoop
    nop

    .align 2048
ProgramEnd:
    .close
