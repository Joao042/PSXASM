.psx
.create "RelPSX\main.exe", 0x80010000-0x800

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

SCENE_LIST  equ 0x800A0000          ; refeita a cada frame
STATIC_LIST equ 0x800A1000          ; HUD fixo, enviado 1 vez
INIT_LIST   equ 0x800A2000          ; fundo da cena, enviado 1 vez
HUD_DYN     equ 0x800A3000          ; dígitos, só quando muda

.include "asm\macros.asm"

ProgramStart:
    lui     t3, 0x1F80              ; IO_BASE
    li      sp, 0x801FFF00

    jal     GpuInit
    nop

    li      s0, SCENE_LIST
    li      s1, 0                   ; X atual do triângulo
    li      s2, 0                   ; X anterior (para apagar)
    li      s7, 0                   ; contador de voltas (0..999)
    li      s6, 1                   ; flag HUD sujo (1 = desenhar 1ª vez)

    jal     SceneInit               ; monta fundo
    nop
    jal     BuildHudStatic          ; monta HUD fixo
    nop

    WaitVBlank
    li      a0, INIT_LIST           ; fundo -> HUD fixo (encadeados)
    jal     DmaSend
    nop

MainLoop:
    jal     BuildScene              ; imagem ativa: monta a cena (pode setar s6)
    nop

    beqz    s6, SkipHudBuild        ; <<< desvio: HUD só se mudou
    nop
    jal     BuildHudDyn
    nop
SkipHudBuild:

    WaitVBlank
    li      a0, SCENE_LIST
    jal     DmaSend
    nop

    beqz    s6, MainLoop            ; <<< desvio: nada a enviar do HUD
    nop
    li      a0, HUD_DYN
    jal     DmaSend                 ; ainda dentro do VBlank
    nop
    move    s6, zero                ; HUD limpo

    j       MainLoop
    nop

.include "asm\gpu.asm"
.include "asm\scene.asm"
.include "asm\hud.asm"
.include "asm\font.asm"

    .align 2048
ProgramEnd:
    .close