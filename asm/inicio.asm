;==============Cabeçalho=============

.psx
.create "RelPSX\inicio.exe", 0x80010000 -0x800

    .org 0x80010000 - 0x800              ; PC do montador

    .db  "PS-X EXE"
    .dw  0
    .dw  0
    .dw  0x80010000                      ; PC
    .dw  0xFFFFFFFF                      ; GP
    .dw  0x80010000                      ; Inicio do executavel
    .dw  ProgramEnd - ProgramStart       ; Tamanho programa
    .dw  0
    .dw  0
    .dw  0
    .dw  0
    .dw  0x801FFF00                      ; SP e FP

    .org 0x80010000

ProgramStart:
;==========Variaveis Globais=========

.definelabel UserRam, 0x80020000
Back         equ 0x100
Once         equ 0x101
ClickX       equ 0x102
ClickXPulse  equ 0x103
TimerGlob    equ 0x110
PadBuf1      equ 0x200
PadBuf2      equ 0x240

.definelabel ObjetRam, 0x80050000
Cursor       equ 0x100                   ; 0xYYYYXXXXSPEDDirxDiryStat
CantosTela   equ 0x118
TrocaCTela   equ 0x11C
OF           equ 8

;==========Registradores Base========

lui     s0, 0x1F80                       ; IO_Base
li      s1, UserRam
li      s2, ObjetRam
li	    sp, 0x801FFF00

;===========Inicializacoes===========

.include "asm\macros.asm"
.include "asm\init.asm"
.include "asm\Mapas\Deserto\Init_deserto.asm"

;=============Config GPU=============

    move    t0, zero                     ; Reset estado gpu
    sw      t0, 0x1814(s0)               
    li      t0, 0x08000001               ; 320x240 NTSC 15 bits de cor
    sw      t0, 0x1814(s0)               
    li      t0, 0x06C60260               ; Alcance de H
    sw      t0, 0x1814(s0)               
    li      t0, 0x07040010               ; Alcance de V
    sw      t0, 0x1814(s0)               
    li      t0, 0x05000000               ; Inicia display em (0,0)
    sw      t0, 0x1814(s0)               
    li      t0, 0xE1000000               ; Modo de desenho padrao
    sw      t0, 0x1810(s0)               

main:

    Read
    Draw
    Troca
    j main
    nop

    .include "asm\controlador_cenas.asm"

    .org 0x800A0000
    .include "asm\Mapas\Deserto\Fundo_deserto.asm"

    .org 0x800B0000
    .include "asm\Mapas\Deserto\Puzzle_Montar.asm"

    .org 0x800D0000
    ;.include "asm\Mapas\Deserto\Puzzle_Pads.asm"

    .align   2048
ProgramEnd:
.close