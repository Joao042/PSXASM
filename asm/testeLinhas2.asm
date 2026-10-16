.psx
.create "RelPSX\testeLinhas2.exe", 0x80010000-0x800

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

    .macro WaitGPU
    @@w:
    lw      t0, 0x1814(t3)
    nop                         ; load delay slot
    lui     t1, 0x1000          ; bit 28
    and     t0, t0, t1
    beqz    t0, @@w
    nop
.endmacro

ProgramStart:


; ============================================================
; Inicializa��o da GPU
; ============================================================
    lui     t3, 0x1F80                  ; IO_BASE

    ; Reset GPU
    li      t0, 0x00000000
    sw      t0, 0x1814(t3)
    ; Display Enable
    li      t0, 0x03000000
    sw      t0, 0x1814(t3)
    ; Display Mode 320x240 16bpp NTSC
    li      t0, 0x08000027
    sw      t0, 0x1814(t3)
    ; H Display Range
    li      t0, 0x06C60260
    sw      t0, 0x1814(t3)
    ; V Display Range
    li      t0, 0x07042018
    sw      t0, 0x1814(t3)

    ; Texpage
    li      t0, 0xE1000400
    sw      t0, 0x1810(t3)
    ; Drawing Area TL
    li      t0, 0xE3000000
    sw      t0, 0x1810(t3)
    ; Drawing Area BR
    li      t0, 0xE403BD3F
    sw      t0, 0x1810(t3)
    ; Drawing Offset
    li      t0, 0xE5000000
    sw      t0, 0x1810(t3)

    li      sp, 0x801FFF00


    ;;dma

    li      s0, 0x800A0000          ; endereço do pacote na RAM (livre, fora do seu programa)

    li      t0, 0x04FFFFFF          ; header: 4 words, fim da lista
    sw      t0, 0(s0)
    li      t0, 0x20FF0000          ; triângulo flat opaco, azul
    sw      t0, 4(s0)
    li      t0, 0x000000A0          ; V1 (160,0)
    sw      t0, 8(s0)
    li      t0, 0x00EF0000          ; V2 (0,239)
    sw      t0, 12(s0)
    li      t0, 0x00EF013F          ; V3 (319,239)
    sw      t0, 16(s0)


    

; ============================================================
; Limpar tela (fundo preto)
; ============================================================

    li      t0, 0x02FF0CA0              ; Fill Rectangle, 
    sw      t0, 0x1810(t3)
    li      t0, 0x00000000              ; Top-left (0,0)
    sw      t0, 0x1810(t3)
    li      t0, 0x01E00280              ; Height=480, Width=640
    sw      t0, 0x1810(t3)

    li      t0, 0x020000FF              ; Fill Rectangle, vermelho
    sw      t0, 0x1810(t3)
    li      t0, 0x00000000              ; Top-left (0,0)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F00140              ; Height=240, Width=320
    sw      t0, 0x1810(t3)
    li      t0, 0x02FFFFFF              ; Fill Rectangle, branco
    sw      t0, 0x1810(t3)
    li      t0, 0x00000000              ; Top-left (0,0)
    sw      t0, 0x1810(t3)
    li      t0, 0x00F000A0              ; Height=240, Width=320
    sw      t0, 0x1810(t3)



; poligno

    li t0, 0x3AFF0000
    sw t0, 0x1810(t3)

    li t0, 0x00F00000 ; (x = 0,y =240)
    sw t0, 0x1810(t3)

    li t0, 0xFF000000; azul
    sw t0, 0x1810(t3)

   

    li t0, 0x000000A0 ; (x = 160, y = 0)
    sw t0, 0x1810(t3)

    li t0, 0xFFFFFFFF; branco
    sw t0, 0x1810(t3)

     

    li t0, 0x006400A0; (x= 160, y = 1000 )
    sw t0, 0x1810(t3)

    li t0, 0xFF000000; azul
    sw t0, 0x1810(t3)
    

    li t0, 0x00F00140 ;(x= 320, y = 240)
    sw t0, 0x1810(t3)

    
    li t0, 0xFF000000; azul
    sw t0, 0x1810(t3)

;linhas

    li t0, 0x40000000
    sw t0, 0x1810(t3)

    li t0, 0x00780000
    sw t0, 0x1810(t3)

    li t0, 0x00780140
    sw t0, 0x1810(t3)

    li t0, 0x4200FF00
    sw t0, 0x1810(t3)

    li t0, 0x00000000
    sw t0, 0x1810(t3)

    li t0, 0x00F00140
    sw t0, 0x1810(t3)

    WaitGPU
    ;polyline
    li t0, 0x4A00FFFF
    sw t0, 0x1810(t3)

    li t0, 0x000000A0 ; (x = 160, y = 0)
    sw t0, 0x1810(t3)

    li t0, 0x00780000 ; (x = 0, y = 160)
    sw t0, 0x1810(t3)

    li t0, 0x00F000A0 ; (x = 160, y = 240)
    sw t0, 0x1810(t3)

    li t0, 0x00780140 ; (x = 320, y = 120)
    sw t0, 0x1810(t3)

    li t0, 0x000000A0 ; (x = 160, y = 0)
    sw t0, 0x1810(t3)

    li t0, 0x55555555 ; TC
    sw t0, 0x1810(t3)

    ;retangulo

    li t0, 0x6000FF00
    sw t0, 0x1810(t3)
    li t0, 0x007800A0
    sw t0, 0x1810(t3)
    li t0, 0x01900190
    sw t0, 0x1810(t3)

    li t0, 0x7AFFFFFF
    sw t0, 0x1810(t3)
    li t0, 0x007800A0
    sw t0, 0x1810(t3)

    li t0, 0x6AFF00FF
    sw t0, 0x1810(t3)
    li t0, 0x007800A0
    sw t0, 0x1810(t3)


    ;copy retangulo vram to vram

    li t0, 0x80000000      ; VRAM -> VRAM
    sw t0, 0x1810(t3)
    li t0, 0x007800A0      ; origem  (X=160, Y=120)
    sw t0, 0x1810(t3)
    li t0, 0x00000000      ; destino (X=0,   Y=0)
    sw t0, 0x1810(t3)
    li t0, 0x007800A0      ; largura=160, altura=120
    sw t0, 0x1810(t3)


    ;;pegando da ram

    ;;configurando o dma
    li t0, 0x04000002
    sw t0, 0x1814(t3)

    lw t0, 0x10f0(t3)
    nop
    ori t0, t0, 0x0800
    sw t0, 0x10F0(t3)

    ;;lista
    sw s0, 0x10A0(t3)
    sw zero, 0x10A4(t3)
    li t0, 0x01000401
    sw t0, 0x10A8(t3)
 @@dmawait:
    lw   t0, 0x10A8(t3)
    nop
    lui  t1, 0x0100
    and  t0, t0, t1         ; bit 24 = DMA ainda ativo
    bnez t0, @@dmawait
    nop







    

    
    

    

    
    
   
    


; ============================================================
; Loop infinito
; ============================================================
InfLoop:
    j       InfLoop
    nop

    .align 2048
ProgramEnd:
    .close