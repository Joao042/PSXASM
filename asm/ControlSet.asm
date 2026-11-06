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


