.psx
.create "RelPSX\vtest.exe", 0x80010000-0x800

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

; ============================================================
; Constantes (mude SCENE_H e HUD_H para alterar a altura)
; ============================================================
.definelabel SCREEN_W,  640
.definelabel SCENE_H,   128                 ; linhas da cena (até 208)
.definelabel HUD_H,     32                  ; linhas do HUD
.definelabel TOTAL_H,   SCENE_H+HUD_H       ; máx. prático: 240 (teórico 246)
.definelabel HUD_Y,     SCENE_H             ; primeira linha do HUD
.definelabel Y_MID,     0x88                ; meio padrão do NTSC

.definelabel GP1_08,    0x08000003          ; 640, 240 linhas, NTSC, 15 bits, sem interlace
.definelabel GP1_07,    0x07000000 | ((Y_MID+TOTAL_H/2)<<10) | (Y_MID-TOTAL_H/2)
.definelabel E4_TOTAL,  0xE4000000 | ((TOTAL_H-1)<<10) | (SCREEN_W-1)
.definelabel E4_SCENE,  0xE4000000 | ((SCENE_H-1)<<10) | (SCREEN_W-1)
.definelabel FILL_SCENE_SZ, (SCENE_H<<16) | SCREEN_W
.definelabel FILL_HUD_SZ,   (HUD_H<<16) | SCREEN_W

; triângulo animado (tudo dentro da cena)
.definelabel TRI_TOP,   10
.definelabel TRI_BOT,   SCENE_H-18
.definelabel TRI_W,     240
.definelabel FILL_H,    TRI_BOT-TRI_TOP+1   ; altura do Fill localizado
.definelabel STEP,      4                   ; pixels por frame
.definelabel X_LIMIT,   396                 ; x máx = 392 -> 392+240 = 632

; listas de comandos na RAM
.definelabel SCENE_LIST,  0x800A0000        ; refeita a cada frame
.definelabel STATIC_LIST, 0x800A1000        ; HUD fixo (1 vez)
.definelabel INIT_LIST,   0x800A2000        ; fundo da cena (1 vez)
.definelabel HUD_DYN,     0x800A3000        ; dígitos (só quando muda)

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

; segmento de letra: (x1,y1)-(x2,y2), 4 bits cada
.macro SEG,ax,ay,bx,by
    .dh ((ax)<<12)|((ay)<<8)|((bx)<<4)|(by)
.endmacro

; ============================================================
; Programa principal
; ============================================================
ProgramStart:
    lui     t3, 0x1F80                      ; IO_BASE (não use t3 em mais nada)
    li      sp, 0x801FFF00

    jal     GpuInit
    nop

    li      s0, SCENE_LIST
    li      s1, 0                           ; X atual do triângulo
    li      s2, 0                           ; X anterior (para apagar)
    li      s6, 1                           ; HUD sujo (1 = desenhar na 1ª vez)
    li      s7, 0                           ; contador de voltas (0..999)

    jal     SceneInit                       ; monta fundo da cena
    nop
    jal     BuildHudStatic                  ; monta HUD fixo
    nop

    WaitVBlank
    li      a0, INIT_LIST                   ; fundo -> HUD fixo (encadeados)
    jal     DmaSend
    nop

MainLoop:
    jal     BuildScene                      ; imagem ativa: CPU monta a cena
    nop                                     ; (pode setar s6)

    beqz    s6, SkipHudBuild                ; desvio: HUD só se mudou
    nop
    jal     BuildHudDyn
    nop
SkipHudBuild:

    WaitVBlank
    li      a0, SCENE_LIST
    jal     DmaSend                         ; desenha a cena no VBlank
    nop

    beqz    s6, MainLoop                    ; desvio: nada do HUD a enviar
    nop
    li      a0, HUD_DYN
    jal     DmaSend                         ; ainda dentro do VBlank
    nop
    move    s6, zero                        ; HUD limpo

    j       MainLoop
    nop

