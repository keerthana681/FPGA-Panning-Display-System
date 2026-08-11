`timescale 1ns / 1ps
module characters_select(
input wire [27:0] select,
input wire [1:0] pos,
output reg [15:0] frame
);

	always @(*) begin
		case (pos)
			2'b00: frame = select[27:12];
			2'b01: frame = select[23:8];
			2'b10: frame = select[19:4];
			2'b11: frame = select[15:0];
		endcase
	end
endmodule
