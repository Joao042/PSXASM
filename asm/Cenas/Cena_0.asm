;;OnCreate
ImgOnCreate Layer1



;;Update
Colisao Cursor, Obj2
EsquerdaPara Cena_1

    SetTimer 65
    lw t1, Timer+4(s1)
    nop
    xori t1, 1
    beqz t1, @@NaoAtingiuTm
    nop
    Img Layer_4_D
    @@NaoAtingiuTm:
