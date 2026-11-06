.psx
.create "RelPSX\demo2buf.exe", 0x80010000-0x800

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

.definelabel UserRam, 0x80020000

; offsets dentro de UserRam
CursorX   equ 0x104
CursorY   equ 0x108
V1X       equ 0x10C
V1Y       equ 0x110
Cliques   equ 0x114
Prev      equ 0x118
Back      equ 0x11C             ; buffer onde se desenha (0/1)
LineCnt   equ 0x120
PadBuf1   equ 0x200             ; 0x22 bytes
PadBuf2   equ 0x240             ; 0x22 bytes
Lines     equ 0x400             ; 8 bytes por linha (v1, v2 já empacotados)
MAXLINES  equ 256
SPEED     equ 2

; ============================================================
; Macros
; ============================================================
.macro WaitGPUIdle                          ; bit 28 (FIFO vazio) + bit 26 (pronto)
@@g:
    lw      t0, 0x1814(s0)
    nop
    lui     t1, 0x1400
    and     t0, t0, t1
    bne     t0, t1, @@g
    nop
.endmacro

; Espera o VBlank usando o evento da BIOS (a BIOS já trata o IRQ0, então
; consultar o I_STAT direto poderia nunca ver o bit). s6 = handle do evento.
.macro WaitVBlank
@@w:
    move    a0, s6
    li      t1, 0x0B                        ; B(0Bh) TestEvent
    li      t2, 0xB0
    jalr    t2
    nop
    beqz    v0, @@w
    nop
.endmacro

ProgramStart:
    lui     s0, 0x1F80                      ; IO_BASE
    li      sp, 0x801FFF00
    li      s1, UserRam

; ------------------------------------------------------------
; GPU: 320x240, 15 bits, NTSC. Display fica desligado até o 1º quadro.
; ------------------------------------------------------------
    li      t0, 0x00000000                  ; reset
    sw      t0, 0x1814(s0)
    li      t0, 0x08000001                  ; 320x240 NTSC 15 bits
    sw      t0, 0x1814(s0)
    li      t0, 0x06C60260                  ; H range
    sw      t0, 0x1814(s0)
    li      t0, 0x07040010                  ; V range: Y1=16, Y2=256
    sw      t0, 0x1814(s0)
    li      t0, 0x05000000                  ; display start (0,0)
    sw      t0, 0x1814(s0)
    li      t0, 0xE1000000                  ; draw mode padrão
    sw      t0, 0x1810(s0)

; ------------------------------------------------------------
; Variáveis
; ------------------------------------------------------------
    li      t0, 160
    sw      t0, CursorX(s1)
    li      t0, 120
    sw      t0, CursorY(s1)
    sw      zero, Cliques(s1)
    sw      zero, LineCnt(s1)
    li      t0, 4                           ; 4 = botão solto (bit 2 em 1)
    sw      t0, Prev(s1)
    li      t0, 1                           ; primeiro quadro desenha no buffer 1
    sw      t0, Back(s1)

; ------------------------------------------------------------
; Controle (BIOS). Buffers começam em FFh = nenhum botão.
; ------------------------------------------------------------
    li      t0, 0x80
    addiu   t1, s1, PadBuf1
@@fillpad:
    li      t2, 0xFF
    sb      t2, 0(t1)
    addiu   t1, t1, 1
    addiu   t0, t0, -1
    bnez    t0, @@fillpad
    nop

    addiu   a0, s1, PadBuf1                 ; InitPAD(buf1,size1,buf2,size2)
    li      a1, 0x22
    addiu   a2, s1, PadBuf2
    li      a3, 0x22
    li      t1, 0x12
    li      t2, 0xB0
    jalr    t2
    nop
    li      t1, 0x13                        ; StartPAD
    li      t2, 0xB0
    jalr    t2
    nop

