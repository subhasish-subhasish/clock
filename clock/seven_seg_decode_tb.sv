`timescale 1ns/1ps

module tb;
    logic [3:0] digit;
    logic [6:0] seg;

    seven_seg_decoder dut(.digit(digit),.seg(seg));

    initial begin
        digit = 4'b0000;  //0
        #10;
        digit = 4'b0001;  //1
        #10;
        digit = 4'b0010;  //2
        #10;
        digit = 4'b0011;  //3
        #10;
        digit = 4'b0100;  //4
        #10;
        digit = 4'b0101;  //5
        #10
        digit = 4'b0110;  //6
        #10;
        digit = 4'b0111;  //7
        #10;
        digit = 4'b1000;  //8
        #10;
        digit = 4'b1001;  //9
        #10;
        digit = 4'b1010;  //10
        #10;
        digit = 4'b1011;  //11
        #10;
    end
    initial begin
        $monitor("Input digit : %d | Output Bit : %b",digit,seg);
    end



endmodule