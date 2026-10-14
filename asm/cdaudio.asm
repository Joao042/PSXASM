; ============================================================
; MÓDULO: cdda.asm
; Funções para controle de áudio CD-DA (Red Book) no PS1
; ============================================================

; ------------------------------------------------------------
; InitCDDA: Configura volumes e barramentos da SPU e do CD-ROM
; Call: jal InitCDDA
; ------------------------------------------------------------
InitCDDA:
    lui     t5, 0x1F80

    ;; 1. Volume Master da SPU
    li      t0, 0x3FFF3FFF
    sw      t0, 0x1D80(t5)      ; 0x1F801D80 (Main Volume L/R)

    ;; 2. Volume de Entrada do CD na SPU
    li      t0, 0x7FFF
    sh      t0, 0x1DB0(t5)      ; CD Volume Left
    sh      t0, 0x1DB2(t5)      ; CD Volume Right

    ;; 3. Habilita Entrada de Áudio do CD no SPUCNT
    lh      t0, 0x1DAA(t5)
    ori     t0, t0, 0xC001      ; Enable CD Audio
    sh      t0, 0x1DAA(t5)

    ;; 4. Roteamento e Volume do Mixer do CD-ROM
    li      t0, 2
    sb      t0, 0x1800(t5)      ; Index 2
    li      t0, 0x80
    sb      t0, 0x1802(t5)      ; Left  -> Left
    sb      zero, 0x1803(t5)    ; Left  -> Right = 0

    li      t0, 3
    sb      t0, 0x1800(t5)      ; Index 3
    sb      t0, 0x1801(t5)      ; Right -> Right
    sb      zero, 0x1802(t5)    ; Right -> Left = 0
    li      t0, 0x20
    sb      t0, 0x1803(t5)      ; Aplica alterações de volume

    ;; 5. Envia comando DEMUTE (0x0C) ao controlador do CD
    sb      zero, 0x1800(t5)    ; Index 0

WaitCD_Init:
    lbu     t0, 0x1800(t5)
    andi    t0, t0, 0x80
    bnez    t0, WaitCD_Init
    nop

    li      t0, 0x0C           ; ; Opcode Demute
    sb      t0, 0x1801(t5)
    jr      ra
    nop


; ------------------------------------------------------------
; PlayCDDA: Toca uma faixa de áudio especificada
; Entrada: $a0 = Número da Faixa em Hex/BCD (ex: 2 para Track 2)
; Call: li a0, 2 -> jal PlayCDDA
; ------------------------------------------------------------
PlayCDDA:
    lui     t5, 0x1F80

    ;; Espera o controlador de CD estar pronto
WaitCD_Play:
    lbu     t0, 0x1800(t5)
    andi    t0, t0, 0x80
    bnez    t0, WaitCD_Play
    nop

    ;; Envia a faixa recebida em $a0 para a FIFO de parâmetros
    sb      a0, 0x1802(t5)      ;; Parameter FIFO

    ;; Envia o comando PLAY (0x03)
    li      t0, 0x03            ;; Opcode Play
    sb      t0, 0x1801(t5)
    jr      ra
    nop


; ------------------------------------------------------------
; StopCDDA: Para a reprodução de áudio do CD
; Call: jal StopCDDA
; ------------------------------------------------------------
StopCDDA:
    lui     t5, 0x1F80

WaitCD_Stop:
    lbu     t0, 0x1800(t5)
    andi    t0, t0, 0x80
    bnez    t0, WaitCD_Stop
    nop

    li      t0, 0x09            ;; Opcode Pause (ou 0x08 para Stop)
    sb      t0, 0x1801(t5)
    jr      ra
    nop