; ------------------------------------------------------------
; Evento de VBlank da BIOS: OpenEvent(F2000003h, 0002h, 2000h, 0) + EnableEvent
; (valores de memória do PSX-SPX; confira na seção de eventos da BIOS)
; ------------------------------------------------------------
    li      a0, 0xF2000003
    li      a1, 0x0002
    li      a2, 0x2000
    move    a3, zero
    li      t1, 0x08                        ; B(08h) OpenEvent
    li      t2, 0xB0
    jalr    t2
    nop
    move    s6, v0
    move    a0, s6
    li      t1, 0x0C                        ; B(0Ch) EnableEvent
    li      t2, 0xB0
    jalr    t2
    nop

; ============================================================
; Loop principal: entrada -> desenha no back buffer -> VBlank -> troca
; ============================================================
MainLoop:
    jal     ReadInput
    nop
    jal     DrawFrame
    nop

    WaitVBlank

    lw      t0, Back(s1)
    nop
    li      t1, 0x05000000                  ; exibe o buffer 0 (Y=0)
    beqz    t0, @@show
    nop
    li      t1, 0x0503C000                  ; exibe o buffer 1 (Y=240)
@@show:
    sw      t1, 0x1814(s0)                  ; GP1(05h)
    li      t1, 0x03000000                  ; display on
    sw      t1, 0x1814(s0)
    xori    t0, t0, 1                       ; o outro vira back buffer
    sw      t0, Back(s1)

    j       MainLoop
    nop

; ============================================================
; ReadInput: move o cursor e registra os cliques (borda de descida do L1)
; ============================================================
ReadInput:
    lbu     t0, PadBuf1+2(s1)               ; direcionais
    lbu     t1, PadBuf1+3(s1)               ; outros botões
    lw      a0, CursorX(s1)
    lw      a1, CursorY(s1)
    nop

    andi    t2, t0, 0x20                    ; direita (0 = pressionado)
    bnez    t2, @@nr
    nop
    addiu   a0, a0, SPEED
@@nr:
    slti    t2, a0, 320
    bnez    t2, @@okx1
    nop
    li      a0, 319
@@okx1:
    andi    t2, t0, 0x80                    ; esquerda
    bnez    t2, @@nl
    nop
    addiu   a0, a0, -SPEED
@@nl:
    bgez    a0, @@okx2
    nop
    move    a0, zero
@@okx2:
    andi    t2, t0, 0x10                    ; cima
    bnez    t2, @@nu
    nop
    addiu   a1, a1, -SPEED
@@nu:
    bgez    a1, @@oky1
    nop
    move    a1, zero
@@oky1:
    andi    t2, t0, 0x40                    ; baixo
    bnez    t2, @@nd
    nop
    addiu   a1, a1, SPEED
@@nd:
    slti    t2, a1, 240
    bnez    t2, @@oky2
    nop
    li      a1, 239
@@oky2:
    sw      a0, CursorX(s1)
    sw      a1, CursorY(s1)

    ; ---- clique: L1 (bit 2 do 2º byte), só na transição solto -> pressionado ----
    andi    t2, t1, 0x04                    ; 0 = pressionado agora
    lw      t3, Prev(s1)
    nop
    sw      t2, Prev(s1)
    bnez    t2, @@done                      ; solto agora: nada a fazer
    nop
    beqz    t3, @@done                      ; já estava pressionado antes
    nop

    lw      t4, Cliques(s1)
    nop
    bnez    t4, @@second
    nop
    sw      a0, V1X(s1)                     ; 1º clique: guarda o vértice
    sw      a1, V1Y(s1)
    li      t4, 1
    sw      t4, Cliques(s1)
    j       @@done
    nop

@@second:                                   ; 2º clique: grava a linha na lista
    sw      zero, Cliques(s1)
    lw      t5, V1X(s1)
    lw      t6, V1Y(s1)
    nop
    andi    t5, t5, 0x7FF
    andi    t6, t6, 0x7FF
    sll     t6, t6, 16
    or      t5, t5, t6                      ; vértice 1 empacotado
    andi    t7, a0, 0x7FF
    andi    t8, a1, 0x7FF
    sll     t8, t8, 16
    or      t7, t7, t8                      ; vértice 2 empacotado
    lw      t8, LineCnt(s1)
    nop
    slti    t9, t8, MAXLINES
    beqz    t9, @@done                      ; lista cheia: ignora
    nop
    sll     t9, t8, 3
    addu    t9, t9, s1
    sw      t5, Lines(t9)
    sw      t7, Lines+4(t9)
    addiu   t8, t8, 1
    sw      t8, LineCnt(s1)
