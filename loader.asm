		.ba $8000
		
setlfs	.de $ffba
setnam	.de $ffbd
load	.de $$ffd5
msgflg	.de $9d

		lda #0
		sta *msgflg
		
		lda #0
		ldx #8
		ldy #1
		jsr setlfs
		lda #2
		ldx #<name1
		ldy #>name1
		jsr setnam
		lda #0
		jsr load
		
		lda #0
		ldx #8
		ldy #1
		jsr setlfs
		lda #6
		ldx #<name2
		ldy #>name2
		jsr setnam
		lda #0
		jsr load

		lda #0
		ldx #8
		ldy #1
		jsr setlfs
		lda #5
		ldx #<name3
		ldy #>name3
		jsr setnam
		lda #0
		jsr load

		jmp $7000
		
name1	.by 'ts'
name2	.by 'kernel'
name3	.by 'start'
