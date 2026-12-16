module riscv_tinyml_fpga_top (

    input  wire       CLK125MHZ,
    input  wire [3:0] BTN,

    output wire [3:0] LED

);

    // =========================================
    // 1. RESET
    // PYNQ-Z2 buttons are active HIGH
    // =========================================

    wire reset;

    assign reset = BTN[0];


    // =========================================
    // 2. CPU DEBUG SIGNALS
    // =========================================

   (* MARK_DEBUG = "TRUE", KEEP = "TRUE" *)
wire [31:0] pc_debug;

(* MARK_DEBUG = "TRUE", KEEP = "TRUE" *)
wire [31:0] instruction_debug;

(* MARK_DEBUG = "TRUE", KEEP = "TRUE" *)
wire [2:0] state_debug;

    wire cpu_done;

    wire [31:0] x1_debug;
    wire [31:0] x2_debug;
    wire [31:0] x3_debug;


    // =========================================
    // 3. RISC-V CPU
    // =========================================

    riscv_cpu cpu_inst (

        .clk               (CLK125MHZ),
        .reset             (reset),

        .pc_debug          (pc_debug),
        .instruction_debug (instruction_debug),
        .state_debug       (state_debug),

        .done              (cpu_done),

        .x1_debug          (x1_debug),
        .x2_debug          (x2_debug),
        .x3_debug          (x3_debug)

    );


    // =========================================
    // 4. HEARTBEAT COUNTER
    // 125 MHz clock
    // Toggle every 0.5 seconds
    // =========================================

    reg [25:0] heartbeat_counter = 26'd0;

    reg heartbeat_led = 1'b0;

    always @(posedge CLK125MHZ) begin

        if (reset) begin

            heartbeat_counter <= 26'd0;
            heartbeat_led <= 1'b0;

        end

        else if (heartbeat_counter == 26'd62_499_999) begin

            heartbeat_counter <= 26'd0;
            heartbeat_led <= ~heartbeat_led;

        end

        else begin

            heartbeat_counter <= heartbeat_counter + 1'b1;

        end

    end


    // =========================================
    // 5. CPU ACTIVITY DETECTOR
    // =========================================

    reg [31:0] previous_pc = 32'd0;

    reg cpu_activity_led = 1'b0;

    always @(posedge CLK125MHZ) begin

        if (reset) begin

            previous_pc <= 32'd0;
            cpu_activity_led <= 1'b0;

        end

        else begin

            if (pc_debug != previous_pc)

                cpu_activity_led <= ~cpu_activity_led;

            previous_pc <= pc_debug;

        end

    end


    // =========================================
    // 6. LED OUTPUTS
    // =========================================

    assign LED[3] = heartbeat_led;

    assign LED[2] = cpu_activity_led;

    assign LED[1] = cpu_done;

    assign LED[0] = state_debug[0];


endmodule