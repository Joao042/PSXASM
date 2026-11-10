;; ============================================================
;; Inicialização de Variáveis, Controles e VBlank
;; ============================================================

;; Posição inicial do cursor 
    li      t0, 160
    sw      t0, Cursor(s1)
    li      t0, 120
    sw      t0, Cursor+4(s1)

; Caixa
    li      t0, 128
    sw      t0, Caixa(s1)
    li      t0, 88
    sw      t0, Caixa+4(s1) 
    li      t0, 192
    sw      t0, Caixa+8(s1)
    li      t0, 152
    sw      t0, Caixa+12(s1) 

;; Primeiro FrameBuffer
    li      s3, 0
    li      t0, 1                           ; primeiro quadro desenha no buffer 1
    sw      t0, Back(s1)


.include "asm\Bios.asm"

