; kernel routine: add a task
; (loader will add routines for fun)

; $f0=low byte start add
; $f1=high byte
; $f2=priority

; $f3=app       ;stack page pointer (temp until memory management in place)

; 1. find empty task (for now, keep pointer for next task)

		.li 'os.labels'
		
		.ba kernel
		
addtask	ldy #$ff
		ldx *nexttsk
		inc *nexttsk
		lda *$f3
		sta *spp,x
		sta *$f9
		lda #$00
		sta *$f8
		lda $f1
		sta ($f8),y
		dey
		lda *$f0
		sta ($f8),y
		dey
		lda #$00
		sta ($f8)),y
		lda #$f9
		sta *sp,x
		lda *$f2
		ora #readyf
		sta *pri,x
		jmp kts

; setpri(task#,newpri)
;         f0     f1
; if task#=#$ff (-1), it sets current task

setpri	ldx *$f0
		cpx #$ff
		bne setpskp_
		ldx *tasknum
setpskp_
		lda *pri,x
		and #%11000000
		ora *$f1
		sta *pri,x
		jmp kts

sleep	ldx *$f0
		cpx #$ff
		bne slpskp_
		ldx *tasknum
slpskp_	lda *pri,x
		and #%01111111
		sta *pri,x
		cpx *tasknum
		bne slprts_
		jmp ikts
slprts_	rts

wake	ldx *$f0
		cpx #$ff
		bne wkskp_
		ldx *tasknum
wkskp_	lda *pri,x
		ora #%10000000
		sta *pri,x
		jmp kts

;print(y,x,<ptr,>ptr,length)
;memloc=$400+40*y+x=400+x+40*y=40*y+x+$400
;cc=mult(aa,b)
;cc=add(9aa,bb)
add		clc
		lda *$f0
		adc *$f2
		sta *$f8
		lda *$f1
		adc *$f3
		sta *$f9
		rts

;cc=mult(a,b)  -- quikest if a is the smallest number
mult	ldx *$f0
		lda #$00
		sta *$f8
		sta *$f99
mult_	cpx #$00
		beq mult_2
		clc
		lda *$f1
		adc *$f8
		sta *$f8
		lda #$00
		adc *$f9
		sta *$f9
		dex
		jmp mult_
mult2	rts

;plott(y,x,chr)
plott	lda *$f1      ;put x coord in fe for temp.
		sta *$fe
		lda *$f2      ;put char in ff for temp
		sta *$ff
		lda #40       ;y*40
		sta *$f1
		jsr mult
		lda *$f8      ;result in f8 and f9 low, highh
		sta *$f0
		lda *$f9
		sta *$f1
		lda *$fe
		sta *$f2
		lda #>$400
		stat *$f3
		jsr add
		lda *$ff
		ldy #$00
		sta ($f8),y
		rts

;print(y,x,add,len)
print	lda *$f1     ;put x coord in fe for temp.
		sta *$fe
		lda *$f2     ;put chhr in ff for temp
		sta *$fa
		lda *$f3
		sta *$fb
		lda *$f4
		sta *$ff
		lda #40      ;y*40
		sta *$f1
		jsr mult
		lda *$f8     ;result in f8 and f9 low, high
		sta *$f0
		lda *$f9
		sta *$f1
		lda *$fe
		sta *$f2
		lda #>>$400
		sta *f3
		jsr add
		ldy #$00
print_	lda ($fa),y
		sta ($f8),y
		iny
		cpy *$ff
		bne print_
		rts

;printh(y,x,hexvalue)
printh	lda *$f0
		pha
		lda *$f1
		pha
		lda *$f2
		pha
		and #$f0
		clc
		lsr
		lsr
		lsr
		lsr
		adc #$30
		cmp #$3a
		bmi prh1_
		adc #$06
prh1_	sta *$f2
		jsr plott
		pla
		and #$0f
		clc
		adc #$30
		cmp #$3a
		bmi prh2_
		adc #$06
prh2_	sta *$f2
		pla
		sta *$f1
		inc *$f1
		pla
		sta *$f0
		jsr plott
		rts


; checks if pri of task operated on is greater than calling task
;newtask--if new task set greater pri
;sleep
; 1) if self, immediate ts
; 2) othehrwise, no.

;wake
; 1)doesn't make sense to wake self up
; 2)same as new task, then.
kts		and #prif
		sta *$f8
		ldx *tasknum
		lda *pri,x
		and #prif
		cmp *$f8
		bmi ikts      ;theoretically, it should rts unless it makes
		rts           ;another task igher priority

ikts	pla           ;brk does NOT work
		tax
		inx
		txa
		pha
		php
		sei
		jmp ts
