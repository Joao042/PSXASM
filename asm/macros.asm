;================Macros==============

.macro WaitGPU
@@g:
    lw      t0, 0x1814(s0)              ; Recebe status gpu
    nop
    lui     t1, 0x1400                  ; 1 = Pode DMA, 4 = Pode comando
    and     t0, t0, t1                  ; Compara (zera o lixo)
    bne     t0, t1, @@g                 ; Se !=, refaz
    nop
.endmacro

.macro WaitVBlank
@@w:
    move    a0, s6                      ; Passa o handle
    li      t1, 0x0B                    ; Funcao testEvent
    li      t2, 0x0B
    jalr    t2
    nop
    bnez    v0, @@w                     ; Se != 0, refaz
    nop
.endmacro

.macro DmaSend
    WaitGPU

    li      t0, 0x04000002              ; DMA da CPU para GPU
    sw      t0, 0x1814(s0)

    lw      t0, 0x10F0(s0)              ; Carrega reg de controle DMA
    nop
    ori		t0, t0, 0x0800              ; Habilita DMA2
    sw      t0, 0x10F0(s0)

    li		t1, 0x1FFFFFFF
    and     t0, a0, t1                  ; Guarda end fisico comparando ponteiro a0 com t1     
    sw      t0, 0x10A0(s0)              ; Inicio da linked-list
    sw      zero, 0x10A4(s0)            ; Zera cont de blocos
    li      t0, 0x01000401              ; Ram para GPU, modo linked-list
    sw      zero, 0x10A8(s0)

    @@wait_dma:
        lw      t0, 0x10A8(s0)          ; Carrega bit 24 do DMA2
        nop                             ; 1 = transferindo, 0 = terminado
        lui     t1, 0x0100              
        and     t0, t0, t1
        bnez    t0, @@wait_dma          ; Se transferindo, refaz
        nop
.endmacro