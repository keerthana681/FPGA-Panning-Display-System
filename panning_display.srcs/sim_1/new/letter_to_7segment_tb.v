`timescale 1ns / 1ps

module letter_to_7segment_tb;

    // Inputs
    reg [3:0] x;

    // Outputs
    wire [6:0] r;

    // Instantiate the Unit Under Test (UUT)
    letter_to_7segment uut (
        .x(x),
        .r(r)
    );

    integer i;

    initial begin
        $display("==================================================");
        $display("     STARTING LETTER TO 7-SEGMENT TESTBENCH       ");
        $display("==================================================");
        $display("Input (x) | Output (r) [g f e d c b a]");
        $display("--------------------------------------------------");

        // Loop through all possible 4-bit values (0 to 15)
        for (i = 0; i < 16; i = i + 1) begin
            x = i[3:0];
            #10; // Wait 10ns for combinational output to settle
            
            case (x)
                4'b0000: $display("  x=%b (%2d) | r=%b ('A')", x, x, r);
                4'b0001: $display("  x=%b (%2d) | r=%b ('d')", x, x, r);
                4'b0010: $display("  x=%b (%2d) | r=%b ('F')", x, x, r);
                4'b0011: $display("  x=%b (%2d) | r=%b ('G')", x, x, r);
                4'b0100: $display("  x=%b (%2d) | r=%b ('I')", x, x, r);
                4'b0101: $display("  x=%b (%2d) | r=%b ('K')", x, x, r);
                4'b0110: $display("  x=%b (%2d) | r=%b ('N')", x, x, r);
                4'b0111: $display("  x=%b (%2d) | r=%b ('o')", x, x, r);
                4'b1000: $display("  x=%b (%2d) | r=%b ('t')", x, x, r);
                4'b1001: $display("  x=%b (%2d) | r=%b ('U')", x, x, r);
                4'b1010: $display("  x=%b (%2d) | r=%b ('Y')", x, x, r);
                4'b1111: $display("  x=%b (%2d) | r=%b ('BLANK')", x, x, r);
                default: $display("  x=%b (%2d) | r=%b (DEFAULT BLANK)", x, x, r);
            endcase
        end

        $display("==================================================");
        $display("             TESTBENCH COMPLETE                   ");
        $display("==================================================");
        $finish;
    end

endmodule