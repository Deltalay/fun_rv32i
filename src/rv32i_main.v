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

  reg [31:0] alu_result_reg;


  reg gp_write_enable = 0;
  reg [4:0] gp_write_register = 1;
  reg [31:0] PC = 0;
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
  wire instruction_writes_register = (opcode != OP_STORE) && (opcode != OP_BRANCH);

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
  reg [31:0] mem_read_reg;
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
    gp_write_register = 0;
    gp_write_data = 0;
    mem_read_address = 0;
    mem_write_address = 0;
    mem_write_data = 0;
    mem_write_byte = 0;
    mem_read_reg = 0;
    alu_a = 0;
    alu_b = 0;
    alu_operation = ALU_ADD;
    gp_write_enable = (current_state == PL_WRITE_BACK) && instruction_writes_register;
    mem_read_enable = (opcode == OP_LOAD) && (current_state == PL_MEMORY);
    mem_write_enable = (opcode == OP_STORE) && (current_state == PL_MEMORY);
    case (opcode)
      OP_REG: begin
        alu_a = gp_rd1_data;
        alu_b = gp_rd2_data;
        case (funct7)
          7'b0000000: begin
            case (funct3)
              3'b000:  alu_operation = ALU_ADD;
              3'b001:  alu_operation = ALU_SLL;
              3'b010:  alu_operation = ALU_SLT;
              3'b011:  alu_operation = ALU_SLTU;
              3'b100:  alu_operation = ALU_XOR;
              3'b101:  alu_operation = ALU_SRL;
              3'b110:  alu_operation = ALU_OR;
              3'b111:  alu_operation = ALU_AND;
              default: ;
            endcase
          end
          7'b0100000: begin
            case (funct3)
              3'b000:  alu_operation = ALU_SUB;
              3'b101:  alu_operation = ALU_SRA;
              default: ;
            endcase
          end

          default: ;
        endcase

        gp_write_register = rd;
        gp_write_data = alu_result_reg;
      end
      OP_IMM: begin

        alu_a = gp_rd1_data;
        alu_b = immediate;
        case (funct3)
          3'b000: alu_operation = ALU_ADD;
          3'b001: begin
            if (funct7 == 7'b0000000) alu_operation = ALU_SLL;
          end

          3'b010: alu_operation = ALU_SLT;
          3'b011: alu_operation = ALU_SLTU;
          3'b100: alu_operation = ALU_XOR;

          3'b101: begin
            case (funct7)
              7'b0000000: alu_operation = ALU_SRL;
              7'b0100000: alu_operation = ALU_SRA;
              default: ;
            endcase
          end

          3'b110: alu_operation = ALU_OR;
          3'b111: alu_operation = ALU_AND;

          default: ;
        endcase
        gp_write_register = rd;
        gp_write_data = alu_result_reg;
      end
      OP_LOAD: begin
        alu_a = immediate;
        alu_b = gp_rd1_data;
        alu_operation = ALU_ADD;
        mem_read_address = alu_result_reg;
        case (funct3)
          3'b000: begin
            case (alu_result_reg[1:0])
              2'b00:   mem_read_reg = {{24{mem_read_data[7]}}, mem_read_data[7:0]};
              2'b01:   mem_read_reg = {{24{mem_read_data[15]}}, mem_read_data[15:8]};
              2'b10:   mem_read_reg = {{24{mem_read_data[23]}}, mem_read_data[23:16]};
              2'b11:   mem_read_reg = {{24{mem_read_data[31]}}, mem_read_data[31:24]};
              default: ;

            endcase
          end
          3'b001: begin
            mem_read_reg = alu_result_reg[1] ? {{16{mem_read_data[31]}}, mem_read_data[31:16]}
                                             : {{16{mem_read_data[15]}}, mem_read_data[15:0]};
          end
          3'b010:  mem_read_reg = mem_read_data;  // lw
          3'b100: begin
            case (alu_result_reg[1:0])
              2'b00:   mem_read_reg = {24'b0, mem_read_data[7:0]};
              2'b01:   mem_read_reg = {24'b0, mem_read_data[15:8]};
              2'b10:   mem_read_reg = {24'b0, mem_read_data[23:16]};
              2'b11:   mem_read_reg = {24'b0, mem_read_data[31:24]};
              default: ;
            endcase
          end
          3'b101: begin  // lhu
            mem_read_reg = alu_result_reg[1] ? {16'b0, mem_read_data[31:16]}
                                             : {16'b0, mem_read_data[15:0]};
          end
          default: mem_read_reg = mem_read_data;
        endcase
        gp_write_register = rd;
        gp_write_data = mem_read_reg;
      end
      OP_STORE: begin
        alu_a = gp_rd1_data;
        alu_b = immediate;
        alu_operation = ALU_ADD;
        mem_write_address = alu_result_reg;
        case (funct3)
          3'b000: begin  // sb
            mem_write_byte = 4'b0001 << alu_result_reg[1:0];
            mem_write_data = gp_rd2_data << (alu_result_reg[1:0] * 8);
          end
          3'b001: begin  // sh
            mem_write_byte = alu_result_reg[1] ? 4'b1100 : 4'b0011;
            mem_write_data = alu_result_reg[1] ? {gp_rd2_data[15:0], 16'b0}
                                                 : {16'b0, gp_rd2_data[15:0]};
          end
          3'b010: begin  // sw
            mem_write_byte = 4'b1111;
            mem_write_data = gp_rd2_data;
          end
          default: begin
            mem_write_byte = 4'b0000;
            mem_write_data = 32'b0;
          end
        endcase
      end
      default: ;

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
        default: ;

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
        if (opcode == OP_LOAD || opcode == OP_STORE) next_state = PL_MEMORY;
        else if (opcode == OP_REG || opcode == OP_IMM) next_state = PL_WRITE_BACK;
        else next_state = PL_INSTRUCTION_FETCH;
      end

      PL_MEMORY: begin
        if (opcode == OP_LOAD) next_state = PL_WRITE_BACK;
        else next_state = PL_INSTRUCTION_FETCH;
      end

      PL_WRITE_BACK: next_state = PL_INSTRUCTION_FETCH;

      default: next_state = PL_INSTRUCTION_FETCH;
    endcase
  end
  assign led[0] = ~(gp_rd1_data != 0);
  assign led[2] = ~(gp_rd2_data != 0);



endmodule
