; ---------- HUD fixo (1 vez) ----------
BuildHudStatic:
    addiu   sp, sp, -4
    sw      ra, 0(sp)

    li      s4, STATIC_LIST

    li      t0, 0x030A1010          ; Fill cinza, linhas 128..159
    sw      t0, 0x00(s4)
    li      t0, 0x02404040
    sw      t0, 0x04(s4)
    li      t0, 0x00800000
    sw      t0, 0x08(s4)
    li      t0, 0x00200140
    sw      t0, 0x0C(s4)

    li      t0, 0x030A1020          ; linha separadora y=128
    sw      t0, 0x10(s4)
    li      t0, 0x4000FFFF
    sw      t0, 0x14(s4)
    li      t0, 0x00800000
    sw      t0, 0x18(s4)
    li      t0, 0x0080013F
    sw      t0, 0x1C(s4)
    addiu   s4, s4, 0x20

    li      s5, 0
    la      a0, Str1                ; "LAPS"
    li      a1, 16
    li      a2, 134
    jal     PutString
    nop
    la      a0, Str2                ; "DIRTY FILL"
    li      a1, 16
    li      a2, 146
    jal     PutString
    nop

    li      t0, 0x00FFFFFF          ; fim da lista
    sw      t0, 0(s4)

    lw      ra, 0(sp)
    nop
    addiu   sp, sp, 4
    jr      ra
    nop

; ---------- HUD dinâmico (só quando s6 = 1) ----------
BuildHudDyn:
    addiu   sp, sp, -4
    sw      ra, 0(sp)

    move    a0, s7                  ; valor -> 3 dígitos ASCII
    la      a1, DigBuf
    jal     ToDec3
    nop

    li      s4, HUD_DYN
    li      t0, 0x010A3008          ; Drawing Area volta a Y<=159
    sw      t0, 0(s4)
    li      t0, 0xE4027D3F
    sw      t0, 4(s4)
    addiu   s4, s4, 8

    li      s5, 0
    la      a0, DigBuf
    li      a1, 66                  ; logo após "LAPS"
    li      a2, 134
    jal     PutString               ; cada dígito: retângulo (apaga) + linhas
    nop

    li      t0, 0x00FFFFFF
    sw      t0, 0(s4)

    lw      ra, 0(sp)
    nop
    addiu   sp, sp, 4
    jr      ra
    nop

; a0 = valor 0..999, a1 = destino (4 bytes): "ddd",0
ToDec3:
    li      t0, 10
    divu    a0, t0
    mflo    a0
    mfhi    t1
    addiu   t1, t1, '0'
    sb      t1, 2(a1)
    divu    a0, t0
    mflo    a0
    mfhi    t1
    addiu   t1, t1, '0'
    sb      t1, 1(a1)
    addiu   a0, a0, '0'             ; centena (<10 pois valor<1000)
    sb      a0, 0(a1)
    sb      zero, 3(a1)
    jr      ra
    nop

; a0 = string, a1 = x, a2 = y, s4 = ponteiro de escrita, s5 = contador de cor
; Aceita A-Z, a-z (viram maiúsculas) e 0-9. Outros só avançam a posição.
PutString:
@@next:
    lbu     t4, 0(a0)
    addiu   a0, a0, 1
    beqz    t4, @@done
    nop
    addiu   t5, t4, -48             ; dígito?
    sltiu   t6, t5, 10
    beqz    t6, @@notdig
    nop
    addiu   t4, t5, 26              ; índice 26..35
    j       @@have
    nop
@@notdig:
    sltiu   t5, t4, 'a'
    bnez    t5, @@chk
    nop
    addiu   t4, t4, -32
@@chk:
    addiu   t4, t4, -65
    sltiu   t5, t4, 26
    beqz    t5, @@skip
    nop
@@have:
    sll     t4, t4, 2
    la      t5, GlyphTable
    addu    t5, t5, t4
    lw      t5, 0(t5)
    nop

    move    t6, s4
    addiu   s4, s4, 4

    andi    t7, s5, 7               ; cor de fundo = Palette[s5 & 7]
    sll     t7, t7, 2
    la      t8, Palette
    addu    t7, t7, t8
    lw      t7, 0(t7)
    nop
    addiu   s5, s5, 1
    lui     t8, 0x7000              ; retângulo 8x8 opaco
    or      t7, t7, t8
    sw      t7, 0(s4)
    sll     t8, a2, 16
    or      t8, t8, a1
    sw      t8, 4(s4)
    addiu   s4, s4, 8

@@seg:
    lhu     t7, 0(t5)
    addiu   t5, t5, 2
    li      t9, 0xFFFF
    beq     t7, t9, @@endg
    nop

    srl     v0, t7, 12
    andi    v0, v0, 15
    srl     v1, t7, 8
    andi    v1, v1, 15
    addu    v0, v0, a1
    addu    v1, v1, a2
    sll     v1, v1, 16
    or      v0, v0, v1

    srl     t8, t7, 4
    andi    t8, t8, 15
    andi    t9, t7, 15
    addu    t8, t8, a1
    addu    t9, t9, a2
    sll     t9, t9, 16
    or      t8, t8, t9

    lui     t9, 0x4000              ; linha preta opaca
    sw      t9, 0(s4)
    sw      v0, 4(s4)
    sw      t8, 8(s4)
    addiu   s4, s4, 12
    j       @@seg
    nop

@@endg:
    subu    t7, s4, t6
    addiu   t7, t7, -4
    srl     t7, t7, 2
    sll     t7, t7, 24
    li      t8, 0x00FFFFFF
    and     t9, s4, t8
    or      t7, t7, t9
    sw      t7, 0(t6)

@@skip:
    addiu   a1, a1, 10
    j       @@next
    nop
@@done:
    jr      ra
    nop