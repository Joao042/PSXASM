.psx
.create "RelPSX\demo.exe", 0x80010000-0x800

.org 0x80010000-0x800

    .db "PS-X EXE"
    .dw 0                       ; zero
    .dw 0                       ; zero
    .dw 0x80010000              ; initial PC
    .dw 0                       ; initial GP (R28)
    .dw 0x80010000              ; destination in RAM
    .dw ProgramEnd-ProgramStart ; filesize
    .dw 0                       ; memfill start
    .dw 0                       ; memfill size
    .dw 0x801FFF00              ; initial SP base
    .dw 0                       ; initial SP offset
    .dw 0                       ; reserved
    .dw 0                       ; reserved

.org 0x80010000

ProgramStart:

lui  t3, 0x1F80

;;reset da GPU

li t0, 0x00000000 ;; inicia o reset
sw t0, 0x1814(t3) 
li t0, 0x01000000 ;; limpa a fifo
sw t0, 0x1814(t3)
li t0, 0x03000000 ;; display off
sw t0, 0x1814(t3)
li t0, 0x04000000 ;; DMA off
sw t0, 0x1814(t3)
li t0, 0x80000037 ;; display mod ; 640x480i ntsc 24bit
sw t0, 0x1814(t3)
li t0, 0x06260C60 ;; H display 640
sw t0, 0x1814(t3)
li t0, 0x07048C23 ;; V display 480
sw t0, 0x1814(t3)










ProgramEnd:
.close