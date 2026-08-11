`timescale 1ns / 1ps
module rising_edge_detector(
    input wire clk,
    input wire signal,
    input wire reset,
    output reg outedge
);
    reg signal_dly;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            signal_dly <= 1'b0;
            outedge    <= 1'b0;
        end else begin
            signal_dly <= signal;
            outedge    <= signal & ~signal_dly;
        end
    end
endmodule