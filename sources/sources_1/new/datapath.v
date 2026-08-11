`timescale 1ns / 1ps
module datapath(
	input wire [1:0] string_select,
	input wire [3:0] led_pattern,
	input wire pos_enable,
	input wire pos_load,
	input wire clk,
	input wire reset,
	output wire [3:0] an,
	output wire [6:0] sseg,
	output reg [3:0] LED_out
);

always @(*)
	LED_out = led_pattern;

wire mux_clock;
wire slow_clock;

clkdiv #(
    .WIDTH(17)
)mux(
	.clk(clk),
	.reset(reset),
	.clk_out(mux_clock)
);

clkdiv #(
.WIDTH(26)
) slow (
	.clk(clk),
	.reset(reset),
	.clk_out(slow_clock)
);



wire [27:0] word;

string_rom words (
	.string_select(string_select),
	.string(word)
);

wire [1:0] pos;
reg [1:0] pos_max;

always @ (*) begin
    case (string_select)
        2'b00: pos_max= 2'b00;
        2'b01: pos_max=2'b10;
        2'b10: pos_max=2'b00;
        2'b11: pos_max=2'b10;
        default: pos_max=2'b00;
    endcase
end
position_counter poscnt (
    .clk(clk),
	.slow_clk(slow_clock),
	.reset(reset),
	.load(pos_load),
	.enable(pos_enable),
	.pos_max(pos_max),
	.pos(pos)
);


wire [15:0] frame;
wire [6:0] in0, in1, in2, in3;

characters_select window (
	.select(word),
	.pos(pos),
	.frame(frame)
);


letter_to_7segment ONE(
    .x(frame[3:0]),
    .r(in0)
);

letter_to_7segment TWO(
    .x(frame[7:4]),
    .r(in1)
);

letter_to_7segment THREE(
    .x(frame[11:8]),
    .r(in2)
);

letter_to_7segment FOUR(
    .x(frame[15:12]),
    .r(in3)
);

time_mux_state_machine display (
    .clk (mux_clock),
    .reset(reset),
	.in0(in0),
	.in1(in1),
	.in2(in2),
	.in3(in3),
	.an(an),
	.sseg(sseg)
);

endmodule
