module rv32i_flash #(
    parameter DEPTH = 4096
) (
    input             clk,
    input      [31:0] flash_addr,
    output reg [31:0] flash_data
);

  reg [31:0] flash[0:DEPTH-1];

  integer i;
  initial begin

    $readmemh("output.hex", flash);
  end

  always @(posedge clk) begin
    flash_data <= flash[flash_addr[31:2]];
  end

endmodule
