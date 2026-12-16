
`timescale 1ns/1ps

module tinyml_mmio (
    input  wire        clk,
    input  wire        reset,

    // CPU memory-mapped bus
    input  wire [31:0] address,
    input  wire [31:0] write_data,
    input  wire        mem_read,
    input  wire        mem_write,
    output reg  [31:0] read_data,

    // Accelerator status
    output wire        tinyml_busy,
    output wire        tinyml_done
);

    // Address map: 0x2000 to 0x2034
    localparam ADDR_FEATURE0 = 32'h00002000;
    localparam ADDR_FEATURE1 = 32'h00002004;
    localparam ADDR_FEATURE2 = 32'h00002008;
    localparam ADDR_FEATURE3 = 32'h0000200C;
    localparam ADDR_FEATURE4 = 32'h00002010;
    localparam ADDR_FEATURE5 = 32'h00002014;
    localparam ADDR_FEATURE6 = 32'h00002018;
    localparam ADDR_FEATURE7 = 32'h0000201C;

    localparam ADDR_CONTROL = 32'h00002020;
    localparam ADDR_STATUS  = 32'h00002024;
    localparam ADDR_CLASS   = 32'h00002028;
    localparam ADDR_SCORE0  = 32'h0000202C;
    localparam ADDR_SCORE1  = 32'h00002030;
    localparam ADDR_SCORE2  = 32'h00002034;

    // Eight 16-bit features, each stored in the low half
    // of a 32-bit CPU register.
    reg [31:0] feature_reg [0:7];

    wire [127:0] features;

    assign features = {
        feature_reg[7][15:0],
        feature_reg[6][15:0],
        feature_reg[5][15:0],
        feature_reg[4][15:0],
        feature_reg[3][15:0],
        feature_reg[2][15:0],
        feature_reg[1][15:0],
        feature_reg[0][15:0]
    };

    reg start_pulse;
    reg done_sticky;

    wire [1:0] class_id;
    wire signed [31:0] score0;
    wire signed [31:0] score1;
    wire signed [31:0] score2;
    wire inference_busy;
    wire inference_done;

    assign tinyml_busy = inference_busy;
    assign tinyml_done = done_sticky;

    // Existing verified TinyML inference engine
    tinyml_accelerator inference_inst (
        .clk(clk),
        .reset(reset),
        .start(start_pulse),
        .features(features),
        .class_id(class_id),
        .score0(score0),
        .score1(score1),
        .score2(score2),
        .busy(inference_busy),
        .done(inference_done)
    );

    integer i;

    // Register writes and accelerator control
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < 8; i = i + 1)
                feature_reg[i] <= 32'd0;

            start_pulse <= 1'b0;
            done_sticky <= 1'b0;
        end
        else begin
            // Default: no start pulse
            start_pulse <= 1'b0;

            if (inference_done)
                done_sticky <= 1'b1;

            if (mem_write) begin
                case (address)
                    ADDR_FEATURE0: feature_reg[0] <= write_data;
                    ADDR_FEATURE1: feature_reg[1] <= write_data;
                    ADDR_FEATURE2: feature_reg[2] <= write_data;
                    ADDR_FEATURE3: feature_reg[3] <= write_data;
                    ADDR_FEATURE4: feature_reg[4] <= write_data;
                    ADDR_FEATURE5: feature_reg[5] <= write_data;
                    ADDR_FEATURE6: feature_reg[6] <= write_data;
                    ADDR_FEATURE7: feature_reg[7] <= write_data;

                    ADDR_CONTROL: begin
                        if (write_data[0] && !inference_busy) begin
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

    // CPU register reads
    always @(*) begin
        read_data = 32'd0;

        if (mem_read) begin
            case (address)
                ADDR_FEATURE0: read_data = feature_reg[0];
                ADDR_FEATURE1: read_data = feature_reg[1];
                ADDR_FEATURE2: read_data = feature_reg[2];
                ADDR_FEATURE3: read_data = feature_reg[3];
                ADDR_FEATURE4: read_data = feature_reg[4];
                ADDR_FEATURE5: read_data = feature_reg[5];
                ADDR_FEATURE6: read_data = feature_reg[6];
                ADDR_FEATURE7: read_data = feature_reg[7];

                ADDR_STATUS: begin
                    read_data[0] = inference_busy;
                    read_data[1] = done_sticky;
                end

                ADDR_CLASS:
                    read_data = {30'd0, class_id};

                ADDR_SCORE0:
                    read_data = score0;

                ADDR_SCORE1:
                    read_data = score1;

                ADDR_SCORE2:
                    read_data = score2;

                default:
                    read_data = 32'd0;
            endcase
        end
    end

endmodule
