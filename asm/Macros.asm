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
    li      t1, 0x02FF0C00                  ; Fill roxo (ignora offset: Y explícito)
    sw      t1, 0x1810(s0)
    sll     t1, s3, 16                      ; (X=0, Y=s3)
    sw      t1, 0x1810(s0)
    li      t1, 0x00F00140                  ; 320x240
    sw      t1, 0x1810(s0)
.endmacro

;; Envia uma Linked-List de pacotes para a GPU via Canal 2 de DMA (DMA2)
.macro SendDMA2, addr
    WaitGPUIdle

    li      t0, 0x04000002                  ; GP1(04h): Direção do DMA = CPU -> GPU
    sw      t0, 0x1814(s0)

    lw      t0, 0x10F0(s0)                  ; Lê DPCR (0x1F8010F0)
    nop
    ori     t0, t0, 0x0800                  ; Habilita o Canal 2 de DMA (bit 11)
    sw      t0, 0x10F0(s0)

    li      t0, addr
    lui     t1, 0x1FFF
    ori     t1, t1, 0xFFFF
    and     t0, t0, t1                      ; Máscara para endereço físico (24 bits)
    sw      t0, 0x10A0(s0)                  ; D2_MADR (0x1F8010A0) = endereço inicial
    sw      zero, 0x10A4(s0)                ; D2_BCR  (0x1F8010A4) = 0 (modo Linked-List)
    li      t0, 0x01000401                  ; D2_CHCR (0x1F8010A8) = Start + Linked-List + RAM->GPU
    sw      t0, 0x10A8(s0)

@@wait_dma:
    lw      t0, 0x10A8(s0)                  ; Aguarda o bit 24 (busy) do DMA2 zerar
    nop
    lui     t1, 0x0100
    and     t0, t0, t1
    bnez    t0, @@wait_dma
    nop
.endmacro
