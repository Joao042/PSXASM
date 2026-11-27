; ------------------------------------------------------------
; Layer: Layer 1 (Base Address: 0x800C0000)
; ------------------------------------------------------------
LayerPad:
    lw t0, PadControl+8(s2)
    .dw t0; Tag: 4 words, next: 0x800C0014
    li t0, 0x28000000
    or t0, t0, t6
    .dw t0
    add t0, t2, t7
    srl t0, t0, 16
    or t0, t0, t3
    .dw t0
    .dw t0
    .dw t0
    .dw t0