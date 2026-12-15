`timescale 1ns / 1ps

module tb_top;

  reg clk = 0;
  reg rst = 1;
  wire [5:0] led;
  top uut (
      .clk(clk),
      .rst(rst),
      .led(led)
  );


  always #5 clk = ~clk;
  always @(posedge clk) begin
    $display("TIME=%0t | PC=%h | STATE=%d | INSTR=%h | A=%h | B=%h | ALU=%h | WE=%b | RD=%d",
             $time, uut.PC, uut.current_state, uut.instruction, uut.alu_a, uut.alu_b,
             uut.alu_result, uut.gp_write_enable, uut.rd);
    $display("x1=%h | x2=%h | WE=%b | WADDR=%d | WDATA=%h", uut.general_register.gp_register[1],
             uut.general_register.gp_register[2], uut.gp_write_enable, uut.gp_write_register,
             uut.gp_write_data);


  end

  initial begin
    // MAKE LSP shut up about warning
    $display("LED: %h", led);
    // Reset
    #2;
    rst = 0;
    #20;
    rst = 1;

    // Inspect instruction memory
    $display("Instruction 0: %h", uut.instruction_memory.flash[0]);
    $display("Instruction 1: %h", uut.instruction_memory.flash[1]);
    $display("Instruction 2: %h", uut.instruction_memory.flash[2]);
    $display("Instruction 3: %h", uut.instruction_memory.flash[3]);

    #200

    // Inspect processor state
    $display(
        "PC = %h", uut.PC
    );
    $display("Current state = %d", uut.current_state);
    $display("Current instruction = %h", uut.instruction);
    $display("x1 = %d", uut.general_register.gp_register[1]);
    $display("x2 = %d", uut.general_register.gp_register[2]);
    $display("x3 = %d", uut.general_register.gp_register[3]);
    $display("x4 = %d", uut.general_register.gp_register[4]);

    // Verify results
    if (
        uut.general_register.gp_register[1] === 32'd10 &&
        uut.general_register.gp_register[2] === 32'd20 &&
        uut.general_register.gp_register[3] === 32'd30 &&
        uut.general_register.gp_register[4] === 32'd10
    ) begin
      $display("TEST PASSED!");
    end else begin
      $display("TEST FAILED!");
    end

    $finish;
  end

endmodule
