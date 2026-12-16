
module mac_mmio (
    input  wire        clk,
    input  wire        reset,

    // CPU memory-mapped bus
    input  wire [31:0] address,
    input  wire [31:0] write_data,
    input  wire        mem_read,
    input  wire        mem_write,
    output reg  [31:0] read_data,

    // MAC status
    output wire        mac_busy,
    output wire        mac_done
);

    // ================================================
    // 1. MEMORY-MAPPED ADDRESSES
    // ================================================

    localparam ADDR_OPERAND0 = 32'h00001000;
    localparam ADDR_OPERAND1 = 32'h00001004;
    localparam ADDR_OPERAND2 = 32'h00001008;
    localparam ADDR_OPERAND3 = 32'h0000100C;

    localparam ADDR_CONTROL  = 32'h00001010;
    localparam ADDR_STATUS   = 32'h00001014;
    localparam ADDR_RESULT_L = 32'h00001018;
    localparam ADDR_RESULT_H = 32'h0000101C;

    // ================================================
    // 2. OPERAND REGISTERS
    // ================================================

    reg [31:0] operand0;
    reg [31:0] operand1;
    reg [31:0] operand2;
    reg [31:0] operand3;

    // Packing convention:
    // Lower 16 bits = A input
    // Upper 16 bits = B input

    wire signed [15:0] A0 = operand0[15:0];
    wire signed [15:0] B0 = operand0[31:16];

    wire signed [15:0] A1 = operand1[15:0];
    wire signed [15:0] B1 = operand1[31:16];

    wire signed [15:0] A2 = operand2[15:0];
    wire signed [15:0] B2 = operand2[31:16];

    wire signed [15:0] A3 = operand3[15:0];
    wire signed [15:0] B3 = operand3[31:16];

    // ================================================
    // 3. MAC CONTROL
    // ================================================

    reg start_pulse;
    reg done_sticky;

    wire signed [39:0] mac_result;

    // ================================================
    // 4. EXISTING MAC ACCELERATOR
    // ================================================

    mac_pipelined #(
        .DATA_WIDTH(16),
        .ACC_WIDTH(40)
    ) mac_inst (
        .clk(clk),
        .reset(reset),
        .start(start_pulse),

        .A0(A0),
        .B0(B0),

        .A1(A1),
        .B1(B1),

        .A2(A2),
        .B2(B2),

        .A3(A3),
        .B3(B3),

        .result(mac_result),
        .busy(mac_busy),
        .done(mac_done)
    );

    // ================================================
    // 5. CPU WRITES
    // ================================================

    always @(posedge clk) begin
        if (reset) begin
            operand0   <= 32'd0;
            operand1   <= 32'd0;
            operand2   <= 32'd0;
            operand3   <= 32'd0;

            start_pulse <= 1'b0;
            done_sticky <= 1'b0;
        end
        else begin
            // Default: start is a one-cycle pulse.
            start_pulse <= 1'b0;

            // Latch completion until another start.
            if (mac_done)
                done_sticky <= 1'b1;

            if (mem_write) begin
                case (address)

                    ADDR_OPERAND0:
                        operand0 <= write_data;

                    ADDR_OPERAND1:
                        operand1 <= write_data;

                    ADDR_OPERAND2:
                        operand2 <= write_data;

                    ADDR_OPERAND3:
                        operand3 <= write_data;

                    ADDR_CONTROL: begin
                        if (write_data[0] && !mac_busy) begin
                            start_pulse <= 1'b1;
                            done_sticky <= 1'b0;
                        end
                    end

                    default: begin
                    end

                endcase
            end
        end
    end

    // ================================================
    // 6. CPU READS
    // ================================================

    always @(*) begin
        read_data = 32'd0;

        if (mem_read) begin
            case (address)

                ADDR_OPERAND0:
                    read_data = operand0;

                ADDR_OPERAND1:
                    read_data = operand1;

                ADDR_OPERAND2:
                    read_data = operand2;

                ADDR_OPERAND3:
                    read_data = operand3;

                ADDR_STATUS: begin
                    read_data[0] = mac_busy;
                    read_data[1] = done_sticky;
                end

                ADDR_RESULT_L:
                    read_data = mac_result[31:0];

                ADDR_RESULT_H:
                    read_data = {
                        24'd0,
                        mac_result[39:32]
                    };

                default:
                    read_data = 32'd0;

            endcase
        end
    end

endmodule
