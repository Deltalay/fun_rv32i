# Initialize registers
addi x1, x0, 20
addi x2, x0, 3
# R-type instructions
add  x3, x1, x2       # 23
sub  x4, x1, x2       # 17
sll  x5, x2, x2       # 24
slt  x6, x2, x1       # 1
sltu x7, x1, x2       # 0
xor  x8, x1, x2       # 23
srl  x9, x1, x2       # 2
addi x11, x0, -16
sra  x12, x11, x2     # -2
srl  x13, x11, x2     # 0x1ffffffe
or   x14, x1, x2      # 23
and  x15, x1, x2      # 0
# OP-IMM instructions
addi  x16, x1, -5     # 15
slti  x17, x2, 5      # 1
sltiu x18, x2, -1     # 1
xori  x19, x1, 7      # 19
ori   x20, x1, 3      # 23
andi  x21, x1, 7      # 4
slli  x22, x2, 2      # 12
srli  x23, x1, 2      # 5
srai  x24, x11, 2     # -4
