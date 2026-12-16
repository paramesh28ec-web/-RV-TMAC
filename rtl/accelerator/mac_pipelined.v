module mac_pipelined #(
    parameter DATA_WIDTH = 16,
    parameter ACC_WIDTH  = 40
)(
    input wire clk,
    input wire reset,
    input wire start,

    input wire signed [DATA_WIDTH-1:0] A0,
    input wire signed [DATA_WIDTH-1:0] B0,

    input wire signed [DATA_WIDTH-1:0] A1,
    input wire signed [DATA_WIDTH-1:0] B1,

    input wire signed [DATA_WIDTH-1:0] A2,
    input wire signed [DATA_WIDTH-1:0] B2,

    input wire signed [DATA_WIDTH-1:0] A3,
    input wire signed [DATA_WIDTH-1:0] B3,

    output reg signed [ACC_WIDTH-1:0] result,
    output reg busy,
    output reg done
);

    // ========================================================
    // PIPELINE STAGE 1
    // Four parallel multipliers
    // ========================================================

    reg signed [(2*DATA_WIDTH)-1:0] product0;
    reg signed [(2*DATA_WIDTH)-1:0] product1;
    reg signed [(2*DATA_WIDTH)-1:0] product2;
    reg signed [(2*DATA_WIDTH)-1:0] product3;

    reg valid_stage1;


    // ========================================================
    // PIPELINE STAGE 2
    // Pairwise additions
    // ========================================================

    reg signed [(2*DATA_WIDTH):0] sum0;
    reg signed [(2*DATA_WIDTH):0] sum1;

    reg valid_stage2;


    // ========================================================
    // PIPELINE STAGE 3
    // Final addition
    // ========================================================

    reg valid_stage3;


    // ========================================================
    // INITIALIZATION
    // Prevent unknown startup values during simulation
    // ========================================================

    initial begin

        product0 = 0;
        product1 = 0;
        product2 = 0;
        product3 = 0;

        sum0 = 0;
        sum1 = 0;

        result = 0;

        valid_stage1 = 0;
        valid_stage2 = 0;
        valid_stage3 = 0;

        busy = 0;
        done = 0;

    end


    // ========================================================
    // PIPELINE
    // ========================================================

    always @(posedge clk) begin

        if (reset) begin

            product0 <= 0;
            product1 <= 0;
            product2 <= 0;
            product3 <= 0;

            sum0 <= 0;
            sum1 <= 0;

            result <= 0;

            valid_stage1 <= 0;
            valid_stage2 <= 0;
            valid_stage3 <= 0;

            busy <= 0;
            done <= 0;

        end

        else begin

            // ------------------------------------------------
            // Default
            // ------------------------------------------------

            done <= 0;


            // =================================================
            // STAGE 1
            // Multiplication
            // =================================================

            if (start) begin

                product0 <= A0 * B0;
                product1 <= A1 * B1;
                product2 <= A2 * B2;
                product3 <= A3 * B3;

                valid_stage1 <= 1;

                busy <= 1;

            end
            else begin

                valid_stage1 <= 0;

            end


            // =================================================
            // STAGE 2
            // Pairwise addition
            // =================================================

            if (valid_stage1) begin

                sum0 <= product0 + product1;
                sum1 <= product2 + product3;

                valid_stage2 <= 1;

            end
            else begin

                valid_stage2 <= 0;

            end


            // =================================================
            // STAGE 3
            // Final addition
            // =================================================

            if (valid_stage2) begin

                result <= sum0 + sum1;

                valid_stage3 <= 1;

            end
            else begin

                valid_stage3 <= 0;

            end


            // =================================================
            // DONE
            // =================================================

            if (valid_stage3) begin

                done <= 1;
                busy <= 0;

            end

        end

    end

endmodule