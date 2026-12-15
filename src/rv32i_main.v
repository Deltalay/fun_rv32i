module top (
    input wire rst,
    input wire clk,
    output wire [5:0] led
);
  localparam [2:0] PL_INSTRUCTION_FETCH = 3'b000;
  localparam [2:0] PL_INSTRUCTION_DECODE = 3'b001;
  localparam [2:0] PL_EXECUTE = 3'b010;
  localparam [2:0] PL_MEMORY = 3'b011;
  localparam [2:0] PL_FETCH_WAIT = 3'b101;
  localparam [2:0] PL_WRITE_BACK = 3'b100;

  localparam [3:0] ALU_ADD = 4'b0000;
  localparam [3:0] ALU_SUB = 4'b0001;
  localparam [3:0] ALU_SLL = 4'b0010;
  localparam [3:0] ALU_SLT = 4'b0011;
  localparam [3:0] ALU_SLTU = 4'b0100;
  localparam [3:0] ALU_XOR = 4'b0101;
  localparam [3:0] ALU_SRL = 4'b0110;
  localparam [3:0] ALU_SRA = 4'b0111;
  localparam [3:0] ALU_OR = 4'b1000;
  localparam [3:0] ALU_AND = 4'b1001;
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
  localparam GP_DATA_WIDTH = 32;

  reg [0:0] led_reg = 1;
  reg [31:0] alu_result_reg;

  reg gp_write_enable = 0;
  reg [4:0] gp_write_register = 1;
  reg [31:0] PC = 0;
  wire [31:0] PC_PLUS_FOUR = PC + 32'd4;
  reg [GP_DATA_WIDTH-1:0] gp_write_data;
  wire [GP_DATA_WIDTH-1:0] gp_rd1_data;
  wire [GP_DATA_WIDTH-1:0] gp_rd2_data;
  wire [31:0] flash_instruction;
  reg [31:0] instruction;
  wire [2:0] instruction_type;
  wire [4:0] rs1;
  wire [4:0] rs2;
  wire [4:0] rd;
  wire [2:0] funct3;
  wire [6:0] funct7;
  wire [31:0] immediate;
  wire [4:0] gp_rd1 = rs1;
  wire [4:0] gp_rd2 = rs2;
  reg [31:0] alu_a;
  reg [31:0] alu_b;
  wire [31:0] alu_result;
  reg [3:0] alu_operation;

  wire alu_zero;
  wire [6:0] opcode = instruction[6:0];
  wire instruction_writes_register = (opcode == OP_IMM) || (opcode == OP_REG);
  rv32i_flash #(
      .DEPTH(4096)
  ) instruction_memory (
      .clk(clk),
      .flash_addr(PC),
      .flash_data(flash_instruction)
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


  always @(*) begin
    gp_write_enable = 0;
    gp_write_register = 0;
    gp_write_data = 0;

    alu_a = 0;
    alu_b = 0;
    alu_operation = ALU_ADD;
    gp_write_enable = (current_state == PL_WRITE_BACK) && instruction_writes_register;

    case (opcode)
      OP_REG: begin
        alu_a = gp_rd1_data;
        alu_b = gp_rd2_data;
        if (funct7 == 7'b0000000) begin
          if (funct3 == 3'b000) begin
            alu_operation = ALU_ADD;
          end else if (funct3 == 3'b001) begin
            alu_operation = ALU_SLL;
          end else if (funct3 == 3'b010) begin
            alu_operation = ALU_SLT;
          end else if (funct3 == 3'b011) begin
            alu_operation = ALU_SLTU;
          end else if (funct3 == 3'b100) begin
            alu_operation = ALU_XOR;
          end else if (funct3 == 3'b101) begin
            alu_operation = ALU_SRL;
          end else if (funct3 == 3'b110) begin
            alu_operation = ALU_OR;
          end else if (funct3 == 3'b111) begin
            alu_operation = ALU_AND;
          end
        end else if (funct7 == 7'b0100000) begin
          if (funct3 == 3'b000) begin
            alu_operation = ALU_SUB;
          end else if (funct3 == 3'b101) begin
            alu_operation = ALU_SRA;
          end

        end
        gp_write_register = rd;
        gp_write_data = alu_result_reg;
      end
      OP_IMM: begin

        alu_a = gp_rd1_data;
        alu_b = immediate;
        if (funct3 == 3'b000) begin
          alu_operation = ALU_ADD;
        end else if (funct3 == 3'b010) begin
          alu_operation = ALU_SLT;
        end else if (funct3 == 3'b011) begin
          alu_operation = ALU_SLTU;
        end else if (funct3 == 3'b100) begin
          alu_operation = ALU_XOR;
        end else if (funct3 == 3'b110) begin
          alu_operation = ALU_OR;
        end else if (funct3 == 3'b111) begin
          alu_operation = ALU_AND;
        end else if (funct3 == 3'b001) begin
          if (funct7 == 7'b0000000) alu_operation = ALU_SLL;
        end else if (funct3 == 3'b101) begin
          if (funct7 == 7'b0100000) alu_operation = ALU_SRA;
          else if (funct7 == 7'b0000000) alu_operation = ALU_SRL;
        end
        gp_write_register = rd;
        gp_write_data = alu_result_reg;
      end
    endcase
  end

  always @(posedge clk or negedge rst) begin
    if (!rst) begin
      PC <= 0;
      current_state <= PL_INSTRUCTION_FETCH;
      instruction <= 0;
      alu_result_reg <= 0;
    end else begin
      current_state <= next_state;

      case (current_state)
        PL_INSTRUCTION_FETCH: begin
        end

        PL_FETCH_WAIT: begin
          instruction <= flash_instruction;
          PC <= PC + 4;
        end
        PL_EXECUTE: begin
          alu_result_reg <= alu_result;
        end
      endcase
    end
  end
  always @(*) begin
    next_state = PL_INSTRUCTION_FETCH;

    case (current_state)
      PL_INSTRUCTION_FETCH: next_state = PL_FETCH_WAIT;

      PL_FETCH_WAIT: next_state = PL_INSTRUCTION_DECODE;

      PL_INSTRUCTION_DECODE: next_state = PL_EXECUTE;

      PL_EXECUTE: begin
        if (mem_read_enable || mem_write_enable) next_state = PL_MEMORY;
        else if (opcode == OP_REG || opcode == OP_IMM) next_state = PL_WRITE_BACK;
        else next_state = PL_INSTRUCTION_FETCH;
      end

      PL_MEMORY: next_state = PL_INSTRUCTION_FETCH;

      PL_WRITE_BACK: next_state = PL_INSTRUCTION_FETCH;

      default: next_state = PL_INSTRUCTION_FETCH;
    endcase
  end
  assign led[0] = ~(gp_rd1_data != 0);
  assign led[2] = ~(gp_rd2_data != 0);



endmodule
