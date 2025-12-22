;  This program:
; 1)initializes memory
; 2)sets up the first task
; 3)sets up task2
; 4)starts multitasking
;
; task2 sets up task 3
; so a task is added at run time....neet, no?

		.li 'kernel.labels'
		
		.ba $7000
		
		sei     ;we are messing with zero page, and i dont think
		        ;c='s interrupt is gonna like it
		
		lda #$01
		sta *nexttsk    ;used by kernel
		lda #$00
		sta *tasknum    ;used by ts
		sta *$0a
		lda #qntm
		sta *tqntm
;must initialize pri array
		ldx #$0f
initpri	sta *pri,x
		dex
		cpx #$ff
		bne initpri
		
		lda #$ff
		sta *sp
		lda #$ca
		sta *spp
		lda #readyf + 1
		sta *pri

; the following routine is theh c equiv.:
; addtask(<t2,>t2,spp,pri)

		lda #<t2
		sta $f0
		lda #>t2
		sta $f1
		lda #$01
		sta $f2
		lda #$cb
		sta $f3
		jsr addtask     ;kernel should not do a brk unless task
		                ;is higher than task 00

; all setup routines done...lets start MULTI-Tasking!!!!!!!!

		jsr $c000
		
t1		inc $400
		jmp t1          ;for all those who dont know....
		                ;thhis is like basic 10 print "hi": goto 10

t2		lda #l,t3       ;addtask(t3,1,c5)
		sta $f0
		lda #h,t3
		sta $f1
		lda #$01
		sta $f2
		lda #$cc
		sta $f3
		jsr addtask     ;it should NOT ts at this point
t2loop	inc $401
		jmp t2loop

t3
		lda #13         ;line 13
		sta $f0
		lda #10         ;column 10
		sta $f1
		lda #<string    ;ptr to the string
		sta $f2
		lda #>string
		sta $f3
		lda #5          ;length of string
		sta $f4
		jsr print
		
		lda #1
		sta $f0
		lda #30
		sta $f1
		lda #$38
		sta $f2
		jsr printh
		
		lda #2
		sta $f0
		lda #30
		sta $f1
		lda #$#a0
		sta $f2
		jsr printh
		
		lda #3
		sta $f0
		lda #30
		sta $f1
		lda #$ff
		sta $f2
		jsr printh
		
t3loop	inc $402
		jmp t3loop

string	.by 'hello'     ;my assembler puts everything uppercase, so these
		                ;turns out as shifted chharacters (use lowercase)
