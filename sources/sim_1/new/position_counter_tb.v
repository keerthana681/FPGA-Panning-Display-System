`timescale 1ns / 1ps

module tb_position_counter;

    // Testbench Inputs
    reg clk;
    reg slow_clk;
    reg reset;
    reg enable;
    reg load;
    reg [1:0] pos_max;

    // Testbench Output
    wire [1:0] pos;

    // Instantiate the Unit Under Test (UUT)
    position_counter uut (
        .clk(clk),
        .slow_clk(slow_clk),
        .reset(reset),
        .enable(enable),
        .load(load),
        .pos_max(pos_max),
        .pos(pos)
    );

    // 1. Generate 100 MHz Main System Clock (10ns period)
    always #5 clk = ~clk;

    // 2. Generate Slower Panning Clock (e.g., 200ns period for quick TB simulation)
    always #100 slow_clk = ~slow_clk;

    initial begin
        // Initialize Signals
        clk = 0;
        slow_clk = 0;
        reset = 1;
        enable = 0;
        load = 0;
        pos_max = 2'd2; // Set max position for testing

        // Hold reset for 50ns
        #50;
        reset = 0;
        #20;

        // --- TEST 1: Load Initial Value ---
        $display("--- Test 1: Pulse Load Signal ---");
        @(posedge clk);
        load = 1;
        @(posedge clk);
        load = 0;
        
        // Enable counter
        enable = 1;

        // --- TEST 2: Verify skip_tick and Normal Panning ---
        // Let it run through multiple slow_clk cycles to observe:
        // 1. pos staying at 0 during the first slow_tick due to skip_tick
        // 2. pos incrementing to pos_max (2'd3)
        // 3. pos bouncing and decrementing back down
        #2000;

        // --- TEST 3: Mid-panning Load Pulse ---
        $display("--- Test 3: Pulse Load during operation ---");
        @(posedge clk);
        load = 1;
        @(posedge clk);
        load = 0;

        // Observe re-sync to pos = 0
        #1000;

        // --- TEST 4: Pause/Disable Check ---
        $display("--- Test 4: Disable Panning ---");
        enable = 0;
        #400; // Counter should stay frozen during slow ticks
        
        enable = 1;
        #600;

        $display("Simulation finished cleanly!");
        $finish;
    end

    // Monitor changes in terminal
    initial begin
        $monitor("Time=%0t | reset=%b | load=%b | enable=%b | slow_clk=%b | pos=%d", 
                 $time, reset, load, enable, slow_clk, pos);
    end

endmodule