;;macros
    .macro WaitGPU
        @@m:
            lw t0, 0x1814(s0)
            nop
            lui t1, 0x1400
            and t0, t0, t1
            bne t0, t1, @@m
            nop
    .endmacro

    .macro DrawArea
        sll t1, s3, 10
        lui t2, 0xE300
        or t1, t1, t2
        sw t1, 0x1810(s0)
        addiu t1, s3, 239
        sll t1, t1, 10
        ori t1, t1, 319
        lui t2, 0xE400
        or t1, t1, t2
        sw t1, 0x1810(s0)
        sll t1, s3, 11
        lui t2, 0xE500
        or t1, t1, t2
        sw t1, 0x1810(s0)
    .endmacro

    .macro WaitVBlanck
        move a0, s6
        li t1, 0x0B
        li t2, 0xB0
        jalr t2
        nop
        beqz v0, WaitVBlanck
        nop
    .endmacro
    
    .macro CPD
        .include "asm\ArquivosdoErick.asm"
    .endmacro