; ============================================================
; GpuInit: 640 x TOTAL_H, 15 bits, NTSC, DMA2 habilitado
; ============================================================
GpuInit:
    sw      zero, 0x1074(t3)                ; I_MASK = 0 (I_STAT continua sendo atualizado)
    li      t0, 0x00000000                  ; reset GPU
    sw      t0, 0x1814(t3)
    li      t0, 0x03000000                  ; display on
    sw      t0, 0x1814(t3)
    li      t0, 0x05000000                  ; display start (0,0)
    sw      t0, 0x1814(t3)
    li      t0, GP1_08                      ; 640 de largura
    sw      t0, 0x1814(t3)
    li      t0, 0x06C60260                  ; X1=260h, X2=C60h (640 pixels x 4 ciclos)
    sw      t0, 0x1814(t3)
    li      t0, GP1_07                      ; Y1/Y2 calculados de TOTAL_H
    sw      t0, 0x1814(t3)

    li      t0, 0xE1000000                  ; draw mode padrão (sem dither, sem interlace)
    sw      t0, 0x1810(t3)
    li      t0, 0xE3000000                  ; drawing area topo-esq (0,0)
    sw      t0, 0x1810(t3)
    li      t0, E4_TOTAL                    ; drawing area baixo-dir (639,TOTAL_H-1)
    sw      t0, 0x1810(t3)
    li      t0, 0xE5000000                  ; drawing offset (0,0)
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
; SceneInit (1 vez): Fill do fundo da cena -> aponta para STATIC_LIST
; ============================================================
SceneInit:
    li      t0, INIT_LIST
    li      t1, 0x030A1000                  ; 3 words, próximo = STATIC_LIST
    sw      t1, 0(t0)
    li      t1, 0x02300000                  ; Fill azul-escuro
    sw      t1, 4(t0)
    sw      zero, 8(t0)                     ; (0,0)
    li      t1, FILL_SCENE_SZ               ; 640 x SCENE_H
    sw      t1, 12(t0)
    jr      ra
    nop

; ============================================================
; BuildScene (por frame). Usa s0, s1, s2, s6, s7.
; Tudo aqui precisa ficar em Y < SCENE_H.
; ============================================================
BuildScene:
    ; P0 @00: Drawing Area limitado à cena (protege o HUD)
    li      t0, 0x010A0008
    sw      t0, 0x00(s0)
    li      t0, E4_SCENE
    sw      t0, 0x04(s0)

    ; P1 @08: Fill localizado, apaga só a caixa do triângulo anterior
    li      t0, 0x030A0018
    sw      t0, 0x08(s0)
    li      t0, 0x02300000                  ; mesma cor do fundo
    sw      t0, 0x0C(s0)
    andi    t1, s2, 0xFFF0                  ; x0 = xAnt AND NOT 0Fh
    lui     t2, TRI_TOP                     ; Y << 16
    or      t0, t1, t2
    sw      t0, 0x10(s0)
    addiu   t4, s2, TRI_W+15                ; xAnt + largura + 15
    andi    t4, t4, 0xFFF0                  ; x1 arredondado para cima
    subu    t4, t4, t1                      ; largura (múltipla de 16)
    lui     t2, FILL_H
    or      t0, t4, t2
    sw      t0, 0x14(s0)

    ; P2 @18: retângulo verde 64x20 em (10,10) (o Fill pode ter coberto)
    li      t0, 0x030A0028
    sw      t0, 0x18(s0)
    li      t0, 0x6000FF00
    sw      t0, 0x1C(s0)
    li      t0, 0x000A000A
    sw      t0, 0x20(s0)
    li      t0, 0x00140040                  ; altura 20, largura 64
    sw      t0, 0x24(s0)

    ; P3 @28: triângulo amarelo, fim da lista
    li      t0, 0x04FFFFFF
    sw      t0, 0x28(s0)
    li      t0, 0x2000FFFF                  ; cmd 20h, R=FF G=FF B=00
    sw      t0, 0x2C(s0)
    addiu   t0, s1, TRI_W/2                 ; V1 (x+TRI_W/2, TRI_TOP)
    lui     t1, TRI_TOP
    or      t0, t0, t1
    sw      t0, 0x30(s0)
    lui     t1, TRI_BOT
    or      t0, s1, t1                      ; V2 (x, TRI_BOT)
    sw      t0, 0x34(s0)
    addiu   t0, s1, TRI_W
    or      t0, t0, t1                      ; V3 (x+TRI_W, TRI_BOT)
    sw      t0, 0x38(s0)

    ; avança: guarda X anterior, x += STEP
    move    s2, s1
    addiu   s1, s1, STEP
    slti    t0, s1, X_LIMIT
    bnez    t0, @@ok
    nop
    li      s1, 0                           ; completou uma volta
    addiu   s7, s7, 1
    slti    t0, s7, 1000
    bnez    t0, @@sujo
    nop
    li      s7, 0
@@sujo:
    li      s6, 1                           ; contador mudou -> HUD sujo
@@ok:
    jr      ra
    nop

