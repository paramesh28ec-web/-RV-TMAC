`timescale 1ns/1ps

module tb_tinyml_accelerator;

    reg clk;
    reg reset;
    reg start;

    reg [127:0] features;

    wire [1:0] class_id;

    wire signed [31:0] score0;
    wire signed [31:0] score1;
    wire signed [31:0] score2;

    wire busy;
    wire done;

    // Test data
    reg [15:0] test_vectors [0:79];
    reg [7:0] expected_classes [0:9];

    integer expected_score0 [0:9];
    integer expected_score1 [0:9];
    integer expected_score2 [0:9];

    integer score_file;
    integer scan_result;

    integer i;
    integer errors;

    // DUT
    tinyml_accelerator DUT (
        .clk(clk),
        .reset(reset),
        .start(start),
        .features(features),
        .class_id(class_id),
        .score0(score0),
        .score1(score1),
        .score2(score2),
        .busy(busy),
        .done(done)
    );

    // Clock: 10 ns
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Load test data
    initial begin

        $readmemh(
        "C:/Users/param/Desktop/pynq projects/RISC_V_TINYML/MEMORY/test_vectors.mem",
        test_vectors);

        $readmemh(
        "C:/Users/param/Desktop/pynq projects/RISC_V_TINYML/MEMORY/expected_classes.mem",
        expected_classes);

        score_file = $fopen(
        "C:/Users/param/Desktop/pynq projects/RISC_V_TINYML/MEMORY/expected_scores.txt",
        "r");

        if (score_file == 0) begin
            $display("ERROR: Cannot open expected_scores.txt");
            $finish;
        end

        for (i = 0; i < 10; i = i + 1) begin

            scan_result = $fscanf(
                score_file,
                "%d %d %d",
                expected_score0[i],
                expected_score1[i],
                expected_score2[i]
            );

            if (scan_result != 3) begin
                $display("ERROR: Could not read expected score %0d", i);
                $finish;
            end

        end

        $fclose(score_file);

    end

    // Main simulation
    initial begin

        reset = 1;
        start = 0;
        features = 0;
        errors = 0;

        #20;
        reset = 0;

        $display("");
        $display("======================================");
        $display(" TINYML ACCELERATOR TESTING STARTED");
        $display("======================================");

        for (i = 0; i < 10; i = i + 1) begin

            // Wait until accelerator is ready
            wait (busy == 0);
            wait (done == 0);

            @(negedge clk);

            // Feature 0 occupies the least significant 16 bits
            features = {
                test_vectors[i*8+7],
                test_vectors[i*8+6],
                test_vectors[i*8+5],
                test_vectors[i*8+4],
                test_vectors[i*8+3],
                test_vectors[i*8+2],
                test_vectors[i*8+1],
                test_vectors[i*8]
            };

            // Start inference
            start = 1;

            @(negedge clk);
            start = 0;

            // Wait for inference completion
            wait (done == 1);

            #1;

            $display("");
            $display("--------------------------------------");
            $display("TEST VECTOR %0d", i+1);

            $display("Expected Scores: %0d %0d %0d",
                expected_score0[i],
                expected_score1[i],
                expected_score2[i]);

            $display("Actual Scores:   %0d %0d %0d",
                score0, score1, score2);

            $display("Expected Class:  %0d",
                expected_classes[i]);

            $display("Actual Class:    %0d", class_id);

            if (
                score0 == expected_score0[i] &&
                score1 == expected_score1[i] &&
                score2 == expected_score2[i] &&
                class_id == expected_classes[i]
            ) begin

                $display("RESULT: PASS");

            end
            else begin

                $display("RESULT: FAIL");
                errors = errors + 1;

            end

        end

        $display("");
        $display("======================================");
        $display(" SIMULATION SUMMARY");
        $display("======================================");

        $display("Total Tests : 10");
        $display("Passed      : %0d", 10-errors);
        $display("Failed      : %0d", errors);

        if (errors == 0)
            $display("FINAL RESULT: ALL TESTS PASSED");
        else
            $display("FINAL RESULT: SOME TESTS FAILED");

        $display("======================================");

        $finish;

    end

    // Simulation timeout
    initial begin
        #500000;

        $display("ERROR: SIMULATION TIMEOUT");
        $finish;
    end

endmodule