.psx
.create "RelPSX\vectormain.exe", 0x80010000-0x800 ;0x800 byte header

    .org 0x80010000-0x800 ;EXE Header

    .db "PS-X EXE"
    .dw 0
    .dw 0
    .dw 0x80010000              ; Execution address
    .dw 0xFFFFFFFF              ; Initial GP/R28
    .dw 0x80010000              ; Destination address in RAM
    .dw ProgramEnd-ProgramStart ; Program Length
    .dw 0
    .dw 0
    .dw 0
    .dw 0
    .dw 0x801FFF00              ; Initial SP & FP

    .org 0x80010000             ; Entry Point Of Code

.definelabel LIST, 0x800A0000   ; endereço da lista (igual à Base Address do exportador)

; ============================================================
; Macros (precisam vir antes do uso)
; ============================================================
.macro WaitVBlank
    li      t0, 0xFFFFFFFE      ; escrever 0 limpa o bit 0 (VBlank)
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
    lui     t1, 0x0100          ; bit 24 = DMA ativo
    and     t0, t0, t1
    bnez    t0, @@d
    nop
.endmacro

.macro WaitGPUIdle
@@g:
    lw      t0, 0x1814(t3)
    nop
    lui     t1, 0x1400          ; bit 28 (FIFO vazio) + bit 26 (pronto)
    and     t0, t0, t1
    bne     t0, t1, @@g
    nop
.endmacro

ProgramStart:
    lui     t3, 0x1F80          ; IO_BASE
    li      sp, 0x801FFF00

    sw      zero, 0x1074(t3)    ; I_MASK = 0 (I_STAT continua sendo atualizado)

    ; --- GPU ---
    li      t0, 0x00000000      ; reset
    sw      t0, 0x1814(t3)
    li      t0, 0x08000001      ; 320x240, 15 bits, NTSC
    sw      t0, 0x1814(t3)
    li      t0, 0x06C60260      ; H range
    sw      t0, 0x1814(t3)
    li      t0, 0x07040010      ; V range: Y1=16, Y2=256 (Y2 <= 106h)
    sw      t0, 0x1814(t3)
    li      t0, 0x05000000      ; display start (0,0)
    sw      t0, 0x1814(t3)

    li      t0, 0xE1000000      ; draw mode padrão
    sw      t0, 0x1810(t3)
    li      t0, 0xE3000000      ; drawing area topo-esq (0,0)
    sw      t0, 0x1810(t3)
    li      t0, 0xE403BD3F      ; drawing area baixo-dir (319,239)
    sw      t0, 0x1810(t3)
    li      t0, 0xE5000000      ; drawing offset (0,0)
    sw      t0, 0x1810(t3)

    ; --- Fill do fundo (3 words, direto) ---
    li      t0, 0x02281810      ; fill azul-escuro
    sw      t0, 0x1810(t3)
    li      t0, 0x00000000      ; (0,0)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00140      ; 320x240
    sw      t0, 0x1810(t3)
    WaitGPUIdle

    ; --- DMA2: direção CPU->GPU e canal habilitado ---
    li      t0, 0x04000002      ; GP1(04h)
    sw      t0, 0x1814(t3)
    lw      t0, 0x10F0(t3)      ; DPCR
    nop
    ori     t0, t0, 0x0800      ; habilita canal 2 (bit 11)
    sw      t0, 0x10F0(t3)

    li      t0, 0x03000000      ; display on
    sw      t0, 0x1814(t3)

InfLoop:
    WaitVBlank
    li      a0, LIST
    jal     DmaSend
    nop
    j       InfLoop
    nop

; a0 = endereço da lista; dispara o DMA2 e espera DMA + GPU
DmaSend:
    sw      a0, 0x10A0(t3)      ; D2_MADR
    sw      zero, 0x10A4(t3)    ; D2_BCR
    li      t0, 0x01000401      ; linked list, RAM->GPU, start
    sw      t0, 0x10A8(t3)      ; D2_CHCR
    WaitDMA2
    WaitGPUIdle
    jr      ra
    nop

; ============================================================
; Dados da lista, no endereço fixo que o exportador usou
; ============================================================
    .org 0x800A0000
.include "asm/testevetoro.asm"
    .dw 0x00FFFFFF              ; terminador em 0x800A0050 (0 words, fim)

    .align 2048
ProgramEnd:
    .close