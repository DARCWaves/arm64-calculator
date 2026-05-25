.global _start

.section .data

erroDiv:
	 .ascii "Erro de Divisão ∅\n"
tamErro = . - erroDiv

menos:
	.ascii "-\n"

newline:
	.ascii "\n"

.section .bss

buffer:
	.skip 32

saida:
	.skip 1

.section .text

_start:
	mov x8, 63
	mov x0, 0
	adr x1, buffer
	mov x2, 32
	svc 0

	mov x2, 0
	mov w4, 0
	mov w5, 0
	mov w5, 0
	mov w6, 0
	mov w7, 0

Loop:
	ldrb w3, [x1, x2]

	cmp w3, #10
	beq Fim

	cmp w3, #'='
	beq Fim

	cmp w3, #'+'
	beq GuardaOperador

	cmp w3, #'-'
	beq GuardaOperador

	cmp w3, #'*'
	beq GuardaOperador

	cmp w3, #'/'
	beq GuardaOperador

	sub w3, w3, #'0'

	cmp w7, 0
	beq Numero1
	b Numero2

Numero1:
	mov w8, 10
	mul w4, w4, w8
	add w4, w4, w3

	add x2, x2, 1
	b Loop

Numero2:
	mov w8, 10
	mul w5, w5, w8
	add w5, w5, w3

	add x2, x2, 1
	b Loop

GuardaOperador:
	mov w6, w3
	mov w7, 1

	add x2, x2, 1
	b Loop

Fim:
	cmp w6, #'+'
	beq soma

	cmp w6, #'-'
	beq subtracao

	cmp w6, #'*'
	beq multiplicacao

	cmp w6, #'/'
	beq divisao

soma:
	add w9, w4, w5
	mov w14, 0
	bl Converter
	b Exit

subtracao:

	cmp w4, w5
	blt Negative

	sub w9, w4, w5
	mov w14, 0

	bl Converter
	b Exit

Negative:

	sub w9, w5,w4
	mov w14, 0

	mov x8, 64
	mov x0, 1
	adr x1, menos
	mov x2, 1
	svc 0

	bl Converter
	b Exit

multiplicacao:
	mul w9, w4, w5
	mov w14, 0
	bl Converter
	b Exit

divisao:
	cmp w5, 0
	beq Erro
	udiv w9, w4, w5
	mov w14, 0
	bl Converter
	b Exit

Erro:

	mov x8, 64
	mov x0, 1
	adr x1, erroDiv
	mov x2, tamErro
	svc 0

	b Exit

Converter:
	mov w11, 10
	udiv w10, w9, w11
	mul w12, w10, w11
	sub w13, w9, w12
	add w13, w13, #'0'
	mov w9, w10

	add w14, w14, 1
	sub sp, sp, 16
	strb w13, [sp]

	cmp w9, 0
	bne Converter

Imprimir:
	ldrb w13, [sp]
	add sp, sp, 16

	sub w14, w14, 1

	adr x1, saida
	strb w13, [x1]

	mov x8, 64
	mov x0, 1
	mov x2, 1
	svc 0

	cmp w14, 0
	bne Imprimir

	ret

Exit:

	mov x8, 64
	mov x0, 1
	adr x1, newline
	mov x2, 1
	svc 0

	b _start

	mov x8, 93
	mov x0, 0
	svc 0