; ============================================================
; HUD fixo (1 vez)
; ============================================================
BuildHudStatic:
    addiu   sp, sp, -4
    sw      ra, 0(sp)

    li      s4, STATIC_LIST

    li      t0, 0x030A1010                  ; Fill cinza do HUD
    sw      t0, 0x00(s4)
    li      t0, 0x02404040
    sw      t0, 0x04(s4)
    li      t0, (HUD_Y<<16)
    sw      t0, 0x08(s4)
    li      t0, FILL_HUD_SZ
    sw      t0, 0x0C(s4)

    li      t0, 0x030A1020                  ; linha amarela separadora
    sw      t0, 0x10(s4)
    li      t0, 0x4000FFFF
    sw      t0, 0x14(s4)
    li      t0, (HUD_Y<<16)
    sw      t0, 0x18(s4)
    li      t0, (HUD_Y<<16)|(SCREEN_W-1)
    sw      t0, 0x1C(s4)
    addiu   s4, s4, 0x20

    li      s5, 0
    la      a0, Str1                        ; "LAPS"
    li      a1, 32
    li      a2, HUD_Y+6
    jal     PutString
    nop
    la      a0, Str2                        ; "DIRTY FILL"
    li      a1, 32
    li      a2, HUD_Y+18
    jal     PutString
    nop

    li      t0, 0x00FFFFFF                  ; fim da lista
    sw      t0, 0(s4)

    lw      ra, 0(sp)
    nop
    addiu   sp, sp, 4
    jr      ra
    nop

; ============================================================
; HUD dinâmico (só quando s6 = 1): 3 dígitos do contador s7
; ============================================================
BuildHudDyn:
    addiu   sp, sp, -4
    sw      ra, 0(sp)

    move    a0, s7                          ; valor -> "ddd"
    la      a1, DigBuf
    jal     ToDec3
    nop

    li      s4, HUD_DYN
    li      t0, 0x010A3008                  ; 1 word, próximo = primeira letra
    sw      t0, 0(s4)
    li      t0, E4_TOTAL                    ; Drawing Area volta a cobrir o HUD
    sw      t0, 4(s4)
    addiu   s4, s4, 8

    li      s5, 0                           ; cores recomeçam
    la      a0, DigBuf
    li      a1, 116                         ; logo após "LAPS" (32 + 4*20 + 4)
    li      a2, HUD_Y+6
    jal     PutString                       ; retângulo (apaga o antigo) + linhas
    nop

    li      t0, 0x00FFFFFF
    sw      t0, 0(s4)

    lw      ra, 0(sp)
    nop
    addiu   sp, sp, 4
    jr      ra
    nop

; a0 = valor 0..999, a1 = destino (4 bytes) -> "ddd",0
ToDec3:
    li      t0, 10
    divu    a0, t0
    mflo    a0
    mfhi    t1
    addiu   t1, t1, '0'
    sb      t1, 2(a1)                       ; unidade
    divu    a0, t0
    mflo    a0
    mfhi    t1
    addiu   t1, t1, '0'
    sb      t1, 1(a1)                       ; dezena
    addiu   a0, a0, '0'                     ; centena (valor < 1000)
    sb      a0, 0(a1)
    sb      zero, 3(a1)
    jr      ra
    nop

; ============================================================
; PutString
;   a0 = string   a1 = x   a2 = y
;   s4 = ponteiro de escrita da lista   s5 = contador de cor
;   Aceita A-Z, a-z (viram maiúsculas) e 0-9. Outros só avançam a posição.
;   Cada caractere = 1 pacote: retângulo 16x8 colorido + linhas pretas
;   (X dos glifos dobrado para compensar o pixel estreito de 640).
;   Usa t4-t9, v0, v1.
; ============================================================
PutString:
@@next:
    lbu     t4, 0(a0)
    addiu   a0, a0, 1
    beqz    t4, @@done
    nop
    addiu   t5, t4, -48                     ; dígito?
    sltiu   t6, t5, 10
    beqz    t6, @@notdig
    nop
    addiu   t4, t5, 26                      ; índices 26..35
    j       @@have
    nop
@@notdig:
    sltiu   t5, t4, 'a'
    bnez    t5, @@chk
    nop
    addiu   t4, t4, -32                     ; minúscula -> maiúscula
@@chk:
    addiu   t4, t4, -65                     ; 'A' = 0
    sltiu   t5, t4, 26
    beqz    t5, @@skip
    nop
