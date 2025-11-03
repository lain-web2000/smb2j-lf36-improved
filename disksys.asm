;-------------------------------------------------------------------------------------
;DEFINES

PPU_CTRL              = $2000
PPU_MASK              = $2001
PPU_STATUS            = $2002
PPU_SCROLL            = $2005
PPU_ADDR              = $2006
PPU_DATA              = $2007

DMC_FREQ              = $4010
APU_STATUS            = $4015
JOY1                  = $4016
JOY2_FRAME            = $4017

.base $e000
.fillvalue $ff

.pad $e000
LevelSelect:
	lda $06fc
	and #$0f
	tax
	lda LevelData,x
	sta $075f
	rts
	
.pad $e010
LevelData:
	.db $00, $00, $04, $00, $06, $07, $05, $00, $02, $01, $03, $00, $00, $00, $00, $00
	
.pad $e149
Delay131:
	pha
	lda #$16
	sec
DlyLoop:
	sbc #$01
	bcs DlyLoop
	pla
	rts

.pad $e18b
FDS_NMI:
	bit $0100
	bpl NMI_Vec1
	bvc NMI_Vec2
	jmp ($dffa)
NMI_Vec2:
	jmp ($dff8)
NMI_Vec1:
	bvc prg_e19d
	jmp ($dff6)
prg_e19d:
	lda $ff
	and #$7f
	sta $ff
	sta PPU_CTRL
	lda PPU_STATUS
	pla
	pla
	pla
	pla
	sta $0100
	pla
	rts

.pad $e1c7
FDS_IRQ:
	bit $0101
	bmi JMPAndDoThings
	bvc Part2
	ldx $4031
	sta $4024
	pla
	pla
	pla
	txa
	rts
Part2:
	pha
	lda $0101
	sec
	sbc #$01
	bcc ExitIRQ
	sta $0101
	lda $4031
ExitIRQ:
	pla
	rti
	
JMPAndDoThings:
	bvc DontJump
	jmp ($DFFE)
DontJump:
	pha
	lda $4030
	jsr Delay131
	pla
	rti
	
.pad $e1f8
LoadFiles:
	txa
	and #$03
	cmp #$02
	bne NoOra
	ora #$08
NoOra:
	sta $FFFF
	lda #$00
	rts
	
.pad $e239
WriteFileStub:
	pla
	clc
	adc #$04
	pha
	lda #$00
	rts

.pad $ee24
Reset:
	sei
	lda #$10
	sta PPU_CTRL
	lda #$06
	sta PPU_MASK
	ldx #$02
VBlank:
	lda PPU_STATUS
	bpl VBlank
	dex
	bne VBlank
	stx JOY1
	stx DMC_FREQ
	lda #$c0
	sta JOY2_FRAME
	lda #$0f
	sta APU_STATUS
	ldx #$ff
	txs
	
	lda #$c0
	sta $0100              ;PC action on NMI
	lda #$80
	sta $0101              ;PC action on IRQ
	lda $0102              ;mimic warm boot check in FDS BIOS
	cmp #$35
	bne ColdBoot           ;$0102 must be $35 for a warm boot
	lda $0103
	cmp #$53
	beq WarmBoot           ;$0103 will be $53 if game was soft-reset
	cmp #$ac
	bne ColdBoot           ;$0103 will be $ac if first boot of game
	lda #$53               ;if $0103 is $ac, change to $53 to indicate
	sta $0103              ;that the user did a soft-reset
	bne WarmBoot
ColdBoot:
	lda #$35               ;cold boot, must init PRG-RAM and CHR-RAM
	sta $0102              ;PC action on reset
	lda #$ac
	sta $0103              ;PC action on reset
WarmBoot:
	ldx #CopyToWRAMEnd-CopyToWRAM
CopyData:
	lda CopyToWRAM,X
	sta $0140,x
	dex
	bpl CopyData
	ldx #$00
	jsr $e1f8
	
	lda PPU_STATUS         ;FDS BIOS stuff
	lda #$00
	sta PPU_SCROLL
	sta PPU_SCROLL
	lda #$10
	sta PPU_STATUS
	cli
	jmp ($dffc)            ;run game
	
.pad $f800
CopyToWRAM:
MenuCursorTemplate:
        .db $22, $4b, $83
        .db $ce, $24, $24
        .db $00

MenuCursorTiles:
        .db $ce, $24, $ce
  
PlayerColors:
      .db $22, $16, $27, $18 ;player's normal colors, may be overwritten
      .db $22, $37, $27, $16 ;player's colors after grabbing fire flower
	  
	  ldy $0744
	  
	  .db $ff
	  
LeavesYPos:
        .db $30, $70, $b8, $50, $98, $30
        .db $70, $b8, $50, $98, $30, $70

LeavesXPos:
        .db $30, $30, $30, $60, $60, $a0
        .db $a0, $a0, $d0, $d0, $d0, $60

LeavesTile:
        .db $7b, $7b, $7b, $7b, $7a, $7a
        .db $7b, $7b, $7b, $7a, $7b, $7a

EnemyAttributeData:
      .db $01, $02, $03, $02, $22, $01, $03, $03
      .db $03, $01, $01, $02, $02, $21, $01, $02
      .db $01, $01, $02, $ff, $02, $02, $01, $01
      .db $02, $02, $02
	 
ChkPlayerNearPipe_Stub:
      lda $00                     ;get saved horizontal difference
      cmp #$21
	  rts

JumpMForceData:
  .db $20, $20, $1e, $28, $28, $0d, $04
 
FallMForceData:
  .db $70, $70, $60, $90, $90, $0a, $09
  
FrictionData:
  .db $e4, $98, $d0

HalfwayPageNybbles:
      .db $66, $60
      .db $88, $60
      .db $66, $70
      .db $77, $60
      .db $d6, $00
      .db $77, $80
      .db $70, $b0
      .db $00, $00
      .db $00, $00
	  
SoundEngineVector:
      jmp $D2A0

CopyToWRAMEnd:


.pad $ff00
CheckPlayerOpcode:
	lda $0753
	bne Exit
	asl $0702
	rol $0701
Exit:
	rts
.pad $fffa
	.dw FDS_NMI     ;nmi
    .dw Reset       ;reset
    .dw FDS_IRQ		;irq