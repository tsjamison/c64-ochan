; saves stack & half the zero page (zero page is basically used for
; registers to send information to system functions)

; The 6 steps of switching:
; 1) push registers
; 2) update waiting list
; 3) find suitable task
; 4) >save old stack and  ; if next and prev. tasks are the
; 5) <load new stack      ; same then skip these two steps.
; 6) pull registers

; stack storage:
; $10-1f=$f0-ff
; $00-0f=$e0-ef
; 32 bytes of zero page...should be enough.  it limits theh stack, tho.

        .li 'kernel.labels'

        .ba $c000

;install interrupt handler
;This interrupt handler is way too big.  Dunno what I should do with it.
;it interrupts by the tie it has to return.

        sei
		
		lda #<start
		sta $fffe
		
		lda #>start
		sta $ffff
		
		lda #<nmi
		sta $fffa
		sta $fffc
		
		lda #>nmi
		sta $fffb
		sta $fffd
		
		lda #$f8
		and *$01
		sta *$01
		cli
		rts
		
; 1. start of interrupt handler
start   pha
		txa
		pha
		tya
		pha
		
; 1.5. Test whether the task hahs it's quantum done with
;      The setting is in 'os.i'
		dec *tqntm
		beq gots
		jmp skpstk
gots    ldx #qntm
		stx tqntm       ;qntm reached...reset it.

; 2. update waiting list
uwl

; 3. finds a suitable task

;pseudocode:
;(x=current task #,ct=current task #)

;       mp=0
;loop:  x=x+1
;       if x=16 then x=0
;       if prri(x)>mp, thhen mp=pri(x):mpt=x
;       if x<>ct, then goto loop
;       if mp=0 then goto update waiting
;       if mpt=tasknum, then goto skpstk

;       bmi = if a<cmp then branchh

		ldx *tasknum
		lda #$00
		sta *mp         ;initialize max pri to 0
loop    inx
		cpx #mxtasks
		bne skpx0
		ldx #$00
skpx0   lda *pri,x
		and #readyf
		beq skpmx
		lda *pri,x
		and #prif
		cmp *mp
		bmi skpmx       ;if a<=mp, then skip
		beq skpmx
		sta *mp
		stx *mpt
skpmx   cpx *tasknum
		bne loop
		lda *mp
		beq uwl         ;no task ready to run
		cpx *mpt
		beq skpstk      ;same task running.
		lda *pri,x
		and #$10111111  ;clear running flag
		sta *pri,x

; 4. Now to fix up theh stacks and zero page

		lda *spp,x
		sta *hi
		lda #$00
		sta *lo
		tsx
		txa
		tay
		ldx *tasknum
		sta *sp,x
sloop   pla
		iny
		sta (lo),y
		cpy #$ff
		bne sloop
		ldy #$1f
szloop  lda $e0,y
		sta (lo),y
		dey
		cpy #$ff
		bne szloop

;old stack saved
;now to throw in new stack and zero page

		ldx *mpt
		lda *sp,x
		sta *tsp
		lda *spp,x
		sta *hi
lloop   lda (lo),y
		pha
		dey
		cpy *tsp
		bne lloop
		stx *tasknum
		
		ldy #$1f
lzloop  lda (lo),y
		sta $e0,y
		dey
		cpy #$ff
		bne lzloop
		lda *pri,x
		ora #$01000000
		sta *pri,x

;and to transfer back the registers

skpstk
		pla
		tay
		pla
		tax
		pla
		
		rti
		
; NMI handler
nmi     pha
		txa
		pha
		tya
		pha
		
		lda #$1
		sta $f0
		lda #$00
		sta $f1
		lda $0a
		sta $f2
		jsr printh
		inc $0a
		
		pla
		tay
		pla
		tax
		pla
		
		rti
