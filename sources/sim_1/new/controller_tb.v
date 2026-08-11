`timescale 1ns / 1ps

module controller_tb;

    // Inputs
    reg clk;
    reg reset;
    reg button;
    reg pause;

    // Outputs
    wire [3:0] led_pattern;
    wire [1:0] string_select;
    wire pos_enable;
    wire pos_load;

    // Instantiate the Controller (Unit Under Test)
    controller uut (
        .clk(clk),
        .reset(reset),
        .button(button),
        .pause(pause),
        .led_pattern(led_pattern),
        .string_select(string_select),
        .pos_enable(pos_enable),
        .pos_load(pos_load)
    );

    // =========================================================================
    // CRITICAL FOR SIMULATION: 
    // Speed up clkdiv counter width so the testbench runs in microseconds.
    // =========================================================================
    defparam uut.button_edge_det.c1.WIDTH = 4;

    // 100 MHz System Clock Generation (10ns period)
    always #5 clk = ~clk;

    // Helper Task: Simulates holding down a raw button press and releasing it
    task press_button;
        begin
            $display("[%0t ns] ---> Pressing Button...", $time);
            button = 1'b1;
            // Hold long enough for the divided clock to sample it
            repeat (30) @(posedge clk); 
            button = 1'b0;
            $display("[%0t ns] ---> Released Button", $time);
            repeat (30) @(posedge clk);
        end
    endtask

    // Main Test Stimulus
initial begin
        // Initialize Inputs
        clk = 0;
        reset = 1;
        button = 0;
        pause = 0;

        $display("==================================================");
        $display("          STARTING CONTROLLER TESTBENCH           ");
        $display("==================================================");

        // 1. Apply Reset
        #50;
        reset = 0;
        #20;
        $display("[%0t ns] Reset released.", $time);
        $display("[%0t ns] Initial State (OFF): Pattern=%b (Exp: 0001), StringSel=%b (Exp: 00), pos_enable=%b (Exp: 0)", 
                 $time, led_pattern, string_select, pos_enable);

        // 2. Transition: OFF -> MSG1
        press_button();
        $display("[%0t ns] State MSG1: Pattern=%b (Exp: 0010), StringSel=%b (Exp: 01), pos_enable=%b (Exp: 1)", 
                 $time, led_pattern, string_select, pos_enable);

        // 3. Test Pause in MSG1
        $display("\n--- Testing Pause Toggle in MSG1 ---");
        pause = 1'b1;
        #20;
        $display("[%0t ns] Pause = 1 -> pos_enable = %b (Expected: 0)", $time, pos_enable);
        pause = 1'b0;
        #20;
        $display("[%0t ns] Pause = 0 -> pos_enable = %b (Expected: 1)", $time, pos_enable);

        // 4. Transition: MSG1 -> MSG2
        $display("\n--- Transitioning to MSG2 ---");
        press_button();
        $display("[%0t ns] State MSG2: Pattern=%b (Exp: 0100), StringSel=%b (Exp: 10), pos_enable=%b (Exp: 1)", 
                 $time, led_pattern, string_select, pos_enable);

        // 5. Transition: MSG2 -> MSG3
        $display("\n--- Transitioning to MSG3 ---");
        press_button();
        $display("[%0t ns] State MSG3: Pattern=%b (Exp: 1000), StringSel=%b (Exp: 11), pos_enable=%b (Exp: 1)", 
                 $time, led_pattern, string_select, pos_enable);

        // 6. Transition: MSG3 -> OFF
        $display("\n--- Transitioning back to OFF ---");
        press_button();
        $display("[%0t ns] State OFF: Pattern=%b (Exp: 0001), StringSel=%b (Exp: 00), pos_enable=%b (Exp: 0)", 
                 $time, led_pattern, string_select, pos_enable);

        $display("==================================================");
        $display("             TESTBENCH COMPLETE                   ");
        $display("==================================================");
        $finish;
    end

    // Optional Waveform Dump for GTKWave / Vivado
    initial begin
        $dumpfile("controller_tb.vcd");
        $dumpvars(0, controller_tb);
    end

endmodule