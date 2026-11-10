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

; Offsets em UserRam
Cursor   equ 0x104
;CursorY   equ 0x108 = Cursor + 4 (s1) 
Back      equ 0x11C             ; Buffer onde se desenha (0 ou 1)
Caixa     equ 0x120
PadBuf1   equ 0x200             ; 0x22 bytes
PadBuf2   equ 0x240             ; 0x22 bytes
SPEED     equ 1

.include "asm\Macros.asm"

ProgramStart:
    lui     s0, 0x1F80          ; IO_BASE
    li      sp, 0x801FFF00      ;stack pointer
    li      s1, UserRam

    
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

.include "asm\Inicializacao.asm"

; ============================================================
; Loop Principal: Lê Entrada -> Desenha no Back Buffer -> VBlank -> Swap
; ============================================================
main:

    jal     read
    nop
    Draw
    Troca

    j       main
    nop


; ============================================================
; Rotina de Entrada (Pad)
; ============================================================
read:
    .include "asm\ControlSet.asm"
    isDentro_PontoCaixa Cursor, Caixa
    beq t2, zero, fora
    li t1, 0
    sw t1, Cursor(s1)
    fora:
    
    jr      ra
    nop





.org 0x800A0000
.include "asm\ArquivosdoErick.asm"

    .align 2048
ProgramEnd:
    .close
