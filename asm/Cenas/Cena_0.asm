
;;OnCreate
Img Layer1



;;Update
Retangulo Obj2, Obj2
Colisao Cursor, Obj1
ColisaoCCaixa Obj2, Obj1
EsquerdaPara Cena_1

    SetTimer Timer, 600
    lw t1, Timer+4(s1)
    nop
    xori t1, 1
    beqz t1, @@NaoAtingiuTm
    nop
    Img Layer_4_D
    @@NaoAtingiuTm:

