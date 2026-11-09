;; ============================================================
;; Inicialização de Variáveis, Controles e VBlank
;; ============================================================

;; Posição inicial do cursor 
    li      t0, 160
    sw      t0, CursorX(s1)
    li      t0, 120
    sw      t0, CursorY(s1)

;; Primeiro FrameBuffer
    li      s3, 0
    li      t0, 1                           ; primeiro quadro desenha no buffer 1
    sw      t0, Back(s1)


.include "asm\Bios.asm"

