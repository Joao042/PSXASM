;; ============================================================
;; Inicialização de Variáveis, Controles e VBlank
;; ============================================================


;; Posição inicial do cursor 
    li      t0, 160
    sw      t0, Cursor(s2)
    li      t0, 120
    sw      t0, Cursor+4(s2)

; Caixa
    li      t0, 128 
    sw      t0, Caixa(s2)
    li      t0, 88
    sw      t0, Caixa+4(s2) 
    li      t0, 192
    sw      t0, Caixa+8(s2)
    li      t0, 152
    sw      t0, Caixa+12(s2) 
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
   li t1, 1
   sw t1, Once+4(s1)

;;s4 - controle de cena
li s4, Cena_0 ;; cena inicial


.include "asm\Bios.asm"

