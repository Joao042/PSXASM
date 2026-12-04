;; ============================================================
;; Cena_3: Fase de Encaixe e Combinação de 6 Retângulos Móveis
;; ============================================================

;; Fundo da cena
Img Layer1

;; Salva ra antes das chamadas jal
addiu   sp, sp, -4
sw      ra, 0(sp)

;; Inicializa a fase uma vez ao entrar na cena
lb      t0, Once(s1)
nop
beqz    t0, @@ja_iniciou
nop
sb      zero, Once(s1)
jal     FasePuzzle_Init
nop
@@ja_iniciou:

;; Atualiza lógica (pegar/arrastar/soltar/expulsar/verificar)
jal     FasePuzzle_Update
nop

;; Renderiza lacunas, botão, LEDs de acertos e peças via DMA
jal     FasePuzzle_RenderDMA
nop

;; Restaura ra da Cena_3
lw      ra, 0(sp)
addiu   sp, sp, 4

;; Se venceu, aguarda 2 segundos (120 frames) e desbloqueia -> Cena_0
lw      t0, PuzzleStatus(s2)
nop
beqz    t0, @@sem_vitoria
nop
TimerReg 120, t1
beqz    t1, @@sem_vitoria
nop
li      t0, 2
sb      t0, Once(s1)
li      s4, Cena_0
@@sem_vitoria:

EsquerdaPara Cena_2
