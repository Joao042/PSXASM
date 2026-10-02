; Fundo da cena (executado 1 vez): Fill 320x128 -> aponta para STATIC_LIST
SceneInit:
    li      t0, INIT_LIST
    li      t1, 0x030A1000          ; 3 words, próximo = STATIC_LIST
    sw      t1, 0(t0)
    li      t1, 0x02300000          ; Fill azul-escuro
    sw      t1, 4(t0)
    sw      zero, 8(t0)             ; (0,0)
    li      t1, 0x00800140          ; 320x128
    sw      t1, 12(t0)
    jr      ra
    nop

; Cena por frame. Usa s0 (lista), s1 (X), s2 (X anterior), s6, s7.
BuildScene:
    ; P0 @00: Drawing Area limitado a Y<=127 (protege o HUD)
    li      t0, 0x010A0008
    sw      t0, 0x00(s0)
    li      t0, 0xE401FD3F
    sw      t0, 0x04(s0)

    ; P1 @08: Fill localizado, apaga só a caixa do triângulo anterior
    li      t0, 0x030A0018
    sw      t0, 0x08(s0)
    li      t0, 0x02300000          ; mesma cor do fundo
    sw      t0, 0x0C(s0)
    andi    t1, s2, 0xFFF0          ; x0 = xAnt AND NOT 0Fh
    lui     t2, 0x000A              ; Y = 10
    or      t0, t1, t2
    sw      t0, 0x10(s0)
    addiu   t4, s2, 135             ; xAnt + 120 + 15
    andi    t4, t4, 0xFFF0          ; x1 arredondado para cima
    subu    t4, t4, t1              ; largura (múltipla de 16)
    lui     t2, 0x006C              ; altura 108
    or      t0, t4, t2
    sw      t0, 0x14(s0)

    ; P2 @18: retângulo verde fixo (redesenhado: o Fill pode ter coberto)
    li      t0, 0x030A0028
    sw      t0, 0x18(s0)
    li      t0, 0x6000FF00
    sw      t0, 0x1C(s0)
    li      t0, 0x000A000A          ; (10,10)
    sw      t0, 0x20(s0)
    li      t0, 0x00140020          ; 32x20
    sw      t0, 0x24(s0)

    ; P3 @28: triângulo amarelo, fim da lista
    li      t0, 0x04FFFFFF
    sw      t0, 0x28(s0)
    li      t0, 0x2000FFFF
    sw      t0, 0x2C(s0)
    addiu   t0, s1, 60              ; V1 (x+60, 10)
    lui     t1, 0x000A
    or      t0, t0, t1
    sw      t0, 0x30(s0)
    lui     t1, 0x0075              ; Y = 117
    or      t0, s1, t1              ; V2 (x, 117)
    sw      t0, 0x34(s0)
    addiu   t0, s1, 120
    or      t0, t0, t1              ; V3 (x+120, 117)
    sw      t0, 0x38(s0)

    ; avança: guarda X anterior, x += 2
    move    s2, s1
    addiu   s1, s1, 2
    slti    t0, s1, 190
    bnez    t0, @@ok
    nop
    li      s1, 0                   ; completou uma volta
    addiu   s7, s7, 1
    slti    t0, s7, 1000
    bnez    t0, @@sujo
    nop
    li      s7, 0
@@sujo:
    li      s6, 1                   ; contador mudou -> HUD sujo
@@ok:
    jr      ra
    nop