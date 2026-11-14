;================Macros==============

.macro WaitGPU
@@g:
    lw      t0, 0x1814(s0)              ; Recebe status gpu
    nop
    lui     t1, 0x1400                  ; 1 = Pode DMA, 4 = Pode comando
    and     t0, t0, t1                  ; Compara (zera o lixo)
    bne     t0, t1, @@g                 ; Se != refaz
    nop
.endmacro

.macro WaitVBlank
@@w:
    move    a0, s6                      ; Passa o handle
    li      t1, 0x0B                    ; Funcao testEvent
    li      t2, 0x0B
    jalr    t2
    nop
    bnez    v0, @@w                     ; Se != 0 refaz
    nop
.endmacro
