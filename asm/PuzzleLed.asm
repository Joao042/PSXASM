; ------------------------------------------------------------
; Layer: Layer 1 (Base Address: 0x800C0000)
; ------------------------------------------------------------
LayerPad:
    lw t1, 0x800C0000
    lw t0, PadControl+8(s2)
    nop
    sw t0, 0(t1); Tag: 4 words, next: 0x800C0014
    li t0, 0x28000000
    or t0, t0, t6
    sw t0, 4(t1)
    add t0, t2, t7
    srl v0, t0, 16
    or v0, t0, t3
    sw v0, 8(t1); A
    add v0, t0, t4 
    srl v0, v0, 16
    or v0, v0, t3
    sw t0, 12(t1); B
    sw t0, 16(t1); C
    sw t0, 20(t1); D

LayerReset:
    ; Primitive 0: Flat Quad (GP0 0x28)
    .dw 0x05FFFFFF ; Tag: 5 words, next: 0x800A0018
    .dw 0x28C08000
    .dw 0x00110017
    .dw 0x001100A4
    .dw 0x006A0017
    .dw 0x006A00A4