@@done:
    jr      ra
    nop

; ============================================================
; DrawFrame: configura o back buffer, limpa, redesenha linhas e cursor
;   s3 = Y base do buffer (0 ou 240)
; ============================================================
DrawFrame:
    lw      t0, Back(s1)
    nop
    move    s3, zero
    beqz    t0, @@b0
    nop
    li      s3, 240
@@b0:
    WaitGPUIdle                             ; E3..E5 só com a GPU ociosa

    sll     t1, s3, 10                      ; E3: topo-esquerda (0, Ybase)
    lui     t2, 0xE300
    or      t1, t1, t2
    sw      t1, 0x1810(s0)
    addiu   t1, s3, 239                     ; E4: baixo-direita (319, Ybase+239)
    sll     t1, t1, 10
    ori     t1, t1, 319
    lui     t2, 0xE400
    or      t1, t1, t2
    sw      t1, 0x1810(s0)
    sll     t1, s3, 11                      ; E5: offset (0, Ybase)
    lui     t2, 0xE500
    or      t1, t1, t2
    sw      t1, 0x1810(s0)

    li      t1, 0x02FF0CA0                  ; Fill roxo (ignora o offset: Y explícito)
    sw      t1, 0x1810(s0)
    sll     t1, s3, 16
    sw      t1, 0x1810(s0)
    li      t1, 0x00F00140                  ; 320x240
    sw      t1, 0x1810(s0)

    ; ---- linhas salvas ----
    lw      s4, LineCnt(s1)
    addiu   s5, s1, Lines
    nop
@@ln:
    beqz    s4, @@lnend
    nop
    WaitGPUIdle
    li      t1, 0x40FFFFFF                  ; linha mono branca opaca
    sw      t1, 0x1810(s0)
    lw      t1, 0(s5)
    lw      t2, 4(s5)
    nop
    sw      t1, 0x1810(s0)
    sw      t2, 0x1810(s0)
    addiu   s5, s5, 8
    addiu   s4, s4, -1
    j       @@ln
    nop
@@lnend:

    ; ---- marcador do 1º vértice pendente (quadrado 4x4 azul) ----
    lw      t4, Cliques(s1)
    nop
    beqz    t4, @@nomark
    nop
    lw      t5, V1X(s1)
    lw      t6, V1Y(s1)
    nop
    andi    t5, t5, 0x7FF
    andi    t6, t6, 0x7FF
    sll     t6, t6, 16
    or      t5, t5, t6
    WaitGPUIdle
    li      t1, 0x60FF0000                  ; retângulo variável, azul
    sw      t1, 0x1810(s0)
    sw      t5, 0x1810(s0)
    li      t1, 0x00040004
    sw      t1, 0x1810(s0)
@@nomark:

    ; ---- cursor: triângulo branco (0,0) (0,8) (6,4) relativo à posição ----
    lw      a0, CursorX(s1)
    lw      a1, CursorY(s1)
    nop
    WaitGPUIdle
    li      t1, 0x20FFFFFF
    sw      t1, 0x1810(s0)
    andi    t2, a0, 0x7FF                   ; v1 = (x, y)
    andi    t3, a1, 0x7FF
    sll     t3, t3, 16
    or      t2, t2, t3
    sw      t2, 0x1810(s0)
    addiu   t3, a1, 8                       ; v2 = (x, y+8)
    andi    t3, t3, 0x7FF
    sll     t3, t3, 16
    andi    t2, a0, 0x7FF
    or      t2, t2, t3
    sw      t2, 0x1810(s0)
    addiu   t2, a0, 6                       ; v3 = (x+6, y+4)
    andi    t2, t2, 0x7FF
    addiu   t3, a1, 4
    andi    t3, t3, 0x7FF
    sll     t3, t3, 16
    or      t2, t2, t3
    sw      t2, 0x1810(s0)

    WaitGPUIdle                             ; quadro completo antes da troca
    jr      ra
    nop

    .align 2048
ProgramEnd:
    .close