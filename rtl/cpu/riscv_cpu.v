
module riscv_cpu (
    input  wire        clk,
    input  wire        reset,

    output wire [31:0] pc_debug,
    output wire [31:0] instruction_debug,
    output wire [2:0]  state_debug,
    output reg         done,

    output reg [31:0] x1_debug,
    output reg [31:0] x2_debug,
    output reg [31:0] x3_debug
);

    // =====================================================
    // 1. CPU STATES
    // =====================================================

    localparam S_FETCH     = 3'd0;
    localparam S_DECODE    = 3'd1;
    localparam S_EXECUTE   = 3'd2;
    localparam S_MEMORY    = 3'd3;
    localparam S_WRITEBACK = 3'd4;

    reg [2:0] state;
    reg [2:0] next_state;

    assign state_debug = state;

    // =====================================================
    // 2. PROGRAM COUNTER AND INSTRUCTION ROM
    // =====================================================

    reg [31:0] PC;
    reg [31:0] instruction_pc;
   (* MARK_DEBUG = "TRUE", KEEP = "TRUE" *)
reg [32:0] IR;
    wire [31:0] instruction_from_rom;

    assign pc_debug = PC;
    assign instruction_debug = IR;

    instruction_rom rom_inst (
        .address(PC),
        .instruction(instruction_from_rom)
    );

    // =====================================================
    // 3. INSTRUCTION DECODER
    // =====================================================

    wire [6:0] opcode;
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [4:0] rd;

    wire [31:0] immediate;
    wire [3:0] alu_control;

    wire alu_src;
    wire pc_to_alu;
    wire decoded_reg_write;
    wire mem_read;
    wire mem_write;
    wire branch;
    wire [2:0] branch_type;
    wire jump;
    wire [1:0] wb_sel;
    wire illegal;

    assign opcode = IR[6:0];

    instruction_decoder decoder_inst (
        .instruction(IR),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .immediate(immediate),
        .alu_control(alu_control),
        .alu_src(alu_src),
        .pc_to_alu(pc_to_alu),
        .reg_write(decoded_reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .branch(branch),
        .branch_type(branch_type),
        .jump(jump),
        .wb_sel(wb_sel),
        .illegal(illegal)
    );

    // =====================================================
    // 4. REGISTER FILE
    // =====================================================

    wire [31:0] reg_data1;
    wire [31:0] reg_data2;
    wire [31:0] writeback_data;

    reg [31:0] A;
    reg [31:0] B;

    wire rf_write;

    assign rf_write =
        (state == S_WRITEBACK) &&
        decoded_reg_write &&
        !illegal;

    register_file rf_inst (
        .clk(clk),
        .reset(reset),
        .reg_write(rf_write),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .write_data(writeback_data),
        .read_data1(reg_data1),
        .read_data2(reg_data2)
    );

    // =====================================================
    // 5. ALU
    // =====================================================

    wire [31:0] alu_a;
    wire [31:0] alu_b;
    wire [31:0] alu_result;
    wire alu_zero;
    // Registered decoder outputs
reg [3:0]  alu_control_reg;
reg        alu_src_reg;
reg        pc_to_alu_reg;
reg [31:0] immediate_reg;
   assign alu_a = pc_to_alu_reg ? instruction_pc : A;
assign alu_b = alu_src_reg ? immediate_reg : B;

    alu alu_inst (
        .a(alu_a),
        .b(alu_b),
        .alu_control(alu_control_reg),
        .result(alu_result),
        .zero(alu_zero)
    );

    reg [31:0] ALUOut;
    reg [31:0] MDR;

    // =====================================================
    // 6. BRANCH CONDITION LOGIC
    // =====================================================

    reg branch_condition;
    wire branch_taken;

    always @(*) begin
        case (branch_type)
            3'b000: branch_condition = (A == B);
            3'b001: branch_condition = (A != B);
            3'b100: branch_condition =
                    ($signed(A) < $signed(B));
            3'b101: branch_condition =
                    ($signed(A) >= $signed(B));
            3'b110: branch_condition = (A < B);
            3'b111: branch_condition = (A >= B);
            default: branch_condition = 1'b0;
        endcase
    end

    assign branch_taken =
        branch && branch_condition && !illegal;

    wire [31:0] branch_target;
    wire [31:0] jump_target;

    assign branch_target = instruction_pc + immediate_reg;
    assign jump_target   = instruction_pc + immediate_reg;

    // =====================================================
    // 7. ORDINARY DATA MEMORY
    // =====================================================

    reg [31:0] data_mem [0:255];

    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1)
            data_mem[i] = 32'd0;
    end

    // =====================================================
    // 8. MEMORY-MAPPED MAC INTERFACE
    // Address range: 0x1000 - 0x101C
    // =====================================================

    wire [31:0] mac_read_data;
    wire mac_busy;
    wire mac_done;

    wire mac_address_selected;

    assign mac_address_selected =
        (ALUOut >= 32'h00001000) &&
        (ALUOut <= 32'h0000101C);

    mac_mmio mac_interface (
        .clk(clk),
        .reset(reset),

        .address(ALUOut),
        .write_data(B),

        .mem_read(
            (state == S_MEMORY) &&
            (opcode == 7'b0000011) &&
            mac_address_selected
        ),

        .mem_write(
            (state == S_MEMORY) &&
            (opcode == 7'b0100011) &&
            mac_address_selected
        ),

        .read_data(mac_read_data),
        .mac_busy(mac_busy),
        .mac_done(mac_done)
    );

    // =====================================================
    // 8B. MEMORY-MAPPED TINYML INTERFACE
    // Address range: 0x2000 - 0x2034
    // =====================================================

    wire [31:0] tinyml_read_data;
    wire tinyml_busy;
    wire tinyml_done;

    wire tinyml_address_selected;

    assign tinyml_address_selected =
        (ALUOut >= 32'h00002000) &&
        (ALUOut <= 32'h00002034);

    tinyml_mmio tinyml_interface (
        .clk(clk),
        .reset(reset),

        .address(ALUOut),
        .write_data(B),

        .mem_read(
            (state == S_MEMORY) &&
            (opcode == 7'b0000011) &&
            tinyml_address_selected
        ),

        .mem_write(
            (state == S_MEMORY) &&
            (opcode == 7'b0100011) &&
            tinyml_address_selected
        ),

        .read_data(tinyml_read_data),
        .tinyml_busy(tinyml_busy),
        .tinyml_done(tinyml_done)
    );

    // =====================================================
    // 9. WRITE-BACK MULTIPLEXER
    // =====================================================

    reg [31:0] wb_mux;

    always @(*) begin
        case (wb_sel)
            2'b00: wb_mux = ALUOut;
            2'b01: wb_mux = MDR;
            2'b10: wb_mux = instruction_pc + 32'd4;
            2'b11: wb_mux = immediate_reg;
            default: wb_mux = 32'd0;
        endcase
    end

    assign writeback_data = wb_mux;

    // =====================================================
    // 10. CONTROL FSM
    // =====================================================

    always @(posedge clk) begin
        if (reset)
            state <= S_FETCH;
        else
            state <= next_state;
    end

    always @(*) begin
        next_state = S_FETCH;

        case (state)

            S_FETCH:
                next_state = S_DECODE;

            S_DECODE: begin
                if (illegal)
                    next_state = S_FETCH;
                else
                    next_state = S_EXECUTE;
            end

            S_EXECUTE: begin
                if (illegal)
                    next_state = S_FETCH;
                else if (opcode == 7'b0000011 ||
                         opcode == 7'b0100011)
                    next_state = S_MEMORY;
                else if (opcode == 7'b1100011)
                    next_state = S_FETCH;
                else if (decoded_reg_write)
                    next_state = S_WRITEBACK;
                else
                    next_state = S_FETCH;
            end

            S_MEMORY: begin
                if (opcode == 7'b0000011)
                    next_state = S_WRITEBACK;
                else
                    next_state = S_FETCH;
            end

            S_WRITEBACK:
                next_state = S_FETCH;

            default:
                next_state = S_FETCH;

        endcase
    end

    // =====================================================
    // 11. CPU SEQUENCING
    // =====================================================

    always @(posedge clk) begin
        if (reset) begin
            PC             <= 32'd0;
            instruction_pc <= 32'd0;
            IR             <= 32'h00000013;
            alu_control_reg <= 4'b0000;
alu_src_reg     <= 1'b0;
pc_to_alu_reg   <= 1'b0;
immediate_reg   <= 32'd0;

            A              <= 32'd0;
            B              <= 32'd0;
            ALUOut         <= 32'd0;
            MDR            <= 32'd0;

            done           <= 1'b0;

            x1_debug       <= 32'd0;
            x2_debug       <= 32'd0;
            x3_debug       <= 32'd0;
        end
        else begin
            done <= 1'b0;

            case (state)

                // -----------------------------------------
                // FETCH
                // -----------------------------------------
                S_FETCH: begin
                    instruction_pc <= PC;
                    IR <= instruction_from_rom;
                    PC <= PC + 32'd4;
                end

                // -----------------------------------------
                // DECODE
                // -----------------------------------------
               S_DECODE: begin
    A <= reg_data1;
    B <= reg_data2;

    // Capture decoded instruction controls
    alu_control_reg <= alu_control;
    alu_src_reg     <= alu_src;
    pc_to_alu_reg   <= pc_to_alu;
    immediate_reg   <= immediate;
end

                // -----------------------------------------
                // EXECUTE
                // -----------------------------------------
                S_EXECUTE: begin
                    if (!illegal) begin

                        // LUI
                        if (opcode == 7'b0110111) begin
                            ALUOut <= immediate_reg;
                        end

                        // AUIPC
                        else if (opcode == 7'b0010111) begin
                            ALUOut <= instruction_pc + immediate_reg;
                        end

                        // LW/SW effective address
                        else if (opcode == 7'b0000011 ||
                                 opcode == 7'b0100011) begin
                            ALUOut <= A + immediate_reg;
                        end

                        // Conditional branch
                        else if (opcode == 7'b1100011) begin
                            if (branch_taken)
                                PC <= branch_target;

                            done <= 1'b1;
                        end

                        // JAL
                        else if (opcode == 7'b1101111) begin
                            PC <= jump_target;
                        end

                        // Arithmetic and logical instructions
                        else begin
                            ALUOut <= alu_result;
                        end
                    end
                end

                // -----------------------------------------
                // MEMORY
                // -----------------------------------------
                S_MEMORY: begin
                    if (!illegal) begin

                        // LW: MAC, TinyML, or ordinary memory
                        if (opcode == 7'b0000011) begin
                            if (mac_address_selected)
                                MDR <= mac_read_data;
                            else if (tinyml_address_selected)
                                MDR <= tinyml_read_data;
                            else
                                MDR <= data_mem[ALUOut[9:2]];
                        end

                        // SW: route writes to selected peripheral
                        else if (opcode == 7'b0100011) begin
                            if (!mac_address_selected &&
                                !tinyml_address_selected)
                                data_mem[ALUOut[9:2]] <= B;

                            done <= 1'b1;
                        end
                    end
                end

                // -----------------------------------------
                // WRITE-BACK
                // -----------------------------------------
                S_WRITEBACK: begin
                    done <= 1'b1;

                    if (rf_write) begin
                        case (rd)
                            5'd1: x1_debug <= writeback_data;
                            5'd2: x2_debug <= writeback_data;
                            5'd3: x3_debug <= writeback_data;
                            default: begin
                            end
                        endcase
                    end
                end

                default: begin
                end

            endcase
        end
    end

endmodule