@@have:
    sll     t4, t4, 2
    la      t5, GlyphTable
    addu    t5, t5, t4
    lw      t5, 0(t5)                       ; t5 = dados dos segmentos
    nop

    move    t6, s4                          ; t6 = endereço do header
    addiu   s4, s4, 4

    andi    t7, s5, 7                       ; cor de fundo = Palette[s5 & 7]
    sll     t7, t7, 2
    la      t8, Palette
    addu    t7, t7, t8
    lw      t7, 0(t7)
    nop
    addiu   s5, s5, 1
    lui     t8, 0x6000                      ; cmd 60h: retângulo variável opaco
    or      t7, t7, t8
    sw      t7, 0(s4)
    sll     t8, a2, 16
    or      t8, t8, a1
    sw      t8, 4(s4)
    li      t8, 0x00080010                  ; altura 8, largura 16
    sw      t8, 8(s4)
    addiu   s4, s4, 12                      ; 3 words

@@seg:
    lhu     t7, 0(t5)
    addiu   t5, t5, 2
    li      t9, 0xFFFF
    beq     t7, t9, @@endg
    nop

    srl     v0, t7, 12
    andi    v0, v0, 15                      ; x1
    sll     v0, v0, 1                       ; X dobrado
    srl     v1, t7, 8
    andi    v1, v1, 15                      ; y1
    addu    v0, v0, a1
    addu    v1, v1, a2
    sll     v1, v1, 16
    or      v0, v0, v1                      ; vértice 1

    srl     t8, t7, 4
    andi    t8, t8, 15                      ; x2
    sll     t8, t8, 1                       ; X dobrado
    andi    t9, t7, 15                      ; y2
    addu    t8, t8, a1
    addu    t9, t9, a2
    sll     t9, t9, 16
    or      t8, t8, t9                      ; vértice 2

    lui     t9, 0x4000                      ; linha preta opaca
    sw      t9, 0(s4)
    sw      v0, 4(s4)
    sw      t8, 8(s4)
    addiu   s4, s4, 12
    j       @@seg
    nop

@@endg:
    subu    t7, s4, t6
    addiu   t7, t7, -4
    srl     t7, t7, 2                       ; nº de words após o header
    sll     t7, t7, 24
    li      t8, 0x00FFFFFF
    and     t9, s4, t8                      ; próximo = fim deste pacote
    or      t7, t7, t9
    sw      t7, 0(t6)

@@skip:
    addiu   a1, a1, 20                      ; 16 da célula + 4 de espaço
    j       @@next
    nop
@@done:
    jr      ra
    nop

; ============================================================
; Dados
; ============================================================
    .align 4
Str1:   .asciiz "LAPS"
Str2:   .asciiz "DIRTY FILL"

    .align 4
DigBuf: .fill 4

    .align 4
Palette:
    .word 0x000000FF        ; vermelho
    .word 0x0000FFFF        ; amarelo
    .word 0x0000FF00        ; verde
    .word 0x00FFFF00        ; ciano
    .word 0x00FF8040        ; azul claro
    .word 0x00FF00FF        ; magenta
    .word 0x000080FF        ; laranja
    .word 0x00FFFFFF        ; branco

    .align 4
GlyphTable:
    .word GA, GB, GC, GD, GE, GF, GG, GH, GI, GJ, GK, GL, GM
    .word GN, GO, GP, GQ, GR, GS, GT, GU, GV, GW, GX, GY, GZ
    .word Gd0, Gd1, Gd2, Gd3, Gd4, Gd5, Gd6, Gd7, Gd8, Gd9

; grade da letra: x 1..5, y 1..6 (meio em y=3)
GA: SEG 1,1,1,6
    SEG 1,1,5,1
    SEG 5,1,5,6
    SEG 1,3,5,3
    .dh 0xFFFF
GB: SEG 1,1,1,6
    SEG 1,1,4,1
    SEG 4,1,5,2
    SEG 5,2,4,3
    SEG 1,3,4,3
    SEG 4,3,5,4
    SEG 5,4,5,5
    SEG 5,5,4,6
    SEG 1,6,4,6
    .dh 0xFFFF
GC: SEG 1,1,1,6
    SEG 1,1,5,1
    SEG 1,6,5,6
    .dh 0xFFFF
GD: SEG 1,1,1,6
    SEG 1,1,4,1
    SEG 4,1,5,2
    SEG 5,2,5,5
    SEG 5,5,4,6
    SEG 1,6,4,6
    .dh 0xFFFF
