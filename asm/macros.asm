;===============Macros===============

.macro WaitGPU
@@g:
    lw  t0, 0x1814(s0)              ; Recebe status gpu
    nop
    lui t1, 0x1400                  ; 1 = Pode DMA, 4 = Pode comando
    and t0, t0, t1                  ; Compara e zera o lixo
    bne t0, t1, @@g                 ; Se = ta pronto, se != refaz o loop
    nop
.endmacro