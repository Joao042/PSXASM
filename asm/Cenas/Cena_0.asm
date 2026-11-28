
;;OnCreate
Img Layer1



;;Update
Retangulo Obj2, Obj2
Colisao Cursor, Obj1

TimerReg 120, t1
beqz t1, @@NaoD
nop
Img Layer_3_D
@@NaoD:


TimerMem 120, TimerT
lw t1, TimerT(s2)
nop
beqz t1, @@NaoD2
nop
Img Layer_4_D
@@NaoD2:

EsquerdaPara Cena_1


