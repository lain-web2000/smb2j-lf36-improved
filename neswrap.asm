;-------------------------------------------------------------------------------------
;DIRECTIVES

;iNES header
 .db $4e,$45,$53,$1a                           ;  magic signature
 .db 4                                         ;  PRG ROM size in 16384 byte units
 .db 1                                         ;  CHR
 .db $81                                       ;  mirroring type and mapper number lower nibble
 .db $28                                       ;  mapper number upper nibble
 .db $00,$00,$00,$00,$00,$00,$00,$01
 
;bank 0
.incbin "sm2main.bin",$6000,$2000

;bank 1
.incbin "sm2main.bin",$6000,$0470
.incbin "sm2data2.bin"
.incbin "sm2main.bin",$729f

;bank 2
.incbin "sm2main.bin",$6000,$0470
.incbin "sm2data2.bin",$0000,$0160
.incbin "sm2data3.bin"
.incbin "sm2main.bin",$729f

;bank 3
.incbin "sm2main.bin",$6000,$02b4
.incbin "sm2data4.bin"
.incbin "sm2main.bin",$7200

;bank 4
.incbin "sm2main.bin",$2000,$2000

;bank 5
.incbin "sm2main.bin",$4000,$2000

;bank 6
.incbin "sm2main.bin",$0000,$2000

;bank 7
.include "disksys.asm"

;CHR (temp)
.incbin "SM2CHAR1.CHR"