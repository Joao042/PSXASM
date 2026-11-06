;; DesenhaCursor:
    lui t5, 0x1F80
    li t7, UserRam
    lw a0, CursorX(t7)
    lw a1, CursorY(t7)

    sll t0, a1, 11 ;;transforma a coordenada y no formato do comando E5 (Offset Draw)
    or t0, t0, a0 ;; junta com a coordenada x
    lui t1, 0XE500 ;; define o comando
    or t0, t0, t1 ;; monta o comando para que o Cursor X,Y seja o ancora (ponto 0)
    sw t0, 0x1810(t5)

    li t0, 0x20FFFFFF ;; triangulo (cursor) branco
    sw t0, 0x1810(t5) 
    li t0, 0x00000000 ;; vertice 1 0x0
    sw t0, 0x1810(t5)
    li t0, 0x00080000 ;; vertice 2 0x8
    sw t0, 0x1810(t5)
    li t0, 0x00040006 ;; vertice 3 6x4
    sw t0, 0x1810(t5)
    
    li t0, 0xE5000000 ;; reseta offset
    sw t0, 0x1810(t5)


;; apagaCursor:
    li t0, 0x02FF0CA0 ; Retangulo roxo
    sw t0, 0x1F801810
    li t0, 0x00000000
    sw t0, 0x1F801810
    li t0, 0x00F00140
    sw t0, 0x1F801810
    
