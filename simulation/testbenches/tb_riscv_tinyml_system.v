`timescale 1ns/1ps

module tb_riscv_tinyml_system;

    reg clk;
    reg reset;

    wire [31:0] pc_debug;
    wire [31:0] instruction_debug;
    wire [2:0] state_debug;

    wire done;

    wire [31:0] x1_debug;
    wire [31:0] x2_debug;
    wire [31:0] x3_debug;

    integer errors;

    // =========================================
    // DUT: COMPLETE RISC-V CPU
    // =========================================

    riscv_cpu DUT (
        .clk(clk),
        .reset(reset),

        .pc_debug(pc_debug),
        .instruction_debug(instruction_debug),
        .state_debug(state_debug),
        .done(done),

        .x1_debug(x1_debug),
        .x2_debug(x2_debug),
        .x3_debug(x3_debug)
    );

    // =========================================
    // CLOCK GENERATION
    // =========================================

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // =========================================
    // MAIN TEST
    // =========================================

    initial begin

        reset = 1;
        errors = 0;

        #20;
        reset = 0;

        $display("");
        $display("======================================");
        $display(" RISC-V + TINYML SYSTEM TEST STARTED");
        $display("======================================");

        // Wait until CPU reaches writeback
        // of the final score-reading instruction.

        wait (
            (DUT.instruction_pc == 32'd100) &&
            (DUT.state == 3'd4)
        );

        @(posedge clk);
        #1;

        // =====================================
        // DISPLAY CPU REGISTERS
        // =====================================

        $display("");
        $display("CPU REGISTER RESULTS");

        $display("x1 = %h", DUT.rf_inst.registers[1]);
        $display("x2 = %h", DUT.rf_inst.registers[2]);
        $display("x3 = %h", DUT.rf_inst.registers[3]);

        $display("x4 = %h", DUT.rf_inst.registers[4]);
        $display("x5 = %0d", $signed(DUT.rf_inst.registers[5]));
        $display("x6 = %0d", $signed(DUT.rf_inst.registers[6]));
        $display("x7 = %0d", $signed(DUT.rf_inst.registers[7]));

        // =====================================
        // DISPLAY ACCELERATOR RESULTS
        // =====================================

        $display("");
        $display("TINYML ACCELERATOR RESULTS");

        $display("Class  = %0d",
            DUT.tinyml_interface.class_id);

        $display("Score0 = %0d",
            DUT.tinyml_interface.score0);

        $display("Score1 = %0d",
            DUT.tinyml_interface.score1);

        $display("Score2 = %0d",
            DUT.tinyml_interface.score2);

        // =====================================
        // CHECK FEATURE WRITES
        // =====================================

        $display("");
        $display("CHECKING FEATURE REGISTERS");

        if (DUT.tinyml_interface.feature_reg[0] == 0 &&
            DUT.tinyml_interface.feature_reg[1] == 1 &&
            DUT.tinyml_interface.feature_reg[2] == 2 &&
            DUT.tinyml_interface.feature_reg[3] == 3 &&
            DUT.tinyml_interface.feature_reg[4] == 4 &&
            DUT.tinyml_interface.feature_reg[5] == 5 &&
            DUT.tinyml_interface.feature_reg[6] == 6 &&
            DUT.tinyml_interface.feature_reg[7] == 7) begin

            $display("FEATURE WRITE: PASS");

        end
        else begin

            $display("FEATURE WRITE: FAIL");
            errors = errors + 1;

        end

        // =====================================
        // CHECK ACCELERATOR COMPLETION
        // =====================================

        if (DUT.tinyml_interface.done_sticky == 1'b1) begin

            $display("INFERENCE COMPLETION: PASS");

        end
        else begin

            $display("INFERENCE COMPLETION: FAIL");
            errors = errors + 1;

        end

        // =====================================
        // CHECK CPU READ RESULTS
        // =====================================

        if (
            DUT.rf_inst.registers[4] ==
            {30'd0, DUT.tinyml_interface.class_id}
        ) begin

            $display("CLASS READ: PASS");

        end
        else begin

            $display("CLASS READ: FAIL");
            errors = errors + 1;

        end

        if (
            DUT.rf_inst.registers[5] ==
            DUT.tinyml_interface.score0 &&
            DUT.rf_inst.registers[6] ==
            DUT.tinyml_interface.score1 &&
            DUT.rf_inst.registers[7] ==
            DUT.tinyml_interface.score2
        ) begin

            $display("SCORE READ: PASS");

        end
        else begin

            $display("SCORE READ: FAIL");
            errors = errors + 1;

        end

        // =====================================
        // FINAL SUMMARY
        // =====================================

        $display("");
        $display("======================================");
        $display(" SYSTEM TEST SUMMARY");
        $display("======================================");

        $display("Total checks: 4");
        $display("Passed      : %0d", 4-errors);
        $display("Failed      : %0d", errors);

        if (errors == 0)
            $display("FINAL RESULT: SYSTEM TEST PASSED");
        else
            $display("FINAL RESULT: SYSTEM TEST FAILED");

        $display("======================================");

        $finish;

    end

    // =========================================
    // SIMULATION TIMEOUT
    // =========================================

    initial begin
        #500000;

        $display("ERROR: SIMULATION TIMEOUT");
        $finish;
    end

endmodule