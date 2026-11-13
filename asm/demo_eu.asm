.psx
.create "RelPSX\demo_eu.exe", 0x80010000-0x800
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

; Offsets em UserRam
CursorX   equ 0x104
CursorY   equ 0x108
Back      equ 0x11C             ; Buffer onde se desenha (0 ou 1)
PadBuf1   equ 0x200             ; 0x22 bytes
PadBuf2   equ 0x240             ; 0x22 bytes
SPEED     equ 5
PrevButton equ 0x118

.include "asm\Macros.asm"

ProgramStart:
    lui     s0, 0x1F80          ; IO_BASE
    li      sp, 0x801FFF00
    li      s1, UserRam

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

.include "asm\Inicializacao.asm"

; ============================================================
; Loop Principal: Lê Entrada -> Desenha no Back Buffer -> VBlank -> Swap
; ============================================================
main:
    jal     read
    nop
    jal     draw
    nop

    WaitVBlank                  ; Aguarda o início do VBlank

    lw      t0, Back(s1)
    nop
    li      t1, 0x05000000      ; Exibe buffer 0 (Y=0)
    beqz    t0, @@show
    nop
    li      t1, 0x0503C000      ; Exibe buffer 1 (Y=240)
@@show:
    sw      t1, 0x1814(s0)      ; GP1(05h) Display Area Start
    li      t1, 0x03000000      ; GP1(03h) Display Enable
    sw      t1, 0x1814(s0)
    xori    t0, t0, 1           ; Alterna o back buffer (0 vira 1, 1 vira 0)
    sw      t0, Back(s1)

    j       main
    nop

; ============================================================
; Rotina de Entrada (Pad)
; ============================================================
read:
    .include "asm\ControlSet.asm"
    jr      ra
    nop

; ============================================================
; Rotina de Desenho no Back Buffer
; ============================================================
draw:
    addiu   sp, sp, -4
    sw      ra, 0(sp)           ; Salva o endereço de retorno (ra) na pilha

    lw      t0, Back(s1)
    nop
    move    s3, zero
    beqz    t0, @@b0
    nop
    li      s3, 240
@@b0:
    WaitGPUIdle                 ; Aguarda GPU ociosa para comandos de área

    DrawArea                    ; Configura E3, E4 e offset E5 para s3
    ClearBackBuffer             ; Limpa o back buffer com a cor de fundo

    jal     UpdateSequence      ; v0 = endereço da Scene_X_DMA atual
    nop
    move    a0, v0
    jal     DmaSend             ; Envia a cena atual via DMA2
    nop

    .include "asm\HUD.asm"      ; Desenha o cursor

    WaitGPUIdle                 ; Garante que o desenho terminou antes do VBlank/flip
    lw      ra, 0(sp)           ; Restaura ra da pilha
    addiu   sp, sp, 4
    jr      ra
    nop

; ============================================================
; Sub-rotina DmaSend: envia a Linked-List cujo endereço está em a0
; ============================================================
DmaSend:
    lui     t3, 0x1F80              ; Garante IO_BASE em t3 (0x1F800000)

@@wait_gpu:
    lw      t0, 0x1814(t3)          ; Aguarda a GPU ficar pronta (GP1)
    nop
    lui     t1, 0x1400
    and     t0, t0, t1
    bne     t0, t1, @@wait_gpu
    nop

    li      t0, 0x04000002          ; GP1(04h): Direção do DMA = CPU -> GPU
    sw      t0, 0x1814(t3)

    lw      t0, 0x10F0(t3)          ; Lê DPCR (0x1F8010F0)
    nop
    ori     t0, t0, 0x0800          ; Habilita Canal 2 de DMA (bit 11)
    sw      t0, 0x10F0(t3)

    lui     t1, 0x1FFF
    ori     t1, t1, 0xFFFF
    and     t0, a0, t1              ; Converte a0 para endereço físico (24 bits)
    sw      t0, 0x10A0(t3)          ; D2_MADR = endereço inicial da lista
    sw      zero, 0x10A4(t3)        ; D2_BCR  = 0 (modo Linked-List)
    li      t0, 0x01000401          ; D2_CHCR = Start + Linked-List + RAM->GPU
    sw      t0, 0x10A8(t3)

@@wait_dma:
    lw      t0, 0x10A8(t3)          ; Aguarda o bit 24 (busy) do DMA2 zerar
    nop
    lui     t1, 0x0100
    and     t0, t0, t1
    bnez    t0, @@wait_dma
    nop

    jr      ra
    nop

    .org 0x800A0000
.include "asm\ArquivosdoErick.asm"
    .align 2048
ProgramEnd:
    .close
