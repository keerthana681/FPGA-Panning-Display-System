`timescale 1ns / 1ps
module controller(
    input wire clk,
    input wire reset,
    input wire button, // raw button (not edge-detected)
    input wire pause, // raw level switch
    output reg [3:0] led_pattern,
    output reg [1:0] string_select,
    output reg pos_enable,
    output reg pos_load
);
    reg [2:0] state, next_state;


    wire B;
    rising_edge_detector button_edge_det (
        .clk(clk),
        .reset(reset),
        .signal(button),
        .outedge(B)
    );
    
    reg B_dly;
    always @(posedge clk or posedge reset) begin
        if (reset)
            B_dly <= 1'b0;
        else
            B_dly <= B;
    end

    
    wire B_pulse = B && !B_dly;
    
    always @(*) begin
        case (state)
            3'b000: next_state = 3'b001; // init -> OFF
            3'b001: next_state = B_pulse ? 3'b010 : 3'b001; // OFF -> MSG1
            3'b010: next_state = B_pulse ? 3'b011 : 3'b010; // MSG1 -> MSG2
            3'b011: next_state = B_pulse ? 3'b100 : 3'b011; // MSG2 -> MSG3
            3'b100: next_state = B_pulse ? 3'b001 : 3'b100; // MSG3 -> OFF
            default: next_state = 3'b000;
        endcase
    end

    // Output logic
    always @(*) begin
        // defaults
        led_pattern = 4'b0001;
        string_select = 2'b00;
        pos_enable = 1'b0;
        pos_load = 1'b0;

        case (state)
            3'b001: begin // OFF
                led_pattern = 4'b0001;
                string_select = 2'b00;
                pos_enable = 1'b0; // OFF never pans
                if (B_pulse) pos_load = 1'b1; // reset position on exit
            end
            3'b010: begin // MSG1
                led_pattern = 4'b0010;
                string_select = 2'b01;
                pos_enable = ~pause;
                if (B_pulse) pos_load = 1'b1;
            end
            3'b011: begin // MSG2
                led_pattern = 4'b0100;
                string_select = 2'b10;
                pos_enable = ~pause;
                if (B_pulse) pos_load = 1'b1;
            end
            3'b100: begin // MSG3
                led_pattern = 4'b1000;
                string_select = 2'b11;
                pos_enable = ~pause;
                if (B_pulse) pos_load = 1'b1;
            end
            default: begin
                led_pattern = 4'b0001;
                string_select = 2'b00;
            end
        endcase
    end

    // State register
    always @(posedge clk or posedge reset) begin
        if (reset) state <= 3'b000;
        else state <= next_state;
    end

endmodule