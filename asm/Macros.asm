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

.macro Troca
    WaitGPUIdle                     ; quadro completo antes de trocar
    WaitVBlank                      ; só use no main: o jalr da BIOS destrói o ra

    sll     t1, s3, 10              ; Y do buffer no campo de bits 10-18
    ori    t1, 0x0500              ; byte de comando 05h
    sw      t1, 0x1814(s0)          ; GP1(05h): exibe o buffer recém-desenhado

    li      t1, 0x03000000          ; GP1(03h): display on
    sw      t1, 0x1814(s0)

    lw      t1, Back(s1)
    nop
    xori    t1, t1, 1               ; alterna o back buffer
    sw      t1, Back(s1)
.endmacro


;; Envia uma Linked-List de pacotes para a GPU via Canal 2 de DMA (DMA2)
.macro DmaSend
    WaitGPUIdle

    li      t0, 0x04000002          ; GP1(04h): Direção do DMA = CPU -> GPU
    sw      t0, 0x1814(s0)

    lw      t0, 0x10F0(s0)          ; Lê DPCR (0x1F8010F0)
    nop
    ori     t0, t0, 0x0800          ; Habilita Canal 2 de DMA (bit 11)
    sw      t0, 0x10F0(s0)

    lui     t1, 0x1FFF
    ori     t1, t1, 0xFFFF
    and     t0, a0, t1              ; Converte a0 para endereço físico (24 bits)
    sw      t0, 0x10A0(s0)          ; D2_MADR = endereço inicial da lista
    sw      zero, 0x10A4(s0)        ; D2_BCR  = 0 (modo Linked-List)
    li      t0, 0x01000401          ; D2_CHCR = Start + Linked-List + RAM->GPU
    sw      t0, 0x10A8(s0)

@@wait_dma:
    lw      t0, 0x10A8(s0)          ; Aguarda o bit 24 (busy) do DMA2 zerar
    nop
    lui     t1, 0x0100
    and     t0, t0, t1
    bnez    t0, @@wait_dma
    nop
.endmacro

.macro Draw


    lw      t0, Back(s1)
    nop
    move    s3, zero
    beqz    t0, @@b0
    nop
    li      s3, 240
@@b0:
    WaitGPUIdle                 ; antes de E3..E5
    DrawArea

    jal     UpdateSequence
    nop
    move    a0, v0
    DmaSend

    .include "asm\HUD.asm"
    WaitGPUIdle                 ; quadro completo antes da troca

.endmacro

