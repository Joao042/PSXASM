.psx
.create "RelPSX\dunapoligon.exe", 0x80010000-0x800

    .org 0x80010000-0x800
    .db "PS-X EXE"
    .dw 0
    .dw 0
    .dw 0x80010000
    .dw 0xFFFFFFFF
    .dw 0x80010000
    .dw ProgramFim-ProgramInicio
    .dw 0
    .dw 0
    .dw 0
    .dw 0
    .dw 0x801FFF00

    .org 0x80010000

ProgramInicio:

.definelabel UserRam, 0x00020000

; ============================================================
; Configuração do GPU
; ============================================================
    lui     a0, 0x1F80

    ; Reset do GPU
    li      t0, 0x00000000
    sw      t0, 0x1814(a0)

    ; Display Enable
    li      t0, 0x03000000
    sw      t0, 0x1814(a0)

    ; Display Mode: 320x240, NTSC, 15bpp
    li      t0, 0x08000001
    sw      t0, 0x1814(a0)

    ; Horizontal Display Range
    li      t0, 0x06C60260
    sw      t0, 0x1814(a0)

    ; Vertical Display Range
    li      t0, 0x07042010
    sw      t0, 0x1814(a0)

    ; Configura Área de Desenho
    li      t0, 0xE1000400
    sw      t0, 0x1810(a0)

    li      t0, 0xE3000000
    sw      t0, 0x1810(a0)

    li      t0, 0xE403BD3F
    sw      t0, 0x1810(a0)

    li      t0, 0xE5000000
    sw      t0, 0x1810(a0)

    ; Inicializa pilha
    li      sp, UserRam

; ============================================================
; Limpa a tela
; ============================================================
    jal     Cls
    nop

; ============================================================
; Envia a OT via DMA2 (draw image)
; ============================================================
    jal     DrawImage
    nop

; ============================================================
; Loop infinito
; ============================================================
InfLoop:
    j       InfLoop
    nop

; ============================================================
; Rotina: Cls
; ============================================================
Cls:
    lui     a0, 0x1F80

    li      t0, 0x02000000
    sw      t0, 0x1810(a0)

    li      t0, 0x00000000
    sw      t0, 0x1810(a0)

    li      t0, 0x0EF0013F
    sw      t0, 0x1810(a0)

    jr      ra
    nop

; ============================================================
; Rotina: DrawImage
; Envia a OT via DMA2 Linked-List
; ============================================================
DrawImage:
    lui     t0, 0x1F80

WaitGPU:
    lw      t1, 0x1814(t0)
    nop
    lui     t2, 0x0400
    and     t1, t1, t2
    beqz    t1, WaitGPU
    nop

    li      t1, 0x10000401
    sw      t1, 0x1F8010A8

    la      t1, OT_TABLE
    sw      t1, 0x1F8010A0

    lw      t1, 0x1F8010F0
    nop
    ori     t1, t1, 0x0800
    sw      t1, 0x1F8010F0

WaitDMA:
    lw      t1, 0x1F8010A8
    nop
    lui     t2, 0x0100
    and     t1, t1, t2
    bnez    t1, WaitDMA
    nop

    jr      ra
    nop

; ============================================================
; Inclui os dados dos polígonos + OT (gerado pelo Python)
; ============================================================
.include "asm\dunapoligono.asm"

; ============================================================
    .align 2048
ProgramFim:
    .close