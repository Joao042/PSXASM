    SelectBuffer
    
   ; jal     UpdateSequence ;de ArquivosdoErick
   ; nop
   ; move    a0, v0
   ; DmaSend
   ; nop
   li a0, Layer1
   DmaSend
    isDentro_PontoCaixa Cursor, Caixa
    beq t2, zero, fora
   nop
   li a0, Layer_1
   DmaSend
   fora:

    
    .include "asm\HUD.asm"
    WaitGPUIdle                 ; quadro completo antes da troca