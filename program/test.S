.section .text
.globl _start

_start:
    lui   x1, 0x80000          # x1 = 0x80000000 (LED MMIO address)
    addi  x2, x0, 1            # x2 = 0b000001 (active LED bitmask)
    addi  x3, x0, 32           # x3 = 0b100000 (leftmost LED boundary)
    addi  x4, x0, 1            # x4 = 0b000001 (rightmost LED boundary)
    lui   x5, 0xD0             # x5 = 0x000D0000 (~851,968 delay iterations)

shift_left:
    sw    x2, 0(x1)            # Output LED bitmask to 0x80000000
    sw    x2, 0(x0)            # Write to RAM[0]
    lw    x6, 0(x0)            # Read back from RAM[0]
    add   x7, x5, x6           # x7 = delay count + bitmask

delay_l:
    addi  x7, x7, -1
    bne   x7, x0, delay_l      # Wait until delay finishes
    beq   x2, x3, shift_right  # If at bit 5 (32), reverse direction
    slli  x2, x2, 1            # Shift LED left (x2 <<= 1)
    jal   x0, shift_left

shift_right:
    srli  x2, x2, 1            # Shift LED right (x2 >>= 1)
    sw    x2, 0(x1)            # Output LED bitmask to 0x80000000
    add   x7, x5, x0           # Load delay count into x7

delay_r:
    addi  x7, x7, -1
    bne   x7, x0, delay_r      # Wait until delay finishes
    beq   x2, x4, pre_left     # If back at bit 0 (1), reverse direction
    jal   x0, shift_right

pre_left:
    slli  x2, x2, 1            # Step to bit 1 (2) so bit 0 isn't repeated twice
    jal   x0, shift_left