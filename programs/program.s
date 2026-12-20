    .option norvc
    .option norelax
    .section .text
    .globl _start

_start:
    addi x1, x0, 0
    addi x2, x0, 21
    addi x3, x2, 10
    add  x4, x3, x2
    sub  x5, x4, x2
    and  x6, x5, x2
    or   x7, x6, x2
    xor  x8, x7, x2
    addi x10, x0, 2
    sll  x9, x2, x10
    srl  x11, x9, x10
    andi x12, x7, 15
    ori  x13, x12, 16
    xori x14, x13, 3
    slli x15, x2, 2
    srli x16, x15, 1
    sd   x2, 0(x1)
    ld   x17, 0(x1)
    add  x18, x17, x2
    addi x19, x0, 77
    sd   x19, 8(x1)
    ld   x20, 8(x1)
    addi x21, x0, 5
    addi x22, x0, 5
    beq  x21, x22, taken_target
    addi x23, x0, 99
    sd   x19, 16(x1)
taken_target:
    addi x25, x0, 1
    beq  x21, x2, not_taken_target
    addi x26, x0, 7
not_taken_target:
    addi x27, x0, 8
    addi x28, x0, -1
    addi x29, x0, 1
    blt  x28, x29, blt_target
    addi x30, x0, 99
blt_target:
    addi x31, x0, 42
