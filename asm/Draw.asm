    SelectBuffer
    jal     UpdateSequence
    nop
    move    a0, v0
    DmaSend

    .include "asm\HUD.asm"
    WaitGPUIdle                 ; quadro completo antes da troca