; ============================================================
; Audio.asm — SPU Init, Upload (FIFO em lotes de 64B) e SFX
; Usa s0 = 0x1F800000 (já definido em Inicializacao.asm)
; ============================================================

SPU_Init:
    ; 1. Liga a SPU mantendo mutada durante a limpeza e upload
    li      t0, 0x8000
    sh      t0, 0x1DAA(s0)          ; SPUCNT = Enable (Muted)

    @@wait_SPU:
        lhu     t0, 0x1DAE(s0)
        nop
        andi    t0, t0, 0x003F
        bnez    t0, @@wait_SPU
        nop

    li      t0, 0x3FFF
    sh      t0, 0x1D80(s0)          ; Main Volume Left
    sh      t0, 0x1D82(s0)          ; Main Volume Right
    sh      zero, 0x1D84(s0)        ; Reverb Vol Left 
    sh      zero, 0x1D86(s0)        ; Reverb Vol Right

    sw      zero, 0x1D90(s0)        
    sw      zero, 0x1D94(s0)
    sw      zero, 0x1D98(s0)        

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

    li      t0, 0xC000
    sh      t0, 0x1DAA(s0)
    jr      ra
    nop

SPU_UploadDMA:
    li      t0, 0xC000
    sh      t0, 0x1DAA(s0)

    @@wait_Stop:
        lhu     t0, 0x1DAE(s0)
        nop
        andi    t0, t0, 0x003F
        bnez    t0, @@wait_Stop
        nop
    
    li      t0, 0x0004
    sh      t0, 0x1DAC(s0)
    sh      a2, 0x1DA6(s0)

    li      t0, 0xC020
    sh      t0, 0x1DAA(s0)

    @@wait_Mode:
        lhu     t0, 0x1DAE(s0)
        nop
        andi    t0, t0, 0x003F
        li      t1, 0x0020
        bne     t0, t1, @@wait_Mode
        nop

    lw      t0, 0x10F0(s0)
    lui     t1, 0x0008
    or      t0, t0, t1
    sw      t0, 0x10F0(s0)

    lui     t1, 0x1FFF
    ori     t1, t1, 0xFFFF
    and     t0, a0, t1
    sw      t0, 0x10C0(s0)

    addiu   t0, a1, 63
    srl     t0, t0, 6
    sll     t0, t0, 16
    ori     t0, t0, 0x0010
    sw      t0, 0x10C4(s0)

    li      t0, 0x01000201
    sw      t0, 0x10C8(s0)

    @@wait_DMA:
        lw      t0, 0x10C8(s0)
        nop
        lui     t1, 0x0100
        and     t0, t0, t1
        bnez    t0, @@wait_DMA
        nop
    
    li      t0, 0xC000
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

SPU_PlayMusica:
    sh      zero, 0x1C10(s0)        ; Voz 1 Volume Left = 0 (começa mudo)
    sh      zero, 0x1C12(s0)        ; Voz 1 Volume Right = 0
    sw      zero, VolMusica(s1)
    li      t1, 0x0800              ; Pitch: 0x0800 = 22050 Hz (ajuste se usou outra taxa)
    sh      t1, 0x1C14(s0)
    li      t1, 0x0600              ; Start Address = 0x3000 / 8
    sh      t1, 0x1C16(s0)
    sh      t1, 0x1C1E(s0)          ; Repeat Address = 0x3000 / 8
    li      t1, 0x000F              ; ADSR Low (Attack rápido, Sustain máximo)
    sh      t1, 0x1C18(s0)
    li      t1, 0x1F00              ; ADSR High (mantém Sustain constante)
    sh      t1, 0x1C1A(s0)

    li      t0, 0x0002              ; Bit 1 = Voz 1
    sh      t0, 0x1D88(s0)          ; KON
    jr      ra
    nop

SPU_FadeInMusica:
    lhu     t2, 0x1D9C(s0)          ; Lê ENDX (vozes 0..15)
    nop
    andi    t2, t2, 0x0002          ; Testa bit 1 (Voz 1)
    beqz    t2, @@faz_fade
    nop

    sw      zero, VolMusica(s1)
    sh      zero, 0x1C10(s0)        ; Voz 1 Volume Left = 0
    sh      zero, 0x1C12(s0)        ; Voz 1 Volume Right = 0
    li      t0, 0x0002              ; Bit 1 = Voz 1
    sh      t0, 0x1D88(s0)          ; KON (reinicia e limpa ENDX.bit1)
    jr      ra
    nop

        @@faz_fade:
            lw      t0, VolMusica(s1)
            li      t1, 0x2400              ; Volume alvo da música
            bge     t0, t1, @@fim           ; Se já atingiu o alvo, não faz nada
            nop

            addiu   t0, t0, 0x0040          ; 0x0040 = ~2,4s a 60fps
            ble     t0, t1, @@aplica_vol
            nop
            move    t0, t1                  ; Garante que não passe de 0x2400

        @@aplica_vol:
            sw      t0, VolMusica(s1)
            sh      t0, 0x1C10(s0)          ; Voz 1 Volume Left
            sh      t0, 0x1C12(s0)          ; Voz 1 Volume Right

        @@fim:
            jr      ra
            nop