GE: SEG 1,1,1,6
    SEG 1,1,5,1
    SEG 1,3,4,3
    SEG 1,6,5,6
    .dh 0xFFFF
GF: SEG 1,1,1,6
    SEG 1,1,5,1
    SEG 1,3,4,3
    .dh 0xFFFF
GG: SEG 1,1,1,6
    SEG 1,1,5,1
    SEG 1,6,5,6
    SEG 5,6,5,3
    SEG 3,3,5,3
    .dh 0xFFFF
GH: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,3,5,3
    .dh 0xFFFF
GI: SEG 1,1,5,1
    SEG 3,1,3,6
    SEG 1,6,5,6
    .dh 0xFFFF
GJ: SEG 5,1,5,5
    SEG 5,5,4,6
    SEG 4,6,2,6
    SEG 2,6,1,5
    .dh 0xFFFF
GK: SEG 1,1,1,6
    SEG 1,3,5,1
    SEG 1,3,5,6
    .dh 0xFFFF
GL: SEG 1,1,1,6
    SEG 1,6,5,6
    .dh 0xFFFF
GM: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,1,3,3
    SEG 3,3,5,1
    .dh 0xFFFF
GN: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,1,5,6
    .dh 0xFFFF
GO: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,1,5,1
    SEG 1,6,5,6
    .dh 0xFFFF
GP: SEG 1,1,1,6
    SEG 1,1,5,1
    SEG 5,1,5,3
    SEG 1,3,5,3
    .dh 0xFFFF
GQ: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,1,5,1
    SEG 1,6,5,6
    SEG 3,4,5,6
    .dh 0xFFFF
GR: SEG 1,1,1,6
    SEG 1,1,5,1
    SEG 5,1,5,3
    SEG 1,3,5,3
    SEG 3,3,5,6
    .dh 0xFFFF
GS: SEG 1,1,5,1
    SEG 1,1,1,3
    SEG 1,3,5,3
    SEG 5,3,5,6
    SEG 1,6,5,6
    .dh 0xFFFF
GT: SEG 1,1,5,1
    SEG 3,1,3,6
    .dh 0xFFFF
GU: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,6,5,6
    .dh 0xFFFF
GV: SEG 1,1,3,6
    SEG 3,6,5,1
    .dh 0xFFFF
GW: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,6,3,4
    SEG 3,4,5,6
    .dh 0xFFFF
GX: SEG 1,1,5,6
    SEG 5,1,1,6
    .dh 0xFFFF
GY: SEG 1,1,3,3
    SEG 5,1,3,3
    SEG 3,3,3,6
    .dh 0xFFFF
GZ: SEG 1,1,5,1
    SEG 5,1,1,6
    SEG 1,6,5,6
    .dh 0xFFFF

Gd0: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,1,5,1
    SEG 1,6,5,6
    SEG 1,6,5,1
    .dh 0xFFFF
Gd1: SEG 3,1,3,6
    SEG 2,2,3,1
    SEG 1,6,5,6
    .dh 0xFFFF
Gd2: SEG 1,1,5,1
    SEG 5,1,5,3
    SEG 1,3,5,3
    SEG 1,3,1,6
    SEG 1,6,5,6
    .dh 0xFFFF
Gd3: SEG 1,1,5,1
    SEG 5,1,5,6
    SEG 1,3,5,3
    SEG 1,6,5,6
    .dh 0xFFFF
Gd4: SEG 1,1,1,3
    SEG 1,3,5,3
    SEG 5,1,5,6
    .dh 0xFFFF
Gd5: SEG 1,1,5,1
    SEG 1,1,1,3
    SEG 1,3,5,3
    SEG 5,3,5,6
    SEG 1,6,5,6
    .dh 0xFFFF
Gd6: SEG 1,1,5,1
    SEG 1,1,1,6
    SEG 1,3,5,3
    SEG 5,3,5,6
    SEG 1,6,5,6
    .dh 0xFFFF
Gd7: SEG 1,1,5,1
    SEG 5,1,3,6
    .dh 0xFFFF
Gd8: SEG 1,1,1,6
    SEG 5,1,5,6
    SEG 1,1,5,1
    SEG 1,3,5,3
    SEG 1,6,5,6
    .dh 0xFFFF
Gd9: SEG 1,1,5,1
    SEG 1,1,1,3
    SEG 5,1,5,6
    SEG 1,3,5,3
    SEG 1,6,5,6
    .dh 0xFFFF

    .align 2048
ProgramEnd:
    .close