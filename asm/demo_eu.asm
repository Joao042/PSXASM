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
lui s0, 0x1F80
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
    lw a0, Back(s1)
    nop
    xori a0, a0, 1
    sw a0, Back(s1)
    Ndireita:
    jal draw
    nop

jr ra
nop

draw:

    li t0, 1
    lw a0, Back(s1)
    beq t0, a0, desvia
    lui t3, 0x1F80
    li t0, 0x03000000
    sw t0, 0x1814(t3)
    li t0, 0x02FF0CA0 ; Retangulo roxo
    sw t0, 0x1810(t3)
    li t0, 0x00000000
    sw t0, 0x1810(t3)
    li t0, 0x00F00140
    sw t0, 0x1810(t3)
    desvia:
    


jr ra
nop


    .align 2048
ProgramEnd:
    .close