.psx
.create "RelPSX\arranjo.exe", 0x80010000-0x800

    .org 0x80010000-0x800

    .db "PS-X EXE"
    .dw 0
    .dw 0
    .dw 0x80010000
    .dw 0xFFFFFFFF
    .dw 0x80010000
    .dw ProgramEnd-ProgramStart
    .dw 0
    .dw 0
    .dw 0
    .dw 0
    .dw 0x801FFF00

    .org 0x80010000

.definelabel SCENE_LIST,  0x800A0000        ; lista de comandos (refeita todo quadro)
.definelabel HOLD_FRAMES, 60                ; quadros parados em cada figura
.definelabel TOTAL_FRAMES, 64+HOLD_FRAMES   ; 64 de movimento + parada

; ============================================================
; Macros
; ============================================================
.macro WaitVBlank
    li      t0, 0xFFFFFFFE                  ; escrever 0 limpa o bit 0 (VBlank)
    sw      t0, 0x1070(t3)
@@v:
    lw      t0, 0x1070(t3)
    nop
    andi    t0, t0, 1
    beqz    t0, @@v
    nop
.endmacro

.macro WaitDMA2
@@d:
    lw      t0, 0x10A8(t3)
    nop
    lui     t1, 0x0100                      ; bit 24 = DMA ativo
    and     t0, t0, t1
    bnez    t0, @@d
    nop
.endmacro

.macro WaitGPUIdle
@@g:
    lw      t0, 0x1814(t3)
    nop
    lui     t1, 0x1400                      ; bit 28 (FIFO vazio) + bit 26 (pronto)
    and     t0, t0, t1
    bne     t0, t1, @@g
    nop
.endmacro

; ============================================================
; Programa principal
;   s1 = back buffer (0/1)   s2 = figura inicial (0..2)   s3 = quadro (0..TOTAL-1)
; ============================================================
ProgramStart:
    lui     t3, 0x1F80                      ; IO_BASE (não use t3 em mais nada)
    li      sp, 0x801FFF00

    jal     GpuInit
    nop

    li      s1, 1                           ; desenha no buffer 1, exibe o 0
    li      s2, 0                           ; começa no quadrado
    li      s3, 0

MainLoop:
    jal     BuildFrame                      ; monta a lista do back buffer
    nop
    li      a0, SCENE_LIST
    jal     DmaSend                         ; desenha e espera a GPU terminar
    nop

    WaitVBlank
    sll     t0, s1, 4                       ; ponteiro BufTab + s1*20
    sll     t1, s1, 2
    addu    t0, t0, t1
    la      t1, BufTab
    addu    t0, t0, t1
    lw      t1, 16(t0)                      ; GP1(05h) do back buffer
    nop
    sw      t1, 0x1814(t3)                  ; passa a exibi-lo
    li      t0, 0x03000000                  ; display on (repetir é inofensivo)
    sw      t0, 0x1814(t3)
    xori    s1, s1, 1                       ; o outro vira back buffer

    addiu   s3, s3, 1                       ; avança a animação
    slti    t0, s3, TOTAL_FRAMES
    bnez    t0, @@nochg
    nop
    li      s3, 0
    addiu   s2, s2, 1
    slti    t0, s2, 3
    bnez    t0, @@nochg
    nop
    li      s2, 0
@@nochg:
    j       MainLoop
    nop

; ============================================================
; GpuInit: 320x240, 15 bits, NTSC, DMA2 habilitado
; ============================================================
GpuInit:
    sw      zero, 0x1074(t3)                ; I_MASK = 0 (I_STAT continua sendo atualizado)
    li      t0, 0x00000000                  ; reset GPU (display fica desligado)
    sw      t0, 0x1814(t3)
    li      t0, 0x05000000                  ; display start (0,0)
    sw      t0, 0x1814(t3)
    li      t0, 0x08000001                  ; 320 de largura, 240 linhas, NTSC, 15 bits
    sw      t0, 0x1814(t3)
    li      t0, 0x06C60260                  ; X1=260h, X2=C60h
    sw      t0, 0x1814(t3)
    li      t0, 0x07040010                  ; Y1=16, Y2=256 (240 linhas)
    sw      t0, 0x1814(t3)
    li      t0, 0xE1000000                  ; draw mode padrão
    sw      t0, 0x1810(t3)

    li      t0, 0x04000002                  ; GP1(04h): DMA CPU->GPU
    sw      t0, 0x1814(t3)
    lw      t0, 0x10F0(t3)                  ; DPCR
    nop
    ori     t0, t0, 0x0800                  ; habilita o canal 2 (bit 11)
    sw      t0, 0x10F0(t3)
    jr      ra
    nop

