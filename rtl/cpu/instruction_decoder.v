
module instruction_decoder (
    input  wire [31:0] instruction,

    output wire [4:0]  rs1,
    output wire [4:0]  rs2,
    output wire [4:0]  rd,

    output reg  [31:0] immediate,
    output reg  [3:0]  alu_control,

    output reg         alu_src,
    output reg         pc_to_alu,
    output reg         reg_write,
    output reg         mem_read,
    output reg         mem_write,
    output reg         branch,
    output reg  [2:0]  branch_type,
    output reg         jump,
    output reg  [1:0]  wb_sel,
    output reg         illegal
);

    wire [6:0] opcode = instruction[6:0];
    wire [2:0] funct3 = instruction[14:12];
    wire [6:0] funct7 = instruction[31:25];

    assign rd  = instruction[11:7];
    assign rs1 = instruction[19:15];
    assign rs2 = instruction[24:20];

    // ALU control encodings
    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_AND  = 4'b0010;
    localparam ALU_OR   = 4'b0011;
    localparam ALU_XOR  = 4'b0100;
    localparam ALU_SLT  = 4'b0101;
    localparam ALU_SLTU = 4'b0110;
    localparam ALU_SLL  = 4'b0111;
    localparam ALU_SRL  = 4'b1000;
    localparam ALU_SRA  = 4'b1001;

    // Write-back selection:
    // 00 = ALU result
    // 01 = memory read data
    // 10 = PC + 4
    // 11 = immediate

    always @(*) begin

        // Default values prevent unintended latches.
        immediate   = 32'd0;
        alu_control = ALU_ADD;

        alu_src     = 1'b0;
        pc_to_alu   = 1'b0;
        reg_write   = 1'b0;
        mem_read    = 1'b0;
        mem_write   = 1'b0;
        branch      = 1'b0;
        branch_type = 3'b000;
        jump        = 1'b0;
        wb_sel      = 2'b00;
        illegal     = 1'b0;

        case (opcode)

            // R-type instructions
            // ADD, SUB, AND, OR, XOR, SLT, SLTU,
            // SLL, SRL and SRA
            7'b0110011: begin
                reg_write = 1'b1;

                case (funct3)

                    3'b000: begin
                        if (funct7 == 7'b0000000)
                            alu_control = ALU_ADD;
                        else if (funct7 == 7'b0100000)
                            alu_control = ALU_SUB;
                        else
                            illegal = 1'b1;
                    end

                    3'b001: begin
                        alu_control = ALU_SLL;
                        if (funct7 != 7'b0000000)
                            illegal = 1'b1;
                    end

                    3'b010: begin
                        alu_control = ALU_SLT;
                        if (funct7 != 7'b0000000)
                            illegal = 1'b1;
                    end

                    3'b011: begin
                        alu_control = ALU_SLTU;
                        if (funct7 != 7'b0000000)
                            illegal = 1'b1;
                    end

                    3'b100: begin
                        alu_control = ALU_XOR;
                        if (funct7 != 7'b0000000)
                            illegal = 1'b1;
                    end

                    3'b101: begin
                        if (funct7 == 7'b0000000)
                            alu_control = ALU_SRL;
                        else if (funct7 == 7'b0100000)
                            alu_control = ALU_SRA;
                        else
                            illegal = 1'b1;
                    end

                    3'b110: begin
                        alu_control = ALU_OR;
                        if (funct7 != 7'b0000000)
                            illegal = 1'b1;
                    end

                    3'b111: begin
                        alu_control = ALU_AND;
                        if (funct7 != 7'b0000000)
                            illegal = 1'b1;
                    end

                    default: illegal = 1'b1;

                endcase
            end

            // I-type arithmetic instructions
            7'b0010011: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;

                immediate = {{20{instruction[31]}},
                             instruction[31:20]};

                case (funct3)

                    3'b000: alu_control = ALU_ADD;
                    3'b010: alu_control = ALU_SLT;
                    3'b011: alu_control = ALU_SLTU;
                    3'b100: alu_control = ALU_XOR;
                    3'b110: alu_control = ALU_OR;
                    3'b111: alu_control = ALU_AND;

                    3'b001: begin
                        alu_control = ALU_SLL;
                        if (funct7 != 7'b0000000)
                            illegal = 1'b1;
                    end

                    3'b101: begin
                        if (funct7 == 7'b0000000)
                            alu_control = ALU_SRL;
                        else if (funct7 == 7'b0100000)
                            alu_control = ALU_SRA;
                        else
                            illegal = 1'b1;
                    end

                    default: illegal = 1'b1;

                endcase
            end

            // Load word: LW
            7'b0000011: begin
                if (funct3 == 3'b010) begin
                    immediate = {{20{instruction[31]}},
                                 instruction[31:20]};
                    alu_src     = 1'b1;
                    mem_read    = 1'b1;
                    reg_write   = 1'b1;
                    wb_sel      = 2'b01;
                    alu_control = ALU_ADD;
                end
                else begin
                    illegal = 1'b1;
                end
            end

            // Store word: SW
            7'b0100011: begin
                if (funct3 == 3'b010) begin
                    immediate = {{20{instruction[31]}},
                                 instruction[31:25],
                                 instruction[11:7]};
                    alu_src     = 1'b1;
                    mem_write   = 1'b1;
                    alu_control = ALU_ADD;
                end
                else begin
                    illegal = 1'b1;
                end
            end

            // Conditional branches:
            // BEQ, BNE, BLT, BGE, BLTU and BGEU
            7'b1100011: begin
                immediate = {{19{instruction[31]}},
                             instruction[31],
                             instruction[7],
                             instruction[30:25],
                             instruction[11:8],
                             1'b0};

                branch      = 1'b1;
                branch_type = funct3;
                alu_control = ALU_SUB;

                case (funct3)
                    3'b000, 3'b001,
                    3'b100, 3'b101,
                    3'b110, 3'b111: begin
                        // Supported branch encodings
                    end

                    default: illegal = 1'b1;
                endcase
            end

            // JAL
            7'b1101111: begin
                immediate = {{11{instruction[31]}},
                             instruction[31],
                             instruction[19:12],
                             instruction[20],
                             instruction[30:21],
                             1'b0};

                jump      = 1'b1;
                reg_write = 1'b1;
                wb_sel    = 2'b10;
            end

            // LUI
            7'b0110111: begin
                immediate = {instruction[31:12], 12'b0};
                reg_write = 1'b1;
                wb_sel    = 2'b11;
            end

            // AUIPC
            7'b0010111: begin
                immediate   = {instruction[31:12], 12'b0};
                reg_write   = 1'b1;
                pc_to_alu   = 1'b1;
                alu_src     = 1'b1;
                alu_control = ALU_ADD;
            end

            // Unsupported opcode
            default: begin
                illegal = 1'b1;
            end

        endcase

        // Safety check: suppress side effects for illegal instructions.
        if (illegal) begin
            reg_write = 1'b0;
            mem_read  = 1'b0;
            mem_write = 1'b0;
            branch    = 1'b0;
            jump      = 1'b0;
            alu_src   = 1'b0;
            pc_to_alu = 1'b0;
            wb_sel    = 2'b00;
        end

    end

endmodule
