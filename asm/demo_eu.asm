.psx
.create "RelPSX\demo_eu.exe", 0x80010000-0x800
    .org 0x80010000-0x800

    .db "PS-X EXE"
    .dw 0
    .dw 0
    .dw 0x80010000
    .dw 0xFFFFFFFF
    .dw 0x80010000
    .dw ProgramEnd-ProgramStart
    .dw 0
    .dw 0
    .dw 0
    .dw 0
    .dw 0x801FFF00

    .org 0x80010000

.definelabel UserRam, 0x80020000
.definelabel ObjetosRam, 0x80050000

    lui     s0, 0x1F80          ; IO_BASE
    li      sp, 0x801FFF00      ;stack pointer
    li      s1, UserRam
    li      s2, ObjetosRam
    
.include "asm\Macros.asm"
.include "asm\Inicializacao.asm"


ProgramStart:

    
; ------------------------------------------------------------
; GPU: 320x240, 15 bits, NTSC. Display fica desligado até o 1º quadro.
; ------------------------------------------------------------
    li      t0, 0x00000000      ; Reset
    sw      t0, 0x1814(s0)
    li      t0, 0x08000001      ; 320x240 NTSC 15 bits
    sw      t0, 0x1814(s0)
    li      t0, 0x06C60260      ; H range
    sw      t0, 0x1814(s0)
    li      t0, 0x07040010      ; V range: Y1=16, Y2=256
    sw      t0, 0x1814(s0)
    li      t0, 0x05000000      ; Display start (0,0)
    sw      t0, 0x1814(s0)
    li      t0, 0xE1000000      ; Draw mode padrão
    sw      t0, 0x1810(s0)


; ============================================================
; Loop Principal: Lê Entrada -> Desenha no Back Buffer -> VBlank -> Swap
; ============================================================
main:
    Read
    Draw
    Troca

    j       main
    nop


.include "asm\Cenas\CenaControle.asm"
;.org 0x800A0000
;.include "asm\ArquivosdoErick.asm"
.org 0x800A0000
;.include "asm\ArquivosdoErick.asm"
.include "asm\Cena_deserto.asm"
.org 0x800C0000
.include "asm\cabecudo.asm"
.org 0x800D0000
.include "asm\teste.asm"


    .align 2048
ProgramEnd:
    .close
