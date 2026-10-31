; ============================================================
; Arquivo gerado automaticamente por png2asm.py
; Imagem original : dunas.png
; Resolução       : 16x16 polígonos
; Total polígonos : 256
; ============================================================

POLYGON_DATA_ADDR equ 0x80020000
OT_SIZE equ 1024
NUM_POLYGONS equ 256

; ------------------------------------------------------------
; Ordering Table (OT)
; Cada entrada aponta para o primeiro pacote da lista ligada
; 0xFFFFFF = Fim da lista
; ------------------------------------------------------------
OT_TABLE:
    .dw 0x8002021C
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x8002045C
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x8002069C
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x800208DC
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x80020B1C
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x80020D5C
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x80020F9C
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x800211DC
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x8002141C
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x8002165C
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x8002189C
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x80021ADC
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x80021D1C
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x80021F5C
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x8002219C
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x800223DC
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF
    .dw 0x00FFFFFF

; ------------------------------------------------------------
; Dados dos polígonos (cabeçalho da lista ligada + pacote)
; Cada polígono ocupa 9 palavras (36 bytes):
;   [0] Cabeçalho: [Endereço próximo | Tamanho]
;   [1] Comando GP0(0x38) + Cor0
;   [2] Vertex0 (Y<<16 | X)
;   [3] Cor1
;   [4] Vertex1
;   [5] Cor2
;   [6] Vertex2
;   [7] Cor3
;   [8] Vertex3
; ------------------------------------------------------------
    .org 0x80020000
