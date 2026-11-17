;; ============================================================
;; Inicialização de Variáveis, Controles e VBlank
;; ============================================================


;; Posição inicial do cursor 
    li      t0, 50
    sw      t0, Cursor(s2)
    li      t0, 50
    sw      t0, Cursor+4(s2)

; Obj1
;   li      t0, 160 ; Ancora X
;   sw      t0, Obj1(s2)
;   li      t0, 120 ; Ancora Y
;   sw      t0, Obj1+4(s2) 
;   li      t0, 32 ; L
;   sw      t0, Obj1+8(s2)
;   li      t0, 48 ; H
;   sw      t0, Obj1+12(s2) 
;   li      t0, 0x0000FF00 ; Cor
;   sw      t0, Obj1+16(s2) 
Obj1 equ 0x120
CreateObj_Ret Obj1, 160, 120, 32, 48, 0x0000FF00

Obj2 equ 0x200
CreateObj_Ret Obj2, 100, 100, 20, 60, 0x00FF0000

; Colisao_Circulo
    li      t0, 160 ; Ancora X
    sw      t0, Colisao_Circulo(s2) 
    li      t0, 120 ; Ancora Y
    sw      t0, Colisao_Circulo+4(s2) 
    li      t0, 32 ; R 
    sw      t0, Colisao_Circulo+8(s2) 
    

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

;;Once- para executar uma vez só
   li t0, 2
   sw t0, Once(s1)

;;s4 - controle de cena
li s4, Cena_0 ;; cena inicial

;;ClickX
    li t0, 1
    sw t0, ClickX(s1)
   


.include "asm\Bios.asm"

