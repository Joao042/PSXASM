.psx
.create "RelPSX\demo.exe", 0x80010000-0x800 ;0x800 byte header

    .org 0x80010000-0x800 ;EXE Header
	
	.db "PS-X EXE"		;0000:
	.dw 0				;0008:
	.dw 0				;000C:
	.dw 0x80010000		;0010: Execution address
	.dw 0xFFFFFFFF		;0014: Initial GP/R28
	.dw 0x80010000		;0018: Destination address in RAM
	.dw ProgramEnd-ProgramStart ;001C: Program Length
	.dw 0				;0020:
	.dw 0				;0024:
	.dw 0				;0028:
	.dw 0				;002C:
	.dw 0x801FFF00		;0030: Initial SP & FP
	
	
	.org 0x80010000 		;Entry Point Of Code


ProgramStart:


; ============================================================
; Inicialização da GPU
; ============================================================
    lui     t3, 0x1F80                  ; IO_BASE

    ; Reset GPU
    li      t0, 0x00000000
    sw      t0, 0x1814(t3)
    ; Display Mode 320x240 16bpp NTSC
    li      t0, 0x08000001
    sw      t0, 0x1814(t3)
    ; H Display Range
    li      t0, 0x06C60260
    sw      t0, 0x1814(t3)
    ; V Display Range
    li      t0, 0x07042018
    sw      t0, 0x1814(t3)
    ; Display Enable
    li      t0, 0x03000000
    sw      t0, 0x1814(t3)

    ;Setup Drawing area
	    li t0,0xE1000400
        sw t0,0x1810(t3)			;GP0 Command Port 0x1F801810
    ;Start 0,0	
	    li t0,0xE3000000		;$E3 - Drawing Area TopLeft - %YYYYYYYYYYXXXXXXXXXX (10 bit X Y)
        sw t0,0x1810(t3)			;GP0 Command Port 0x1F801810
    ; End 319x239
        li t0, 0xE403BD3F       ;$E4 - Drawing Area Bottom Right  
        sw t0, 0x1810(t3)
    ;Offset 0
	    li t0,0xE5000000		;$E5 - Drawing Offset - %YYYYYYYYYYYXXXXXXXXXXXX
        sw t0,0x1810(t3)			;GP0 Command Port 0x1F801810


.definelabel UserRam,0x00020000	  ;Address of our program ram

P1        equ UserRam+0x200
CursorX   equ 0x104
CursorY   equ 0x108
vertice1X equ 0x10C
vertice1Y equ 0x110
Cliques   equ 0x114
Pulso     equ 0x118






;;desenha o fundo
    lui t3, 0x1F80
    li t0, 0x02FF0CA0 ; Retangulo roxo
    sw t0, 0x1810(t3)
    li t0, 0x00000000
    sw t0, 0x1810(t3)
    li t0, 0x00F00140
    sw t0, 0x1810(t3)

;;contador de cliques zerado
li t7, UserRam
sw zero, Cliques(t7)
    
;;posicao inicial do cursor
    li t7, UserRam
    li t8, 160
    sw t8, CursorX(t7)
    li t8, 120
    sw t8, CursorY(t7)
    jal DesenhaCursor
    nop

;;inicia controle
    li t0, 0xB0
    li t1, 0x12 ; initpad
    la a0, P1
    li a1, 0x22 
    jalr t0
    nop
;;ativa controle   
    li t0, 0XB0
    li t1, 0x13 ;;startpad
    jalr t0
    nop



    
    

; ============================================================
; Loop infinito
; ============================================================
InfLoop:
    li t0,0x040000
    Delay:
    addi t0, t0, -1
    bnez t0,Delay
    nop

    ;;testa direção
    

    li t6, P1
    lbu a3, 2(t6);;direcionais
    lbu t4, 3(t6);;outros botoes
    nop

    ;;testa Clique
    andi t0, t4, 0b00000100
    bnez t0, NClique
    nop

    jal onClick
    nop
    NClique:

    
    

    li t1, 255
    beq t1, a3, InfLoop ;;verifica se existe algum botao pressionado
    nop

    addi sp, sp, -4
    sw a3, 0(sp)
        jal apagaCursor
        nop
    lw a3, 0(sp)
    addi sp,sp,4

    li t7, UserRam
    lw a0, CursorX(t7)
    lw a1, CursorY(t7)

    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;testa direções 

    ;;testa direita
    andi t0, a3, 0b00100000 ;; verifica se direita não está pressionado
    bnez t0, Ndireita
    nop
    li t0, 319
    beq t0, a0, Ndireita ;; verifica se está dentro da tela (pela direita)
    nop
    addi a0, a0, 1 ;; soma 1px para andar na diretia, se a diretia está pressionada
    Ndireita:
    ;testa esquerda
    andi t0, a3, 0b10000000 ;; verifica se esquerda não está pressionado
    bnez t0, Nesquerda
    nop
    li t0, 1
    beq t0, a0, Nesquerda ;; verifica se está dentro da tela (pela esquerda)
    nop
    addi a0, a0, -1 ;; subtrai 1px para andar na esquerda, se a esquerda está pressionada
    Nesquerda:
    ;testa cima
    andi t0, a3, 0b00010000 ;; verifica se cima não está pressionado
    bnez t0, Ncima
    nop
    li t0, 1
    beq t0, a1, Ncima ;; verifica se está dentro da tela (por cima)
    nop
    addi a1, a1, -1 ;; subtrai 1px para andar para cima, se a cima está pressionada
    Ncima:
    ;testa baixo
    andi t0, a3, 0b01000000 ;; verifica se baixo não está pressionado
    bnez t0, Nbaixo
    nop
    li t0, 239
    beq t0, a1, Nbaixo ;; verifica se está dentro da tela (por baixo)
    nop
    addi a1, a1, 1 ;; soma 1px para andar para baixo, se baixo está pressionada
    Nbaixo:



    sw a0, CursorX(t7)
    sw a1, CursorY(t7)

    jal DesenhaCursor ;; atualiza posição
    nop

    j   InfLoop
    nop

 onClick:
    lui  t5, 0x1F80
    li   t7, UserRam
    lw   a0, CursorX(t7)
    lw   a1, CursorY(t7)
    lw   t0, Cliques(t7)
    nop
    bnez t0, SegundoClique
    nop

    ;; primeiro clique: salva o vértice 
    sw   a0, vertice1X(t7)
    sw   a1, vertice1Y(t7)
    li   t0, 1
    sw   t0, Cliques(t7)
    jr   ra
    nop

SegundoClique:
    sw   zero, Cliques(t7)      ; volta ao estado inicial
    lw   v0, vertice1X(t7)
    lw   v1, vertice1Y(t7)
    nop
    li t0, 0x40FFFFFF
    sw t0, 0x1810(t5)
    
    andi t3, v0, 0xFFFF
    sll t4, v1, 16
    or t3, t3, t4
    sw t3, 0x1810(t5)

    andi t3, a0, 0xFFFF
    sll t4, a1, 16
    or t3, t3, t4
    sw t3, 0x1810(t5)
    

    jr ra
    nop
 



    DesenhaCursor:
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

    jr ra
    nop

    apagaCursor:
    li t0, 0x02FF0CA0 ; Retangulo roxo
    sw t0, 0x1F801810
    li t0, 0x00000000
    sw t0, 0x1F801810
    li t0, 0x00F00140
    sw t0, 0x1F801810
    
    jr ra
    nop

    
    .align 2048
ProgramEnd:
    .close