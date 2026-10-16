.macro WaitVBlank
    li      t0, 0xFFFFFFFE
    sw      t0, 0x1070(t3)
@@v:
    lw      t0, 0x1070(t3)
    nop
    andi    t0, t0, 1
    beqz    t0, @@v
    nop
.endmacro

.macro WaitDMA2
@@d:
    lw      t0, 0x10A8(t3)
    nop
    lui     t1, 0x0100
    and     t0, t0, t1
    bnez    t0, @@d
    nop
.endmacro

.macro WaitGPUIdle
@@g:
    lw      t0, 0x1814(t3)
    nop
    lui     t1, 0x1400
    and     t0, t0, t1
    bne     t0, t1, @@g
    nop
.endmacro