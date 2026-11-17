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
Once      equ 0x000
Back      equ 0x11C             ; Buffer onde se desenha (0 ou 1)
PadBuf1   equ 0x200             ; 0x22 bytes
PadBuf2   equ 0x240             ; 0x22 bytes
SPEED     equ 1 ;; velocidade do cursor
ClickX    equ 0x280

.definelabel ObjetosRam, 0x80050000
; Offsets em ObjetosRam
Cursor   equ 0x104 ;CursorY   equ 0x108 = Cursor + 4 (s2) 
;Obj1     equ 0x120
Colisao_Circulo    equ 0x134
CantosTela equ 0x000 ; [0]Esquerda[1]Direita[2]Cima[3]Baixo

.include "asm\Macros.asm"
    lui     s0, 0x1F80          ; IO_BASE
    li      sp, 0x801FFF00      ;stack pointer
    li      s1, UserRam
    li      s2, ObjetosRam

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
