;================Fixos===============
    Estatico Layer1

;=============Atualizaveis===========
    Calc_Ret Obj2
    Colisao_Ret Cursor, Obj1
    ResetPuzzleLed Cursor, ResetBtn, LastBotao
    CreatePad Pad, 4

    ;TimerReg 120, t1
    beqz t1, @@NaoD
    nop
    Dinamico Layer_3_D
    
    @@NaoD:
        TimerMem 120, TimerT
        lw t1, TimerT(s1)
        nop
        beqz t1, @@NaoD2
        nop
        li t0, 0x00A01B0F
        sw t0, Pad+16(s2)
    @@NaoD2:
        EsquerdaPara Cena0_1