; ============================================================
; DmaSend: a0 = endereço da lista. Dispara DMA2 e espera DMA + GPU.
; ============================================================
DmaSend:
    sw      a0, 0x10A0(t3)                  ; D2_MADR
    sw      zero, 0x10A4(t3)                ; D2_BCR (não usado em linked list)
    li      t0, 0x01000401                  ; linked list, RAM->GPU, start
    sw      t0, 0x10A8(t3)                  ; D2_CHCR
    WaitDMA2
    WaitGPUIdle
    jr      ra
    nop

; ============================================================
; SinLookup: a0 = ângulo (0..255, 64 = 90 graus) -> v0 = seno (1.0 = 0x1000)
;   cosseno(a) = SinLookup(a+64). Usa t0, t1, t2.
; ============================================================
SinLookup:
    andi    t0, a0, 0xFF
    andi    t1, t0, 0x3F                    ; i = a & 63
    andi    t2, t0, 0x40                    ; quadrante ímpar?
    beqz    t2, @@even
    nop
    li      t2, 64
    subu    t1, t2, t1                      ; 64 - i
@@even:
    sll     t1, t1, 1                       ; tabela de halfwords
    la      t2, SinTab
    addu    t1, t1, t2
    lh      v0, 0(t1)
    nop
    andi    t0, t0, 0x80                    ; metade inferior: seno negativo
    beqz    t0, @@pos
    nop
    subu    v0, zero, v0
@@pos:
    jr      ra
    nop

; ============================================================
; BuildFrame: monta a lista do quadro no back buffer s1
;   [E3,E4,E5] -> [Fill tela cheia] -> 4 triângulos flat
;   Usa s0, s4-s8, t0-t9, a0-a3.
; ============================================================
BuildFrame:
    addiu   sp, sp, -4
    sw      ra, 0(sp)

    ; ---- E = smoothstep(T) em 0..256, com T = min(s3, 64) ----
    move    t0, s3
    slti    t1, t0, 65
    bnez    t1, @@tok
    nop
    li      t0, 64
@@tok:
    mult    t0, t0
    mflo    t1                              ; T*T
    sll     t2, t0, 1
    li      t4, 192
    subu    t4, t4, t2                      ; 192 - 2T
    nop
    mult    t1, t4
    mflo    t1
    nop
    nop
    srl     s7, t1, 10                      ; E = T*T*(192-2T) >> 10

    ; ---- s5 = pose inicial, s6 = pose final (48 bytes por figura) ----
    sll     t0, s2, 5
    sll     t1, s2, 4
    addu    t0, t0, t1                      ; s2 * 48
    la      s5, Poses
    addu    s5, s5, t0
    addiu   t0, s2, 1
    slti    t1, t0, 3
    bnez    t1, @@nw
    nop
    li      t0, 0
@@nw:
    sll     t1, t0, 5
    sll     t2, t0, 4
    addu    t1, t1, t2
    la      s6, Poses
    addu    s6, s6, t1

    ; ---- prefixo da lista ----
    li      s0, SCENE_LIST
    li      t9, 0x00FFFFFF                  ; máscara de endereço (mantida em t9)
    sll     a3, s1, 4                       ; ponteiro BufTab + s1*20
    sll     t0, s1, 2
    addu    a3, a3, t0
    la      t0, BufTab
    addu    a3, a3, t0

    li      t0, 0x03000000                  ; pacote A: E3, E4, E5 (3 words)
    addiu   t1, s0, 16
    and     t1, t1, t9
    or      t0, t0, t1
    sw      t0, 0(s0)
    lw      t0, 0(a3)
    lw      t1, 4(a3)
    lw      t2, 8(a3)
    nop
    sw      t0, 4(s0)
    sw      t1, 8(s0)
    sw      t2, 12(s0)

    li      t0, 0x03000000                  ; pacote B: Fill de 320x240 (3 words)
    addiu   t1, s0, 32
    and     t1, t1, t9
    or      t0, t0, t1
    sw      t0, 16(s0)
    li      t0, 0x02281810                  ; fundo azul-escuro (B=28 G=18 R=10)
    sw      t0, 20(s0)
    lw      t0, 12(a3)                      ; Y do buffer (o Fill ignora o E5)
    nop
    sw      t0, 24(s0)
    li      t0, 0x00F00140                  ; altura 240, largura 320
    sw      t0, 28(s0)
    addiu   s0, s0, 32

    ; ---- 4 peças ----
    la      s8, PieceTab
    li      s4, 4

@@piece:
    ; x = x0 + ((x1-x0)*E >> 8)
    lw      t0, 0(s5)
    lw      t1, 0(s6)
    nop
    subu    t1, t1, t0
    mult    t1, s7
    mflo    t1
    nop
    nop
    sra     t1, t1, 8
    addu    t4, t0, t1                      ; t4 = x

    ; y
    lw      t0, 4(s5)
    lw      t1, 4(s6)
    nop
    subu    t1, t1, t0
    mult    t1, s7
    mflo    t1
    nop
    nop
    sra     t1, t1, 8
    addu    t5, t0, t1                      ; t5 = y

    ; ângulo, pelo caminho mais curto
    lw      t0, 8(s5)
    lw      t1, 8(s6)
    nop
    subu    t1, t1, t0
    andi    t1, t1, 0xFF
    slti    t2, t1, 129
    bnez    t2, @@dok
    nop
    addiu   t1, t1, -256
