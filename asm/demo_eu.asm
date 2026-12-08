.psx
.create "RelPSX\demo_eu.exe", 0x80010000-0x800
    .org 0x80010000-0x800

    .db "PS-X EXE"
    .dw 0
    .dw 0
    .dw 0x80010000
    .dw 0xFFFFFFFF
    .dw 0x80010000
    .dw ProgramEnd-0x80010000
    .dw 0
    .dw 0
    .dw 0
    .dw 0
    .dw 0x801FFF00

    .org 0x80010000


.include "asm\Inicializacao.asm"


ProgramStart:

    
; ------------------------------------------------------------
; GPU: 320x240, 15 bits, NTSC. Display fica desligado até o 1º quadro.
; ------------------------------------------------------------
    li      t0, 0x00000000      ; Reset
    sw      t0, 0x1814(s0)
    li      t0, 0x08000001      ; 320x240 NTSC 15 bits
    sw      t0, 0x1814(s0)
    li      t0, 0x06C60260      ; H range
    sw      t0, 0x1814(s0)
    li      t0, 0x07040010      ; V range: Y1=16, Y2=256
    sw      t0, 0x1814(s0)
    li      t0, 0x05000000      ; Display start (0,0)
    sw      t0, 0x1814(s0)
    li      t0, 0xE1000000      ; Draw mode padrão
    sw      t0, 0x1810(s0)

    jal     SPU_Init
    nop

    la      a0, Sfx_Mouse
    li      a1, Sfx_Mouse_End - Sfx_Mouse
    li      a2, 0x0200
    jal     SPU_UploadDMA
    nop

    la      a0, MusicStart
    li      a1, MusicEnd - MusicStart
    li      a2, 0x0600
    jal     SPU_UploadDMA
    nop

    jal     SPU_PlayMusica
    nop


; ============================================================
; Loop Principal: Lê Entrada -> Desenha no Back Buffer -> VBlank -> Swap
; ============================================================


main:
    Read
    jal     SPU_FadeInMusica
    nop
    lw      t0, ClickX_Pulse(s1)
    nop
    beqz    t0, @@sem_som
    nop
    jal     SPU_PlayMouse
    nop
@@sem_som:
    Draw
    Troca

    j       main
    nop

    .include "asm\Cenas\CenaControle.asm"
    .include "asm\FasePuzzle.asm"
    .org 0x800A0000
    .include "asm\Cena_deserto.asm"
    .org 0x800D0000
    .include "asm\teste.asm"

    .include "asm\Audio.asm"
    .org 0x800E0000
    .align 64
Sfx_Mouse:
    .incbin "sfx\mouse.adpcm"
Sfx_Mouse_End:

    .align 64
MusicStart:
    .incbin "sfx\Project_Cap342.snd"
MusicEnd:

    .align 2048
ProgramEnd:
.close
