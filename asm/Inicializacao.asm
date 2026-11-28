

.definelabel UserRam, 0x80020000
.definelabel ObjetosRam, 0x80050000
    lui     s0, 0x1F80          ; IO_BASE
    li      sp, 0x801FFF00      ;stack pointer
    li      s1, UserRam
    li      s2, ObjetosRam
    
.include "asm\Macros.asm"



; Offsets em UserRam
Once      equ 0x000
Back      equ 0x11C             ; Buffer onde se desenha (0 ou 1)
TimerCont equ 0x120             ; Contador global timer
PadBuf1   equ 0x200             ; 0x22 bytes
PadBuf2   equ 0x240             ; 0x22 bytes
ClickX    equ 0x280



; Offsets em ObjetosRam
CantosTela equ 0x000 ; [0]Esquerda[1]Direita[2]Cima[3]Baixo

Cursor equ 0x104
CreateCursor Cursor, 160, 120, 1

Obj1 equ 0x120
CreateObj_Ret Obj1, 160, 120, 32, 48, 0x0000FF00

Obj2 equ 0x200
CreateObj_Ret Obj2, 100, 100, 20, 60, 0x00FF0000

Pad equ 0x150
CreateObj_Ret Pad, 0, 0, 20, 20, 0x00FFF000

PadControl equ 0x140

;;Timers -> todos em s2
TimerT equ 0x100 

li t0, -1
sw t0,  PadControl(s2)  ;I
sw zero, PadControl+4(s2);J
li t0, 0x050C0018
sw t0, PadControl+8(s2); Endereço base DMA
sw t0, PadControl+12(s2); acumulador L 
sw t0, PadControl+16(s2); acumulador H

Circulo equ 0x134
CreateCol_Cir Circulo, 160, 120, 10

;LimitesTela


;CantosTela
;[0]Esquerda[1]Direita[2]Cima[3]Baixo
    .definelabel OF, 16
    sw zero, CantosTela(s2)
    sw zero, CantosTela+4(s2)
    sw zero, CantosTela+8(s2)
    sw zero, CantosTela+12(s2)


;; Primeiro FrameBuffer
    li      s3, 0
    li      t0, 1                           ; primeiro quadro desenha no buffer 1
    sw      t0, Back(s1)
    sw      zero, TimerCont(s1)             ; zera timer

;;Once- para executar uma vez só
   li t0, 2
   sw t0, Once(s1)

;;s4 - controle de cena
li s4, Cena_0 ;; cena inicial

;;ClickX
    li t0, 1
    sw t0, ClickX(s1)
   


.include "asm\Bios.asm"

