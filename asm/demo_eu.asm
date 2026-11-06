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

P1   equ UserRam+0x200
Back equ 0x110



ProgramStart:
lui s0, 0x1F80  ; registrador base GP
li sp,  0x801FFF00
li s1, UserRam
; ------------------------------------------------------------
; GPU: 320x240, 15 bits, NTSC. Display fica desligado até o 1º quadro.
; ------------------------------------------------------------
    li      t0, 0x00000000                  ; reset
    sw      t0, 0x1814(s0)
    li      t0, 0x08000001                  ; 320x240 NTSC 15 bits
    sw      t0, 0x1814(s0)
    li      t0, 0x06C60260                  ; H range
    sw      t0, 0x1814(s0)
    li      t0, 0x07040010                  ; V range: Y1=16, Y2=256
    sw      t0, 0x1814(s0)
    li      t0, 0x05000000                  ; display start (0,0)
    sw      t0, 0x1814(s0)
    li      t0, 0xE1000000                  ; draw mode padrão
    sw      t0, 0x1810(s0)

    ;;;;;;;;;;;;;;;;arrumar controle
 
;;variaveis
li t0, 1
sw t0, Back(s1)
li s3, 0    ; y = 0 


;;inicia controle
    li t0, 0xB0
    li t1, 0x12 ; initpad
    la a0, P1
    li a1, 0x22 
    jalr t0
    nop
;;ativa controle   
    li t0, 0XB0
    li t1, 0x13 ;;startpad
    jalr t0
    nop

.include "asm\Macros.asm"

main:
jal read
nop
jal draw
nop





j main
nop

read:
    andi t0, a3, 0b00100000 ;; verifica se direita não está pressionado
    bnez t0, Ndireita
    nop

    Ndireita:

jr ra
nop

draw:
    lw t0, Back(s1)
    nop
    bnez t0, B1
    nop
    j B0
    nop
    B1:
    li s3, 240
    B0:
    WaitGPU
    DrawArea
    WaitVBlanck

    



    

jr ra
nop


    .align 2048
ProgramEnd:
    .close