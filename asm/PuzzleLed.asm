; ------------------------------------------------------------
; Layer: Layer 1 (Base Address: 0x800C0000)
; ------------------------------------------------------------
LayerPad:
    lw t0, PadControl+8(s2)
    nop
    sw t0, 0(t9);;#tag
    addi t0, 0x00000018
    sw t0, PadControl+8(s2)
    li t0, 0x28000000
    or t0, t0, t6
    sw t0, 4(t9) ;;#cor
    srl t0, t3, 16
    or t0, t0, t2
    sw t0, 8(t9) ;;#A
    add t0, t2, t4
    srl t0, t0, 16
    or t0, t0, t3
    sw t0, 12(t9) ;;#B
    srl t0, t2, 16
    add t1, t3, t5
    or t0, t0, t1
    sw t0, 16(t9) ;;#C
    add t0, t2, t4
    srl t0, t0, 16
    add t1, t3, t5
    or t0, t0, t1
    sw t0, 20(t9) ;;#D


    
