# This program computes the value of Amdahl’s Law
		.data
inputOne:	.asciiz	"\nInput the number of processors, 0 to terminate: "
inputTwo:	.asciiz	"\nInput the percent of the program that must be run serially: "
output:		.asciiz	"\nThe maximum performance gain using Amdahls Law is: "
err:		.asciiz	"\nInvalid input, try again."
one:		.float	1.0
c99:		.float	99.0
c100:		.float	100.0
		.text
		.globl	main
main:
	li		$v0, 4			# print string
	la		$a0, inputOne		# load add
	syscall
	li		$v0, 5			# read integer
	syscall
	move		$s0, $v0		# $s0 = N
	beqz		$s0, quit		# if N = 0, terminate
	bgtz		$s0, getPercent		# if N > 0, continue
	jal		error			# if N < 0, throw error
	j		main			# ask again

getPercent:
	li		$v0, 4			# print string
	la		$a0, inputTwo		# load add
	syscall
	li		$v0, 6			# read float into $f0
	syscall
	l.s		$f2, one		# $f2  = 1.0
	l.s		$f10, c99		# $f10 = 99.0
	c.lt.s		$f0, $f2		# is percent < 1 ?
	bc1t		badPercent
	c.lt.s		$f10, $f0		# is percent > 99 ?
	bc1t		badPercent

	l.s		$f10, c100		# $f10 = 100.0
	div.s		$f4, $f0, $f10		# S = percent / 100
	sub.s		$f6, $f2, $f4		# 1 - S
	mtc1		$s0, $f8		# N into FP register
	cvt.s.w		$f8, $f8		# convert N to float
	div.s		$f6, $f6, $f8		# (1 - S) / N
	add.s		$f6, $f4, $f6		# S + (1 - S) / N
	div.s		$f12, $f2, $f6		# speedup = 1 / denominator

	li		$v0, 4			# print string
	la		$a0, output		# result label
	syscall
	li		$v0, 2			# print float
	syscall
	j		main			# jump back
error:
	li		$v0, 4			# print string
	la		$a0, err		# error message
	syscall
	jr		$ra			# return to caller
badPercent:
	jal		error			# call bad percent
	j		getPercent		# ask for percent again
quit:
	li		$v0, 10			# quit
	syscall