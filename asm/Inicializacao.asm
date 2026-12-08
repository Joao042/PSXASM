

.definelabel UserRam, 0x80020000
.definelabel ObjetosRam, 0x80050000
    lui     s0, 0x1F80          ; IO_BASE
    li      sp, 0x801FFF00      ;stack pointer
    li      s1, UserRam
    li      s2, ObjetosRam
    
.include "asm\Macros.asm"



; Offsets em UserRam ;; S1
Once      equ 0x000
Back      equ 0x11C             ; Buffer onde se desenha (0 ou 1)
TimerCont equ 0x120             ; Contador global timer
VolMusica equ 0x124
PadBuf1   equ 0x200             ; 0x22 bytes
PadBuf2   equ 0x240             ; 0x22 bytes
ClickX       equ 0x280
ClickX_Pulse equ 0x288             ; 1 apenas no frame em que X foi pressionado

;;Timers
TimerT equ 0x100 



; Offsets em ObjetosRam ;; S2
CantosTela equ 0x000 ; 4 bytes [0]Esquerda[1]Direita[2]Cima[3]Baixo: 1 = cursor na faixa da borda
TrocaCTela equ 0x004 ; 4 bytes, mesma ordem: 1 só no frame em que o cursor ENTRA na faixa
Cursor equ 0x104
CreateCursor Cursor, 160, 120, 1

Obj1 equ 0x120
CreateObj_Ret Obj1, 160, 120, 32, 48, 0x0000FF00

Obj2 equ 0x200
CreateObj_Ret Obj2, 100, 100, 20, 60, 0x00FF0000

PecaSegurada equ 0x220
QtdAcertos   equ 0x224
PuzzleStatus equ 0x228
BotaoVerif   equ 0x230
CreateObj_Ret BotaoVerif, 64, 214, 52, 16, 0x00CC8800

Fase_Lacunas equ 0x400
Lacuna0      equ Fase_Lacunas + 0x00
Lacuna1      equ Fase_Lacunas + 0x20
Lacuna2      equ Fase_Lacunas + 0x40
Lacuna3      equ Fase_Lacunas + 0x60
Lacuna4      equ Fase_Lacunas + 0x80
Lacuna5      equ Fase_Lacunas + 0xA0

Fase_Pecas   equ 0x4C0
Peca0        equ Fase_Pecas + 0x00
Peca1        equ Fase_Pecas + 0x20
Peca2        equ Fase_Pecas + 0x40
Peca3        equ Fase_Pecas + 0x60
Peca4        equ Fase_Pecas + 0x80
Peca5        equ Fase_Pecas + 0xA0

Fase_Leds    equ 0x580
Led0         equ Fase_Leds + 0x00
Led1         equ Fase_Leds + 0x20
Led2         equ Fase_Leds + 0x40
Led3         equ Fase_Leds + 0x60
Led4         equ Fase_Leds + 0x80
Led5         equ Fase_Leds + 0xA0

li t0, -1
sw t0, PecaSegurada(s2)
sw zero, QtdAcertos(s2)
sw zero, PuzzleStatus(s2)

Pad equ 0x150
CreateObj_Ret Pad, 160, 120, 10, 10, 0x00FFF000

ResetBtn equ 0x300
CreateObj_Ret ResetBtn, 180, 200, 40, 40, 0x000000C0 

LastBotao equ 0x170
sw zero, LastBotao(s2)
sw zero, LastBotao+4(s2)
sw zero, LastBotao+8(s2)
sw zero, LastBotao+12(s2)



Botao equ 0x180
li t0, 0x00020A0B     ; botão 1:  1,3,11,12
sw t0, Botao(s2)
li t0, 0x0104080D     ; botão 2:  2,5,9,14
sw t0, Botao+4(s2)
li t0, 0x02040507     ; botão 3:  3,5,6,8
sw t0, Botao+8(s2)
li t0, 0xFF030D0E     ; botão 4:  4,14,15
sw t0, Botao+12(s2)
li t0, 0xFF040809     ; botão 5:  5,9,10
sw t0, Botao+16(s2)
li t0, 0x04050C0D     ; botão 6:  5,6,13,14
sw t0, Botao+20(s2)
li t0, 0x0206070D     ; botão 7:  3,7,8,14
sw t0, Botao+24(s2)
li t0, 0x0204070D     ; botão 8:  3,5,8,14
sw t0, Botao+28(s2)
li t0, 0x01040608     ; botão 9:  2,5,7,9
sw t0, Botao+32(s2)
li t0, 0x01090B0D     ; botão 10: 2,10,12,14
sw t0, Botao+36(s2)
li t0, 0x060A0D0E     ; botão 11: 7,11,14,15
sw t0, Botao+40(s2)
li t0, 0x03080B0C     ; botão 12: 4,9,12,13
sw t0, Botao+44(s2)
li t0, 0x0005060A     ; botão 13: 1,6,7,11 (+13 em Botao5)
sw t0, Botao+48(s2)
li t0, 0x0304060D     ; botão 14: 4,5,7,14
sw t0, Botao+52(s2)
li t0, 0x02040C0E     ; botão 15: 3,5,13,15
sw t0, Botao+56(s2)
li t0, 0x00060708     ; botão 16: 1,7,8,9 (+16 em Botao5)
sw t0, Botao+60(s2)

Botao5 equ Botao+64

li t0, 0xFFFFFFFF     ; botões 1-4
sw t0, Botao5(s2)
sw t0, Botao5+4(s2)   ; botões 5-8
sw t0, Botao5+8(s2)   ; botões 9-12
li t0, 0x0FFFFF0C     ; botões 13-16: 13->0x0C, 14,15->0xFF, 16->0x0F
sw t0, Botao5+12(s2)









Circulo equ 0x134
CreateCol_Cir Circulo, 160, 120, 10

;LimitesTela


;CantosTela / TrocaCTela
    .definelabel OF, 8              ; largura da faixa de borda, em pixels
    sb zero, CantosTela(s2)
    sb zero, CantosTela+1(s2)
    sb zero, CantosTela+2(s2)
    sb zero, CantosTela+3(s2)
    sb zero, TrocaCTela(s2)
    sb zero, TrocaCTela+1(s2)
    sb zero, TrocaCTela+2(s2)
    sb zero, TrocaCTela+3(s2)


;; Primeiro FrameBuffer
    li      s3, 0
    li      t0, 1                           ; primeiro quadro desenha no buffer 1
    sw      t0, Back(s1)
    sw      zero, TimerCont(s1)             ; zera timer

;;Once- para executar uma vez só
   li t0, 2
   sb t0, Once(s1)

;;s4 - controle de cena
li s4, Cena_0 ;; cena inicial

;;ClickX
    li t0, 1
    sw t0, ClickX(s1)
   


.include "asm\Bios.asm"