POLYGON_DATA:
    .dw 0x08FFFFFF    ; Polígono 0 - Cabeçalho
    .dw 0x38003272    ; Polígono 0 - Comando + Cor0
    .dw 0x00000000    ; Polígono 0 - Vertex0
    .dw 0x00005F7D    ; Polígono 0 - Cor1
    .dw 0x0000000F    ; Polígono 0 - Vertex1
    .dw 0x00003EB5    ; Polígono 0 - Cor2
    .dw 0x000F000F    ; Polígono 0 - Vertex2
    .dw 0x00002E52    ; Polígono 0 - Cor3
    .dw 0x000F0000    ; Polígono 0 - Vertex3
    .dw 0x08020000    ; Polígono 1 - Cabeçalho
    .dw 0x38005B39    ; Polígono 1 - Comando + Cor0
    .dw 0x00000010    ; Polígono 1 - Vertex0
    .dw 0x00005270    ; Polígono 1 - Cor1
    .dw 0x0000001F    ; Polígono 1 - Vertex1
    .dw 0x00003E95    ; Polígono 1 - Cor2
    .dw 0x000F001F    ; Polígono 1 - Vertex2
    .dw 0x00002631    ; Polígono 1 - Cor3
    .dw 0x000F0010    ; Polígono 1 - Vertex3
    .dw 0x08020024    ; Polígono 2 - Cabeçalho
    .dw 0x380066B0    ; Polígono 2 - Comando + Cor0
    .dw 0x00000020    ; Polígono 2 - Vertex0
    .dw 0x00007337    ; Polígono 2 - Cor1
    .dw 0x0000002F    ; Polígono 2 - Vertex1
    .dw 0x0000635A    ; Polígono 2 - Cor2
    .dw 0x000F002F    ; Polígono 2 - Vertex2
    .dw 0x00003652    ; Polígono 2 - Cor3
    .dw 0x000F0020    ; Polígono 2 - Vertex3
    .dw 0x08020048    ; Polígono 3 - Cabeçalho
    .dw 0x38007B56    ; Polígono 3 - Comando + Cor0
    .dw 0x00000030    ; Polígono 3 - Vertex0
    .dw 0x000072CD    ; Polígono 3 - Cor1
    .dw 0x0000003F    ; Polígono 3 - Vertex1
    .dw 0x00007B32    ; Polígono 3 - Cor2
    .dw 0x000F003F    ; Polígono 3 - Vertex2
    .dw 0x00003274    ; Polígono 3 - Cor3
    .dw 0x000F0030    ; Polígono 3 - Vertex3
    .dw 0x0802006C    ; Polígono 4 - Cabeçalho
    .dw 0x38006AAA    ; Polígono 4 - Comando + Cor0
    .dw 0x00000040    ; Polígono 4 - Vertex0
    .dw 0x000036B4    ; Polígono 4 - Cor1
    .dw 0x0000004F    ; Polígono 4 - Vertex1
    .dw 0x000045CD    ; Polígono 4 - Cor2
    .dw 0x000F004F    ; Polígono 4 - Vertex2
    .dw 0x00007B32    ; Polígono 4 - Cor3
    .dw 0x000F0040    ; Polígono 4 - Vertex3
    .dw 0x08020090    ; Polígono 5 - Cabeçalho
    .dw 0x380025EE    ; Polígono 5 - Comando + Cor0
    .dw 0x00000050    ; Polígono 5 - Vertex0
    .dw 0x00007B31    ; Polígono 5 - Cor1
    .dw 0x0000005F    ; Polígono 5 - Vertex1
    .dw 0x00001D51    ; Polígono 5 - Cor2
    .dw 0x000F005F    ; Polígono 5 - Vertex2
    .dw 0x000014AB    ; Polígono 5 - Cor3
    .dw 0x000F0050    ; Polígono 5 - Vertex3
    .dw 0x080200B4    ; Polígono 6 - Cabeçalho
    .dw 0x38007B31    ; Polígono 6 - Comando + Cor0
    .dw 0x00000060    ; Polígono 6 - Vertex0
    .dw 0x0000770F    ; Polígono 6 - Cor1
    .dw 0x0000006F    ; Polígono 6 - Vertex1
    .dw 0x000039D3    ; Polígono 6 - Cor2
    .dw 0x000F006F    ; Polígono 6 - Vertex2
    .dw 0x00002594    ; Polígono 6 - Cor3
    .dw 0x000F0060    ; Polígono 6 - Vertex3
    .dw 0x080200D8    ; Polígono 7 - Cabeçalho
    .dw 0x38007B0F    ; Polígono 7 - Comando + Cor0
    .dw 0x00000070    ; Polígono 7 - Vertex0
    .dw 0x00007B0F    ; Polígono 7 - Cor1
    .dw 0x0000007F    ; Polígono 7 - Vertex1
    .dw 0x00007B31    ; Polígono 7 - Cor2
    .dw 0x000F007F    ; Polígono 7 - Vertex2
    .dw 0x000039F3    ; Polígono 7 - Cor3
    .dw 0x000F0070    ; Polígono 7 - Vertex3
    .dw 0x080200FC    ; Polígono 8 - Cabeçalho
    .dw 0x38007B0F    ; Polígono 8 - Comando + Cor0
    .dw 0x00000080    ; Polígono 8 - Vertex0
    .dw 0x00007B0F    ; Polígono 8 - Cor1
    .dw 0x0000008F    ; Polígono 8 - Vertex1
    .dw 0x00003EF5    ; Polígono 8 - Cor2
    .dw 0x000F008F    ; Polígono 8 - Vertex2
    .dw 0x0000770F    ; Polígono 8 - Cor3
    .dw 0x000F0080    ; Polígono 8 - Vertex3
    .dw 0x08020120    ; Polígono 9 - Cabeçalho
    .dw 0x38007B0F    ; Polígono 9 - Comando + Cor0
    .dw 0x00000090    ; Polígono 9 - Vertex0
    .dw 0x00007B10    ; Polígono 9 - Cor1
    .dw 0x0000009F    ; Polígono 9 - Vertex1
    .dw 0x0000770F    ; Polígono 9 - Cor2
    .dw 0x000F009F    ; Polígono 9 - Vertex2
    .dw 0x000056D0    ; Polígono 9 - Cor3
    .dw 0x000F0090    ; Polígono 9 - Vertex3
    .dw 0x08020144    ; Polígono 10 - Cabeçalho
    .dw 0x38007B10    ; Polígono 10 - Comando + Cor0
    .dw 0x000000A0    ; Polígono 10 - Vertex0
    .dw 0x00007B10    ; Polígono 10 - Cor1
    .dw 0x000000AF    ; Polígono 10 - Vertex1
    .dw 0x00007B30    ; Polígono 10 - Cor2
    .dw 0x000F00AF    ; Polígono 10 - Vertex2
    .dw 0x0000770E    ; Polígono 10 - Cor3
    .dw 0x000F00A0    ; Polígono 10 - Vertex3
    .dw 0x08020168    ; Polígono 11 - Cabeçalho
    .dw 0x38007B10    ; Polígono 11 - Comando + Cor0
    .dw 0x000000B0    ; Polígono 11 - Vertex0
    .dw 0x00007B10    ; Polígono 11 - Cor1
    .dw 0x000000BF    ; Polígono 11 - Vertex1
    .dw 0x00007B30    ; Polígono 11 - Cor2
    .dw 0x000F00BF    ; Polígono 11 - Vertex2
    .dw 0x00007B30    ; Polígono 11 - Cor3
    .dw 0x000F00B0    ; Polígono 11 - Vertex3
    .dw 0x0802018C    ; Polígono 12 - Cabeçalho
    .dw 0x38007B10    ; Polígono 12 - Comando + Cor0
    .dw 0x000000C0    ; Polígono 12 - Vertex0
    .dw 0x00007B30    ; Polígono 12 - Cor1
    .dw 0x000000CF    ; Polígono 12 - Vertex1
    .dw 0x00007B30    ; Polígono 12 - Cor2
    .dw 0x000F00CF    ; Polígono 12 - Vertex2
    .dw 0x00007B30    ; Polígono 12 - Cor3
    .dw 0x000F00C0    ; Polígono 12 - Vertex3
    .dw 0x080201B0    ; Polígono 13 - Cabeçalho
    .dw 0x38007B30    ; Polígono 13 - Comando + Cor0
    .dw 0x000000D0    ; Polígono 13 - Vertex0
    .dw 0x00007B31    ; Polígono 13 - Cor1
    .dw 0x000000DF    ; Polígono 13 - Vertex1
    .dw 0x00007B31    ; Polígono 13 - Cor2
    .dw 0x000F00DF    ; Polígono 13 - Vertex2
    .dw 0x00007B31    ; Polígono 13 - Cor3
    .dw 0x000F00D0    ; Polígono 13 - Vertex3
    .dw 0x080201D4    ; Polígono 14 - Cabeçalho
    .dw 0x38007B31    ; Polígono 14 - Comando + Cor0
    .dw 0x000000E0    ; Polígono 14 - Vertex0
    .dw 0x00007B31    ; Polígono 14 - Cor1
    .dw 0x000000EF    ; Polígono 14 - Vertex1
    .dw 0x00007B52    ; Polígono 14 - Cor2
    .dw 0x000F00EF    ; Polígono 14 - Vertex2
    .dw 0x00007B31    ; Polígono 14 - Cor3
    .dw 0x000F00E0    ; Polígono 14 - Vertex3
    .dw 0x080201F8    ; Polígono 15 - Cabeçalho
    .dw 0x38007B31    ; Polígono 15 - Comando + Cor0
    .dw 0x000000F0    ; Polígono 15 - Vertex0
    .dw 0x00007B11    ; Polígono 15 - Cor1
    .dw 0x000000FF    ; Polígono 15 - Vertex1
    .dw 0x00007B32    ; Polígono 15 - Cor2
    .dw 0x000F00FF    ; Polígono 15 - Vertex2
    .dw 0x00007B52    ; Polígono 15 - Cor3
    .dw 0x000F00F0    ; Polígono 15 - Vertex3
    .dw 0x08FFFFFF    ; Polígono 16 - Cabeçalho
    .dw 0x38001AD6    ; Polígono 16 - Comando + Cor0
    .dw 0x00100000    ; Polígono 16 - Vertex0
    .dw 0x00003294    ; Polígono 16 - Cor1
    .dw 0x0010000F    ; Polígono 16 - Vertex1
    .dw 0x000036D5    ; Polígono 16 - Cor2
    .dw 0x001F000F    ; Polígono 16 - Vertex2
    .dw 0x000026D6    ; Polígono 16 - Cor3
    .dw 0x001F0000    ; Polígono 16 - Vertex3
    .dw 0x08020240    ; Polígono 17 - Cabeçalho
    .dw 0x38002A32    ; Polígono 17 - Comando + Cor0
    .dw 0x00100010    ; Polígono 17 - Vertex0
    .dw 0x000039EF    ; Polígono 17 - Cor1
    .dw 0x0010001F    ; Polígono 17 - Vertex1
    .dw 0x000073BE    ; Polígono 17 - Cor2
    .dw 0x001F001F    ; Polígono 17 - Vertex2
    .dw 0x00001DED    ; Polígono 17 - Cor3
    .dw 0x001F0010    ; Polígono 17 - Vertex3
    .dw 0x08020264    ; Polígono 18 - Cabeçalho
    .dw 0x38002DEE    ; Polígono 18 - Comando + Cor0
    .dw 0x00100020    ; Polígono 18 - Vertex0
    .dw 0x00005739    ; Polígono 18 - Cor1
    .dw 0x0010002F    ; Polígono 18 - Vertex1
    .dw 0x00004F18    ; Polígono 18 - Cor2
    .dw 0x001F002F    ; Polígono 18 - Vertex2
    .dw 0x000077DF    ; Polígono 18 - Cor3
    .dw 0x001F0020    ; Polígono 18 - Vertex3
    .dw 0x08020288    ; Polígono 19 - Cabeçalho
    .dw 0x38004251    ; Polígono 19 - Comando + Cor0
    .dw 0x00100030    ; Polígono 19 - Vertex0
    .dw 0x00007B32    ; Polígono 19 - Cor1
    .dw 0x0010003F    ; Polígono 19 - Vertex1
    .dw 0x00003E8F    ; Polígono 19 - Cor2
    .dw 0x001F003F    ; Polígono 19 - Vertex2
    .dw 0x00004A91    ; Polígono 19 - Cor3
    .dw 0x001F0030    ; Polígono 19 - Vertex3
    .dw 0x080202AC    ; Polígono 20 - Cabeçalho
    .dw 0x38007B32    ; Polígono 20 - Comando + Cor0
    .dw 0x00100040    ; Polígono 20 - Vertex0
    .dw 0x00002D4B    ; Polígono 20 - Cor1
    .dw 0x0010004F    ; Polígono 20 - Vertex1
    .dw 0x00002DF5    ; Polígono 20 - Cor2
    .dw 0x001F004F    ; Polígono 20 - Vertex2
    .dw 0x00007F33    ; Polígono 20 - Cor3
    .dw 0x001F0040    ; Polígono 20 - Vertex3
    .dw 0x080202D0    ; Polígono 21 - Cabeçalho
    .dw 0x3800250C    ; Polígono 21 - Comando + Cor0
    .dw 0x00100050    ; Polígono 21 - Vertex0
    .dw 0x0000212E    ; Polígono 21 - Cor1
    .dw 0x0010005F    ; Polígono 21 - Vertex1
    .dw 0x00006B2B    ; Polígono 21 - Cor2
    .dw 0x001F005F    ; Polígono 21 - Vertex2
    .dw 0x00004236    ; Polígono 21 - Cor3
    .dw 0x001F0050    ; Polígono 21 - Vertex3
    .dw 0x080202F4    ; Polígono 22 - Cabeçalho
    .dw 0x38001D51    ; Polígono 22 - Comando + Cor0
    .dw 0x00100060    ; Polígono 22 - Vertex0
    .dw 0x00002DB6    ; Polígono 22 - Cor1
    .dw 0x0010006F    ; Polígono 22 - Vertex1
    .dw 0x0000734D    ; Polígono 22 - Cor2
    .dw 0x001F006F    ; Polígono 22 - Vertex2
    .dw 0x00006F6D    ; Polígono 22 - Cor3
    .dw 0x001F0060    ; Polígono 22 - Vertex3
    .dw 0x08020318    ; Polígono 23 - Cabeçalho
    .dw 0x380029B6    ; Polígono 23 - Comando + Cor0
    .dw 0x00100070    ; Polígono 23 - Vertex0
    .dw 0x0000739D    ; Polígono 23 - Cor1
    .dw 0x0010007F    ; Polígono 23 - Vertex1
    .dw 0x0000316A    ; Polígono 23 - Cor2
    .dw 0x001F007F    ; Polígono 23 - Vertex2
    .dw 0x00004A8B    ; Polígono 23 - Cor3
    .dw 0x001F0070    ; Polígono 23 - Vertex3
    .dw 0x0802033C    ; Polígono 24 - Cabeçalho
    .dw 0x380077BC    ; Polígono 24 - Comando + Cor0
    .dw 0x00100080    ; Polígono 24 - Vertex0
    .dw 0x00004AD1    ; Polígono 24 - Cor1
    .dw 0x0010008F    ; Polígono 24 - Vertex1
    .dw 0x0000418D    ; Polígono 24 - Cor2
    .dw 0x001F008F    ; Polígono 24 - Vertex2
    .dw 0x00000D70    ; Polígono 24 - Cor3
    .dw 0x001F0080    ; Polígono 24 - Vertex3
    .dw 0x08020360    ; Polígono 25 - Cabeçalho
    .dw 0x38007B12    ; Polígono 25 - Comando + Cor0
    .dw 0x00100090    ; Polígono 25 - Vertex0
    .dw 0x0000770F    ; Polígono 25 - Cor1
    .dw 0x0010009F    ; Polígono 25 - Vertex1
    .dw 0x0000210D    ; Polígono 25 - Cor2
    .dw 0x001F009F    ; Polígono 25 - Vertex2
    .dw 0x00001D0A    ; Polígono 25 - Cor3
    .dw 0x001F0090    ; Polígono 25 - Vertex3
    .dw 0x08020384    ; Polígono 26 - Cabeçalho
    .dw 0x3800770E    ; Polígono 26 - Comando + Cor0
    .dw 0x001000A0    ; Polígono 26 - Vertex0
    .dw 0x00007B30    ; Polígono 26 - Cor1
    .dw 0x001000AF    ; Polígono 26 - Vertex1
    .dw 0x000046EF    ; Polígono 26 - Cor2
    .dw 0x001F00AF    ; Polígono 26 - Vertex2
    .dw 0x000014CB    ; Polígono 26 - Cor3
    .dw 0x001F00A0    ; Polígono 26 - Vertex3
    .dw 0x080203A8    ; Polígono 27 - Cabeçalho
    .dw 0x38007B30    ; Polígono 27 - Comando + Cor0
    .dw 0x001000B0    ; Polígono 27 - Vertex0
    .dw 0x00007B30    ; Polígono 27 - Cor1
    .dw 0x001000BF    ; Polígono 27 - Vertex1
    .dw 0x00007F51    ; Polígono 27 - Cor2
    .dw 0x001F00BF    ; Polígono 27 - Vertex2
    .dw 0x00004A8B    ; Polígono 27 - Cor3
    .dw 0x001F00B0    ; Polígono 27 - Vertex3
    .dw 0x080203CC    ; Polígono 28 - Cabeçalho
    .dw 0x38007B30    ; Polígono 28 - Comando + Cor0
    .dw 0x001000C0    ; Polígono 28 - Vertex0
    .dw 0x00007B30    ; Polígono 28 - Cor1
    .dw 0x001000CF    ; Polígono 28 - Vertex1
    .dw 0x00007B51    ; Polígono 28 - Cor2
    .dw 0x001F00CF    ; Polígono 28 - Vertex2
    .dw 0x00007B52    ; Polígono 28 - Cor3
    .dw 0x001F00C0    ; Polígono 28 - Vertex3
    .dw 0x080203F0    ; Polígono 29 - Cabeçalho
    .dw 0x38007B31    ; Polígono 29 - Comando + Cor0
    .dw 0x001000D0    ; Polígono 29 - Vertex0
    .dw 0x00007B31    ; Polígono 29 - Cor1
    .dw 0x001000DF    ; Polígono 29 - Vertex1
    .dw 0x00007B52    ; Polígono 29 - Cor2
    .dw 0x001F00DF    ; Polígono 29 - Vertex2
    .dw 0x00007B52    ; Polígono 29 - Cor3
    .dw 0x001F00D0    ; Polígono 29 - Vertex3
    .dw 0x08020414    ; Polígono 30 - Cabeçalho
    .dw 0x38007B31    ; Polígono 30 - Comando + Cor0
    .dw 0x001000E0    ; Polígono 30 - Vertex0
    .dw 0x00007B52    ; Polígono 30 - Cor1
    .dw 0x001000EF    ; Polígono 30 - Vertex1
    .dw 0x00007B53    ; Polígono 30 - Cor2
    .dw 0x001F00EF    ; Polígono 30 - Vertex2
    .dw 0x00007B52    ; Polígono 30 - Cor3
    .dw 0x001F00E0    ; Polígono 30 - Vertex3
    .dw 0x08020438    ; Polígono 31 - Cabeçalho
    .dw 0x38007B52    ; Polígono 31 - Comando + Cor0
    .dw 0x001000F0    ; Polígono 31 - Vertex0
    .dw 0x00007B32    ; Polígono 31 - Cor1
    .dw 0x001000FF    ; Polígono 31 - Vertex1
    .dw 0x00007B53    ; Polígono 31 - Cor2
    .dw 0x001F00FF    ; Polígono 31 - Vertex2
    .dw 0x00007B53    ; Polígono 31 - Cor3
    .dw 0x001F00F0    ; Polígono 31 - Vertex3
    .dw 0x08FFFFFF    ; Polígono 32 - Cabeçalho
    .dw 0x38001F39    ; Polígono 32 - Comando + Cor0
    .dw 0x00200000    ; Polígono 32 - Vertex0
    .dw 0x00003293    ; Polígono 32 - Cor1
    .dw 0x0020000F    ; Polígono 32 - Vertex1
    .dw 0x00000F19    ; Polígono 32 - Cor2
    .dw 0x002F000F    ; Polígono 32 - Vertex2
    .dw 0x0000033A    ; Polígono 32 - Cor3
    .dw 0x002F0000    ; Polígono 32 - Vertex3
    .dw 0x08020480    ; Polígono 33 - Cabeçalho
    .dw 0x380021EE    ; Polígono 33 - Comando + Cor0
    .dw 0x00200010    ; Polígono 33 - Vertex0
    .dw 0x000052D8    ; Polígono 33 - Cor1
    .dw 0x0020001F    ; Polígono 33 - Vertex1
    .dw 0x00005317    ; Polígono 33 - Cor2
    .dw 0x002F001F    ; Polígono 33 - Vertex2
    .dw 0x00000AB6    ; Polígono 33 - Cor3
    .dw 0x002F0010    ; Polígono 33 - Vertex3
    .dw 0x080204A4    ; Polígono 34 - Cabeçalho
    .dw 0x38004EB8    ; Polígono 34 - Comando + Cor0
    .dw 0x00200020    ; Polígono 34 - Vertex0
    .dw 0x000073BE    ; Polígono 34 - Cor1
    .dw 0x0020002F    ; Polígono 34 - Vertex1
    .dw 0x00001AD4    ; Polígono 34 - Cor2
    .dw 0x002F002F    ; Polígono 34 - Vertex2
    .dw 0x00005737    ; Polígono 34 - Cor3
    .dw 0x002F0020    ; Polígono 34 - Vertex3
    .dw 0x080204C8    ; Polígono 35 - Cabeçalho
    .dw 0x3800737B    ; Polígono 35 - Comando + Cor0
    .dw 0x00200030    ; Polígono 35 - Vertex0
    .dw 0x0000326E    ; Polígono 35 - Cor1
    .dw 0x0020003F    ; Polígono 35 - Vertex1
    .dw 0x00001F18    ; Polígono 35 - Cor2
    .dw 0x002F003F    ; Polígono 35 - Vertex2
    .dw 0x000002B2    ; Polígono 35 - Cor3
    .dw 0x002F0030    ; Polígono 35 - Vertex3
    .dw 0x080204EC    ; Polígono 36 - Cabeçalho
    .dw 0x380056F0    ; Polígono 36 - Comando + Cor0
    .dw 0x00200040    ; Polígono 36 - Vertex0
    .dw 0x000039D3    ; Polígono 36 - Cor1
    .dw 0x0020004F    ; Polígono 36 - Vertex1
    .dw 0x0000630A    ; Polígono 36 - Cor2
    .dw 0x002F004F    ; Polígono 36 - Vertex2
    .dw 0x000016F6    ; Polígono 36 - Cor3
    .dw 0x002F0040    ; Polígono 36 - Vertex3
    .dw 0x08020510    ; Polígono 37 - Cabeçalho
    .dw 0x38003E56    ; Polígono 37 - Comando + Cor0
    .dw 0x00200050    ; Polígono 37 - Vertex0
    .dw 0x00006F4B    ; Polígono 37 - Cor1
    .dw 0x0020005F    ; Polígono 37 - Vertex1
    .dw 0x00001DF2    ; Polígono 37 - Cor2
    .dw 0x002F005F    ; Polígono 37 - Vertex2
    .dw 0x00006B29    ; Polígono 37 - Cor3
    .dw 0x002F0050    ; Polígono 37 - Vertex3
    .dw 0x08020534    ; Polígono 38 - Cabeçalho
    .dw 0x38005AC9    ; Polígono 38 - Comando + Cor0
    .dw 0x00200060    ; Polígono 38 - Vertex0
    .dw 0x00006F4C    ; Polígono 38 - Cor1
    .dw 0x0020006F    ; Polígono 38 - Vertex1
    .dw 0x000021B1    ; Polígono 38 - Cor2
    .dw 0x002F006F    ; Polígono 38 - Vertex2
    .dw 0x0000218E    ; Polígono 38 - Cor3
    .dw 0x002F0060    ; Polígono 38 - Vertex3
    .dw 0x08020558    ; Polígono 39 - Cabeçalho
    .dw 0x3800424C    ; Polígono 39 - Comando + Cor0
    .dw 0x00200070    ; Polígono 39 - Vertex0
    .dw 0x00002D4A    ; Polígono 39 - Cor1
    .dw 0x0020007F    ; Polígono 39 - Vertex1
    .dw 0x00006B4B    ; Polígono 39 - Cor2
    .dw 0x002F007F    ; Polígono 39 - Vertex2
    .dw 0x0000296D    ; Polígono 39 - Cor3
    .dw 0x002F0070    ; Polígono 39 - Vertex3
    .dw 0x0802057C    ; Polígono 40 - Cabeçalho
    .dw 0x3800258F    ; Polígono 40 - Comando + Cor0
    .dw 0x00200080    ; Polígono 40 - Vertex0
    .dw 0x000045CD    ; Polígono 40 - Cor1
    .dw 0x0020008F    ; Polígono 40 - Vertex1
    .dw 0x00004DA9    ; Polígono 40 - Cor2
    .dw 0x002F008F    ; Polígono 40 - Vertex2
    .dw 0x00006B4A    ; Polígono 40 - Cor3
    .dw 0x002F0080    ; Polígono 40 - Vertex3
    .dw 0x080205A0    ; Polígono 41 - Cabeçalho
    .dw 0x3800256F    ; Polígono 41 - Comando + Cor0
    .dw 0x00200090    ; Polígono 41 - Vertex0
    .dw 0x0000210D    ; Polígono 41 - Cor1
    .dw 0x0020009F    ; Polígono 41 - Vertex1
    .dw 0x00005EC2    ; Polígono 41 - Cor2
    .dw 0x002F009F    ; Polígono 41 - Vertex2
    .dw 0x0000190C    ; Polígono 41 - Cor3
    .dw 0x002F0090    ; Polígono 41 - Vertex3
    .dw 0x080205C4    ; Polígono 42 - Cabeçalho
    .dw 0x380014CB    ; Polígono 42 - Comando + Cor0
    .dw 0x002000A0    ; Polígono 42 - Vertex0
    .dw 0x00003AF1    ; Polígono 42 - Cor1
    .dw 0x002000AF    ; Polígono 42 - Vertex1
    .dw 0x0000190E    ; Polígono 42 - Cor2
    .dw 0x002F00AF    ; Polígono 42 - Vertex2
    .dw 0x00005EC3    ; Polígono 42 - Cor3
    .dw 0x002F00A0    ; Polígono 42 - Vertex3
    .dw 0x080205E8    ; Polígono 43 - Cabeçalho
    .dw 0x38005AF1    ; Polígono 43 - Comando + Cor0
    .dw 0x002000B0    ; Polígono 43 - Vertex0
    .dw 0x0000772F    ; Polígono 43 - Cor1
    .dw 0x002000BF    ; Polígono 43 - Vertex1
    .dw 0x00004B56    ; Polígono 43 - Cor2
    .dw 0x002F00BF    ; Polígono 43 - Vertex2
    .dw 0x00001D0E    ; Polígono 43 - Cor3
    .dw 0x002F00B0    ; Polígono 43 - Vertex3
    .dw 0x0802060C    ; Polígono 44 - Cabeçalho
    .dw 0x38007B52    ; Polígono 44 - Comando + Cor0
    .dw 0x002000C0    ; Polígono 44 - Vertex0
    .dw 0x00007F52    ; Polígono 44 - Cor1
    .dw 0x002000CF    ; Polígono 44 - Vertex1
    .dw 0x0000275A    ; Polígono 44 - Cor2
    .dw 0x002F00CF    ; Polígono 44 - Vertex2
    .dw 0x00006B99    ; Polígono 44 - Cor3
    .dw 0x002F00C0    ; Polígono 44 - Vertex3
    .dw 0x08020630    ; Polígono 45 - Cabeçalho
    .dw 0x38007F51    ; Polígono 45 - Comando + Cor0
    .dw 0x002000D0    ; Polígono 45 - Vertex0
    .dw 0x00007B52    ; Polígono 45 - Cor1
    .dw 0x002000DF    ; Polígono 45 - Vertex1
    .dw 0x000042F4    ; Polígono 45 - Cor2
    .dw 0x002F00DF    ; Polígono 45 - Vertex2
    .dw 0x00001AF5    ; Polígono 45 - Cor3
    .dw 0x002F00D0    ; Polígono 45 - Vertex3
    .dw 0x08020654    ; Polígono 46 - Cabeçalho
    .dw 0x38007B52    ; Polígono 46 - Comando + Cor0
    .dw 0x002000E0    ; Polígono 46 - Vertex0
    .dw 0x00007B53    ; Polígono 46 - Cor1
    .dw 0x002000EF    ; Polígono 46 - Vertex1
    .dw 0x00007753    ; Polígono 46 - Cor2
    .dw 0x002F00EF    ; Polígono 46 - Vertex2
    .dw 0x00004EF3    ; Polígono 46 - Cor3
    .dw 0x002F00E0    ; Polígono 46 - Vertex3
    .dw 0x08020678    ; Polígono 47 - Cabeçalho
    .dw 0x38007B53    ; Polígono 47 - Comando + Cor0
    .dw 0x002000F0    ; Polígono 47 - Vertex0
    .dw 0x00007B53    ; Polígono 47 - Cor1
    .dw 0x002000FF    ; Polígono 47 - Vertex1
    .dw 0x00007B74    ; Polígono 47 - Cor2
    .dw 0x002F00FF    ; Polígono 47 - Vertex2
    .dw 0x00007755    ; Polígono 47 - Cor3
    .dw 0x002F00F0    ; Polígono 47 - Vertex3
    .dw 0x08FFFFFF    ; Polígono 48 - Cabeçalho
    .dw 0x38001718    ; Polígono 48 - Comando + Cor0
    .dw 0x00300000    ; Polígono 48 - Vertex0
    .dw 0x00000738    ; Polígono 48 - Cor1
    .dw 0x0030000F    ; Polígono 48 - Vertex1
    .dw 0x000002B6    ; Polígono 48 - Cor2
    .dw 0x003F000F    ; Polígono 48 - Vertex2
    .dw 0x00001718    ; Polígono 48 - Cor3
    .dw 0x003F0000    ; Polígono 48 - Vertex3
    .dw 0x080206C0    ; Polígono 49 - Cabeçalho
    .dw 0x380006D5    ; Polígono 49 - Comando + Cor0
    .dw 0x00300010    ; Polígono 49 - Vertex0
    .dw 0x00002319    ; Polígono 49 - Cor1
    .dw 0x0030001F    ; Polígono 49 - Vertex1
    .dw 0x000019D4    ; Polígono 49 - Cor2
    .dw 0x003F001F    ; Polígono 49 - Vertex2
    .dw 0x00002F7C    ; Polígono 49 - Cor3
    .dw 0x003F0010    ; Polígono 49 - Vertex3
    .dw 0x080206E4    ; Polígono 50 - Cabeçalho
    .dw 0x38003339    ; Polígono 50 - Comando + Cor0
    .dw 0x00300020    ; Polígono 50 - Vertex0
    .dw 0x000042F6    ; Polígono 50 - Cor1
    .dw 0x0030002F    ; Polígono 50 - Vertex1
    .dw 0x00001D31    ; Polígono 50 - Cor2
    .dw 0x003F002F    ; Polígono 50 - Vertex2
    .dw 0x00001DD4    ; Polígono 50 - Cor3
    .dw 0x003F0020    ; Polígono 50 - Vertex3
    .dw 0x08020708    ; Polígono 51 - Cabeçalho
    .dw 0x38002AB3    ; Polígono 51 - Comando + Cor0
    .dw 0x00300030    ; Polígono 51 - Vertex0
    .dw 0x00003B5A    ; Polígono 51 - Cor1
    .dw 0x0030003F    ; Polígono 51 - Vertex1
    .dw 0x00002572    ; Polígono 51 - Cor2
    .dw 0x003F003F    ; Polígono 51 - Vertex2
    .dw 0x0000150F    ; Polígono 51 - Cor3
    .dw 0x003F0030    ; Polígono 51 - Vertex3
    .dw 0x0802072C    ; Polígono 52 - Cabeçalho
    .dw 0x38000F37    ; Polígono 52 - Comando + Cor0
    .dw 0x00300040    ; Polígono 52 - Vertex0
    .dw 0x00003DEB    ; Polígono 52 - Cor1
    .dw 0x0030004F    ; Polígono 52 - Vertex1
    .dw 0x00002991    ; Polígono 52 - Cor2
    .dw 0x003F004F    ; Polígono 52 - Vertex2
    .dw 0x00002572    ; Polígono 52 - Cor3
    .dw 0x003F0040    ; Polígono 52 - Vertex3
    .dw 0x08020750    ; Polígono 53 - Cabeçalho
    .dw 0x38006B2B    ; Polígono 53 - Comando + Cor0
    .dw 0x00300050    ; Polígono 53 - Vertex0
    .dw 0x000031F2    ; Polígono 53 - Cor1
    .dw 0x0030005F    ; Polígono 53 - Vertex1
    .dw 0x0000254E    ; Polígono 53 - Cor2
    .dw 0x003F005F    ; Polígono 53 - Vertex2
    .dw 0x00002992    ; Polígono 53 - Cor3
    .dw 0x003F0050    ; Polígono 53 - Vertex3
    .dw 0x08020774    ; Polígono 54 - Cabeçalho
    .dw 0x38002DAF    ; Polígono 54 - Comando + Cor0
    .dw 0x00300060    ; Polígono 54 - Vertex0
    .dw 0x00002DD3    ; Polígono 54 - Cor1
    .dw 0x0030006F    ; Polígono 54 - Vertex1
    .dw 0x0000292E    ; Polígono 54 - Cor2
    .dw 0x003F006F    ; Polígono 54 - Vertex2
    .dw 0x0000294E    ; Polígono 54 - Cor3
    .dw 0x003F0060    ; Polígono 54 - Vertex3
    .dw 0x08020798    ; Polígono 55 - Cabeçalho
    .dw 0x38002D8E    ; Polígono 55 - Comando + Cor0
    .dw 0x00300070    ; Polígono 55 - Vertex0
    .dw 0x000031CA    ; Polígono 55 - Cor1
    .dw 0x0030007F    ; Polígono 55 - Vertex1
    .dw 0x000031D0    ; Polígono 55 - Cor2
    .dw 0x003F007F    ; Polígono 55 - Vertex2
    .dw 0x00002D4E    ; Polígono 55 - Cor3
    .dw 0x003F0070    ; Polígono 55 - Vertex3
    .dw 0x080207BC    ; Polígono 56 - Cabeçalho
    .dw 0x38005288    ; Polígono 56 - Comando + Cor0
    .dw 0x00300080    ; Polígono 56 - Vertex0
    .dw 0x000021F0    ; Polígono 56 - Cor1
    .dw 0x0030008F    ; Polígono 56 - Vertex1
    .dw 0x00005F07    ; Polígono 56 - Cor2
    .dw 0x003F008F    ; Polígono 56 - Vertex2
    .dw 0x0000214C    ; Polígono 56 - Cor3
    .dw 0x003F0080    ; Polígono 56 - Vertex3
    .dw 0x080207E0    ; Polígono 57 - Cabeçalho
    .dw 0x38000CEC    ; Polígono 57 - Comando + Cor0
    .dw 0x00300090    ; Polígono 57 - Vertex0
    .dw 0x00006B26    ; Polígono 57 - Cor1
    .dw 0x0030009F    ; Polígono 57 - Vertex1
    .dw 0x00006B2C    ; Polígono 57 - Cor2
    .dw 0x003F009F    ; Polígono 57 - Vertex2
    .dw 0x00002D69    ; Polígono 57 - Cor3
    .dw 0x003F0090    ; Polígono 57 - Vertex3
    .dw 0x08020804    ; Polígono 58 - Cabeçalho
    .dw 0x38006F47    ; Polígono 58 - Comando + Cor0
    .dw 0x003000A0    ; Polígono 58 - Vertex0
    .dw 0x00001E54    ; Polígono 58 - Cor1
    .dw 0x003000AF    ; Polígono 58 - Vertex1
    .dw 0x000026D4    ; Polígono 58 - Cor2
    .dw 0x003F00AF    ; Polígono 58 - Vertex2
    .dw 0x00006B2B    ; Polígono 58 - Cor3
    .dw 0x003F00A0    ; Polígono 58 - Vertex3
    .dw 0x08020828    ; Polígono 59 - Cabeçalho
    .dw 0x38002210    ; Polígono 59 - Comando + Cor0
    .dw 0x003000B0    ; Polígono 59 - Vertex0
    .dw 0x000016F4    ; Polígono 59 - Cor1
    .dw 0x003000BF    ; Polígono 59 - Vertex1
    .dw 0x00000F15    ; Polígono 59 - Cor2
    .dw 0x003F00BF    ; Polígono 59 - Vertex2
    .dw 0x00001A70    ; Polígono 59 - Cor3
    .dw 0x003F00B0    ; Polígono 59 - Vertex3
    .dw 0x0802084C    ; Polígono 60 - Cabeçalho
    .dw 0x38001EF5    ; Polígono 60 - Comando + Cor0
    .dw 0x003000C0    ; Polígono 60 - Vertex0
    .dw 0x0000026F    ; Polígono 60 - Cor1
    .dw 0x003000CF    ; Polígono 60 - Vertex1
    .dw 0x00001316    ; Polígono 60 - Cor2
    .dw 0x003F00CF    ; Polígono 60 - Vertex2
    .dw 0x000001C9    ; Polígono 60 - Cor3
    .dw 0x003F00C0    ; Polígono 60 - Vertex3
    .dw 0x08020870    ; Polígono 61 - Cabeçalho
    .dw 0x38000A93    ; Polígono 61 - Comando + Cor0
    .dw 0x003000D0    ; Polígono 61 - Vertex0
    .dw 0x00002AB3    ; Polígono 61 - Cor1
    .dw 0x003000DF    ; Polígono 61 - Vertex1
    .dw 0x00002A50    ; Polígono 61 - Cor2
    .dw 0x003F00DF    ; Polígono 61 - Vertex2
    .dw 0x00001ED5    ; Polígono 61 - Cor3
    .dw 0x003F00D0    ; Polígono 61 - Vertex3
    .dw 0x08020894    ; Polígono 62 - Cabeçalho
    .dw 0x38002717    ; Polígono 62 - Comando + Cor0
    .dw 0x003000E0    ; Polígono 62 - Vertex0
    .dw 0x00005B13    ; Polígono 62 - Cor1
    .dw 0x003000EF    ; Polígono 62 - Vertex1
    .dw 0x00002E70    ; Polígono 62 - Cor2
    .dw 0x003F00EF    ; Polígono 62 - Vertex2
    .dw 0x00000D8C    ; Polígono 62 - Cor3
    .dw 0x003F00E0    ; Polígono 62 - Vertex3
    .dw 0x080208B8    ; Polígono 63 - Cabeçalho
    .dw 0x38006F54    ; Polígono 63 - Comando + Cor0
    .dw 0x003000F0    ; Polígono 63 - Vertex0
    .dw 0x00007F74    ; Polígono 63 - Cor1
    .dw 0x003000FF    ; Polígono 63 - Vertex1
    .dw 0x000016D3    ; Polígono 63 - Cor2
    .dw 0x003F00FF    ; Polígono 63 - Vertex2
    .dw 0x000029EB    ; Polígono 63 - Cor3
    .dw 0x003F00F0    ; Polígono 63 - Vertex3
    .dw 0x08FFFFFF    ; Polígono 64 - Cabeçalho
    .dw 0x38000A94    ; Polígono 64 - Comando + Cor0
    .dw 0x00400000    ; Polígono 64 - Vertex0
    .dw 0x000032B5    ; Polígono 64 - Cor1
    .dw 0x0040000F    ; Polígono 64 - Vertex1
    .dw 0x000006F4    ; Polígono 64 - Cor2
    .dw 0x004F000F    ; Polígono 64 - Vertex2
    .dw 0x00001319    ; Polígono 64 - Cor3
    .dw 0x004F0000    ; Polígono 64 - Vertex3
    .dw 0x08020900    ; Polígono 65 - Cabeçalho
    .dw 0x380022D7    ; Polígono 65 - Comando + Cor0
    .dw 0x00400010    ; Polígono 65 - Vertex0
    .dw 0x0000073B    ; Polígono 65 - Cor1
    .dw 0x0040001F    ; Polígono 65 - Vertex1
    .dw 0x000016B5    ; Polígono 65 - Cor2
    .dw 0x004F001F    ; Polígono 65 - Vertex2
    .dw 0x00000F5B    ; Polígono 65 - Cor3
    .dw 0x004F0010    ; Polígono 65 - Vertex3
    .dw 0x08020924    ; Polígono 66 - Cabeçalho
    .dw 0x38000719    ; Polígono 66 - Comando + Cor0
    .dw 0x00400020    ; Polígono 66 - Vertex0
    .dw 0x00002193    ; Polígono 66 - Cor1
    .dw 0x0040002F    ; Polígono 66 - Vertex1
    .dw 0x0000671A    ; Polígono 66 - Cor2
    .dw 0x004F002F    ; Polígono 66 - Vertex2
    .dw 0x00001671    ; Polígono 66 - Cor3
    .dw 0x004F0020    ; Polígono 66 - Vertex3
    .dw 0x08020948    ; Polígono 67 - Cabeçalho
    .dw 0x38002991    ; Polígono 67 - Comando + Cor0
    .dw 0x00400030    ; Polígono 67 - Vertex0
    .dw 0x0000150E    ; Polígono 67 - Cor1
    .dw 0x0040003F    ; Polígono 67 - Vertex1
    .dw 0x00002993    ; Polígono 67 - Cor2
    .dw 0x004F003F    ; Polígono 67 - Vertex2
    .dw 0x00006B5B    ; Polígono 67 - Cor3
    .dw 0x004F0030    ; Polígono 67 - Vertex3
    .dw 0x0802096C    ; Polígono 68 - Cabeçalho
    .dw 0x380010EE    ; Polígono 68 - Comando + Cor0
    .dw 0x00400040    ; Polígono 68 - Vertex0
    .dw 0x000010ED    ; Polígono 68 - Cor1
    .dw 0x0040004F    ; Polígono 68 - Vertex1
    .dw 0x00002573    ; Polígono 68 - Cor2
    .dw 0x004F004F    ; Polígono 68 - Vertex2
    .dw 0x00002172    ; Polígono 68 - Cor3
    .dw 0x004F0040    ; Polígono 68 - Vertex3
    .dw 0x08020990    ; Polígono 69 - Cabeçalho
    .dw 0x380010EE    ; Polígono 69 - Comando + Cor0
    .dw 0x00400050    ; Polígono 69 - Vertex0
    .dw 0x0000212E    ; Polígono 69 - Cor1
    .dw 0x0040005F    ; Polígono 69 - Vertex1
    .dw 0x00001510    ; Polígono 69 - Cor2
    .dw 0x004F005F    ; Polígono 69 - Vertex2
    .dw 0x00001111    ; Polígono 69 - Cor3
    .dw 0x004F0050    ; Polígono 69 - Vertex3
    .dw 0x080209B4    ; Polígono 70 - Cabeçalho
    .dw 0x3800212E    ; Polígono 70 - Comando + Cor0
    .dw 0x00400060    ; Polígono 70 - Vertex0
    .dw 0x0000252E    ; Polígono 70 - Cor1
    .dw 0x0040006F    ; Polígono 70 - Vertex1
    .dw 0x00001954    ; Polígono 70 - Cor2
    .dw 0x004F006F    ; Polígono 70 - Vertex2
    .dw 0x000014ED    ; Polígono 70 - Cor3
    .dw 0x004F0060    ; Polígono 70 - Vertex3
    .dw 0x080209D8    ; Polígono 71 - Cabeçalho
    .dw 0x3800254E    ; Polígono 71 - Comando + Cor0
    .dw 0x00400070    ; Polígono 71 - Vertex0
    .dw 0x00003591    ; Polígono 71 - Cor1
    .dw 0x0040007F    ; Polígono 71 - Vertex1
    .dw 0x00002194    ; Polígono 71 - Cor2
    .dw 0x004F007F    ; Polígono 71 - Vertex2
    .dw 0x00001DB8    ; Polígono 71 - Cor3
    .dw 0x004F0070    ; Polígono 71 - Vertex3
    .dw 0x080209FC    ; Polígono 72 - Cabeçalho
    .dw 0x38003190    ; Polígono 72 - Comando + Cor0
    .dw 0x00400080    ; Polígono 72 - Vertex0
    .dw 0x000035A8    ; Polígono 72 - Cor1
    .dw 0x0040008F    ; Polígono 72 - Vertex1
    .dw 0x00001A10    ; Polígono 72 - Cor2
    .dw 0x004F008F    ; Polígono 72 - Vertex2
    .dw 0x00002DD7    ; Polígono 72 - Cor3
    .dw 0x004F0080    ; Polígono 72 - Vertex3
    .dw 0x08020A20    ; Polígono 73 - Cabeçalho
    .dw 0x38002D6B    ; Polígono 73 - Comando + Cor0
    .dw 0x00400090    ; Polígono 73 - Vertex0
    .dw 0x00005285    ; Polígono 73 - Cor1
    .dw 0x0040009F    ; Polígono 73 - Vertex1
    .dw 0x00000D4B    ; Polígono 73 - Cor2
    .dw 0x004F009F    ; Polígono 73 - Vertex2
    .dw 0x00000A2E    ; Polígono 73 - Cor3
    .dw 0x004F0090    ; Polígono 73 - Vertex3
    .dw 0x08020A44    ; Polígono 74 - Cabeçalho
    .dw 0x38004E85    ; Polígono 74 - Comando + Cor0
    .dw 0x004000A0    ; Polígono 74 - Vertex0
    .dw 0x000036F5    ; Polígono 74 - Cor1
    .dw 0x004000AF    ; Polígono 74 - Vertex1
    .dw 0x00000A50    ; Polígono 74 - Cor2
    .dw 0x004F00AF    ; Polígono 74 - Vertex2
    .dw 0x00000DAC    ; Polígono 74 - Cor3
    .dw 0x004F00A0    ; Polígono 74 - Vertex3
    .dw 0x08020A68    ; Polígono 75 - Cabeçalho
    .dw 0x38000E91    ; Polígono 75 - Comando + Cor0
    .dw 0x004000B0    ; Polígono 75 - Vertex0
    .dw 0x000026F5    ; Polígono 75 - Cor1
    .dw 0x004000BF    ; Polígono 75 - Vertex1
    .dw 0x00001A30    ; Polígono 75 - Cor2
    .dw 0x004F00BF    ; Polígono 75 - Vertex2
    .dw 0x0000058B    ; Polígono 75 - Cor3
    .dw 0x004F00B0    ; Polígono 75 - Vertex3
    .dw 0x08020A8C    ; Polígono 76 - Cabeçalho
    .dw 0x38002231    ; Polígono 76 - Comando + Cor0
    .dw 0x004000C0    ; Polígono 76 - Vertex0
    .dw 0x00004359    ; Polígono 76 - Cor1
    .dw 0x004000CF    ; Polígono 76 - Vertex1
    .dw 0x00000A51    ; Polígono 76 - Cor2
    .dw 0x004F00CF    ; Polígono 76 - Vertex2
    .dw 0x00002292    ; Polígono 76 - Cor3
    .dw 0x004F00C0    ; Polígono 76 - Vertex3
    .dw 0x08020AB0    ; Polígono 77 - Cabeçalho
    .dw 0x38001A91    ; Polígono 77 - Comando + Cor0
    .dw 0x004000D0    ; Polígono 77 - Vertex0
    .dw 0x00004292    ; Polígono 77 - Cor1
    .dw 0x004000DF    ; Polígono 77 - Vertex1
    .dw 0x000006F7    ; Polígono 77 - Cor2
    .dw 0x004F00DF    ; Polígono 77 - Vertex2
    .dw 0x000026D4    ; Polígono 77 - Cor3
    .dw 0x004F00D0    ; Polígono 77 - Vertex3
    .dw 0x08020AD4    ; Polígono 78 - Cabeçalho
    .dw 0x380015CD    ; Polígono 78 - Comando + Cor0
    .dw 0x004000E0    ; Polígono 78 - Vertex0
    .dw 0x00004292    ; Polígono 78 - Cor1
    .dw 0x004000EF    ; Polígono 78 - Vertex1
    .dw 0x000001AB    ; Polígono 78 - Cor2
    .dw 0x004F00EF    ; Polígono 78 - Vertex2
    .dw 0x000006F6    ; Polígono 78 - Cor3
    .dw 0x004F00E0    ; Polígono 78 - Vertex3
    .dw 0x08020AF8    ; Polígono 79 - Cabeçalho
    .dw 0x380015EE    ; Polígono 79 - Comando + Cor0
    .dw 0x004000F0    ; Polígono 79 - Vertex0
    .dw 0x00001F15    ; Polígono 79 - Cor1
    .dw 0x004000FF    ; Polígono 79 - Vertex1
    .dw 0x000006F5    ; Polígono 79 - Cor2
    .dw 0x004F00FF    ; Polígono 79 - Vertex2
    .dw 0x00000651    ; Polígono 79 - Cor3
    .dw 0x004F00F0    ; Polígono 79 - Vertex3
    .dw 0x08FFFFFF    ; Polígono 80 - Cabeçalho
    .dw 0x38002F3A    ; Polígono 80 - Comando + Cor0
    .dw 0x00500000    ; Polígono 80 - Vertex0
    .dw 0x00001F16    ; Polígono 80 - Cor1
    .dw 0x0050000F    ; Polígono 80 - Vertex1
    .dw 0x0000439B    ; Polígono 80 - Cor2
    .dw 0x005F000F    ; Polígono 80 - Vertex2
    .dw 0x000006D6    ; Polígono 80 - Cor3
    .dw 0x005F0000    ; Polígono 80 - Vertex3
    .dw 0x08020B40    ; Polígono 81 - Cabeçalho
    .dw 0x38000317    ; Polígono 81 - Comando + Cor0
    .dw 0x00500010    ; Polígono 81 - Vertex0
    .dw 0x000002F7    ; Polígono 81 - Cor1
    .dw 0x0050001F    ; Polígono 81 - Vertex1
    .dw 0x00002D6D    ; Polígono 81 - Cor2
    .dw 0x005F001F    ; Polígono 81 - Vertex2
    .dw 0x00000EF5    ; Polígono 81 - Cor3
    .dw 0x005F0010    ; Polígono 81 - Vertex3
    .dw 0x08020B64    ; Polígono 82 - Cabeçalho
    .dw 0x380012D6    ; Polígono 82 - Comando + Cor0
    .dw 0x00500020    ; Polígono 82 - Vertex0
    .dw 0x00006319    ; Polígono 82 - Cor1
    .dw 0x0050002F    ; Polígono 82 - Vertex1
    .dw 0x0000316D    ; Polígono 82 - Cor2
    .dw 0x005F002F    ; Polígono 82 - Vertex2
    .dw 0x000041F2    ; Polígono 82 - Cor3
    .dw 0x005F0020    ; Polígono 82 - Vertex3
    .dw 0x08020B88    ; Polígono 83 - Cabeçalho
    .dw 0x3800631A    ; Polígono 83 - Comando + Cor0
    .dw 0x00500030    ; Polígono 83 - Vertex0
    .dw 0x00002172    ; Polígono 83 - Cor1
    .dw 0x0050003F    ; Polígono 83 - Vertex1
    .dw 0x00003DF1    ; Polígono 83 - Cor2
    .dw 0x005F003F    ; Polígono 83 - Vertex2
    .dw 0x0000292C    ; Polígono 83 - Cor3
    .dw 0x005F0030    ; Polígono 83 - Vertex3
    .dw 0x08020BAC    ; Polígono 84 - Cabeçalho
    .dw 0x38002DB4    ; Polígono 84 - Comando + Cor0
    .dw 0x00500040    ; Polígono 84 - Vertex0
    .dw 0x0000190F    ; Polígono 84 - Cor1
    .dw 0x0050004F    ; Polígono 84 - Vertex1
    .dw 0x000039B0    ; Polígono 84 - Cor2
    .dw 0x005F004F    ; Polígono 84 - Vertex2
    .dw 0x000039D0    ; Polígono 84 - Cor3
    .dw 0x005F0040    ; Polígono 84 - Vertex3
    .dw 0x08020BD0    ; Polígono 85 - Cabeçalho
    .dw 0x38001910    ; Polígono 85 - Comando + Cor0
    .dw 0x00500050    ; Polígono 85 - Vertex0
    .dw 0x00001930    ; Polígono 85 - Cor1
    .dw 0x0050005F    ; Polígono 85 - Vertex1
    .dw 0x00003DD1    ; Polígono 85 - Cor2
    .dw 0x005F005F    ; Polígono 85 - Vertex2
    .dw 0x00003DF1    ; Polígono 85 - Cor3
    .dw 0x005F0050    ; Polígono 85 - Vertex3
    .dw 0x08020BF4    ; Polígono 86 - Cabeçalho
    .dw 0x3800150F    ; Polígono 86 - Comando + Cor0
    .dw 0x00500060    ; Polígono 86 - Vertex0
    .dw 0x00001931    ; Polígono 86 - Cor1
    .dw 0x0050006F    ; Polígono 86 - Vertex1
    .dw 0x00004612    ; Polígono 86 - Cor2
    .dw 0x005F006F    ; Polígono 86 - Vertex2
    .dw 0x00003DF1    ; Polígono 86 - Cor3
    .dw 0x005F0060    ; Polígono 86 - Vertex3
    .dw 0x08020C18    ; Polígono 87 - Cabeçalho
    .dw 0x380025D8    ; Polígono 87 - Comando + Cor0
    .dw 0x00500070    ; Polígono 87 - Vertex0
    .dw 0x00001D53    ; Polígono 87 - Cor1
    .dw 0x0050007F    ; Polígono 87 - Vertex1
    .dw 0x00004633    ; Polígono 87 - Cor2
    .dw 0x005F007F    ; Polígono 87 - Vertex2
    .dw 0x00004633    ; Polígono 87 - Cor3
    .dw 0x005F0070    ; Polígono 87 - Vertex3
    .dw 0x08020C3C    ; Polígono 88 - Cabeçalho
    .dw 0x380025B8    ; Polígono 88 - Comando + Cor0
    .dw 0x00500080    ; Polígono 88 - Vertex0
    .dw 0x00002D6F    ; Polígono 88 - Cor1
    .dw 0x0050008F    ; Polígono 88 - Vertex1
    .dw 0x00006B7E    ; Polígono 88 - Cor2
    .dw 0x005F008F    ; Polígono 88 - Vertex2
    .dw 0x00004E54    ; Polígono 88 - Cor3
    .dw 0x005F0080    ; Polígono 88 - Vertex3
    .dw 0x08020C60    ; Polígono 89 - Cabeçalho
    .dw 0x380035F3    ; Polígono 89 - Comando + Cor0
    .dw 0x00500090    ; Polígono 89 - Vertex0
    .dw 0x00001A52    ; Polígono 89 - Cor1
    .dw 0x0050009F    ; Polígono 89 - Vertex1
    .dw 0x000025F8    ; Polígono 89 - Cor2
    .dw 0x005F009F    ; Polígono 89 - Vertex2
    .dw 0x00007FFF    ; Polígono 89 - Cor3
    .dw 0x005F0090    ; Polígono 89 - Vertex3
    .dw 0x08020C84    ; Polígono 90 - Cabeçalho
    .dw 0x38002A72    ; Polígono 90 - Comando + Cor0
    .dw 0x005000A0    ; Polígono 90 - Vertex0
    .dw 0x00000251    ; Polígono 90 - Cor1
    .dw 0x005000AF    ; Polígono 90 - Vertex1
    .dw 0x0000214F    ; Polígono 90 - Cor2
    .dw 0x005F00AF    ; Polígono 90 - Vertex2
    .dw 0x000021D7    ; Polígono 90 - Cor3
    .dw 0x005F00A0    ; Polígono 90 - Vertex3
    .dw 0x08020CA8    ; Polígono 91 - Cabeçalho
    .dw 0x380009AA    ; Polígono 91 - Comando + Cor0
    .dw 0x005000B0    ; Polígono 91 - Vertex0
    .dw 0x00003AF5    ; Polígono 91 - Cor1
    .dw 0x005000BF    ; Polígono 91 - Vertex1
    .dw 0x00002A72    ; Polígono 91 - Cor2
    .dw 0x005F00BF    ; Polígono 91 - Vertex2
    .dw 0x00001D2F    ; Polígono 91 - Cor3
    .dw 0x005F00B0    ; Polígono 91 - Vertex3
    .dw 0x08020CCC    ; Polígono 92 - Cabeçalho
    .dw 0x38001271    ; Polígono 92 - Comando + Cor0
    .dw 0x005000C0    ; Polígono 92 - Vertex0
    .dw 0x00002293    ; Polígono 92 - Cor1
    .dw 0x005000CF    ; Polígono 92 - Vertex1
    .dw 0x0000020F    ; Polígono 92 - Cor2
    .dw 0x005F00CF    ; Polígono 92 - Vertex2
    .dw 0x00002A72    ; Polígono 92 - Cor3
    .dw 0x005F00C0    ; Polígono 92 - Vertex3
    .dw 0x08020CF0    ; Polígono 93 - Cabeçalho
    .dw 0x38003ED5    ; Polígono 93 - Comando + Cor0
    .dw 0x005000D0    ; Polígono 93 - Vertex0
    .dw 0x00001339    ; Polígono 93 - Cor1
    .dw 0x005000DF    ; Polígono 93 - Vertex1
    .dw 0x00002F17    ; Polígono 93 - Cor2
    .dw 0x005F00DF    ; Polígono 93 - Vertex2
    .dw 0x000005AA    ; Polígono 93 - Cor3
    .dw 0x005F00D0    ; Polígono 93 - Vertex3
    .dw 0x08020D14    ; Polígono 94 - Cabeçalho
    .dw 0x380002F4    ; Polígono 94 - Comando + Cor0
    .dw 0x005000E0    ; Polígono 94 - Vertex0
    .dw 0x0000062F    ; Polígono 94 - Cor1
    .dw 0x005000EF    ; Polígono 94 - Vertex1
    .dw 0x0000220F    ; Polígono 94 - Cor2
    .dw 0x005F00EF    ; Polígono 94 - Vertex2
    .dw 0x00002F5A    ; Polígono 94 - Cor3
    .dw 0x005F00E0    ; Polígono 94 - Vertex3
    .dw 0x08020D38    ; Polígono 95 - Cabeçalho
    .dw 0x38000A92    ; Polígono 95 - Comando + Cor0
    .dw 0x005000F0    ; Polígono 95 - Vertex0
    .dw 0x00000A94    ; Polígono 95 - Cor1
    .dw 0x005000FF    ; Polígono 95 - Vertex1
    .dw 0x000016B6    ; Polígono 95 - Cor2
    .dw 0x005F00FF    ; Polígono 95 - Vertex2
    .dw 0x00002653    ; Polígono 95 - Cor3
    .dw 0x005F00F0    ; Polígono 95 - Vertex3
    .dw 0x08FFFFFF    ; Polígono 96 - Cabeçalho
    .dw 0x38001675    ; Polígono 96 - Comando + Cor0
    .dw 0x00600000    ; Polígono 96 - Vertex0
    .dw 0x00001717    ; Polígono 96 - Cor1
    .dw 0x0060000F    ; Polígono 96 - Vertex1
    .dw 0x00002B9C    ; Polígono 96 - Cor2
    .dw 0x006F000F    ; Polígono 96 - Vertex2
    .dw 0x00000ED9    ; Polígono 96 - Cor3
    .dw 0x006F0000    ; Polígono 96 - Vertex3
    .dw 0x08020D80    ; Polígono 97 - Cabeçalho
    .dw 0x380016F5    ; Polígono 97 - Comando + Cor0
    .dw 0x00600010    ; Polígono 97 - Vertex0
    .dw 0x0000252B    ; Polígono 97 - Cor1
    .dw 0x0060001F    ; Polígono 97 - Vertex1
    .dw 0x0000212D    ; Polígono 97 - Cor2
    .dw 0x006F001F    ; Polígono 97 - Vertex2
    .dw 0x000046D6    ; Polígono 97 - Cor3
    .dw 0x006F0010    ; Polígono 97 - Vertex3
    .dw 0x08020DA4    ; Polígono 98 - Cabeçalho
    .dw 0x38003DF2    ; Polígono 98 - Comando + Cor0
    .dw 0x00600020    ; Polígono 98 - Vertex0
    .dw 0x0000210A    ; Polígono 98 - Cor1
    .dw 0x0060002F    ; Polígono 98 - Vertex1
    .dw 0x00000C89    ; Polígono 98 - Cor2
    .dw 0x006F002F    ; Polígono 98 - Vertex2
    .dw 0x00002570    ; Polígono 98 - Cor3
    .dw 0x006F0020    ; Polígono 98 - Vertex3
    .dw 0x08020DC8    ; Polígono 99 - Cabeçalho
    .dw 0x3800318E    ; Polígono 99 - Comando + Cor0
    .dw 0x00600030    ; Polígono 99 - Vertex0
    .dw 0x000039B0    ; Polígono 99 - Cor1
    .dw 0x0060003F    ; Polígono 99 - Vertex1
    .dw 0x00000447    ; Polígono 99 - Cor2
    .dw 0x006F003F    ; Polígono 99 - Vertex2
    .dw 0x00000868    ; Polígono 99 - Cor3
    .dw 0x006F0030    ; Polígono 99 - Vertex3
    .dw 0x08020DEC    ; Polígono 100 - Cabeçalho
    .dw 0x38002D6E    ; Polígono 100 - Comando + Cor0
    .dw 0x00600040    ; Polígono 100 - Vertex0
    .dw 0x000039D1    ; Polígono 100 - Cor1
    .dw 0x0060004F    ; Polígono 100 - Vertex1
    .dw 0x00000448    ; Polígono 100 - Cor2
    .dw 0x006F004F    ; Polígono 100 - Vertex2
    .dw 0x00000467    ; Polígono 100 - Cor3
    .dw 0x006F0040    ; Polígono 100 - Vertex3
    .dw 0x08020E10    ; Polígono 101 - Cabeçalho
    .dw 0x380041F2    ; Polígono 101 - Comando + Cor0
    .dw 0x00600050    ; Polígono 101 - Vertex0
    .dw 0x00003DD1    ; Polígono 101 - Cor1
    .dw 0x0060005F    ; Polígono 101 - Vertex1
    .dw 0x00000446    ; Polígono 101 - Cor2
    .dw 0x006F005F    ; Polígono 101 - Vertex2
    .dw 0x00000447    ; Polígono 101 - Cor3
    .dw 0x006F0050    ; Polígono 101 - Vertex3
    .dw 0x08020E34    ; Polígono 102 - Cabeçalho
    .dw 0x380035AF    ; Polígono 102 - Comando + Cor0
    .dw 0x00600060    ; Polígono 102 - Vertex0
    .dw 0x00003DD1    ; Polígono 102 - Cor1
    .dw 0x0060006F    ; Polígono 102 - Vertex1
    .dw 0x00000425    ; Polígono 102 - Cor2
    .dw 0x006F006F    ; Polígono 102 - Vertex2
    .dw 0x00000447    ; Polígono 102 - Cor3
    .dw 0x006F0060    ; Polígono 102 - Vertex3
    .dw 0x08020E58    ; Polígono 103 - Cabeçalho
    .dw 0x380041F1    ; Polígono 103 - Comando + Cor0
    .dw 0x00600070    ; Polígono 103 - Vertex0
    .dw 0x00003DD0    ; Polígono 103 - Cor1
    .dw 0x0060007F    ; Polígono 103 - Vertex1
    .dw 0x00000023    ; Polígono 103 - Cor2
    .dw 0x006F007F    ; Polígono 103 - Vertex2
    .dw 0x00000024    ; Polígono 103 - Cor3
    .dw 0x006F0070    ; Polígono 103 - Vertex3
    .dw 0x08020E7C    ; Polígono 104 - Cabeçalho
    .dw 0x38004A33    ; Polígono 104 - Comando + Cor0
    .dw 0x00600080    ; Polígono 104 - Vertex0
    .dw 0x000056FC    ; Polígono 104 - Cor1
    .dw 0x0060008F    ; Polígono 104 - Vertex1
    .dw 0x000010CB    ; Polígono 104 - Cor2
    .dw 0x006F008F    ; Polígono 104 - Vertex2
    .dw 0x00000846    ; Polígono 104 - Cor3
    .dw 0x006F0080    ; Polígono 104 - Vertex3
    .dw 0x08020EA0    ; Polígono 105 - Cabeçalho
    .dw 0x38007BDF    ; Polígono 105 - Comando + Cor0
    .dw 0x00600090    ; Polígono 105 - Vertex0
    .dw 0x000021D6    ; Polígono 105 - Cor1
    .dw 0x0060009F    ; Polígono 105 - Vertex1
    .dw 0x000005EE    ; Polígono 105 - Cor2
    .dw 0x006F009F    ; Polígono 105 - Vertex2
    .dw 0x00000446    ; Polígono 105 - Cor3
    .dw 0x006F0090    ; Polígono 105 - Vertex3
    .dw 0x08020EC4    ; Polígono 106 - Cabeçalho
    .dw 0x38002175    ; Polígono 106 - Comando + Cor0
    .dw 0x006000A0    ; Polígono 106 - Vertex0
    .dw 0x000025D7    ; Polígono 106 - Cor1
    .dw 0x006000AF    ; Polígono 106 - Vertex1
    .dw 0x000077BF    ; Polígono 106 - Cor2
    .dw 0x006F00AF    ; Polígono 106 - Vertex2
    .dw 0x00002652    ; Polígono 106 - Cor3
    .dw 0x006F00A0    ; Polígono 106 - Vertex3
    .dw 0x08020EE8    ; Polígono 107 - Cabeçalho
    .dw 0x380025B5    ; Polígono 107 - Comando + Cor0
    .dw 0x006000B0    ; Polígono 107 - Vertex0
    .dw 0x00003653    ; Polígono 107 - Cor1
    .dw 0x006000BF    ; Polígono 107 - Vertex1
    .dw 0x00001E93    ; Polígono 107 - Cor2
    .dw 0x006F00BF    ; Polígono 107 - Vertex2
    .dw 0x000056B6    ; Polígono 107 - Cor3
    .dw 0x006F00B0    ; Polígono 107 - Vertex3
    .dw 0x08020F0C    ; Polígono 108 - Cabeçalho
    .dw 0x380031EF    ; Polígono 108 - Comando + Cor0
    .dw 0x006000C0    ; Polígono 108 - Vertex0
    .dw 0x00000A0D    ; Polígono 108 - Cor1
    .dw 0x006000CF    ; Polígono 108 - Vertex1
    .dw 0x00001650    ; Polígono 108 - Cor2
    .dw 0x006F00CF    ; Polígono 108 - Vertex2
    .dw 0x00000E30    ; Polígono 108 - Cor3
    .dw 0x006F00C0    ; Polígono 108 - Vertex3
    .dw 0x08020F30    ; Polígono 109 - Cabeçalho
    .dw 0x38000DEC    ; Polígono 109 - Comando + Cor0
    .dw 0x006000D0    ; Polígono 109 - Vertex0
    .dw 0x00001A92    ; Polígono 109 - Cor1
    .dw 0x006000DF    ; Polígono 109 - Vertex1
    .dw 0x00000AD7    ; Polígono 109 - Cor2
    .dw 0x006F00DF    ; Polígono 109 - Vertex2
    .dw 0x00002674    ; Polígono 109 - Cor3
    .dw 0x006F00D0    ; Polígono 109 - Vertex3
    .dw 0x08020F54    ; Polígono 110 - Cabeçalho
    .dw 0x38000A93    ; Polígono 110 - Comando + Cor0
    .dw 0x006000E0    ; Polígono 110 - Vertex0
    .dw 0x00005739    ; Polígono 110 - Cor1
    .dw 0x006000EF    ; Polígono 110 - Vertex1
    .dw 0x00000317    ; Polígono 110 - Cor2
    .dw 0x006F00EF    ; Polígono 110 - Vertex2
    .dw 0x00001E75    ; Polígono 110 - Cor3
    .dw 0x006F00E0    ; Polígono 110 - Vertex3
    .dw 0x08020F78    ; Polígono 111 - Cabeçalho
    .dw 0x3800058A    ; Polígono 111 - Comando + Cor0
    .dw 0x006000F0    ; Polígono 111 - Vertex0
    .dw 0x00000E53    ; Polígono 111 - Cor1
    .dw 0x006000FF    ; Polígono 111 - Vertex1
    .dw 0x000022D5    ; Polígono 111 - Cor2
    .dw 0x006F00FF    ; Polígono 111 - Vertex2
    .dw 0x000012D5    ; Polígono 111 - Cor3
    .dw 0x006F00F0    ; Polígono 111 - Vertex3
    .dw 0x08FFFFFF    ; Polígono 112 - Cabeçalho
    .dw 0x38000A76    ; Polígono 112 - Comando + Cor0
    .dw 0x00700000    ; Polígono 112 - Vertex0
    .dw 0x00001F5B    ; Polígono 112 - Cor1
    .dw 0x0070000F    ; Polígono 112 - Vertex1
    .dw 0x00002232    ; Polígono 112 - Cor2
    .dw 0x007F000F    ; Polígono 112 - Vertex2
    .dw 0x0000439C    ; Polígono 112 - Cor3
    .dw 0x007F0000    ; Polígono 112 - Vertex3
    .dw 0x08020FC0    ; Polígono 113 - Cabeçalho
    .dw 0x38005B9D    ; Polígono 113 - Comando + Cor0
    .dw 0x00700010    ; Polígono 113 - Vertex0
    .dw 0x00002970    ; Polígono 113 - Cor1
    .dw 0x0070001F    ; Polígono 113 - Vertex1
    .dw 0x00000E53    ; Polígono 113 - Cor2
    .dw 0x007F001F    ; Polígono 113 - Vertex2
    .dw 0x00003A95    ; Polígono 113 - Cor3
    .dw 0x007F0010    ; Polígono 113 - Vertex3
    .dw 0x08020FE4    ; Polígono 114 - Cabeçalho
    .dw 0x38002570    ; Polígono 114 - Comando + Cor0
    .dw 0x00700020    ; Polígono 114 - Vertex0
    .dw 0x00000424    ; Polígono 114 - Cor1
    .dw 0x0070002F    ; Polígono 114 - Vertex1
    .dw 0x00001AF6    ; Polígono 114 - Cor2
    .dw 0x007F002F    ; Polígono 114 - Vertex2
    .dw 0x0000218F    ; Polígono 114 - Cor3
    .dw 0x007F0020    ; Polígono 114 - Vertex3
    .dw 0x08021008    ; Polígono 115 - Cabeçalho
    .dw 0x38000C66    ; Polígono 115 - Comando + Cor0
    .dw 0x00700030    ; Polígono 115 - Vertex0
    .dw 0x00000424    ; Polígono 115 - Cor1
    .dw 0x0070003F    ; Polígono 115 - Vertex1
    .dw 0x000042F7    ; Polígono 115 - Cor2
    .dw 0x007F003F    ; Polígono 115 - Vertex2
    .dw 0x000011AA    ; Polígono 115 - Cor3
    .dw 0x007F0030    ; Polígono 115 - Vertex3
    .dw 0x0802102C    ; Polígono 116 - Cabeçalho
    .dw 0x38000424    ; Polígono 116 - Comando + Cor0
    .dw 0x00700040    ; Polígono 116 - Vertex0
    .dw 0x00000424    ; Polígono 116 - Cor1
    .dw 0x0070004F    ; Polígono 116 - Vertex1
    .dw 0x00001D6D    ; Polígono 116 - Cor2
    .dw 0x007F004F    ; Polígono 116 - Vertex2
    .dw 0x00004759    ; Polígono 116 - Cor3
    .dw 0x007F0040    ; Polígono 116 - Vertex3
    .dw 0x08021050    ; Polígono 117 - Cabeçalho
    .dw 0x38000425    ; Polígono 117 - Comando + Cor0
    .dw 0x00700050    ; Polígono 117 - Vertex0
    .dw 0x00000425    ; Polígono 117 - Cor1
    .dw 0x0070005F    ; Polígono 117 - Vertex1
    .dw 0x0000154C    ; Polígono 117 - Cor2
    .dw 0x007F005F    ; Polígono 117 - Vertex2
    .dw 0x00001E94    ; Polígono 117 - Cor3
    .dw 0x007F0050    ; Polígono 117 - Vertex3
    .dw 0x08021074    ; Polígono 118 - Cabeçalho
    .dw 0x38000425    ; Polígono 118 - Comando + Cor0
    .dw 0x00700060    ; Polígono 118 - Vertex0
    .dw 0x00000446    ; Polígono 118 - Cor1
    .dw 0x0070006F    ; Polígono 118 - Vertex1
    .dw 0x0000118E    ; Polígono 118 - Cor2
    .dw 0x007F006F    ; Polígono 118 - Vertex2
    .dw 0x0000192B    ; Polígono 118 - Cor3
    .dw 0x007F0060    ; Polígono 118 - Vertex3
    .dw 0x08021098    ; Polígono 119 - Cabeçalho
    .dw 0x38000446    ; Polígono 119 - Comando + Cor0
    .dw 0x00700070    ; Polígono 119 - Vertex0
    .dw 0x00000422    ; Polígono 119 - Cor1
    .dw 0x0070007F    ; Polígono 119 - Vertex1
    .dw 0x00001A31    ; Polígono 119 - Cor2
    .dw 0x007F007F    ; Polígono 119 - Vertex2
    .dw 0x000021F1    ; Polígono 119 - Cor3
    .dw 0x007F0070    ; Polígono 119 - Vertex3
    .dw 0x080210BC    ; Polígono 120 - Cabeçalho
    .dw 0x38000424    ; Polígono 120 - Comando + Cor0
    .dw 0x00700080    ; Polígono 120 - Vertex0
    .dw 0x000014EC    ; Polígono 120 - Cor1
    .dw 0x0070008F    ; Polígono 120 - Vertex1
    .dw 0x000010EA    ; Polígono 120 - Cor2
    .dw 0x007F008F    ; Polígono 120 - Vertex2
    .dw 0x00000CEA    ; Polígono 120 - Cor3
    .dw 0x007F0080    ; Polígono 120 - Vertex3
    .dw 0x080210E0    ; Polígono 121 - Cabeçalho
    .dw 0x380021B0    ; Polígono 121 - Comando + Cor0
    .dw 0x00700090    ; Polígono 121 - Vertex0
    .dw 0x000001CC    ; Polígono 121 - Cor1
    .dw 0x0070009F    ; Polígono 121 - Vertex1
    .dw 0x00002559    ; Polígono 121 - Cor2
    .dw 0x007F009F    ; Polígono 121 - Vertex2
    .dw 0x00002694    ; Polígono 121 - Cor3
    .dw 0x007F0090    ; Polígono 121 - Vertex3
    .dw 0x08021104    ; Polígono 122 - Cabeçalho
    .dw 0x3800120F    ; Polígono 122 - Comando + Cor0
    .dw 0x007000A0    ; Polígono 122 - Vertex0
    .dw 0x0000427B    ; Polígono 122 - Cor1
    .dw 0x007000AF    ; Polígono 122 - Vertex1
    .dw 0x000042BD    ; Polígono 122 - Cor2
    .dw 0x007F00AF    ; Polígono 122 - Vertex2
    .dw 0x00001CF9    ; Polígono 122 - Cor3
    .dw 0x007F00A0    ; Polígono 122 - Vertex3
    .dw 0x08021128    ; Polígono 123 - Cabeçalho
    .dw 0x38002990    ; Polígono 123 - Comando + Cor0
    .dw 0x007000B0    ; Polígono 123 - Vertex0
    .dw 0x00000A2F    ; Polígono 123 - Cor1
    .dw 0x007000BF    ; Polígono 123 - Vertex1
    .dw 0x00000D8B    ; Polígono 123 - Cor2
    .dw 0x007F00BF    ; Polígono 123 - Vertex2
    .dw 0x0000427B    ; Polígono 123 - Cor3
    .dw 0x007F00B0    ; Polígono 123 - Vertex3
    .dw 0x0802114C    ; Polígono 124 - Cabeçalho
    .dw 0x3800016B    ; Polígono 124 - Comando + Cor0
    .dw 0x007000C0    ; Polígono 124 - Vertex0
    .dw 0x00002A74    ; Polígono 124 - Cor1
    .dw 0x007000CF    ; Polígono 124 - Vertex1
    .dw 0x00000672    ; Polígono 124 - Cor2
    .dw 0x007F00CF    ; Polígono 124 - Vertex2
    .dw 0x0000194B    ; Polígono 124 - Cor3
    .dw 0x007F00C0    ; Polígono 124 - Vertex3
    .dw 0x08021170    ; Polígono 125 - Cabeçalho
    .dw 0x3800198D    ; Polígono 125 - Comando + Cor0
    .dw 0x007000D0    ; Polígono 125 - Vertex0
    .dw 0x00002739    ; Polígono 125 - Cor1
    .dw 0x007000DF    ; Polígono 125 - Vertex1
    .dw 0x00005AAB    ; Polígono 125 - Cor2
    .dw 0x007F00DF    ; Polígono 125 - Vertex2
    .dw 0x0000022D    ; Polígono 125 - Cor3
    .dw 0x007F00D0    ; Polígono 125 - Vertex3
    .dw 0x08021194    ; Polígono 126 - Cabeçalho
    .dw 0x3800375C    ; Polígono 126 - Comando + Cor0
    .dw 0x007000E0    ; Polígono 126 - Vertex0
    .dw 0x000026F5    ; Polígono 126 - Cor1
    .dw 0x007000EF    ; Polígono 126 - Vertex1
    .dw 0x00000AF5    ; Polígono 126 - Cor2
    .dw 0x007F00EF    ; Polígono 126 - Vertex2
    .dw 0x00005286    ; Polígono 126 - Cor3
    .dw 0x007F00E0    ; Polígono 126 - Vertex3
    .dw 0x080211B8    ; Polígono 127 - Cabeçalho
    .dw 0x38002AB3    ; Polígono 127 - Comando + Cor0
    .dw 0x007000F0    ; Polígono 127 - Vertex0
    .dw 0x00000A2F    ; Polígono 127 - Cor1
    .dw 0x007000FF    ; Polígono 127 - Vertex1
    .dw 0x000026F4    ; Polígono 127 - Cor2
    .dw 0x007F00FF    ; Polígono 127 - Vertex2
    .dw 0x000012D4    ; Polígono 127 - Cor3
    .dw 0x007F00F0    ; Polígono 127 - Vertex3
    .dw 0x08FFFFFF    ; Polígono 128 - Cabeçalho
    .dw 0x38002EF8    ; Polígono 128 - Comando + Cor0
    .dw 0x00800000    ; Polígono 128 - Vertex0
    .dw 0x00000A52    ; Polígono 128 - Cor1
    .dw 0x0080000F    ; Polígono 128 - Vertex1
    .dw 0x00002E55    ; Polígono 128 - Cor2
    .dw 0x008F000F    ; Polígono 128 - Vertex2
    .dw 0x000021F1    ; Polígono 128 - Cor3
    .dw 0x008F0000    ; Polígono 128 - Vertex3
    .dw 0x08021200    ; Polígono 129 - Cabeçalho
    .dw 0x38002274    ; Polígono 129 - Comando + Cor0
    .dw 0x00800010    ; Polígono 129 - Vertex0
    .dw 0x00002234    ; Polígono 129 - Cor1
    .dw 0x0080001F    ; Polígono 129 - Vertex1
    .dw 0x00003638    ; Polígono 129 - Cor2
    .dw 0x008F001F    ; Polígono 129 - Vertex2
    .dw 0x00001A94    ; Polígono 129 - Cor3
    .dw 0x008F0010    ; Polígono 129 - Vertex3
    .dw 0x08021224    ; Polígono 130 - Cabeçalho
    .dw 0x380029F1    ; Polígono 130 - Comando + Cor0
    .dw 0x00800020    ; Polígono 130 - Vertex0
    .dw 0x00001271    ; Polígono 130 - Cor1
    .dw 0x0080002F    ; Polígono 130 - Vertex1
    .dw 0x00004699    ; Polígono 130 - Cor2
    .dw 0x008F002F    ; Polígono 130 - Vertex2
    .dw 0x000029B4    ; Polígono 130 - Cor3
    .dw 0x008F0020    ; Polígono 130 - Vertex3
    .dw 0x08021248    ; Polígono 131 - Cabeçalho
    .dw 0x38004AF7    ; Polígono 131 - Comando + Cor0
    .dw 0x00800030    ; Polígono 131 - Vertex0
    .dw 0x00003AF6    ; Polígono 131 - Cor1
    .dw 0x0080003F    ; Polígono 131 - Vertex1
    .dw 0x0000018A    ; Polígono 131 - Cor2
    .dw 0x008F003F    ; Polígono 131 - Vertex2
    .dw 0x00004A79    ; Polígono 131 - Cor3
    .dw 0x008F0030    ; Polígono 131 - Vertex3
    .dw 0x0802126C    ; Polígono 132 - Cabeçalho
    .dw 0x38003AF7    ; Polígono 132 - Comando + Cor0
    .dw 0x00800040    ; Polígono 132 - Vertex0
    .dw 0x000015F0    ; Polígono 132 - Cor1
    .dw 0x0080004F    ; Polígono 132 - Vertex1
    .dw 0x00002A31    ; Polígono 132 - Cor2
    .dw 0x008F004F    ; Polígono 132 - Vertex2
    .dw 0x000001AB    ; Polígono 132 - Cor3
    .dw 0x008F0040    ; Polígono 132 - Vertex3
    .dw 0x08021290    ; Polígono 133 - Cabeçalho
    .dw 0x38002E12    ; Polígono 133 - Comando + Cor0
    .dw 0x00800050    ; Polígono 133 - Vertex0
    .dw 0x00001D4D    ; Polígono 133 - Cor1
    .dw 0x0080005F    ; Polígono 133 - Vertex1
    .dw 0x0000194D    ; Polígono 133 - Cor2
    .dw 0x008F005F    ; Polígono 133 - Vertex2
    .dw 0x00003AF6    ; Polígono 133 - Cor3
    .dw 0x008F0050    ; Polígono 133 - Vertex3
    .dw 0x080212B4    ; Polígono 134 - Cabeçalho
    .dw 0x3800150A    ; Polígono 134 - Comando + Cor0
    .dw 0x00800060    ; Polígono 134 - Vertex0
    .dw 0x0000218E    ; Polígono 134 - Cor1
    .dw 0x0080006F    ; Polígono 134 - Vertex1
    .dw 0x00001D8E    ; Polígono 134 - Cor2
    .dw 0x008F006F    ; Polígono 134 - Vertex2
    .dw 0x00000CA8    ; Polígono 134 - Cor3
    .dw 0x008F0060    ; Polígono 134 - Vertex3
    .dw 0x080212D8    ; Polígono 135 - Cabeçalho
    .dw 0x38002612    ; Polígono 135 - Comando + Cor0
    .dw 0x00800070    ; Polígono 135 - Vertex0
    .dw 0x000015EF    ; Polígono 135 - Cor1
    .dw 0x0080007F    ; Polígono 135 - Vertex1
    .dw 0x00000108    ; Polígono 135 - Cor2
    .dw 0x008F007F    ; Polígono 135 - Vertex2
    .dw 0x000015AE    ; Polígono 135 - Cor3
    .dw 0x008F0070    ; Polígono 135 - Vertex3
    .dw 0x080212FC    ; Polígono 136 - Cabeçalho
    .dw 0x380008E9    ; Polígono 136 - Comando + Cor0
    .dw 0x00800080    ; Polígono 136 - Vertex0
    .dw 0x000010EA    ; Polígono 136 - Cor1
    .dw 0x0080008F    ; Polígono 136 - Vertex1
    .dw 0x000010A8    ; Polígono 136 - Cor2
    .dw 0x008F008F    ; Polígono 136 - Vertex2
    .dw 0x00000485    ; Polígono 136 - Cor3
    .dw 0x008F0080    ; Polígono 136 - Vertex3
    .dw 0x08021320    ; Polígono 137 - Cabeçalho
    .dw 0x38000230    ; Polígono 137 - Comando + Cor0
    .dw 0x00800090    ; Polígono 137 - Vertex0
    .dw 0x0000187B    ; Polígono 137 - Cor1
    .dw 0x0080009F    ; Polígono 137 - Vertex1
    .dw 0x00000A0A    ; Polígono 137 - Cor2
    .dw 0x008F009F    ; Polígono 137 - Vertex2
    .dw 0x0000014B    ; Polígono 137 - Cor3
    .dw 0x008F0090    ; Polígono 137 - Vertex3
    .dw 0x08021344    ; Polígono 138 - Cabeçalho
    .dw 0x3800251B    ; Polígono 138 - Comando + Cor0
    .dw 0x008000A0    ; Polígono 138 - Vertex0
    .dw 0x0000429C    ; Polígono 138 - Cor1
    .dw 0x008000AF    ; Polígono 138 - Vertex1
    .dw 0x00000C23    ; Polígono 138 - Cor2
    .dw 0x008F00AF    ; Polígono 138 - Vertex2
    .dw 0x000015C9    ; Polígono 138 - Cor3
    .dw 0x008F00A0    ; Polígono 138 - Vertex3
    .dw 0x08021368    ; Polígono 139 - Cabeçalho
    .dw 0x3800427A    ; Polígono 139 - Comando + Cor0
    .dw 0x008000B0    ; Polígono 139 - Vertex0
    .dw 0x000025F0    ; Polígono 139 - Cor1
    .dw 0x008000BF    ; Polígono 139 - Vertex1
    .dw 0x00006B7F    ; Polígono 139 - Cor2
    .dw 0x008F00BF    ; Polígono 139 - Vertex2
    .dw 0x00002908    ; Polígono 139 - Cor3
    .dw 0x008F00B0    ; Polígono 139 - Vertex3
    .dw 0x0802138C    ; Polígono 140 - Cabeçalho
    .dw 0x380029F0    ; Polígono 140 - Comando + Cor0
    .dw 0x008000C0    ; Polígono 140 - Vertex0
    .dw 0x00000292    ; Polígono 140 - Cor1
    .dw 0x008000CF    ; Polígono 140 - Vertex1
    .dw 0x00000A91    ; Polígono 140 - Cor2
    .dw 0x008F00CF    ; Polígono 140 - Vertex2
    .dw 0x00005B5D    ; Polígono 140 - Cor3
    .dw 0x008F00C0    ; Polígono 140 - Vertex3
    .dw 0x080213B0    ; Polígono 141 - Cabeçalho
    .dw 0x38000AD3    ; Polígono 141 - Comando + Cor0
    .dw 0x008000D0    ; Polígono 141 - Vertex0
    .dw 0x000062F4    ; Polígono 141 - Cor1
    .dw 0x008000DF    ; Polígono 141 - Vertex1
    .dw 0x0000568A    ; Polígono 141 - Cor2
    .dw 0x008F00DF    ; Polígono 141 - Vertex2
    .dw 0x000001EC    ; Polígono 141 - Cor3
    .dw 0x008F00D0    ; Polígono 141 - Vertex3
    .dw 0x080213D4    ; Polígono 142 - Cabeçalho
    .dw 0x38005289    ; Polígono 142 - Comando + Cor0
    .dw 0x008000E0    ; Polígono 142 - Vertex0
    .dw 0x00001293    ; Polígono 142 - Cor1
    .dw 0x008000EF    ; Polígono 142 - Vertex1
    .dw 0x00001694    ; Polígono 142 - Cor2
    .dw 0x008F00EF    ; Polígono 142 - Vertex2
    .dw 0x00004E65    ; Polígono 142 - Cor3
    .dw 0x008F00E0    ; Polígono 142 - Vertex3
    .dw 0x080213F8    ; Polígono 143 - Cabeçalho
    .dw 0x380006D5    ; Polígono 143 - Comando + Cor0
    .dw 0x008000F0    ; Polígono 143 - Vertex0
    .dw 0x00000E53    ; Polígono 143 - Cor1
    .dw 0x008000FF    ; Polígono 143 - Vertex1
    .dw 0x000029F1    ; Polígono 143 - Cor2
    .dw 0x008F00FF    ; Polígono 143 - Vertex2
    .dw 0x00000DEE    ; Polígono 143 - Cor3
    .dw 0x008F00F0    ; Polígono 143 - Vertex3
    .dw 0x08FFFFFF    ; Polígono 144 - Cabeçalho
    .dw 0x3800190B    ; Polígono 144 - Comando + Cor0
    .dw 0x00900000    ; Polígono 144 - Vertex0
    .dw 0x00001694    ; Polígono 144 - Cor1
    .dw 0x0090000F    ; Polígono 144 - Vertex1
    .dw 0x00006B19    ; Polígono 144 - Cor2
    .dw 0x009F000F    ; Polígono 144 - Vertex2
    .dw 0x0000737C    ; Polígono 144 - Cor3
    .dw 0x009F0000    ; Polígono 144 - Vertex3
    .dw 0x08021440    ; Polígono 145 - Cabeçalho
    .dw 0x38001AD8    ; Polígono 145 - Comando + Cor0
    .dw 0x00900010    ; Polígono 145 - Vertex0
    .dw 0x00003216    ; Polígono 145 - Cor1
    .dw 0x0090001F    ; Polígono 145 - Vertex1
    .dw 0x0000673A    ; Polígono 145 - Cor2
    .dw 0x009F001F    ; Polígono 145 - Vertex2
    .dw 0x00005EF8    ; Polígono 145 - Cor3
    .dw 0x009F0010    ; Polígono 145 - Vertex3
    .dw 0x08021464    ; Polígono 146 - Cabeçalho
    .dw 0x38001D50    ; Polígono 146 - Comando + Cor0
    .dw 0x00900020    ; Polígono 146 - Vertex0
    .dw 0x0000631D    ; Polígono 146 - Cor1
    .dw 0x0090002F    ; Polígono 146 - Vertex1
    .dw 0x000025B0    ; Polígono 146 - Cor2
    .dw 0x009F002F    ; Polígono 146 - Vertex2
    .dw 0x0000673A    ; Polígono 146 - Cor3
    .dw 0x009F0020    ; Polígono 146 - Vertex3
    .dw 0x08021488    ; Polígono 147 - Cabeçalho
    .dw 0x3800675F    ; Polígono 147 - Comando + Cor0
    .dw 0x00900030    ; Polígono 147 - Vertex0
    .dw 0x0000098B    ; Polígono 147 - Cor1
    .dw 0x0090003F    ; Polígono 147 - Vertex1
    .dw 0x00006319    ; Polígono 147 - Cor2
    .dw 0x009F003F    ; Polígono 147 - Vertex2
    .dw 0x00001D07    ; Polígono 147 - Cor3
    .dw 0x009F0030    ; Polígono 147 - Vertex3
    .dw 0x080214AC    ; Polígono 148 - Cabeçalho
    .dw 0x380011EC    ; Polígono 148 - Comando + Cor0
    .dw 0x00900040    ; Polígono 148 - Vertex0
    .dw 0x00002E72    ; Polígono 148 - Cor1
    .dw 0x0090004F    ; Polígono 148 - Vertex1
    .dw 0x00001D0A    ; Polígono 148 - Cor2
    .dw 0x009F004F    ; Polígono 148 - Vertex2
    .dw 0x00003A31    ; Polígono 148 - Cor3
    .dw 0x009F0040    ; Polígono 148 - Vertex3
    .dw 0x080214D0    ; Polígono 149 - Cabeçalho
    .dw 0x38001693    ; Polígono 149 - Comando + Cor0
    .dw 0x00900050    ; Polígono 149 - Vertex0
    .dw 0x0000158E    ; Polígono 149 - Cor1
    .dw 0x0090005F    ; Polígono 149 - Vertex1
    .dw 0x000041F0    ; Polígono 149 - Cor2
    .dw 0x009F005F    ; Polígono 149 - Vertex2
    .dw 0x000018EB    ; Polígono 149 - Cor3
    .dw 0x009F0050    ; Polígono 149 - Vertex3
    .dw 0x080214F4    ; Polígono 150 - Cabeçalho
    .dw 0x38001D2B    ; Polígono 150 - Comando + Cor0
    .dw 0x00900060    ; Polígono 150 - Vertex0
    .dw 0x0000194D    ; Polígono 150 - Cor1
    .dw 0x0090006F    ; Polígono 150 - Vertex1
    .dw 0x00004A32    ; Polígono 150 - Cor2
    .dw 0x009F006F    ; Polígono 150 - Vertex2
    .dw 0x00004E31    ; Polígono 150 - Cor3
    .dw 0x009F0060    ; Polígono 150 - Vertex3
    .dw 0x08021518    ; Polígono 151 - Cabeçalho
    .dw 0x380000C8    ; Polígono 151 - Comando + Cor0
    .dw 0x00900070    ; Polígono 151 - Vertex0
    .dw 0x000000E8    ; Polígono 151 - Cor1
    .dw 0x0090007F    ; Polígono 151 - Vertex1
    .dw 0x0000673A    ; Polígono 151 - Cor2
    .dw 0x009F007F    ; Polígono 151 - Vertex2
    .dw 0x00004DEE    ; Polígono 151 - Cor3
    .dw 0x009F0070    ; Polígono 151 - Vertex3
    .dw 0x0802153C    ; Polígono 152 - Cabeçalho
    .dw 0x38000064    ; Polígono 152 - Comando + Cor0
    .dw 0x00900080    ; Polígono 152 - Vertex0
    .dw 0x000018C9    ; Polígono 152 - Cor1
    .dw 0x0090008F    ; Polígono 152 - Vertex1
    .dw 0x00005F19    ; Polígono 152 - Cor2
    .dw 0x009F008F    ; Polígono 152 - Vertex2
    .dw 0x00005294    ; Polígono 152 - Cor3
    .dw 0x009F0080    ; Polígono 152 - Vertex3
    .dw 0x08021560    ; Polígono 153 - Cabeçalho
    .dw 0x3800110B    ; Polígono 153 - Comando + Cor0
    .dw 0x00900090    ; Polígono 153 - Vertex0
    .dw 0x00002EC0    ; Polígono 153 - Cor1
    .dw 0x0090009F    ; Polígono 153 - Vertex1
    .dw 0x00001190    ; Polígono 153 - Cor2
    .dw 0x009F009F    ; Polígono 153 - Vertex2
    .dw 0x00001210    ; Polígono 153 - Cor3
    .dw 0x009F0090    ; Polígono 153 - Vertex3
    .dw 0x08021584    ; Polígono 154 - Cabeçalho
    .dw 0x380032C0    ; Polígono 154 - Comando + Cor0
    .dw 0x009000A0    ; Polígono 154 - Vertex0
    .dw 0x00000823    ; Polígono 154 - Cor1
    .dw 0x009000AF    ; Polígono 154 - Vertex1
    .dw 0x00006F1A    ; Polígono 154 - Cor2
    .dw 0x009F00AF    ; Polígono 154 - Vertex2
    .dw 0x00001A11    ; Polígono 154 - Cor3
    .dw 0x009F00A0    ; Polígono 154 - Vertex3
    .dw 0x080215A8    ; Polígono 155 - Cabeçalho
    .dw 0x380045CF    ; Polígono 155 - Comando + Cor0
    .dw 0x009000B0    ; Polígono 155 - Vertex0
    .dw 0x000056DC    ; Polígono 155 - Cor1
    .dw 0x009000BF    ; Polígono 155 - Vertex1
    .dw 0x00000A50    ; Polígono 155 - Cor2
    .dw 0x009F00BF    ; Polígono 155 - Vertex2
    .dw 0x00005ADB    ; Polígono 155 - Cor3
    .dw 0x009F00B0    ; Polígono 155 - Vertex3
    .dw 0x080215CC    ; Polígono 156 - Cabeçalho
    .dw 0x38006B7E    ; Polígono 156 - Comando + Cor0
    .dw 0x009000C0    ; Polígono 156 - Vertex0
    .dw 0x00001630    ; Polígono 156 - Cor1
    .dw 0x009000CF    ; Polígono 156 - Vertex1
    .dw 0x0000018B    ; Polígono 156 - Cor2
    .dw 0x009F00CF    ; Polígono 156 - Vertex2
    .dw 0x000009EC    ; Polígono 156 - Cor3
    .dw 0x009F00C0    ; Polígono 156 - Vertex3
    .dw 0x080215F0    ; Polígono 157 - Cabeçalho
    .dw 0x3800060E    ; Polígono 157 - Comando + Cor0
    .dw 0x009000D0    ; Polígono 157 - Vertex0
    .dw 0x00004E65    ; Polígono 157 - Cor1
    .dw 0x009000DF    ; Polígono 157 - Vertex1
    .dw 0x0000016A    ; Polígono 157 - Cor2
    .dw 0x009F00DF    ; Polígono 157 - Vertex2
    .dw 0x0000094B    ; Polígono 157 - Cor3
    .dw 0x009F00D0    ; Polígono 157 - Vertex3
    .dw 0x08021614    ; Polígono 158 - Cabeçalho
    .dw 0x38004A41    ; Polígono 158 - Comando + Cor0
    .dw 0x009000E0    ; Polígono 158 - Vertex0
    .dw 0x000009CE    ; Polígono 158 - Cor1
    .dw 0x009000EF    ; Polígono 158 - Vertex1
    .dw 0x00000909    ; Polígono 158 - Cor2
    .dw 0x009F00EF    ; Polígono 158 - Vertex2
    .dw 0x000011CF    ; Polígono 158 - Cor3
    .dw 0x009F00E0    ; Polígono 158 - Vertex3
    .dw 0x08021638    ; Polígono 159 - Cabeçalho
    .dw 0x380015EE    ; Polígono 159 - Comando + Cor0
    .dw 0x009000F0    ; Polígono 159 - Vertex0
    .dw 0x00001E52    ; Polígono 159 - Cor1
    .dw 0x009000FF    ; Polígono 159 - Vertex1
    .dw 0x000011AD    ; Polígono 159 - Cor2
    .dw 0x009F00FF    ; Polígono 159 - Vertex2
    .dw 0x00000D09    ; Polígono 159 - Cor3
    .dw 0x009F00F0    ; Polígono 159 - Vertex3
    .dw 0x08FFFFFF    ; Polígono 160 - Cabeçalho
    .dw 0x3800739D    ; Polígono 160 - Comando + Cor0
    .dw 0x00A00000    ; Polígono 160 - Vertex0
    .dw 0x00004672    ; Polígono 160 - Cor1
    .dw 0x00A0000F    ; Polígono 160 - Vertex1
    .dw 0x00001D6F    ; Polígono 160 - Cor2
    .dw 0x00AF000F    ; Polígono 160 - Vertex2
    .dw 0x00002DD0    ; Polígono 160 - Cor3
    .dw 0x00AF0000    ; Polígono 160 - Vertex3
    .dw 0x08021680    ; Polígono 161 - Cabeçalho
    .dw 0x3800160E    ; Polígono 161 - Comando + Cor0
    .dw 0x00A00010    ; Polígono 161 - Vertex0
    .dw 0x00005F19    ; Polígono 161 - Cor1
    .dw 0x00A0001F    ; Polígono 161 - Vertex1
    .dw 0x0000212D    ; Polígono 161 - Cor2
    .dw 0x00AF001F    ; Polígono 161 - Vertex2
    .dw 0x0000216F    ; Polígono 161 - Cor3
    .dw 0x00AF0010    ; Polígono 161 - Vertex3
    .dw 0x080216A4    ; Polígono 162 - Cabeçalho
    .dw 0x3800673B    ; Polígono 162 - Comando + Cor0
    .dw 0x00A00020    ; Polígono 162 - Vertex0
    .dw 0x00002D91    ; Polígono 162 - Cor1
    .dw 0x00A0002F    ; Polígono 162 - Vertex1
    .dw 0x000031D2    ; Polígono 162 - Cor2
    .dw 0x00AF002F    ; Polígono 162 - Vertex2
    .dw 0x00004A75    ; Polígono 162 - Cor3
    .dw 0x00AF0020    ; Polígono 162 - Vertex3
    .dw 0x080216C8    ; Polígono 163 - Cabeçalho
    .dw 0x380031CE    ; Polígono 163 - Comando + Cor0
    .dw 0x00A00030    ; Polígono 163 - Vertex0
    .dw 0x0000737D    ; Polígono 163 - Cor1
    .dw 0x00A0003F    ; Polígono 163 - Vertex1
    .dw 0x00004678    ; Polígono 163 - Cor2
    .dw 0x00AF003F    ; Polígono 163 - Vertex2
    .dw 0x00003A14    ; Polígono 163 - Cor3
    .dw 0x00AF0030    ; Polígono 163 - Vertex3
    .dw 0x080216EC    ; Polígono 164 - Cabeçalho
    .dw 0x38006F7C    ; Polígono 164 - Comando + Cor0
    .dw 0x00A00040    ; Polígono 164 - Vertex0
    .dw 0x00002992    ; Polígono 164 - Cor1
    .dw 0x00A0004F    ; Polígono 164 - Vertex1
    .dw 0x00003E35    ; Polígono 164 - Cor2
    .dw 0x00AF004F    ; Polígono 164 - Vertex2
    .dw 0x00004A99    ; Polígono 164 - Cor3
    .dw 0x00AF0040    ; Polígono 164 - Vertex3
    .dw 0x08021710    ; Polígono 165 - Cabeçalho
    .dw 0x380031D4    ; Polígono 165 - Comando + Cor0
    .dw 0x00A00050    ; Polígono 165 - Vertex0
    .dw 0x00000465    ; Polígono 165 - Cor1
    .dw 0x00A0005F    ; Polígono 165 - Vertex1
    .dw 0x00005717    ; Polígono 165 - Cor2
    .dw 0x00AF005F    ; Polígono 165 - Vertex2
    .dw 0x00005AD8    ; Polígono 165 - Cor3
    .dw 0x00AF0050    ; Polígono 165 - Vertex3
    .dw 0x08021734    ; Polígono 166 - Cabeçalho
    .dw 0x38002DF0    ; Polígono 166 - Comando + Cor0
    .dw 0x00A00060    ; Polígono 166 - Vertex0
    .dw 0x00004632    ; Polígono 166 - Cor1
    .dw 0x00A0006F    ; Polígono 166 - Vertex1
    .dw 0x000014C9    ; Polígono 166 - Cor2
    .dw 0x00AF006F    ; Polígono 166 - Vertex2
    .dw 0x00005B37    ; Polígono 166 - Cor3
    .dw 0x00AF0060    ; Polígono 166 - Vertex3
    .dw 0x08021758    ; Polígono 167 - Cabeçalho
    .dw 0x38004E10    ; Polígono 167 - Comando + Cor0
    .dw 0x00A00070    ; Polígono 167 - Vertex0
    .dw 0x00005F18    ; Polígono 167 - Cor1
    .dw 0x00A0007F    ; Polígono 167 - Vertex1
    .dw 0x00005F1A    ; Polígono 167 - Cor2
    .dw 0x00AF007F    ; Polígono 167 - Vertex2
    .dw 0x00000CA9    ; Polígono 167 - Cor3
    .dw 0x00AF0070    ; Polígono 167 - Vertex3
    .dw 0x0802177C    ; Polígono 168 - Cabeçalho
    .dw 0x3800633A    ; Polígono 168 - Comando + Cor0
    .dw 0x00A00080    ; Polígono 168 - Vertex0
    .dw 0x00006319    ; Polígono 168 - Cor1
    .dw 0x00A0008F    ; Polígono 168 - Vertex1
    .dw 0x0000673A    ; Polígono 168 - Cor2
    .dw 0x00AF008F    ; Polígono 168 - Vertex2
    .dw 0x000062F8    ; Polígono 168 - Cor3
    .dw 0x00AF0080    ; Polígono 168 - Vertex3
    .dw 0x080217A0    ; Polígono 169 - Cabeçalho
    .dw 0x38001E10    ; Polígono 169 - Comando + Cor0
    .dw 0x00A00090    ; Polígono 169 - Vertex0
    .dw 0x000000C7    ; Polígono 169 - Cor1
    .dw 0x00A0009F    ; Polígono 169 - Vertex1
    .dw 0x00001E2F    ; Polígono 169 - Cor2
    .dw 0x00AF009F    ; Polígono 169 - Vertex2
    .dw 0x000056D7    ; Polígono 169 - Cor3
    .dw 0x00AF0090    ; Polígono 169 - Vertex3
    .dw 0x080217C4    ; Polígono 170 - Cabeçalho
    .dw 0x38000527    ; Polígono 170 - Comando + Cor0
    .dw 0x00A000A0    ; Polígono 170 - Vertex0
    .dw 0x00005A77    ; Polígono 170 - Cor1
    .dw 0x00A000AF    ; Polígono 170 - Vertex1
    .dw 0x00006B1B    ; Polígono 170 - Cor2
    .dw 0x00AF00AF    ; Polígono 170 - Vertex2
    .dw 0x0000775B    ; Polígono 170 - Cor3
    .dw 0x00AF00A0    ; Polígono 170 - Vertex3
    .dw 0x080217E8    ; Polígono 171 - Cabeçalho
    .dw 0x38004E36    ; Polígono 171 - Comando + Cor0
    .dw 0x00A000B0    ; Polígono 171 - Vertex0
    .dw 0x0000022F    ; Polígono 171 - Cor1
    .dw 0x00A000BF    ; Polígono 171 - Vertex1
    .dw 0x00002316    ; Polígono 171 - Cor2
    .dw 0x00AF00BF    ; Polígono 171 - Vertex2
    .dw 0x00006F5C    ; Polígono 171 - Cor3
    .dw 0x00AF00B0    ; Polígono 171 - Vertex3
    .dw 0x0802180C    ; Polígono 172 - Cabeçalho
    .dw 0x38000672    ; Polígono 172 - Comando + Cor0
    .dw 0x00A000C0    ; Polígono 172 - Vertex0
    .dw 0x00000509    ; Polígono 172 - Cor1
    .dw 0x00A000CF    ; Polígono 172 - Vertex1
    .dw 0x00000EF5    ; Polígono 172 - Cor2
    .dw 0x00AF00CF    ; Polígono 172 - Vertex2
    .dw 0x000016F5    ; Polígono 172 - Cor3
    .dw 0x00AF00C0    ; Polígono 172 - Vertex3
    .dw 0x08021830    ; Polígono 173 - Cabeçalho
    .dw 0x380004E8    ; Polígono 173 - Comando + Cor0
    .dw 0x00A000D0    ; Polígono 173 - Vertex0
    .dw 0x000019CC    ; Polígono 173 - Cor1
    .dw 0x00A000DF    ; Polígono 173 - Vertex1
    .dw 0x00001B16    ; Polígono 173 - Cor2
    .dw 0x00AF00DF    ; Polígono 173 - Vertex2
    .dw 0x000006F4    ; Polígono 173 - Cor3
    .dw 0x00AF00D0    ; Polígono 173 - Vertex3
    .dw 0x08021854    ; Polígono 174 - Cabeçalho
    .dw 0x38001610    ; Polígono 174 - Comando + Cor0
    .dw 0x00A000E0    ; Polígono 174 - Vertex0
    .dw 0x00000D2A    ; Polígono 174 - Cor1
    .dw 0x00A000EF    ; Polígono 174 - Vertex1
    .dw 0x00002317    ; Polígono 174 - Cor2
    .dw 0x00AF00EF    ; Polígono 174 - Vertex2
    .dw 0x00001316    ; Polígono 174 - Cor3
    .dw 0x00AF00E0    ; Polígono 174 - Vertex3
    .dw 0x08021878    ; Polígono 175 - Cabeçalho
    .dw 0x3800216E    ; Polígono 175 - Comando + Cor0
    .dw 0x00A000F0    ; Polígono 175 - Vertex0
    .dw 0x0000094A    ; Polígono 175 - Cor1
    .dw 0x00A000FF    ; Polígono 175 - Vertex1
    .dw 0x00000EF5    ; Polígono 175 - Cor2
    .dw 0x00AF00FF    ; Polígono 175 - Vertex2
    .dw 0x00002B39    ; Polígono 175 - Cor3
    .dw 0x00AF00F0    ; Polígono 175 - Vertex3
    .dw 0x08FFFFFF    ; Polígono 176 - Cabeçalho
    .dw 0x38004699    ; Polígono 176 - Comando + Cor0
    .dw 0x00B00000    ; Polígono 176 - Vertex0
    .dw 0x00003616    ; Polígono 176 - Cor1
    .dw 0x00B0000F    ; Polígono 176 - Vertex1
    .dw 0x000029F4    ; Polígono 176 - Cor2
    .dw 0x00BF000F    ; Polígono 176 - Vertex2
    .dw 0x00003A78    ; Polígono 176 - Cor3
    .dw 0x00BF0000    ; Polígono 176 - Vertex3
    .dw 0x080218C0    ; Polígono 177 - Cabeçalho
    .dw 0x38004699    ; Polígono 177 - Comando + Cor0
    .dw 0x00B00010    ; Polígono 177 - Vertex0
    .dw 0x0000150D    ; Polígono 177 - Cor1
    .dw 0x00B0001F    ; Polígono 177 - Vertex1
    .dw 0x0000198F    ; Polígono 177 - Cor2
    .dw 0x00BF001F    ; Polígono 177 - Vertex2
    .dw 0x00003A77    ; Polígono 177 - Cor3
    .dw 0x00BF0010    ; Polígono 177 - Vertex3
    .dw 0x080218E4    ; Polígono 178 - Cabeçalho
    .dw 0x38004234    ; Polígono 178 - Comando + Cor0
    .dw 0x00B00020    ; Polígono 178 - Vertex0
    .dw 0x00002991    ; Polígono 178 - Cor1
    .dw 0x00B0002F    ; Polígono 178 - Vertex1
    .dw 0x00000CA9    ; Polígono 178 - Cor2
    .dw 0x00BF002F    ; Polígono 178 - Vertex2
    .dw 0x000025B1    ; Polígono 178 - Cor3
    .dw 0x00BF0020    ; Polígono 178 - Vertex3
    .dw 0x08021908    ; Polígono 179 - Cabeçalho
    .dw 0x38002DD2    ; Polígono 179 - Comando + Cor0
    .dw 0x00B00030    ; Polígono 179 - Vertex0
    .dw 0x00001D2E    ; Polígono 179 - Cor1
    .dw 0x00B0003F    ; Polígono 179 - Vertex1
    .dw 0x0000190C    ; Polígono 179 - Cor2
    .dw 0x00BF003F    ; Polígono 179 - Vertex2
    .dw 0x00000887    ; Polígono 179 - Cor3
    .dw 0x00BF0030    ; Polígono 179 - Vertex3
    .dw 0x0802192C    ; Polígono 180 - Cabeçalho
    .dw 0x3800214F    ; Polígono 180 - Comando + Cor0
    .dw 0x00B00040    ; Polígono 180 - Vertex0
    .dw 0x00004E96    ; Polígono 180 - Cor1
    .dw 0x00B0004F    ; Polígono 180 - Vertex1
    .dw 0x00000001    ; Polígono 180 - Cor2
    .dw 0x00BF004F    ; Polígono 180 - Vertex2
    .dw 0x00000C65    ; Polígono 180 - Cor3
    .dw 0x00BF0040    ; Polígono 180 - Vertex3
    .dw 0x08021950    ; Polígono 181 - Cabeçalho
    .dw 0x38005EF9    ; Polígono 181 - Comando + Cor0
    .dw 0x00B00050    ; Polígono 181 - Vertex0
    .dw 0x000056FB    ; Polígono 181 - Cor1
    .dw 0x00B0005F    ; Polígono 181 - Vertex1
    .dw 0x00005B19    ; Polígono 181 - Cor2
    .dw 0x00BF005F    ; Polígono 181 - Vertex2
    .dw 0x00000443    ; Polígono 181 - Cor3
    .dw 0x00BF0050    ; Polígono 181 - Vertex3
    .dw 0x08021974    ; Polígono 182 - Cabeçalho
    .dw 0x3800633D    ; Polígono 182 - Comando + Cor0
    .dw 0x00B00060    ; Polígono 182 - Vertex0
    .dw 0x00001CE9    ; Polígono 182 - Cor1
    .dw 0x00B0006F    ; Polígono 182 - Vertex1
    .dw 0x000077BE    ; Polígono 182 - Cor2
    .dw 0x00BF006F    ; Polígono 182 - Vertex2
    .dw 0x000056D8    ; Polígono 182 - Cor3
    .dw 0x00BF0060    ; Polígono 182 - Vertex3
    .dw 0x08021998    ; Polígono 183 - Cabeçalho
    .dw 0x38000C88    ; Polígono 183 - Comando + Cor0
    .dw 0x00B00070    ; Polígono 183 - Vertex0
    .dw 0x00005F1A    ; Polígono 183 - Cor1
    .dw 0x00B0007F    ; Polígono 183 - Vertex1
    .dw 0x000042B7    ; Polígono 183 - Cor2
    .dw 0x00BF007F    ; Polígono 183 - Vertex2
    .dw 0x000077DF    ; Polígono 183 - Cor3
    .dw 0x00BF0070    ; Polígono 183 - Vertex3
    .dw 0x080219BC    ; Polígono 184 - Cabeçalho
    .dw 0x38005F19    ; Polígono 184 - Comando + Cor0
    .dw 0x00B00080    ; Polígono 184 - Vertex0
    .dw 0x0000673A    ; Polígono 184 - Cor1
    .dw 0x00B0008F    ; Polígono 184 - Vertex1
    .dw 0x00000ED7    ; Polígono 184 - Cor2
    .dw 0x00BF008F    ; Polígono 184 - Vertex2
    .dw 0x000052B9    ; Polígono 184 - Cor3
    .dw 0x00BF0080    ; Polígono 184 - Vertex3
    .dw 0x080219E0    ; Polígono 185 - Cabeçalho
    .dw 0x380056F7    ; Polígono 185 - Comando + Cor0
    .dw 0x00B00090    ; Polígono 185 - Vertex0
    .dw 0x00002AB3    ; Polígono 185 - Cor1
    .dw 0x00B0009F    ; Polígono 185 - Vertex1
    .dw 0x00005AFD    ; Polígono 185 - Cor2
    .dw 0x00BF009F    ; Polígono 185 - Vertex2
    .dw 0x00001739    ; Polígono 185 - Cor3
    .dw 0x00BF0090    ; Polígono 185 - Vertex3
    .dw 0x08021A04    ; Polígono 186 - Cabeçalho
    .dw 0x38007B7C    ; Polígono 186 - Comando + Cor0
    .dw 0x00B000A0    ; Polígono 186 - Vertex0
    .dw 0x000062FA    ; Polígono 186 - Cor1
    .dw 0x00B000AF    ; Polígono 186 - Vertex1
    .dw 0x00006F5C    ; Polígono 186 - Cor2
    .dw 0x00BF00AF    ; Polígono 186 - Vertex2
    .dw 0x00005AFC    ; Polígono 186 - Cor3
    .dw 0x00BF00A0    ; Polígono 186 - Vertex3
    .dw 0x08021A28    ; Polígono 187 - Cabeçalho
    .dw 0x3800671B    ; Polígono 187 - Comando + Cor0
    .dw 0x00B000B0    ; Polígono 187 - Vertex0
    .dw 0x000012F5    ; Polígono 187 - Cor1
    .dw 0x00B000BF    ; Polígono 187 - Vertex1
    .dw 0x00003AFB    ; Polígono 187 - Cor2
    .dw 0x00BF00BF    ; Polígono 187 - Vertex2
    .dw 0x0000737D    ; Polígono 187 - Cor3
    .dw 0x00BF00B0    ; Polígono 187 - Vertex3
    .dw 0x08021A4C    ; Polígono 188 - Cabeçalho
    .dw 0x38000F15    ; Polígono 188 - Comando + Cor0
    .dw 0x00B000C0    ; Polígono 188 - Vertex0
    .dw 0x00000315    ; Polígono 188 - Cor1
    .dw 0x00B000CF    ; Polígono 188 - Vertex1
    .dw 0x000026DA    ; Polígono 188 - Cor2
    .dw 0x00BF00CF    ; Polígono 188 - Vertex2
    .dw 0x00002F1B    ; Polígono 188 - Cor3
    .dw 0x00BF00C0    ; Polígono 188 - Vertex3
    .dw 0x08021A70    ; Polígono 189 - Cabeçalho
    .dw 0x380002D4    ; Polígono 189 - Comando + Cor0
    .dw 0x00B000D0    ; Polígono 189 - Vertex0
    .dw 0x000002D4    ; Polígono 189 - Cor1
    .dw 0x00B000DF    ; Polígono 189 - Vertex1
    .dw 0x00003F3C    ; Polígono 189 - Cor2
    .dw 0x00BF00DF    ; Polígono 189 - Vertex2
    .dw 0x0000271A    ; Polígono 189 - Cor3
    .dw 0x00BF00D0    ; Polígono 189 - Vertex3
    .dw 0x08021A94    ; Polígono 190 - Cabeçalho
    .dw 0x38000AF5    ; Polígono 190 - Comando + Cor0
    .dw 0x00B000E0    ; Polígono 190 - Vertex0
    .dw 0x000016F6    ; Polígono 190 - Cor1
    .dw 0x00B000EF    ; Polígono 190 - Vertex1
    .dw 0x00001F1A    ; Polígono 190 - Cor2
    .dw 0x00BF00EF    ; Polígono 190 - Vertex2
    .dw 0x0000371A    ; Polígono 190 - Cor3
    .dw 0x00BF00E0    ; Polígono 190 - Vertex3
    .dw 0x08021AB8    ; Polígono 191 - Cabeçalho
    .dw 0x38001B17    ; Polígono 191 - Comando + Cor0
    .dw 0x00B000F0    ; Polígono 191 - Vertex0
    .dw 0x00001F17    ; Polígono 191 - Cor1
    .dw 0x00B000FF    ; Polígono 191 - Vertex1
    .dw 0x0000273A    ; Polígono 191 - Cor2
    .dw 0x00BF00FF    ; Polígono 191 - Vertex2
    .dw 0x000016F8    ; Polígono 191 - Cor3
    .dw 0x00BF00F0    ; Polígono 191 - Vertex3
    .dw 0x08FFFFFF    ; Polígono 192 - Cabeçalho
    .dw 0x38005B3C    ; Polígono 192 - Comando + Cor0
    .dw 0x00C00000    ; Polígono 192 - Vertex0
    .dw 0x0000677E    ; Polígono 192 - Cor1
    .dw 0x00C0000F    ; Polígono 192 - Vertex1
    .dw 0x00004F5D    ; Polígono 192 - Cor2
    .dw 0x00CF000F    ; Polígono 192 - Vertex2
    .dw 0x000032FC    ; Polígono 192 - Cor3
    .dw 0x00CF0000    ; Polígono 192 - Vertex3
    .dw 0x08021B00    ; Polígono 193 - Cabeçalho
    .dw 0x3800637E    ; Polígono 193 - Comando + Cor0
    .dw 0x00C00010    ; Polígono 193 - Vertex0
    .dw 0x0000679E    ; Polígono 193 - Cor1
    .dw 0x00C0001F    ; Polígono 193 - Vertex1
    .dw 0x00001E52    ; Polígono 193 - Cor2
    .dw 0x00CF001F    ; Polígono 193 - Vertex2
    .dw 0x0000535D    ; Polígono 193 - Cor3
    .dw 0x00CF0010    ; Polígono 193 - Vertex3
    .dw 0x08021B24    ; Polígono 194 - Cabeçalho
    .dw 0x38004AD9    ; Polígono 194 - Comando + Cor0
    .dw 0x00C00020    ; Polígono 194 - Vertex0
    .dw 0x000010EB    ; Polígono 194 - Cor1
    .dw 0x00C0002F    ; Polígono 194 - Vertex1
    .dw 0x0000571B    ; Polígono 194 - Cor2
    .dw 0x00CF002F    ; Polígono 194 - Vertex2
    .dw 0x00001E32    ; Polígono 194 - Cor3
    .dw 0x00CF0020    ; Polígono 194 - Vertex3
    .dw 0x08021B48    ; Polígono 195 - Cabeçalho
    .dw 0x38000887    ; Polígono 195 - Comando + Cor0
    .dw 0x00C00030    ; Polígono 195 - Vertex0
    .dw 0x00000887    ; Polígono 195 - Cor1
    .dw 0x00C0003F    ; Polígono 195 - Vertex1
    .dw 0x00004ED9    ; Polígono 195 - Cor2
    .dw 0x00CF003F    ; Polígono 195 - Vertex2
    .dw 0x000046B8    ; Polígono 195 - Cor3
    .dw 0x00CF0030    ; Polígono 195 - Vertex3
    .dw 0x08021B6C    ; Polígono 196 - Cabeçalho
    .dw 0x380010C9    ; Polígono 196 - Comando + Cor0
    .dw 0x00C00040    ; Polígono 196 - Vertex0
    .dw 0x00000000    ; Polígono 196 - Cor1
    .dw 0x00C0004F    ; Polígono 196 - Vertex1
    .dw 0x000073DF    ; Polígono 196 - Cor2
    .dw 0x00CF004F    ; Polígono 196 - Vertex2
    .dw 0x000046B8    ; Polígono 196 - Cor3
    .dw 0x00CF0040    ; Polígono 196 - Vertex3
    .dw 0x08021B90    ; Polígono 197 - Cabeçalho
    .dw 0x380010A6    ; Polígono 197 - Comando + Cor0
    .dw 0x00C00050    ; Polígono 197 - Vertex0
    .dw 0x000056F9    ; Polígono 197 - Cor1
    .dw 0x00C0005F    ; Polígono 197 - Vertex1
    .dw 0x0000212B    ; Polígono 197 - Cor2
    .dw 0x00CF005F    ; Polígono 197 - Vertex2
    .dw 0x00006B9E    ; Polígono 197 - Cor3
    .dw 0x00CF0050    ; Polígono 197 - Vertex3
    .dw 0x08021BB4    ; Polígono 198 - Cabeçalho
    .dw 0x380056D8    ; Polígono 198 - Comando + Cor0
    .dw 0x00C00060    ; Polígono 198 - Vertex0
    .dw 0x000073BE    ; Polígono 198 - Cor1
    .dw 0x00C0006F    ; Polígono 198 - Vertex1
    .dw 0x0000316C    ; Polígono 198 - Cor2
    .dw 0x00CF006F    ; Polígono 198 - Vertex2
    .dw 0x000039F0    ; Polígono 198 - Cor3
    .dw 0x00CF0060    ; Polígono 198 - Vertex3
    .dw 0x08021BD8    ; Polígono 199 - Cabeçalho
    .dw 0x380073BE    ; Polígono 199 - Comando + Cor0
    .dw 0x00C00070    ; Polígono 199 - Vertex0
    .dw 0x00003EB7    ; Polígono 199 - Cor1
    .dw 0x00C0007F    ; Polígono 199 - Vertex1
    .dw 0x000041F0    ; Polígono 199 - Cor2
    .dw 0x00CF007F    ; Polígono 199 - Vertex2
    .dw 0x00004633    ; Polígono 199 - Cor3
    .dw 0x00CF0070    ; Polígono 199 - Vertex3
    .dw 0x08021BFC    ; Polígono 200 - Cabeçalho
    .dw 0x38004678    ; Polígono 200 - Comando + Cor0
    .dw 0x00C00080    ; Polígono 200 - Vertex0
    .dw 0x000006F8    ; Polígono 200 - Cor1
    .dw 0x00C0008F    ; Polígono 200 - Vertex1
    .dw 0x00006FBF    ; Polígono 200 - Cor2
    .dw 0x00CF008F    ; Polígono 200 - Vertex2
    .dw 0x00004E74    ; Polígono 200 - Cor3
    .dw 0x00CF0080    ; Polígono 200 - Vertex3
    .dw 0x08021C20    ; Polígono 201 - Cabeçalho
    .dw 0x38001F5C    ; Polígono 201 - Comando + Cor0
    .dw 0x00C00090    ; Polígono 201 - Vertex0
    .dw 0x00005F1D    ; Polígono 201 - Cor1
    .dw 0x00C0009F    ; Polígono 201 - Vertex1
    .dw 0x00003A3B    ; Polígono 201 - Cor2
    .dw 0x00CF009F    ; Polígono 201 - Vertex2
    .dw 0x00006FBF    ; Polígono 201 - Cor3
    .dw 0x00CF0090    ; Polígono 201 - Vertex3
    .dw 0x08021C44    ; Polígono 202 - Cabeçalho
    .dw 0x38005AFC    ; Polígono 202 - Comando + Cor0
    .dw 0x00C000A0    ; Polígono 202 - Vertex0
    .dw 0x00006F3B    ; Polígono 202 - Cor1
    .dw 0x00C000AF    ; Polígono 202 - Vertex1
    .dw 0x000031D9    ; Polígono 202 - Cor2
    .dw 0x00CF00AF    ; Polígono 202 - Vertex2
    .dw 0x00003A5B    ; Polígono 202 - Cor3
    .dw 0x00CF00A0    ; Polígono 202 - Vertex3
    .dw 0x08021C68    ; Polígono 203 - Cabeçalho
    .dw 0x3800737C    ; Polígono 203 - Comando + Cor0
    .dw 0x00C000B0    ; Polígono 203 - Vertex0
    .dw 0x0000371B    ; Polígono 203 - Cor1
    .dw 0x00C000BF    ; Polígono 203 - Vertex1
    .dw 0x0000679E    ; Polígono 203 - Cor2
    .dw 0x00CF00BF    ; Polígono 203 - Vertex2
    .dw 0x0000361A    ; Polígono 203 - Cor3
    .dw 0x00CF00B0    ; Polígono 203 - Vertex3
    .dw 0x08021C8C    ; Polígono 204 - Cabeçalho
    .dw 0x38002AFA    ; Polígono 204 - Comando + Cor0
    .dw 0x00C000C0    ; Polígono 204 - Vertex0
    .dw 0x00002A99    ; Polígono 204 - Cor1
    .dw 0x00C000CF    ; Polígono 204 - Vertex1
    .dw 0x000073BF    ; Polígono 204 - Cor2
    .dw 0x00CF00CF    ; Polígono 204 - Vertex2
    .dw 0x000077DF    ; Polígono 204 - Cor3
    .dw 0x00CF00C0    ; Polígono 204 - Vertex3
    .dw 0x08021CB0    ; Polígono 205 - Cabeçalho
    .dw 0x380022D9    ; Polígono 205 - Comando + Cor0
    .dw 0x00C000D0    ; Polígono 205 - Vertex0
    .dw 0x0000371B    ; Polígono 205 - Cor1
    .dw 0x00C000DF    ; Polígono 205 - Vertex1
    .dw 0x00002B3C    ; Polígono 205 - Cor2
    .dw 0x00CF00DF    ; Polígono 205 - Vertex2
    .dw 0x00004F7E    ; Polígono 205 - Cor3
    .dw 0x00CF00D0    ; Polígono 205 - Vertex3
    .dw 0x08021CD4    ; Polígono 206 - Cabeçalho
    .dw 0x380022FA    ; Polígono 206 - Comando + Cor0
    .dw 0x00C000E0    ; Polígono 206 - Vertex0
    .dw 0x00001EF9    ; Polígono 206 - Cor1
    .dw 0x00C000EF    ; Polígono 206 - Vertex1
    .dw 0x000067BE    ; Polígono 206 - Cor2
    .dw 0x00CF00EF    ; Polígono 206 - Vertex2
    .dw 0x0000273A    ; Polígono 206 - Cor3
    .dw 0x00CF00E0    ; Polígono 206 - Vertex3
    .dw 0x08021CF8    ; Polígono 207 - Cabeçalho
    .dw 0x380012F8    ; Polígono 207 - Comando + Cor0
    .dw 0x00C000F0    ; Polígono 207 - Vertex0
    .dw 0x0000173B    ; Polígono 207 - Cor1
    .dw 0x00C000FF    ; Polígono 207 - Vertex1
    .dw 0x00005F9E    ; Polígono 207 - Cor2
    .dw 0x00CF00FF    ; Polígono 207 - Vertex2
    .dw 0x000067BF    ; Polígono 207 - Cor3
    .dw 0x00CF00F0    ; Polígono 207 - Vertex3
    .dw 0x08FFFFFF    ; Polígono 208 - Cabeçalho
    .dw 0x38003F1B    ; Polígono 208 - Comando + Cor0
    .dw 0x00D00000    ; Polígono 208 - Vertex0
    .dw 0x000073DF    ; Polígono 208 - Cor1
    .dw 0x00D0000F    ; Polígono 208 - Vertex1
    .dw 0x000077DF    ; Polígono 208 - Cor2
    .dw 0x00DF000F    ; Polígono 208 - Vertex2
    .dw 0x000077DF    ; Polígono 208 - Cor3
    .dw 0x00DF0000    ; Polígono 208 - Vertex3
    .dw 0x08021D40    ; Polígono 209 - Cabeçalho
    .dw 0x38007BFF    ; Polígono 209 - Comando + Cor0
    .dw 0x00D00010    ; Polígono 209 - Vertex0
    .dw 0x00001DAE    ; Polígono 209 - Cor1
    .dw 0x00D0001F    ; Polígono 209 - Vertex1
    .dw 0x000077DF    ; Polígono 209 - Cor2
    .dw 0x00DF001F    ; Polígono 209 - Vertex2
    .dw 0x000077DF    ; Polígono 209 - Cor3
    .dw 0x00DF0010    ; Polígono 209 - Vertex3
    .dw 0x08021D64    ; Polígono 210 - Cabeçalho
    .dw 0x380019AD    ; Polígono 210 - Comando + Cor0
    .dw 0x00D00020    ; Polígono 210 - Vertex0
    .dw 0x00003A54    ; Polígono 210 - Cor1
    .dw 0x00D0002F    ; Polígono 210 - Vertex1
    .dw 0x000073BF    ; Polígono 210 - Cor2
    .dw 0x00DF002F    ; Polígono 210 - Vertex2
    .dw 0x000077DF    ; Polígono 210 - Cor3
    .dw 0x00DF0020    ; Polígono 210 - Vertex3
    .dw 0x08021D88    ; Polígono 211 - Cabeçalho
    .dw 0x38004AB6    ; Polígono 211 - Comando + Cor0
    .dw 0x00D00030    ; Polígono 211 - Vertex0
    .dw 0x00004213    ; Polígono 211 - Cor1
    .dw 0x00D0003F    ; Polígono 211 - Vertex1
    .dw 0x00006B9E    ; Polígono 211 - Cor2
    .dw 0x00DF003F    ; Polígono 211 - Vertex2
    .dw 0x000077DF    ; Polígono 211 - Cor3
    .dw 0x00DF0030    ; Polígono 211 - Vertex3
    .dw 0x08021DAC    ; Polígono 212 - Cabeçalho
    .dw 0x38003E12    ; Polígono 212 - Comando + Cor0
    .dw 0x00D00040    ; Polígono 212 - Vertex0
    .dw 0x00004AD7    ; Polígono 212 - Cor1
    .dw 0x00D0004F    ; Polígono 212 - Vertex1
    .dw 0x000073BF    ; Polígono 212 - Cor2
    .dw 0x00DF004F    ; Polígono 212 - Vertex2
    .dw 0x00006FBF    ; Polígono 212 - Cor3
    .dw 0x00DF0040    ; Polígono 212 - Vertex3
    .dw 0x08021DD0    ; Polígono 213 - Cabeçalho
    .dw 0x38004AB7    ; Polígono 213 - Comando + Cor0
    .dw 0x00D00050    ; Polígono 213 - Vertex0
    .dw 0x00000C64    ; Polígono 213 - Cor1
    .dw 0x00D0005F    ; Polígono 213 - Vertex1
    .dw 0x000073DF    ; Polígono 213 - Cor2
    .dw 0x00DF005F    ; Polígono 213 - Vertex2
    .dw 0x00006FBE    ; Polígono 213 - Cor3
    .dw 0x00DF0050    ; Polígono 213 - Vertex3
    .dw 0x08021DF4    ; Polígono 214 - Cabeçalho
    .dw 0x38002D8D    ; Polígono 214 - Comando + Cor0
    .dw 0x00D00060    ; Polígono 214 - Vertex0
    .dw 0x00004612    ; Polígono 214 - Cor1
    .dw 0x00D0006F    ; Polígono 214 - Vertex1
    .dw 0x000073BF    ; Polígono 214 - Cor2
    .dw 0x00DF006F    ; Polígono 214 - Vertex2
    .dw 0x000073BF    ; Polígono 214 - Cor3
    .dw 0x00DF0060    ; Polígono 214 - Vertex3
    .dw 0x08021E18    ; Polígono 215 - Cabeçalho
    .dw 0x38004A54    ; Polígono 215 - Comando + Cor0
    .dw 0x00D00070    ; Polígono 215 - Vertex0
    .dw 0x000052B6    ; Polígono 215 - Cor1
    .dw 0x00D0007F    ; Polígono 215 - Vertex1
    .dw 0x000077DF    ; Polígono 215 - Cor2
    .dw 0x00DF007F    ; Polígono 215 - Vertex2
    .dw 0x000077DF    ; Polígono 215 - Cor3
    .dw 0x00DF0070    ; Polígono 215 - Vertex3
    .dw 0x08021E3C    ; Polígono 216 - Cabeçalho
    .dw 0x380052B6    ; Polígono 216 - Comando + Cor0
    .dw 0x00D00080    ; Polígono 216 - Vertex0
    .dw 0x00006B9E    ; Polígono 216 - Cor1
    .dw 0x00D0008F    ; Polígono 216 - Vertex1
    .dw 0x000073BF    ; Polígono 216 - Cor2
    .dw 0x00DF008F    ; Polígono 216 - Vertex2
    .dw 0x000073DF    ; Polígono 216 - Cor3
    .dw 0x00DF0080    ; Polígono 216 - Vertex3
    .dw 0x08021E60    ; Polígono 217 - Cabeçalho
    .dw 0x38006FBF    ; Polígono 217 - Comando + Cor0
    .dw 0x00D00090    ; Polígono 217 - Vertex0
    .dw 0x00003A3B    ; Polígono 217 - Cor1
    .dw 0x00D0009F    ; Polígono 217 - Vertex1
    .dw 0x0000361A    ; Polígono 217 - Cor2
    .dw 0x00DF009F    ; Polígono 217 - Vertex2
    .dw 0x000073BF    ; Polígono 217 - Cor3
    .dw 0x00DF0090    ; Polígono 217 - Vertex3
    .dw 0x08021E84    ; Polígono 218 - Cabeçalho
    .dw 0x38003A5B    ; Polígono 218 - Comando + Cor0
    .dw 0x00D000A0    ; Polígono 218 - Vertex0
    .dw 0x0000361A    ; Polígono 218 - Cor1
    .dw 0x00D000AF    ; Polígono 218 - Vertex1
    .dw 0x00003619    ; Polígono 218 - Cor2
    .dw 0x00DF00AF    ; Polígono 218 - Vertex2
    .dw 0x00003219    ; Polígono 218 - Cor3
    .dw 0x00DF00A0    ; Polígono 218 - Vertex3
    .dw 0x08021EA8    ; Polígono 219 - Cabeçalho
    .dw 0x38003A5B    ; Polígono 219 - Comando + Cor0
    .dw 0x00D000B0    ; Polígono 219 - Vertex0
    .dw 0x00006B9E    ; Polígono 219 - Cor1
    .dw 0x00D000BF    ; Polígono 219 - Vertex1
    .dw 0x00007BDF    ; Polígono 219 - Cor2
    .dw 0x00DF00BF    ; Polígono 219 - Vertex2
    .dw 0x00003A3A    ; Polígono 219 - Cor3
    .dw 0x00DF00B0    ; Polígono 219 - Vertex3
    .dw 0x08021ECC    ; Polígono 220 - Cabeçalho
    .dw 0x38005F7E    ; Polígono 220 - Comando + Cor0
    .dw 0x00D000C0    ; Polígono 220 - Vertex0
    .dw 0x0000679F    ; Polígono 220 - Cor1
    .dw 0x00D000CF    ; Polígono 220 - Vertex1
    .dw 0x000077DF    ; Polígono 220 - Cor2
    .dw 0x00DF00CF    ; Polígono 220 - Vertex2
    .dw 0x00007BDF    ; Polígono 220 - Cor3
    .dw 0x00DF00C0    ; Polígono 220 - Vertex3
    .dw 0x08021EF0    ; Polígono 221 - Cabeçalho
    .dw 0x38006B9E    ; Polígono 221 - Comando + Cor0
    .dw 0x00D000D0    ; Polígono 221 - Vertex0
    .dw 0x0000475D    ; Polígono 221 - Cor1
    .dw 0x00D000DF    ; Polígono 221 - Vertex1
    .dw 0x000077DF    ; Polígono 221 - Cor2
    .dw 0x00DF00DF    ; Polígono 221 - Vertex2
    .dw 0x000077DF    ; Polígono 221 - Cor3
    .dw 0x00DF00D0    ; Polígono 221 - Vertex3
    .dw 0x08021F14    ; Polígono 222 - Cabeçalho
    .dw 0x3800537D    ; Polígono 222 - Comando + Cor0
    .dw 0x00D000E0    ; Polígono 222 - Vertex0
    .dw 0x000073BF    ; Polígono 222 - Cor1
    .dw 0x00D000EF    ; Polígono 222 - Vertex1
    .dw 0x00005B7D    ; Polígono 222 - Cor2
    .dw 0x00DF00EF    ; Polígono 222 - Vertex2
    .dw 0x000073DF    ; Polígono 222 - Cor3
    .dw 0x00DF00E0    ; Polígono 222 - Vertex3
    .dw 0x08021F38    ; Polígono 223 - Cabeçalho
    .dw 0x3800679E    ; Polígono 223 - Comando + Cor0
    .dw 0x00D000F0    ; Polígono 223 - Vertex0
    .dw 0x00005B9E    ; Polígono 223 - Cor1
    .dw 0x00D000FF    ; Polígono 223 - Vertex1
    .dw 0x0000573C    ; Polígono 223 - Cor2
    .dw 0x00DF00FF    ; Polígono 223 - Vertex2
    .dw 0x0000535D    ; Polígono 223 - Cor3
    .dw 0x00DF00F0    ; Polígono 223 - Vertex3
    .dw 0x08FFFFFF    ; Polígono 224 - Cabeçalho
    .dw 0x380077DF    ; Polígono 224 - Comando + Cor0
    .dw 0x00E00000    ; Polígono 224 - Vertex0
    .dw 0x00006FBF    ; Polígono 224 - Cor1
    .dw 0x00E0000F    ; Polígono 224 - Vertex1
    .dw 0x000073DF    ; Polígono 224 - Cor2
    .dw 0x00EF000F    ; Polígono 224 - Vertex2
    .dw 0x000073BF    ; Polígono 224 - Cor3
    .dw 0x00EF0000    ; Polígono 224 - Vertex3
    .dw 0x08021F80    ; Polígono 225 - Cabeçalho
    .dw 0x38006FBF    ; Polígono 225 - Comando + Cor0
    .dw 0x00E00010    ; Polígono 225 - Vertex0
    .dw 0x000073BF    ; Polígono 225 - Cor1
    .dw 0x00E0001F    ; Polígono 225 - Vertex1
    .dw 0x00007BFF    ; Polígono 225 - Cor2
    .dw 0x00EF001F    ; Polígono 225 - Vertex2
    .dw 0x000077DF    ; Polígono 225 - Cor3
    .dw 0x00EF0010    ; Polígono 225 - Vertex3
    .dw 0x08021FA4    ; Polígono 226 - Cabeçalho
    .dw 0x380073BF    ; Polígono 226 - Comando + Cor0
    .dw 0x00E00020    ; Polígono 226 - Vertex0
    .dw 0x000077DF    ; Polígono 226 - Cor1
    .dw 0x00E0002F    ; Polígono 226 - Vertex1
    .dw 0x000073BF    ; Polígono 226 - Cor2
    .dw 0x00EF002F    ; Polígono 226 - Vertex2
    .dw 0x00007BFF    ; Polígono 226 - Cor3
    .dw 0x00EF0020    ; Polígono 226 - Vertex3
    .dw 0x08021FC8    ; Polígono 227 - Cabeçalho
    .dw 0x380077DF    ; Polígono 227 - Comando + Cor0
    .dw 0x00E00030    ; Polígono 227 - Vertex0
    .dw 0x000077DF    ; Polígono 227 - Cor1
    .dw 0x00E0003F    ; Polígono 227 - Vertex1
    .dw 0x00006FBF    ; Polígono 227 - Cor2
    .dw 0x00EF003F    ; Polígono 227 - Vertex2
    .dw 0x000073BF    ; Polígono 227 - Cor3
    .dw 0x00EF0030    ; Polígono 227 - Vertex3
    .dw 0x08021FEC    ; Polígono 228 - Cabeçalho
    .dw 0x380077DF    ; Polígono 228 - Comando + Cor0
    .dw 0x00E00040    ; Polígono 228 - Vertex0
    .dw 0x00006FBF    ; Polígono 228 - Cor1
    .dw 0x00E0004F    ; Polígono 228 - Vertex1
    .dw 0x000073DF    ; Polígono 228 - Cor2
    .dw 0x00EF004F    ; Polígono 228 - Vertex2
    .dw 0x000073BF    ; Polígono 228 - Cor3
    .dw 0x00EF0040    ; Polígono 228 - Vertex3
    .dw 0x08022010    ; Polígono 229 - Cabeçalho
    .dw 0x3800677E    ; Polígono 229 - Comando + Cor0
    .dw 0x00E00050    ; Polígono 229 - Vertex0
    .dw 0x000073DF    ; Polígono 229 - Cor1
    .dw 0x00E0005F    ; Polígono 229 - Vertex1
    .dw 0x000073BF    ; Polígono 229 - Cor2
    .dw 0x00EF005F    ; Polígono 229 - Vertex2
    .dw 0x000077DF    ; Polígono 229 - Cor3
    .dw 0x00EF0050    ; Polígono 229 - Vertex3
    .dw 0x08022034    ; Polígono 230 - Cabeçalho
    .dw 0x38006FBF    ; Polígono 230 - Comando + Cor0
    .dw 0x00E00060    ; Polígono 230 - Vertex0
    .dw 0x000077DF    ; Polígono 230 - Cor1
    .dw 0x00E0006F    ; Polígono 230 - Vertex1
    .dw 0x00006F9E    ; Polígono 230 - Cor2
    .dw 0x00EF006F    ; Polígono 230 - Vertex2
    .dw 0x00006B9E    ; Polígono 230 - Cor3
    .dw 0x00EF0060    ; Polígono 230 - Vertex3
    .dw 0x08022058    ; Polígono 231 - Cabeçalho
    .dw 0x380077DF    ; Polígono 231 - Comando + Cor0
    .dw 0x00E00070    ; Polígono 231 - Vertex0
    .dw 0x000077DF    ; Polígono 231 - Cor1
    .dw 0x00E0007F    ; Polígono 231 - Vertex1
    .dw 0x00006FBE    ; Polígono 231 - Cor2
    .dw 0x00EF007F    ; Polígono 231 - Vertex2
    .dw 0x000073BF    ; Polígono 231 - Cor3
    .dw 0x00EF0070    ; Polígono 231 - Vertex3
    .dw 0x0802207C    ; Polígono 232 - Cabeçalho
    .dw 0x380077DF    ; Polígono 232 - Comando + Cor0
    .dw 0x00E00080    ; Polígono 232 - Vertex0
    .dw 0x000077BF    ; Polígono 232 - Cor1
    .dw 0x00E0008F    ; Polígono 232 - Vertex1
    .dw 0x000077DF    ; Polígono 232 - Cor2
    .dw 0x00EF008F    ; Polígono 232 - Vertex2
    .dw 0x000077DF    ; Polígono 232 - Cor3
    .dw 0x00EF0080    ; Polígono 232 - Vertex3
    .dw 0x080220A0    ; Polígono 233 - Cabeçalho
    .dw 0x380077DF    ; Polígono 233 - Comando + Cor0
    .dw 0x00E00090    ; Polígono 233 - Vertex0
    .dw 0x00003619    ; Polígono 233 - Cor1
    .dw 0x00E0009F    ; Polígono 233 - Vertex1
    .dw 0x000035D4    ; Polígono 233 - Cor2
    .dw 0x00EF009F    ; Polígono 233 - Vertex2
    .dw 0x000073BF    ; Polígono 233 - Cor3
    .dw 0x00EF0090    ; Polígono 233 - Vertex3
    .dw 0x080220C4    ; Polígono 234 - Cabeçalho
    .dw 0x380031F9    ; Polígono 234 - Comando + Cor0
    .dw 0x00E000A0    ; Polígono 234 - Vertex0
    .dw 0x00003619    ; Polígono 234 - Cor1
    .dw 0x00E000AF    ; Polígono 234 - Vertex1
    .dw 0x00003618    ; Polígono 234 - Cor2
    .dw 0x00EF00AF    ; Polígono 234 - Vertex2
    .dw 0x00004236    ; Polígono 234 - Cor3
    .dw 0x00EF00A0    ; Polígono 234 - Vertex3
    .dw 0x080220E8    ; Polígono 235 - Cabeçalho
    .dw 0x38003A3A    ; Polígono 235 - Comando + Cor0
    .dw 0x00E000B0    ; Polígono 235 - Vertex0
    .dw 0x000073BE    ; Polígono 235 - Cor1
    .dw 0x00E000BF    ; Polígono 235 - Vertex1
    .dw 0x000073DF    ; Polígono 235 - Cor2
    .dw 0x00EF00BF    ; Polígono 235 - Vertex2
    .dw 0x00004EBB    ; Polígono 235 - Cor3
    .dw 0x00EF00B0    ; Polígono 235 - Vertex3
    .dw 0x0802210C    ; Polígono 236 - Cabeçalho
    .dw 0x380077DF    ; Polígono 236 - Comando + Cor0
    .dw 0x00E000C0    ; Polígono 236 - Vertex0
    .dw 0x000077DF    ; Polígono 236 - Cor1
    .dw 0x00E000CF    ; Polígono 236 - Vertex1
    .dw 0x000073BF    ; Polígono 236 - Cor2
    .dw 0x00EF00CF    ; Polígono 236 - Vertex2
    .dw 0x000073DF    ; Polígono 236 - Cor3
    .dw 0x00EF00C0    ; Polígono 236 - Vertex3
    .dw 0x08022130    ; Polígono 237 - Cabeçalho
    .dw 0x38006FBE    ; Polígono 237 - Comando + Cor0
    .dw 0x00E000D0    ; Polígono 237 - Vertex0
    .dw 0x000077DF    ; Polígono 237 - Cor1
    .dw 0x00E000DF    ; Polígono 237 - Vertex1
    .dw 0x000077DF    ; Polígono 237 - Cor2
    .dw 0x00EF00DF    ; Polígono 237 - Vertex2
    .dw 0x000073DF    ; Polígono 237 - Cor3
    .dw 0x00EF00D0    ; Polígono 237 - Vertex3
    .dw 0x08022154    ; Polígono 238 - Cabeçalho
    .dw 0x380077DF    ; Polígono 238 - Comando + Cor0
    .dw 0x00E000E0    ; Polígono 238 - Vertex0
    .dw 0x000073DF    ; Polígono 238 - Cor1
    .dw 0x00E000EF    ; Polígono 238 - Vertex1
    .dw 0x000077DF    ; Polígono 238 - Cor2
    .dw 0x00EF00EF    ; Polígono 238 - Vertex2
    .dw 0x000077DF    ; Polígono 238 - Cor3
    .dw 0x00EF00E0    ; Polígono 238 - Vertex3
    .dw 0x08022178    ; Polígono 239 - Cabeçalho
    .dw 0x38006FBE    ; Polígono 239 - Comando + Cor0
    .dw 0x00E000F0    ; Polígono 239 - Vertex0
    .dw 0x000077DF    ; Polígono 239 - Cor1
    .dw 0x00E000FF    ; Polígono 239 - Vertex1
    .dw 0x000077DF    ; Polígono 239 - Cor2
    .dw 0x00EF00FF    ; Polígono 239 - Vertex2
    .dw 0x00007BDF    ; Polígono 239 - Cor3
    .dw 0x00EF00F0    ; Polígono 239 - Vertex3
    .dw 0x08FFFFFF    ; Polígono 240 - Cabeçalho
    .dw 0x380073BF    ; Polígono 240 - Comando + Cor0
    .dw 0x00F00000    ; Polígono 240 - Vertex0
    .dw 0x00006B9E    ; Polígono 240 - Cor1
    .dw 0x00F0000F    ; Polígono 240 - Vertex1
    .dw 0x000073BF    ; Polígono 240 - Cor2
    .dw 0x00FF000F    ; Polígono 240 - Vertex2
    .dw 0x000077DF    ; Polígono 240 - Cor3
    .dw 0x00FF0000    ; Polígono 240 - Vertex3
    .dw 0x080221C0    ; Polígono 241 - Cabeçalho
    .dw 0x3800739E    ; Polígono 241 - Comando + Cor0
    .dw 0x00F00010    ; Polígono 241 - Vertex0
    .dw 0x00007BFF    ; Polígono 241 - Cor1
    .dw 0x00F0001F    ; Polígono 241 - Vertex1
    .dw 0x000077DF    ; Polígono 241 - Cor2
    .dw 0x00FF001F    ; Polígono 241 - Vertex2
    .dw 0x000077BF    ; Polígono 241 - Cor3
    .dw 0x00FF0010    ; Polígono 241 - Vertex3
    .dw 0x080221E4    ; Polígono 242 - Cabeçalho
    .dw 0x380077DF    ; Polígono 242 - Comando + Cor0
    .dw 0x00F00020    ; Polígono 242 - Vertex0
    .dw 0x000073BF    ; Polígono 242 - Cor1
    .dw 0x00F0002F    ; Polígono 242 - Vertex1
    .dw 0x00006FBE    ; Polígono 242 - Cor2
    .dw 0x00FF002F    ; Polígono 242 - Vertex2
    .dw 0x000077DF    ; Polígono 242 - Cor3
    .dw 0x00FF0020    ; Polígono 242 - Vertex3
    .dw 0x08022208    ; Polígono 243 - Cabeçalho
    .dw 0x380077DF    ; Polígono 243 - Comando + Cor0
    .dw 0x00F00030    ; Polígono 243 - Vertex0
    .dw 0x000073DF    ; Polígono 243 - Cor1
    .dw 0x00F0003F    ; Polígono 243 - Vertex1
    .dw 0x000077DF    ; Polígono 243 - Cor2
    .dw 0x00FF003F    ; Polígono 243 - Vertex2
    .dw 0x00006FBE    ; Polígono 243 - Cor3
    .dw 0x00FF0030    ; Polígono 243 - Vertex3
    .dw 0x0802222C    ; Polígono 244 - Cabeçalho
    .dw 0x380077DF    ; Polígono 244 - Comando + Cor0
    .dw 0x00F00040    ; Polígono 244 - Vertex0
    .dw 0x000073BE    ; Polígono 244 - Cor1
    .dw 0x00F0004F    ; Polígono 244 - Vertex1
    .dw 0x000077DF    ; Polígono 244 - Cor2
    .dw 0x00FF004F    ; Polígono 244 - Vertex2
    .dw 0x000077DF    ; Polígono 244 - Cor3
    .dw 0x00FF0040    ; Polígono 244 - Vertex3
    .dw 0x08022250    ; Polígono 245 - Cabeçalho
    .dw 0x380077DF    ; Polígono 245 - Comando + Cor0
    .dw 0x00F00050    ; Polígono 245 - Vertex0
    .dw 0x000073BF    ; Polígono 245 - Cor1
    .dw 0x00F0005F    ; Polígono 245 - Vertex1
    .dw 0x00006FBE    ; Polígono 245 - Cor2
    .dw 0x00FF005F    ; Polígono 245 - Vertex2
    .dw 0x000077DF    ; Polígono 245 - Cor3
    .dw 0x00FF0050    ; Polígono 245 - Vertex3
    .dw 0x08022274    ; Polígono 246 - Cabeçalho
    .dw 0x38006B9E    ; Polígono 246 - Comando + Cor0
    .dw 0x00F00060    ; Polígono 246 - Vertex0
    .dw 0x00006FBE    ; Polígono 246 - Cor1
    .dw 0x00F0006F    ; Polígono 246 - Vertex1
    .dw 0x000077DF    ; Polígono 246 - Cor2
    .dw 0x00FF006F    ; Polígono 246 - Vertex2
    .dw 0x000073BF    ; Polígono 246 - Cor3
    .dw 0x00FF0060    ; Polígono 246 - Vertex3
    .dw 0x08022298    ; Polígono 247 - Cabeçalho
    .dw 0x38006B9E    ; Polígono 247 - Comando + Cor0
    .dw 0x00F00070    ; Polígono 247 - Vertex0
    .dw 0x000073BE    ; Polígono 247 - Cor1
    .dw 0x00F0007F    ; Polígono 247 - Vertex1
    .dw 0x000073BF    ; Polígono 247 - Cor2
    .dw 0x00FF007F    ; Polígono 247 - Vertex2
    .dw 0x00007BFF    ; Polígono 247 - Cor3
    .dw 0x00FF0070    ; Polígono 247 - Vertex3
    .dw 0x080222BC    ; Polígono 248 - Cabeçalho
    .dw 0x38006B9D    ; Polígono 248 - Comando + Cor0
    .dw 0x00F00080    ; Polígono 248 - Vertex0
    .dw 0x00007BDF    ; Polígono 248 - Cor1
    .dw 0x00F0008F    ; Polígono 248 - Vertex1
    .dw 0x000077DF    ; Polígono 248 - Cor2
    .dw 0x00FF008F    ; Polígono 248 - Vertex2
    .dw 0x00006FBE    ; Polígono 248 - Cor3
    .dw 0x00FF0080    ; Polígono 248 - Vertex3
    .dw 0x080222E0    ; Polígono 249 - Cabeçalho
    .dw 0x380073DF    ; Polígono 249 - Comando + Cor0
    .dw 0x00F00090    ; Polígono 249 - Vertex0
    .dw 0x000035D4    ; Polígono 249 - Cor1
    .dw 0x00F0009F    ; Polígono 249 - Vertex1
    .dw 0x00005F5E    ; Polígono 249 - Cor2
    .dw 0x00FF009F    ; Polígono 249 - Vertex2
    .dw 0x00007BDF    ; Polígono 249 - Cor3
    .dw 0x00FF0090    ; Polígono 249 - Vertex3
    .dw 0x08022304    ; Polígono 250 - Cabeçalho
    .dw 0x380052B8    ; Polígono 250 - Comando + Cor0
    .dw 0x00F000A0    ; Polígono 250 - Vertex0
    .dw 0x00003A18    ; Polígono 250 - Cor1
    .dw 0x00F000AF    ; Polígono 250 - Vertex1
    .dw 0x00006FBE    ; Polígono 250 - Cor2
    .dw 0x00FF00AF    ; Polígono 250 - Vertex2
    .dw 0x00006B9E    ; Polígono 250 - Cor3
    .dw 0x00FF00A0    ; Polígono 250 - Vertex3
    .dw 0x08022328    ; Polígono 251 - Cabeçalho
    .dw 0x38004EBB    ; Polígono 251 - Comando + Cor0
    .dw 0x00F000B0    ; Polígono 251 - Vertex0
    .dw 0x000073BF    ; Polígono 251 - Cor1
    .dw 0x00F000BF    ; Polígono 251 - Vertex1
    .dw 0x00007BDF    ; Polígono 251 - Cor2
    .dw 0x00FF00BF    ; Polígono 251 - Vertex2
    .dw 0x000073BF    ; Polígono 251 - Cor3
    .dw 0x00FF00B0    ; Polígono 251 - Vertex3
    .dw 0x0802234C    ; Polígono 252 - Cabeçalho
    .dw 0x380077DF    ; Polígono 252 - Comando + Cor0
    .dw 0x00F000C0    ; Polígono 252 - Vertex0
    .dw 0x000077DF    ; Polígono 252 - Cor1
    .dw 0x00F000CF    ; Polígono 252 - Vertex1
    .dw 0x000073BF    ; Polígono 252 - Cor2
    .dw 0x00FF00CF    ; Polígono 252 - Vertex2
    .dw 0x000077DF    ; Polígono 252 - Cor3
    .dw 0x00FF00C0    ; Polígono 252 - Vertex3
    .dw 0x08022370    ; Polígono 253 - Cabeçalho
    .dw 0x380077DF    ; Polígono 253 - Comando + Cor0
    .dw 0x00F000D0    ; Polígono 253 - Vertex0
    .dw 0x000073BE    ; Polígono 253 - Cor1
    .dw 0x00F000DF    ; Polígono 253 - Vertex1
    .dw 0x000077DF    ; Polígono 253 - Cor2
    .dw 0x00FF00DF    ; Polígono 253 - Vertex2
    .dw 0x000077DF    ; Polígono 253 - Cor3
    .dw 0x00FF00D0    ; Polígono 253 - Vertex3
    .dw 0x08022394    ; Polígono 254 - Cabeçalho
    .dw 0x38006F9E    ; Polígono 254 - Comando + Cor0
    .dw 0x00F000E0    ; Polígono 254 - Vertex0
    .dw 0x00007BDF    ; Polígono 254 - Cor1
    .dw 0x00F000EF    ; Polígono 254 - Vertex1
    .dw 0x000077DF    ; Polígono 254 - Cor2
    .dw 0x00FF00EF    ; Polígono 254 - Vertex2
    .dw 0x00007BDF    ; Polígono 254 - Cor3
    .dw 0x00FF00E0    ; Polígono 254 - Vertex3
    .dw 0x080223B8    ; Polígono 255 - Cabeçalho
    .dw 0x380077DF    ; Polígono 255 - Comando + Cor0
    .dw 0x00F000F0    ; Polígono 255 - Vertex0
    .dw 0x000077DF    ; Polígono 255 - Cor1
    .dw 0x00F000FF    ; Polígono 255 - Vertex1
    .dw 0x000077DF    ; Polígono 255 - Cor2
    .dw 0x00FF00FF    ; Polígono 255 - Vertex2
    .dw 0x000077DF    ; Polígono 255 - Cor3
    .dw 0x00FF00F0    ; Polígono 255 - Vertex3

POLYGON_DATA_END:
