`timescale  1ns/1ps

module tb;

    logic clk,rst;

    logic [5:0] seconds,minutes;

    logic [4:0] hours;

    time_counter dut(.clk(clk),.reset(rst),.seconds(seconds),.minutes(minutes),.hours(hours));


    initial begin
        clk=0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst =1;
        #5;
        rst =0;
    end

    initial begin
        forever begin
            @(posedge clk);
            $display("Time = %0t | Clock : %b | RST : %b | Hour : %d | Minute : %d | Second : %d",$time,clk,rst,hours,minutes,seconds);
        end
    end


endmodule