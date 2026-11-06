;; ============================================================
;; Macros da GPU e Sistema
;; ============================================================

.macro WaitGPUIdle                          ; bit 28 (FIFO vazio) + bit 26 (pronto)
@@g:
    lw      t0, 0x1814(s0)
    nop
    lui     t1, 0x1400
    and     t0, t0, t1
    bne     t0, t1, @@g
    nop
.endmacro

.macro WaitGPU
    WaitGPUIdle
.endmacro

;; Espera o VBlank usando o evento da BIOS. s6 = handle do evento.
.macro WaitVBlank
@@w:
    move    a0, s6
    li      t1, 0x0B                        ; B(0Bh) TestEvent
    li      t2, 0xB0
    jalr    t2
    nop
    beqz    v0, @@w
    nop
.endmacro

.macro WaitVBlanck
    WaitVBlank
.endmacro

;; Configura Drawing Area (E3, E4) e Drawing Offset (E5) baseado em s3 (Ybase)
.macro DrawArea
    sll     t1, s3, 10                      ; E3: topo-esquerda (0, Ybase)
    lui     t2, 0xE300
    or      t1, t1, t2
    sw      t1, 0x1810(s0)
    addiu   t1, s3, 239                     ; E4: baixo-direita (319, Ybase+239)
    sll     t1, t1, 10
    ori     t1, t1, 319
    lui     t2, 0xE400
    or      t1, t1, t2
    sw      t1, 0x1810(s0)
    sll     t1, s3, 11                      ; E5: offset (0, Ybase)
    lui     t2, 0xE500
    or      t1, t1, t2
    sw      t1, 0x1810(s0)
.endmacro

;; Limpa o buffer atual com retângulo roxo 320x240 nas coordenadas absolutas (0, s3)
.macro ClearBackBuffer
    li      t1, 0x02FF0CA0                  ; Fill roxo (ignora offset: Y explícito)
    sw      t1, 0x1810(s0)
    sll     t1, s3, 16                      ; (X=0, Y=s3)
    sw      t1, 0x1810(s0)
    li      t1, 0x00F00140                  ; 320x240
    sw      t1, 0x1810(s0)
.endmacro
