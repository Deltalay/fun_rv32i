`timescale 1ns / 1ps

module tb_top;

  reg clk;
  reg rst;
  wire [5:0] led;

  top uut (
      .clk(clk),
      .rst(rst),
      .led(led)
  );
  initial clk = 0;
  always #5 clk = ~clk;


  integer pass_count = 0;
  integer fail_count = 0;

  task check_reg;
    input integer index;
    input [31:0] expected;
    input [127:0] name;
    reg [31:0] actual;
    begin
      actual = uut.general_register.gp_register[index];

      if (actual !== expected) begin
        $display("FAIL %s: x%0d | Expected: 0x%08h (%0d) | Got: 0x%08h (%0d)", name, index,
                 expected, $signed(expected), actual, $signed(actual));
        fail_count = fail_count + 1;
      end else begin
        $display("PASS %s: x%0d = 0x%08h (%0d)", name, index, actual, $signed(actual));
        pass_count = pass_count + 1;
      end
    end
  endtask

  task check_mem;
    input integer word_index;
    input [31:0] expected;
    input [127:0] name;
    reg [31:0] actual;
    begin
      actual = uut.u_memory_module.memory[word_index];

      if (actual !== expected) begin
        $display("FAIL %s: MEM[%0d] | Expected: 0x%08h | Got: 0x%08h", name, word_index * 4,
                 expected, actual);
        fail_count = fail_count + 1;
      end else begin
        $display("PASS %s: MEM[%0d] = 0x%08h", name, word_index * 4, actual);
        pass_count = pass_count + 1;
      end
    end
  endtask

  initial begin
    $dumpfile("rv32i_test.vcd");
    $dumpvars(0, tb_top);

    uut.u_memory_module.memory[3] = 32'h0000_0000;

    // Active-low reset pulse
    rst = 1;
    #2 rst = 0;
    #20 rst = 1;


    wait (uut.PC == 32'd96);
    repeat (1) @(posedge clk);


    $display("R-TYPE & I-TYPE RESULTS");

    check_reg(1, 32'd20, "addi_x1");
    check_reg(2, 32'd3, "addi_x2");

    // R-type (OP_REG)
    check_reg(3, 32'd23, "add");
    check_reg(4, 32'd17, "sub");
    check_reg(5, 32'd23, "xor");  // 20 ^ 3 = 23 (was 24 in comment)
    check_reg(6, 32'd1, "slt");
    check_reg(7, 32'd0, "sltu");
    check_reg(8, 32'd23, "or");
    check_reg(9, 32'd2, "srl");
    check_reg(11, 32'hFFFF_FFF0, "addi_n16");
    check_reg(12, 32'hFFFF_FFFE, "sra");
    check_reg(13, 32'h1FFF_FFFE, "srl_neg");
    check_reg(14, 32'd23, "or_2");
    check_reg(15, 32'd0, "and");

    // I-type (OP_IMM)
    check_reg(16, 32'd15, "addi_n5");
    check_reg(17, 32'd1, "slti");
    check_reg(18, 32'd1, "sltiu");
    check_reg(19, 32'd19, "xori");
    check_reg(20, 32'd23, "ori");
    check_reg(21, 32'd4, "andi");
    check_reg(22, 32'd12, "slli");
    check_reg(23, 32'd5, "srli");
    check_reg(24, 32'hFFFF_FFFC, "srai");
    wait (uut.PC == 32'd156);
    repeat (5) @(posedge clk);
    $display("STORE & LOAD RESULTS");

    // Memory contents after sw, sh, sb (little-endian)
    check_mem(1, 32'h0000_0064, "sw_4");  // MEM[4]  = 100
    check_mem(2, 32'hFFFF_FFF6, "sw_8");  // MEM[8]  = -10
    check_mem(3, 32'h0023_0123, "sh_sb_12");  // MEM[12..13]=0x0123, MEM[14]=0x23

    // Store source registers
    check_reg(3, 32'd100, "addi_100");
    check_reg(4, 32'hFFFF_FFF6, "addi_n10");
    check_reg(5, 32'h0000_0123, "addi_123");

    // Loaded registers
    check_reg(6, 32'd100, "lw_4");
    check_reg(7, 32'hFFFF_FFF6, "lw_8");
    check_reg(8, 32'h0000_0123, "lh_12");
    check_reg(9, 32'h0000_0123, "lhu_12");
    check_reg(10, 32'h0000_0023, "lb_14");
    check_reg(11, 32'h0000_0023, "lbu_14");
    check_reg(12, 32'h0000_0001, "lb_13");
    check_reg(13, 32'h0000_0001, "lbu_13");

    $display("SUMMARY: %0d PASSED, %0d FAILED", pass_count, fail_count);

    if (fail_count != 0) $fatal(1, "RV32I testbench failed with %0d error(s).", fail_count);

    $finish;
  end

  // Simulation watchdog
  initial begin
    #10000;
    $display("ERROR: Simulation timeout! Current PC = 0x%08h (%0d)", uut.PC, uut.PC);
    $fatal;
  end

endmodule
