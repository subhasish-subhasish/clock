`timescale 1ns / 1ps

module clock(
    input logic clk, reset,
    output logic [6:0] seg,
    output logic [5:0] anode
);
    logic clk_1Hz;                           
    logic [5:0] seconds, minutes;        
    logic [4:0] hours;                      
    logic [3:0] bcd_sec_tens, bcd_sec_ones; 
    logic [3:0] bcd_min_tens, bcd_min_ones;
    logic [3:0] bcd_hr_tens, bcd_hr_ones;
    
    clock_divider clk_div1(.clk(clk), .reset(reset), .clk_1Hz(clk_1Hz));
    //assign clk_1Hz=clk;
    time_counter counter(.clk(clk_1Hz), .reset(reset), .seconds(seconds), .minutes(minutes), .hours(hours));
    
    bcd_converter sec_bcd(.binary_in(seconds), .tens(bcd_sec_tens), .ones(bcd_sec_ones));
    bcd_converter min_bcd(.binary_in(minutes), .tens(bcd_min_tens), .ones(bcd_min_ones));
    bcd_converter hr_bcd(.binary_in({1'b0,hours}), .tens(bcd_hr_tens), .ones(bcd_hr_ones));
    
    logic [3:0] digits [5:0];   //// 2D array to store 6 BCD digits
    assign digits[0] = bcd_hr_tens;     // Hours (Tens place)
    assign digits[1] = bcd_hr_ones;     // Hours (Ones place)
    assign digits[2] = bcd_min_tens;    // Minutes (Tens place)
    assign digits[3] = bcd_min_ones;    // Minutes (Ones place)
    assign digits[4] = bcd_sec_tens;    // Seconds (Tens place)
    assign digits[5] = bcd_sec_ones;    // Seconds (Ones place)
    
    
    logic clk_360Hz;            //clock for diaplay refersh
    clock_divider_360Hz clk_div2(.clk(clk),.reset(reset),.clk_360Hz(clk_360Hz));
    //assign clk_360Hz=clk;
    display_multiplexer disp_mux(.clk(clk_360Hz), .reset(reset),.digits(digits), .seg(seg), .anode(anode));
    
endmodule


module display_multiplexer(
    input logic clk,                 
    input logic reset,
    input logic [3:0] digits [5:0],  
    output logic [6:0] seg,          
    output logic [5:0] anode      
);
    logic [2:0] refresh_counter;    
    
    always_ff @(posedge clk) begin
    if (reset)  
        refresh_counter <= 3'd0; 
    else if (refresh_counter == 3'd5)
        refresh_counter <= 3'd0;  
    else
        refresh_counter <= refresh_counter + 1;
end
    
logic [3:0] selected_digit;  // Holds the currently selected digit
always_comb begin
    case (refresh_counter)
        3'd0: begin anode = 6'b111110; selected_digit = digits[0]; end  // Hours (Tens)
        3'd1: begin anode = 6'b111101; selected_digit = digits[1]; end  // Hours (Ones)
        3'd2: begin anode = 6'b111011; selected_digit = digits[2]; end  // Minutes (Tens)
        3'd3: begin anode = 6'b110111; selected_digit = digits[3]; end  // Minutes (Ones)
        3'd4: begin anode = 6'b101111; selected_digit = digits[4]; end  // Seconds (Tens)
        3'd5: begin anode = 6'b011111; selected_digit = digits[5]; end  // Seconds (Ones)
        default: begin anode = 6'b111111; selected_digit = 4'd15;  end   // Blank display
    endcase
end


seven_seg_decoder seg_dec(
    .digit(selected_digit),
    .seg(seg)
);

endmodule


module seven_seg_decoder(
    input logic [3:0] digit,
    output logic [6:0] seg
);
    always_comb begin
        case (digit)
            4'd0: seg = 7'b0000001; // 0
            4'd1: seg = 7'b1001111; // 1
            4'd2: seg = 7'b0010010; // 2
            4'd3: seg = 7'b0000110; // 3
            4'd4: seg = 7'b1001100; // 4
            4'd5: seg = 7'b0100100; // 5
            4'd6: seg = 7'b0100000; // 6
            4'd7: seg = 7'b0001111; 
            4'd8: seg = 7'b0000000; 
            4'd9: seg = 7'b0000100; 
            default: seg = 7'b1111111; 
        endcase
    end
endmodule


module bcd_converter(
    input logic [5:0] binary_in,
    output logic [3:0] tens, ones
);
    assign tens = binary_in / 10;
    assign ones = binary_in % 10;
endmodule

//Counter Modules - Tracks hours, minutes, and seconds
module time_counter(
    input logic clk, reset,
    output logic [5:0] seconds, minutes,
    output logic [4:0] hours
);
    
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            seconds <= 0;
            minutes <= 0;
            hours <= 0;
        end else begin
            if (seconds == 59) begin
                seconds <= 0;
                if (minutes == 59) begin
                    minutes <= 0;
                    if (hours == 23) 
                        hours <= 0;
                    else 
                        hours <= hours + 1;
                end else 
                    minutes <= minutes + 1;
            end else 
                seconds <= seconds + 1;
        end
    end
endmodule

//Clock Divider – Converts FPGA clock  100 MHz to 1 Hz
module clock_divider(
    input logic clk, reset,
    output logic clk_1Hz
);
    integer count;  //same as reg[31:0] count    
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            count <= 0;
            clk_1Hz <= 0;
        end else if (count >= 50000000) begin // For 100 MHz clock
            clk_1Hz <= ~clk_1Hz;
            count <= 0;
        end else begin
            count <= count + 1;
        end
    end
endmodule



module clock_divider_360Hz(
    input logic clk, reset,  // Assume clk = 100 MHz
    output logic clk_360Hz
);
    integer count;
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            count <= 0;
            clk_360Hz <= 0;
        end else if (count >= 138888) begin  // 100M / (2*360) = 138888
            clk_360Hz <= ~clk_360Hz;
            count <= 0;
        end else begin
            count <= count + 1;
        end
    end
endmodule


