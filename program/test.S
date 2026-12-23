    addi x1,  x0, 20          # x1  = 20
    addi x2,  x0, 3           # x2  = 3

    add  x3,  x1, x2          # x3  = 20 + 3        = 23
    sub  x4,  x1, x2          # x4  = 20 - 3        = 17
    xor  x5,  x1, x2          # x5  = 20 ^ 3        = 24
    slt  x6,  x2, x1          # x6  = (3 < 20)      = 1
    sltu x7,  x1, x2          # x7  = (20 < 3)      = 0
    or   x8,  x1, x2          # x8  = 20 | 3        = 23
    srl  x9,  x1, x2          # x9  = 20 >> 3       = 2

    addi x11, x0, -16         # x11 = 0xFFFFFFF0 (-16)
    sra  x12, x11, x2         # x12 = 0xFFFFFFF0 >>> 3 = 0xFFFFFFFE (-2)
    srl  x13, x11, x2         # x13 = 0xFFFFFFF0 >>  3 = 0x1FFFFFFE

    or   x14, x1, x2          # x14 = 20 | 3        = 23
    and  x15, x1, x2          # x15 = 20 & 3        = 0

    addi  x16, x1, -5         # x16 = 20 + (-5)     = 15
    slti  x17, x1, 25         # x17 = (20 < 25)     = 1
    sltiu x18, x1, 25         # x18 = (20 < 25)     = 1
    xori  x19, x1, 7          # x19 = 20 ^ 7        = 19
    ori   x20, x1, 3          # x20 = 20 | 3        = 23
    andi  x21, x1, 7          # x21 = 20 & 7        = 4
    slli  x22, x2, 2          # x22 = 3 << 2        = 12
    srli  x23, x1, 2          # x23 = 20 >> 2       = 5
    srai  x24, x11, 2         # x24 = 0xFFFFFFF0 >>> 2 = 0xFFFFFFFC (-4)

    addi x3, x0, 100         # x3 = 100
    sw   x3, 4(x0)           # MEM[4] = 100

    addi x4, x0, -10        # x4 = -10
    sw   x4, 8(x0)           # MEM[8] = 0xFFFFFFF6

    addi x5, x0, 0x123      # x5 = 0x123
    sh   x5, 12(x0)         # MEM[12..13] = 0x0123

    sb   x5, 14(x0)         # MEM[14] = 0x23
    lw   x6, 4(x0)          # x6 = 100
        lw   x7, 8(x0)          # x7 = 0xFFFFFFF6

        lh   x8, 12(x0)         # x8 = 0x00000123
        lhu  x9, 12(x0)         # x9 = 0x00000123

        lb   x10, 14(x0)        # x10 = 0x00000023
        lbu  x11, 14(x0)        # x11 = 0x00000023

        lb   x12, 13(x0)        # x12 = 0x00000001
        lbu  x13, 13(x0)        # x13 = 0x00000001
