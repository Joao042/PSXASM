; ============================================================
; Audio.asm — SPU Init, Upload (FIFO em lotes de 64B) e SFX
; Usa s0 = 0x1F800000 (já definido em Inicializacao.asm)
; ============================================================

SPU_InitMouse:
    ; 1. Liga a SPU mantendo mutada durante a limpeza e upload
    li      t0, 0x8000
    sh      t0, 0x1DAA(s0)          ; SPUCNT = Enable (Muted)

    li      t0, 0x3FFF
    sh      t0, 0x1D80(s0)          ; Main Volume Left
    sh      t0, 0x1D82(s0)          ; Main Volume Right

    sh      zero, 0x1D94(s0)        ; NON = 0 (desliga ruído)
    sh      zero, 0x1D96(s0)
    sh      zero, 0x1D90(s0)        ; PMON = 0
    sh      zero, 0x1D92(s0)

    ; Zera volume de todas as 24 vozes antes do KOFF (silencia sobras da BIOS)
    move    t0, s0
    li      t1, 24
@@zera_vozes:
    sh      zero, 0x1C00(t0)        ; Voice Volume Left = 0
    sh      zero, 0x1C02(t0)        ; Voice Volume Right = 0
    addiu   t0, t0, 16
    addiu   t1, t1, -1
    bnez    t1, @@zera_vozes
    nop

    li      t0, 0xFFFF
    sh      t0, 0x1D8C(s0)          ; KOFF vozes 0..15
    li      t0, 0x00FF
    sh      t0, 0x1D8E(s0)          ; KOFF vozes 16..23

    ; 2. Envia mouse.adpcm para SPU RAM 0x1000 (0x1000 / 8 = 0x0200)
    li      t0, 0x0200
    sh      t0, 0x1DA6(s0)          ; SPU RAM Transfer Address
    li      t0, 0x0004
    sh      t0, 0x1DAC(s0)          ; Transfer Control = Normal

    li      a0, Sfx_Mouse
    li      a1, Sfx_Mouse_End - Sfx_Mouse

@@prox_lote:
    blez    a1, @@fim_upload
    nop
    li      t1, 32                  ; máximo 32 halfwords (64 bytes) por lote
@@fifo:
    blez    a1, @@envia_lote
    nop
    lhu     t2, 0(a0)
    addiu   a0, a0, 2
    addiu   a1, a1, -2
    sh      t2, 0x1DA8(s0)          ; FIFO da SPU
    addiu   t1, t1, -1
    bnez    t1, @@fifo
    nop

@@envia_lote:
    li      t0, 0x8010              ; Manual write trigger (ainda mutada)
    sh      t0, 0x1DAA(s0)
    li      t1, 0x0200              ; aguarda a SPU iniciar/concluir a transferência do FIFO
@@wait_fifo:
    addiu   t1, t1, -1
    bnez    t1, @@wait_fifo
    nop
@@espera_spu:
    lhu     t0, 0x1DAE(s0)          ; SPUSTAT
    nop
    andi    t0, t0, 0x0400          ; bit 10 = Data Transfer Busy
    bnez    t0, @@espera_spu
    nop
    li      t0, 0x8000              ; Stop transfer (ainda mutada)
    sh      t0, 0x1DAA(s0)
    j       @@prox_lote
    nop

@@fim_upload:
    li      t0, 0xC000              ; Só desmuta a SPU após concluir limpeza e upload
    sh      t0, 0x1DAA(s0)
    jr      ra
    nop

; ------------------------------------------------------------
; Toca o som do mouse na Voz 0 (não bloqueia o jogo)
; ------------------------------------------------------------
SPU_PlayMouse:
    li      t0, 0x0001
    sh      t0, 0x1D8C(s0)          ; KOFF Voz 0 (reinicia se já estiver tocando)

    li      t1, 0x3FFF
    sh      t1, 0x1C00(s0)          ; Voice 0 Volume Left
    sh      t1, 0x1C02(s0)          ; Voice 0 Volume Right
    li      t1, 0x0800              ; Pitch: 0x0800 (22050 Hz) ou 0x1000 (44100 Hz)
    sh      t1, 0x1C04(s0)
    li      t1, 0x0200              ; Start Address = 0x1000 / 8
    sh      t1, 0x1C06(s0)
    sh      t1, 0x1C0E(s0)          ; Repeat Address

    li      t1, 0x000F              ; ADSR: ataque instantâneo, sustain máximo
    sh      t1, 0x1C08(s0)
    sh      zero, 0x1C0A(s0)

    sh      t0, 0x1D88(s0)          ; KON Voz 0
    jr      ra
    nop