@@dok:
    mult    t1, s7
    mflo    t1
    nop
    nop
    sra     t1, t1, 8
    addu    t6, t0, t1
    andi    t6, t6, 0xFF                    ; t6 = ângulo

    move    a0, t6
    jal     SinLookup
    nop
    move    t7, v0                          ; t7 = sen
    addiu   a0, t6, 64
    jal     SinLookup
    nop
    move    t8, v0                          ; t8 = cos

    ; A = l*cos, B = l*sin (com arredondamento)
    lw      t0, 0(s8)                       ; cateto da peça
    nop
    mult    t0, t8
    mflo    t1
    nop
    nop
    mult    t0, t7
    mflo    t2
    nop
    addiu   t1, t1, 0x800
    sra     t1, t1, 12                      ; t1 = A
    addiu   t2, t2, 0x800
    sra     t2, t2, 12                      ; t2 = B

    ; header + comando/cor
    addiu   t0, s0, 20
    and     t0, t0, t9
    lui     a1, 0x0400                      ; 4 words após o header
    or      t0, t0, a1
    sw      t0, 0(s0)
    lw      t0, 4(s8)
    lui     a1, 0x2000                      ; comando 20h: triângulo flat opaco
    nop
    or      t0, t0, a1
    sw      t0, 4(s0)

    ; V0 = (x, y)
    andi    a0, t4, 0x7FF
    andi    a1, t5, 0x7FF
    sll     a1, a1, 16
    or      a0, a0, a1
    sw      a0, 8(s0)
    ; V1 = (x+A, y+B)
    addu    a0, t4, t1
    andi    a0, a0, 0x7FF
    addu    a1, t5, t2
    andi    a1, a1, 0x7FF
    sll     a1, a1, 16
    or      a0, a0, a1
    sw      a0, 12(s0)
    ; V2 = (x-B, y+A)
    subu    a0, t4, t2
    andi    a0, a0, 0x7FF
    addu    a1, t5, t1
    andi    a1, a1, 0x7FF
    sll     a1, a1, 16
    or      a0, a0, a1
    sw      a0, 16(s0)

    addiu   s0, s0, 20
    addiu   s5, s5, 12
    addiu   s6, s6, 12
    addiu   s8, s8, 8
    addiu   s4, s4, -1
    bnez    s4, @@piece
    nop

    li      t0, 0x04FFFFFF                  ; último pacote encerra a lista
    sw      t0, -20(s0)

    lw      ra, 0(sp)
    nop
    addiu   sp, sp, 4
    jr      ra
    nop

; ============================================================
; Dados
; ============================================================
    .align 4
; E3, E4, E5, Y do Fill, GP1(05h) -- 20 bytes por buffer
; buffer 0: Y=0..239    buffer 1: Y=240..479
BufTab:
    .word 0xE3000000, 0xE403BD3F, 0xE5000000, 0x00000000, 0x05000000
    .word 0xE303C000, 0xE4077D3F, 0xE5078000, 0x00F00000, 0x0503C000

; cateto (px) e cor BbGgRr de cada peça: L, M, S1, S2
PieceTab:
    .word 140, 0x00FF8020                   ; L  azul
    .word  99, 0x004040FF                   ; M  vermelho
    .word  70, 0x0040E040                   ; S1 verde
    .word  70, 0x0000E0F0                   ; S2 amarelo

; poses: x, y (vértice do ângulo reto), ângulo (0..255)
; ordem das peças: L, M, S1, S2
Poses:
    ; figura 0: quadrado 140x140
    .word  90,  50,   0
    .word 160, 120, 224
    .word 160, 190, 128
    .word 160, 190, 192
    ; figura 1: triângulo grande (base 280)
    .word 160, 190, 128
    .word 230, 120,  96
    .word 230, 190, 192
    .word 230, 190, 128
    ; figura 2: quatro peças separadas
    .word  20,  20,   0
    .word 240,  30,  32
    .word 150, 225, 128
    .word 220, 225, 192

; seno de 0 a 90 graus em 65 passos, 1.0 = 4096
SinTab:
    .dh 0,101,201,301,401,501,601,700,799,897,995,1092,1189,1285,1380,1474
    .dh 1567,1660,1751,1842,1931,2019,2106,2191,2276,2359,2440,2520,2598,2675,2751,2824
    .dh 2896,2966,3035,3102,3166,3229,3290,3349,3406,3461,3513,3564,3612,3659,3703,3745
    .dh 3784,3822,3857,3889,3920,3948,3973,3996,4017,4036,4052,4065,4076,4085,4091,4095,4096

    .align 2048
ProgramEnd:
    .close