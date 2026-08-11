`timescale 1ns / 1ps
module string_rom(
	input wire [1:0] string_select,
	output reg [27:0] string
);


always @(*) begin
	case (string_select)
		2'b00: string =  {4'b0111, 4'b1001, 4'b1000, 4'b1111, 4'b1111, 4'b1111, 4'b1111};
		2'b01: string = {4'b1000, 4'b0000, 4'b0100, 4'b1010, 4'b0000, 4'b0101, 4'b0100};
		2'b10: string = {4'b0001, 4'b0000, 4'b0110, 4'b0011, 4'b0111, 4'b1111, 4'b1111};
		2'b11: string = {4'b0001, 4'b0000, 4'b0100, 4'b0010, 4'b1001, 4'b0101, 4'b1001};
	endcase
end

endmodule
