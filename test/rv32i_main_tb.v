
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

  // 100 MHz simulation clock
  initial clk = 0;
  always #5 clk = ~clk;

  // Register checking task
  task check_reg;
    input integer index;
    input [31:0] expected;
    reg [31:0] actual;
    begin
      actual = uut.general_register.gp_register[index];

      if (actual !== expected) begin
        $display("FAIL: x%0d | Expected: %h | Got: %h", index, expected, actual);
        $fatal;
      end else begin
        $display("PASS: x%0d = %h", index, actual);
      end
    end
  endtask

  initial begin
    $dumpfile("rv32i_test.vcd");
    $dumpvars(0, tb_top);

    rst = 1;

    // Apply active-low reset
    #2 rst = 0;
    #20 rst = 1;

    // Wait until the final instruction is fetched
    wait (uut.PC == 32'd92);

    // Allow remaining pipeline states to complete
    repeat (5) @(posedge clk);

    $display("RV32I TEST RESULTS");

    // R-type results
    check_reg(1, 32'd20);
    check_reg(2, 32'd3);
    check_reg(3, 32'd23);
    check_reg(4, 32'd17);
    check_reg(5, 32'd24);
    check_reg(6, 32'd1);
    check_reg(7, 32'd0);
    check_reg(8, 32'd23);
    check_reg(9, 32'd2);

    check_reg(11, 32'hFFFFFFF0);
    check_reg(12, 32'hFFFFFFFE);
    check_reg(13, 32'h1FFFFFFE);

    check_reg(14, 32'd23);
    check_reg(15, 32'd0);

    // OP-IMM results
    check_reg(16, 32'd15);
    check_reg(17, 32'd1);
    check_reg(18, 32'd1);
    check_reg(19, 32'd19);
    check_reg(20, 32'd23);
    check_reg(21, 32'd4);
    check_reg(22, 32'd12);
    check_reg(23, 32'd5);
    check_reg(24, 32'hFFFFFFFC);


    $display("ALL TESTS PASSED!");


    $finish;
  end

  // Simulation watchdog
  initial begin
    #10000;
    $display("ERROR: Simulation timeout!");
    $fatal;
  end

endmodule
