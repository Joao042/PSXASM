; Configura GPU e DMA2 para 320x160, 15 bits, NTSC. Requer t3 = IO_BASE.
GpuInit:
    sw      zero, 0x1074(t3)        ; I_MASK = 0
    li      t0, 0x00000000          ; reset GPU
    sw      t0, 0x1814(t3)
    li      t0, 0x03000000          ; display on
    sw      t0, 0x1814(t3)
    li      t0, 0x05000000          ; display start (0,0)
    sw      t0, 0x1814(t3)
    li      t0, 0x08000001          ; 320, 15 bits, NTSC
    sw      t0, 0x1814(t3)
    li      t0, 0x06C60260          ; X1=260h, X2=C60h
    sw      t0, 0x1814(t3)
    li      t0, 0x07036038          ; Y1=56, Y2=216 (160 linhas)
    sw      t0, 0x1814(t3)

    li      t0, 0xE1000000
    sw      t0, 0x1810(t3)
    li      t0, 0xE3000000          ; area TL (0,0)
    sw      t0, 0x1810(t3)
    li      t0, 0xE4027D3F          ; area BR (319,159)
    sw      t0, 0x1810(t3)
    li      t0, 0xE5000000          ; offset (0,0)
    sw      t0, 0x1810(t3)

    li      t0, 0x04000002          ; DMA CPU->GPU
    sw      t0, 0x1814(t3)
    lw      t0, 0x10F0(t3)
    nop
    ori     t0, t0, 0x0800          ; habilita canal 2
    sw      t0, 0x10F0(t3)

    jr      ra
    nop

    ; a0 = endereço da lista. Dispara DMA2 e espera DMA + GPU terminarem.
DmaSend:
    sw      a0, 0x10A0(t3)          ; MADR
    sw      zero, 0x10A4(t3)        ; BCR
    li      t0, 0x01000401          ; linked list, RAM->GPU, start
    sw      t0, 0x10A8(t3)
    WaitDMA2
    WaitGPUIdle
    jr      ra
    nop