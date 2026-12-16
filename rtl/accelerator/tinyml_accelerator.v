
`timescale 1ns/1ps

module tinyml_accelerator (
    input  wire clk,
    input  wire reset,
    input  wire start,
    input  wire [127:0] features,

    output reg [1:0] class_id,
    output reg signed [31:0] score0,
    output reg signed [31:0] score1,
    output reg signed [31:0] score2,
    output reg busy,
    output reg done
);

    // Absolute paths to the exported neural-network parameters.
    reg signed [15:0] W1_mem [0:31];
    reg signed [15:0] b1_mem [0:3];
    reg signed [15:0] W2_mem [0:11];
    reg signed [15:0] b2_mem [0:2];

    reg signed [15:0] hidden [0:3];

initial begin
    $readmemh("C:/Users/param/Desktop/pynq projects/RISC_V_TINYML/MEMORY/W1.mem", W1_mem);

    $readmemh("C:/Users/param/Desktop/pynq projects/RISC_V_TINYML/MEMORY/b1.mem", b1_mem);

    $readmemh("C:/Users/param/Desktop/pynq projects/RISC_V_TINYML/MEMORY/W2.mem", W2_mem);

    $readmemh("C:/Users/param/Desktop/pynq projects/RISC_V_TINYML/MEMORY/b2.mem", b2_mem);
end
    // FSM states
    localparam IDLE        = 3'd0;
    localparam ISSUE       = 3'd1;
    localparam WAIT_MAC    = 3'd2;
    localparam SAVE_HIDDEN = 3'd3;
    localparam SAVE_OUTPUT = 3'd4;
    localparam FINISH      = 3'd5;

    reg [2:0] state;

    reg [1:0] neuron_index;
    reg half_index;
    reg [1:0] output_index;
    reg output_layer;

    reg signed [39:0] partial_sum;
    reg signed [39:0] accumulated_sum;
    reg signed [31:0] rounded_value;

    // MAC interface
    reg signed [15:0] mac_A0, mac_B0;
    reg signed [15:0] mac_A1, mac_B1;
    reg signed [15:0] mac_A2, mac_B2;
    reg signed [15:0] mac_A3, mac_B3;

    wire signed [39:0] mac_result;
    wire mac_busy;
    wire mac_done;

    wire mac_start = (state == ISSUE);

    mac_pipelined #(
        .DATA_WIDTH(16),
        .ACC_WIDTH(40)
    ) mac_inst (
        .clk(clk),
        .reset(reset),
        .start(mac_start),

        .A0(mac_A0), .B0(mac_B0),
        .A1(mac_A1), .B1(mac_B1),
        .A2(mac_A2), .B2(mac_B2),
        .A3(mac_A3), .B3(mac_B3),

        .result(mac_result),
        .busy(mac_busy),
        .done(mac_done)
    );

    // Signed round-to-nearest, ties-to-even.
   // Optimized signed round-to-nearest, ties-to-even.
function signed [31:0] round_div256;

    input signed [39:0] value;

    reg signed [39:0] quotient;
    reg [7:0] remainder;

    begin

        // Divide by 256 using arithmetic right shift.
        quotient = value >>> 8;

        // Extract the fractional portion.
        remainder = value[7:0];

        // Round to nearest, ties to even.
        if ((remainder > 8'd128) ||
            ((remainder == 8'd128) && quotient[0])) begin

            quotient = quotient + 40'sd1;

        end

        // Return rounded signed result.
        round_div256 = quotient[31:0];

    end

endfunction
    // Operand selection for both network layers.
    integer lane;
    integer feature_index;
    integer weight_index;

    always @(*) begin
        mac_A0 = 0; mac_B0 = 0;
        mac_A1 = 0; mac_B1 = 0;
        mac_A2 = 0; mac_B2 = 0;
        mac_A3 = 0; mac_B3 = 0;

        feature_index = 0;
        weight_index = 0;

        if (state == ISSUE) begin
            for (lane = 0; lane < 4; lane = lane + 1) begin
                if (!output_layer) begin
                    feature_index = half_index * 4 + lane;
                    weight_index =
                        neuron_index * 8 + feature_index;
                end else begin
                    feature_index = lane;
                    weight_index =
                        output_index * 4 + lane;
                end

                case (lane)
                    0: begin
                        if (!output_layer) begin
                            mac_A0 = W1_mem[weight_index];
                            mac_B0 = $signed(
                                features[feature_index*16 +: 16]
                            );
                        end else begin
                            mac_A0 = W2_mem[weight_index];
                            mac_B0 = hidden[feature_index];
                        end
                    end

                    1: begin
                        if (!output_layer) begin
                            mac_A1 = W1_mem[weight_index];
                            mac_B1 = $signed(
                                features[feature_index*16 +: 16]
                            );
                        end else begin
                            mac_A1 = W2_mem[weight_index];
                            mac_B1 = hidden[feature_index];
                        end
                    end

                    2: begin
                        if (!output_layer) begin
                            mac_A2 = W1_mem[weight_index];
                            mac_B2 = $signed(
                                features[feature_index*16 +: 16]
                            );
                        end else begin
                            mac_A2 = W2_mem[weight_index];
                            mac_B2 = hidden[feature_index];
                        end
                    end

                    3: begin
                        if (!output_layer) begin
                            mac_A3 = W1_mem[weight_index];
                            mac_B3 = $signed(
                                features[feature_index*16 +: 16]
                            );
                        end else begin
                            mac_A3 = W2_mem[weight_index];
                            mac_B3 = hidden[feature_index];
                        end
                    end
                endcase
            end
        end
    end

    // Main controller
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            neuron_index <= 0;
            half_index <= 0;
            output_index <= 0;
            output_layer <= 0;

            partial_sum <= 0;
            accumulated_sum <= 0;
            rounded_value <= 0;

            hidden[0] <= 0;
            hidden[1] <= 0;
            hidden[2] <= 0;
            hidden[3] <= 0;

            score0 <= 0;
            score1 <= 0;
            score2 <= 0;
            class_id <= 0;
            busy <= 0;
            done <= 0;
        end else begin
            done <= 0;

            case (state)
                IDLE: begin
                    busy <= 0;

                    if (start) begin
                        busy <= 1;
                        neuron_index <= 0;
                        half_index <= 0;
                        output_index <= 0;
                        output_layer <= 0;
                        partial_sum <= 0;

                        score0 <= 0;
                        score1 <= 0;
                        score2 <= 0;

                        state <= ISSUE;
                    end
                end

                ISSUE: begin
                    state <= WAIT_MAC;
                end

                WAIT_MAC: begin
                    if (mac_done) begin
                        if (!output_layer) begin
                            if (half_index == 0) begin
                                partial_sum <= mac_result;
                                half_index <= 1;
                                state <= ISSUE;
                            end else begin
                                accumulated_sum <=
                                    partial_sum + mac_result +
                                    ($signed(b1_mem[neuron_index])
                                     * 40'sd256);

                                rounded_value <= round_div256(
                                    partial_sum + mac_result +
                                    ($signed(b1_mem[neuron_index])
                                     * 40'sd256)
                                );

                                state <= SAVE_HIDDEN;
                            end
                        end else begin
                            accumulated_sum <=
                                mac_result +
                                ($signed(b2_mem[output_index])
                                 * 40'sd256);

                            rounded_value <= round_div256(
                                mac_result +
                                ($signed(b2_mem[output_index])
                                 * 40'sd256)
                            );

                            state <= SAVE_OUTPUT;
                        end
                    end
                end

                SAVE_HIDDEN: begin
                    if (rounded_value <= 0)
                        hidden[neuron_index] <= 16'sd0;
                    else if (rounded_value > 32767)
                        hidden[neuron_index] <= 16'sd32767;
                    else
                        hidden[neuron_index] <= rounded_value[15:0];

                    half_index <= 0;

                    if (neuron_index == 3) begin
                        neuron_index <= 0;
                        output_layer <= 1;
                        output_index <= 0;
                    end else begin
                        neuron_index <= neuron_index + 1'b1;
                    end

                    state <= ISSUE;
                end

                SAVE_OUTPUT: begin
                    case (output_index)
                        0: score0 <= rounded_value;
                        1: score1 <= rounded_value;
                        2: score2 <= rounded_value;
                    endcase

                    if (output_index == 2) begin
                        state <= FINISH;
                    end else begin
                        output_index <= output_index + 1'b1;
                        state <= ISSUE;
                    end
                end

                FINISH: begin
                    if ((score0 >= score1) &&
                        (score0 >= score2))
                        class_id <= 2'd0;
                    else if (score1 >= score2)
                        class_id <= 2'd1;
                    else
                        class_id <= 2'd2;

                    busy <= 0;
                    done <= 1;
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                    busy <= 0;
                    done <= 0;
                end
            endcase
        end
    end

endmodule
