module rv32i_imm_gen (
    input  wire [31:0] instruction,
    input  wire [ 2:0] instruction_type,
    output reg  [31:0] immediate
);
  localparam TYPE_I = 3'b010;
  localparam TYPE_S = 3'b011;
  localparam TYPE_B = 3'b100;
  localparam TYPE_U = 3'b101;
  localparam TYPE_J = 3'b110;

  always @(*) begin
    immediate = 32'b0;

    case (instruction_type)
      TYPE_I: begin
        immediate = {{20{instruction[31]}}, instruction[31:20]};
      end
      TYPE_U: begin
        immediate = instruction[31:12] << 12;
      end
      TYPE_S: begin
        immediate = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
      end
      TYPE_B: begin
        immediate = {
          {19{instruction[31]}},
          instruction[31],
          instruction[7],
          instruction[30:25],
          instruction[11:8],
          1'b0
        };
      end
      TYPE_J: begin
        immediate = {
          {11{instruction[31]}},
          instruction[31],
          instruction[19:12],
          instruction[20],
          instruction[30:21],
          1'b0
        };
      end
      default: begin
        immediate = 32'b0;
      end
    endcase
  end
endmodule
