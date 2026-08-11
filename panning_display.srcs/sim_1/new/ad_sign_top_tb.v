`timescale 1ns / 1ps

module ad_sign_top_tb;

    // Board Inputs
    reg button;
    reg pause;
    reg reset;
    reg clk;

    // Board Outputs
    wire [3:0] LED_out;
    wire [3:0] an;
    wire [6:0] sseg;

    // Instantiate Unit Under Test (UUT)
    ad_sign_top uut (
        .button(button),
        .pause(pause),
        .reset(reset),
        .clk(clk),
        .LED_out(LED_out),
        .an(an),
        .sseg(sseg)
    );

    // Speed up internal clock dividers for compact waveform view
    defparam uut.d.mux.WIDTH = 2;                            // Fast multiplexing
    defparam uut.d.slow.WIDTH = 4;                           // Fast panning clock
    defparam uut.c.button_edge_det.c1.WIDTH = 2;            // Button edge detector
    defparam uut.d.poscnt.slow_tick_det.c1.WIDTH = 2;        // Position tick edge detector

    // 100 MHz System Clock (10 ns period)
    always #5 clk = ~clk;

    // Fast, compact button press (holds for 4 cycles, settles for 4 cycles)
    task press_button;
        begin
            #20;
            button = 1;
            #40;
            button = 0;
            #40;
        end
    endtask

    initial begin
        // Initialize Signals
        clk = 0;
        reset = 1;
        button = 0;
        pause = 0;

        $display("==================================================");
        $display("       STARTING FAST INTEGRATION TESTBENCH        ");
        $display("==================================================");

        // Req 1: Reset state (OFF)
        #30;
        reset = 0;
        #30;
        $display("[%0t ns] Req 1 Check: LED_out = %b (Exp: 0001)", $time, LED_out);

        // Req 2: OFF -> MSG1
        press_button();
        $display("[%0t ns] Req 2 Check: LED_out = %b (Exp: 0010)", $time, LED_out);
        #150; // Observe panning

        // Req 3: Assert Pause
        pause = 1;
        #150; // Observe frozen position
        $display("[%0t ns] Req 3 Check: Position paused.", $time);

        // Req 4: Release Pause
        pause = 0;
        #150; // Observe resumed panning
        $display("[%0t ns] Req 4 Check: Position resumed.", $time);

        // Req 5: Cycle through states (MSG1 -> MSG2 -> MSG3 -> OFF)
        press_button(); // -> MSG2
        $display("[%0t ns] Req 5 (1/3) Check: LED_out = %b (Exp: 0100)", $time, LED_out);
        #50;

        press_button(); // -> MSG3
        $display("[%0t ns] Req 5 (2/3) Check: LED_out = %b (Exp: 1000)", $time, LED_out);
        #50;

        press_button(); // -> OFF
        $display("[%0t ns] Req 5 (3/3) Check: LED_out = %b (Exp: 0001)", $time, LED_out);
        #50;

        $display("==================================================");
        $display("           FAST TESTBENCH COMPLETE                ");
        $display("==================================================");
        $finish;
    end

endmodule