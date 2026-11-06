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
CursorX   equ 0x104
CursorY   equ 0x108
V1X       equ 0x10C
V1Y       equ 0x110
Cliques   equ 0x114
Prev      equ 0x118
Back      equ 0x11C             ; Buffer onde se desenha (0 ou 1)
LineCnt   equ 0x120
PadBuf1   equ 0x200             ; 0x22 bytes
PadBuf2   equ 0x240             ; 0x22 bytes
Lines     equ 0x400             ; 8 bytes por linha (v1, v2 empacotados)
MAXLINES  equ 256
SPEED     equ 2

.include "asm\Macros.asm"

ProgramStart:
    lui     s0, 0x1F80          ; IO_BASE
    li      sp, 0x801FFF00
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
    jal     draw
    nop

    WaitVBlank                  ; Aguarda o início do VBlank

    lw      t0, Back(s1)
    nop
    li      t1, 0x05000000      ; Exibe buffer 0 (Y=0)
    beqz    t0, @@show
    nop
    li      t1, 0x0503C000      ; Exibe buffer 1 (Y=240)
@@show:
    sw      t1, 0x1814(s0)      ; GP1(05h) Display Area Start
    li      t1, 0x03000000      ; GP1(03h) Display Enable
    sw      t1, 0x1814(s0)
    xori    t0, t0, 1           ; Alterna o back buffer (0 vira 1, 1 vira 0)
    sw      t0, Back(s1)

    j       main
    nop

; ============================================================
; Rotina de Entrada (Pad)
; ============================================================
read:
    .include "asm\ControlSet.asm"
    jr      ra
    nop

; ============================================================
; Rotina de Desenho no Back Buffer
; ============================================================
draw:
    lw      t0, Back(s1)
    nop
    move    s3, zero
    beqz    t0, @@b0
    nop
    li      s3, 240
@@b0:
    WaitGPUIdle                 ; Aguarda GPU ociosa para comandos de área

    DrawArea                    ; Configura E3, E4 e offset E5 para s3
    ClearBackBuffer             ; Limpa o back buffer com a cor de fundo

    .include "asm\HUD.asm"      ; Desenha elementos (linhas, marcador, cursor)

    WaitGPUIdle                 ; Garante que o desenho terminou antes do VBlank/flip
    jr      ra
    nop

    .align 2048
ProgramEnd:
    .close
