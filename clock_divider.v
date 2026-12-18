`timescale 1ns / 1ps

// outputs two clocks required: one for filter, one for the pseudo_latch

module clock_divider(clk_in,rst,f_samp,f_sw);

// input output
input clk_in,rst;
output reg f_samp;
output reg f_sw;

// count variable and divisor parameter

// f_sw (goes to pseudo latch)
parameter DIVISOR1 = 28'd500;

// f_samp (goes to controller)
parameter DIVISOR2 = 28'd4;

reg [27:0] count1 = 28'd0;
reg [27:0] count2 = 28'd0;

// clk_in posedge
always @(posedge clk_in or posedge rst) begin
    
    if(rst) begin
        count1<= 1'b0;
        f_sw <= 1'b0;
    end
    
    else if(count1 >= (DIVISOR1-1)) begin
        count1 <= 28'd0;
    end
    
    // counter
    else begin
        count1 <= count1 + 1'b1;
        // final clock division circuit(50% duty cycle)
        // If need of changing duty cycle D: change DIVISOR*(D/100)
        f_sw <= (count1 < DIVISOR1/2) ? 1'b1 : 1'b0; 
    end 
end

always @(posedge clk_in or posedge rst) begin
    
    if(rst) begin
        count2<= 1'b0;
        f_samp <= 1'b0;
    end
    
    else if(count2 >= (DIVISOR2-1)) begin
        count2 <= 28'd0;
    end
    
    // counter
    else begin
        count2 <= count2 + 1'b1;
        f_samp <= (count2 < DIVISOR2/2) ? 1'b1 : 1'b0; 
    end
end

endmodule
