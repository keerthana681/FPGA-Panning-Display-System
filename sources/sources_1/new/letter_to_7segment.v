`timescale 1ns / 1ps
module letter_to_7segment(
input wire [3:0] x,
output reg [6:0] r
);
always @(*) begin
case (x)
4'b0000: r = 7'b0001000; //A
4'b0001: r = 7'b1000010; //d
4'b0010: r = 7'b0111000; //F
4'b0011: r = 7'b0100001; //G
4'b0100: r = 7'b1001111; //I
4'b0101: r = 7'b1001000; //K
4'b0110: r = 7'b0001001; //N
4'b0111: r = 7'b1100010; //o
4'b1000: r = 7'b1110000; //t
4'b1001: r = 7'b1000001; //U
4'b1010: r = 7'b1000100; //Y
4'b1111: r = 7'b1111111; //blank
default: r = 7'b1111111; // all segments off (active-low)
endcase
end
endmodule
