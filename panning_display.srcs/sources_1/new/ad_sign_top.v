`timescale 1ns / 1ps
module ad_sign_top (
	input wire button,
	input wire pause,
	input wire reset,
	input wire clk,
	output wire [3:0] LED_out,
	output wire [3:0] an,
	output wire [6:0] sseg
);

wire [1:0] string_select;
wire [3:0] led_pattern;
wire pos_enable;
wire pos_load;

controller c (
	.button(button),
	.pause(pause),
	.reset(reset),
	.clk(clk),
	.string_select(string_select),
	.led_pattern(led_pattern),
	.pos_enable(pos_enable),
	.pos_load(pos_load)
);

datapath d (
	.string_select(string_select),
	.led_pattern(led_pattern),
	.pos_enable(pos_enable),
	.pos_load(pos_load),
	.clk(clk),
	.reset(reset),
	.an(an),
	.sseg(sseg),
	.LED_out(LED_out)
);

endmodule
