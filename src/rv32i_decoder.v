module rv32i_decoder (
    input  wire [31:0] instruction,
    output reg  [ 2:0] instruction_type,
    output wire [ 4:0] rs1,
    output wire [ 4:0] rs2,
    output wire [ 4:0] rd,
    output wire [ 2:0] funct3,
    output wire [ 6:0] funct7
);
  wire [6:0] opcode;
  localparam TYPE_INVALID = 3'b000;
  localparam TYPE_R = 3'b001;
  localparam TYPE_I = 3'b010;
  localparam TYPE_S = 3'b011;
  localparam TYPE_B = 3'b100;
  localparam TYPE_U = 3'b101;
  localparam TYPE_J = 3'b110;
  localparam OP_REG = 7'b0110011;
  localparam OP_IMM = 7'b0010011;
  localparam OP_LOAD = 7'b0000011;
  localparam OP_JALR = 7'b1100111;
  localparam OP_STORE = 7'b0100011;
  localparam OP_BRANCH = 7'b1100011;
  localparam OP_LUI = 7'b0110111;
  localparam OP_AUIPC = 7'b0010111;
  localparam OP_JAL = 7'b1101111;
  assign opcode = instruction[6:0];
  assign rd = instruction[11:7];
  assign rs1 = instruction[19:15];
  assign rs2 = instruction[24:20];
  assign funct3 = instruction[14:12];
  assign funct7 = instruction[31:25];
  always @(*) begin
    instruction_type = TYPE_INVALID;
    case (opcode)
      OP_REG: instruction_type = TYPE_R;

      OP_IMM, OP_LOAD, OP_JALR: instruction_type = TYPE_I;

      OP_STORE: instruction_type = TYPE_S;

      OP_BRANCH: instruction_type = TYPE_B;

      OP_LUI, OP_AUIPC: instruction_type = TYPE_U;

      OP_JAL: instruction_type = TYPE_J;

      default: instruction_type = TYPE_INVALID;

    endcase
  end
endmodule
