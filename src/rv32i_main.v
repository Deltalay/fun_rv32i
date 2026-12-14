module top (
    input  wire rst,
    input  wire clk,
    output wire led
);
  localparam [2:0] PL_INSTRUCTION_FETCH = 3'b000;
  localparam [2:0] PL_INSTRUCTION_DECODE = 3'b001;
  localparam [2:0] PL_EXECUTE = 3'b010;
  localparam [2:0] PL_MEMORY = 3'b011;
  localparam [2:0] PL_WRITE_BACK = 3'b100;

  localparam GP_DATA_WIDTH = 32;

  reg [0:0] led_reg = 1;
  reg gp_write_enable = 0;
  reg [4:0] gp_write_register = 1;
  reg [31:0] PC = 0;
  reg [GP_DATA_WIDTH-1:0] gp_write_data;
  wire [GP_DATA_WIDTH-1:0] gp_rd1_data;
  wire [GP_DATA_WIDTH-1:0] gp_rd2_data;
  wire [31:0] instruction;
  wire [2:0] instruction_type;
  wire [4:0] rs1;
  wire [4:0] rs2;
  wire [4:0] rd;
  wire [2:0] funct3;
  wire [6:0] funct7;
  wire [31:0] immediate;
  wire [4:0] gp_rd1 = rs1;
  wire [4:0] gp_rd2 = rs2;
  wire [31:0] alu_a;
  wire [31:0] alu_b;
  wire [31:0] alu_result;
  wire [3:0] alu_operation;
  wire alu_zero;
  wire [6:0] opcode = instruction[6:0];
  rv32i_flash #(
      .DEPTH(4096)
  ) instruction_memory (
      .clk(clk),
      .flash_addr(PC),
      .flash_data(instruction)
  );

  rv32i_decoder decoder (
      .instruction     (instruction),
      .instruction_type(instruction_type),
      .rs1             (rs1),
      .rs2             (rs2),
      .rd              (rd),
      .funct3          (funct3),
      .funct7          (funct7)
  );
  rv32i_imm_gen immediate_generator (
      .instruction(instruction),
      .instruction_type(instruction_type),
      .immediate(immediate)
  );
  rv32i_alu alu (
      .da(alu_a),
      .db(alu_b),
      .operation(alu_operation),
      .dout(alu_result),
      .zero(alu_zero)
  );
  rv32i_register #(
      .DATA_WIDTH(GP_DATA_WIDTH),
      .AMOUNT    (32)
  ) general_register (
      .clk           (clk),
      .write_enable  (gp_write_enable),
      .rd1           (gp_rd1),
      .rd2           (gp_rd2),
      .write_register(gp_write_register),
      .write_data    (gp_write_data),
      .rd1_data      (gp_rd1_data),
      .rd2_data      (gp_rd2_data)
  );
  reg mem_write_enable = 0;
  reg mem_read_enable = 0;
  reg [31:0] mem_read_address;
  reg [31:0] mem_write_address;
  wire [31:0] mem_read_data;
  reg [31:0] mem_write_data;
  reg [3:0] mem_write_byte;

  memory_module u_memory_module (
      .clk          (clk),
      .write_enable (mem_write_enable),
      .read_enable  (mem_read_enable),
      .write_address(mem_write_address),
      .write_byte   (mem_write_byte),
      .write_data   (mem_write_data),
      .read_address (mem_read_address),
      .read_data    (mem_read_data)
  );

  reg [2:0] current_state;
  reg [2:0] next_state;

  always @(posedge clk or negedge rst) begin
    if (!rst) current_state <= PL_INSTRUCTION_FETCH;
    else current_state <= next_state;
  end
  always @(*) begin

    next_state = current_state;

    case (current_state)

      PL_INSTRUCTION_FETCH: next_state = PL_INSTRUCTION_DECODE;

      PL_INSTRUCTION_DECODE: next_state = PL_EXECUTE;

      PL_EXECUTE: next_state = PL_WRITE_BACK;

      PL_MEMORY: next_state = PL_WRITE_BACK;

      PL_WRITE_BACK: next_state = PL_INSTRUCTION_FETCH;

      default: next_state = PL_INSTRUCTION_FETCH;

    endcase

  end
  assign led = led_reg;
endmodule
