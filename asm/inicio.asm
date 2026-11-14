;==============Cabeçalho=============

.psx
.create "RelPSX\inicio.exe", 0x80010000 -0x800

    .org 0x80010000 - 0x800              ; PC do montador

    .dw  "PS-X EXE"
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

.definelabel UserRam, 0x80020000

;==========Variaveis Globais=========

CursorX     equ 0x104
CursorY     equ 0x108
Back        equ 0x11C
PadBuf1     equ 0x200
PadBuf2     equ 0x240
SPEED       equ 2

.include "asm\macros.asm"

ProgramStart:
    lui     s0, 0x1F80                   ; IO_Base
    li	    sp, 0x8001FFF00
    li      s1, UserRam

;=============Config GPU=============

    move    t0, zero                   
    sw      t0, 0x1814(s0)               ; reset estado gpu
    li      t0, 0x80000001
    sw      t0, 0x1814(s0)               ; 320x240 NTSC 15 bits de cor
    li      t0, 0x06C60260
    sw      t0, 0x1814(s0)               ; alcance de H
    li      t0, 0x07040010
    sw      t0, 0x1814(s0)               ; alcance de V
    li      t0, 0x05000000
    sw      t0, 0x1814(s0)               ; Inicia display em (0,0)
    li      t0, 0xE1000000
    sw      t0, 0x1814(s0)               ; Modo de desenho padrao

;============Inicializacao===========

main:

    ;read
    ;draw
    Troca
    j main
    nop

ProgramEnd:
.close