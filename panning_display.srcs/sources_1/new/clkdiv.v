`timescale 1ns / 1ps
module clkdiv #(
parameter WIDTH = 27
)(
input wire clk,
input wire reset,
output wire clk_out
);
// Widen the counter to 27 bits for hardware (~1 Hz clock)
reg [WIDTH-1:0] count;
// Use the most significant bit (MSB) as the slow clock output
assign clk_out = count[WIDTH-1];
always @(posedge clk) begin
if (reset) begin
count <= {WIDTH{1'b0}};
end else begin
count <= count + 1'b1;
end
end
endmodule