
`timescale 1ns / 1ps

module tb_top;

  reg clk = 0;
  reg rst = 0;
  wire [5:0] led;

  top uut (
      .clk(clk),
      .rst(rst),
      .led(led)
  );

  always #5 clk = ~clk;
  always @(posedge clk) begin
    #1;
    $display("Time=%0t | PC=%h | State=%d | Instruction=%h", $time, uut.PC, uut.current_state,
             uut.instruction);
  end
  initial begin

    rst = 0;
    #20;
    rst = 1;
    $display("Instruction 0: %h", uut.instruction_memory.flash[0]);
    $display("Instruction 1: %h", uut.instruction_memory.flash[1]);
    $display("Instruction 2: %h", uut.instruction_memory.flash[2]);
    #200;
    $display("PC = %h", uut.PC);
    $display("Current state = %d", uut.current_state);

    $display("x1 = %d", uut.general_register.gp_register[1]);
    $display("x2 = %d", uut.general_register.gp_register[2]);
    $display("x3 = %d", uut.general_register.gp_register[3]);


    if (uut.general_register.gp_register[1] == 10 &&
            uut.general_register.gp_register[2] == 20 &&
            uut.general_register.gp_register[3] == 30) begin
      $display("TEST PASSED!");
    end else begin
      $display("TEST FAILED!");
    end

    $finish;
  end

endmodule
