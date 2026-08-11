`timescale 1ns / 1ps
module position_counter (
    input wire clk,                  // 100 MHz board clock
    input wire slow_clk,             // panning-rate clock, sampled as a level
    input wire reset,
    input wire enable,
    input wire load,
    input wire [1:0] pos_max,        // Maximum valid position for current string
    output reg [1:0] pos
);
    wire at_end;
    wire at_start;
    reg dir;                         // 1 = increment, 0 = decrement
    reg skip_tick;                   // Flag to hold position 0 on load

    assign at_end = (pos == pos_max);
    assign at_start = (pos == 2'd1);  // Your custom start logic

    // Convert the slow-clock level into a one-cycle pulse in the 100 MHz domain.
    wire slow_tick;
    rising_edge_detector slow_tick_det (
        .clk(clk),
        .reset(reset),
        .signal(slow_clk),
        .outedge(slow_tick)
    );
    // slow_tick is now already a clean, single-clk-cycle pulse,
    // so no extra delay/pulse-narrowing stage is needed here.

    // Counting logic
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pos <= 2'd0;
            dir <= 1'b1;
            skip_tick <= 1'b0;
        end else if (load) begin
            pos <= 2'd0;
            dir <= 1'b1;
            skip_tick <= 1'b1;        // Set flag when load pulses
        end else if (enable && slow_tick) begin
            if (skip_tick) begin
                skip_tick <= 1'b0;    // Clear flag on first tick, hold pos at 0
                pos <= 2'd0;
            end else begin
                if (at_start) begin
                    dir <= 1'b1;
                end
                if (at_end) begin
                    dir <= 1'b0;
                end
                if (dir == 1'b1) begin
                    pos <= pos + 1;
                end
                if (dir == 1'b0) begin
                    pos <= pos - 1;
                end
            end
        end
    end
endmodule