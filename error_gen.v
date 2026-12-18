`timescale 1ns / 1ps

// performs error = V_ref - adc_input
// input: adc_input
// output: error

/////////// error_gen -> Controller ///////////
module error_gen(v_fb, con_in, clk);

input signed [9:0] v_fb;
input clk;
output signed [9:0] con_in;
reg signed [9:0]v_ref=10'sb0;
reg [16:0]count_1=1'b0;

clk_div C(.clk_in(clk),.clk_out(vref_clk));


// slow start - 125mV/ms so after 1ms I should get 125mV
// the slowest step is taken as 2mV
// 125mV/2mV ~ 63 steps 

////v_ref input generation___63 steps__each step amp__0.002v,width=16microsec
always @(posedge vref_clk)
    begin
        // end condition
        if (count_1 > 63)// counting from 0 to 499
            begin
              v_ref<=10'sb0_001000000; // 125mv
            end
        
        // default condition    
        else
            begin
                count_1 <= count_1 + 1'b1;
                v_ref <= v_ref + 10'sb0_000000001;//0+0.002v--each step amp 
            end
    end
  
// sign-extended subtraction
wire signed [10:0] difference = {v_ref[9],v_ref} - {v_fb[9], v_fb}; 

// final output going to the controller
assign con_in = difference[9:0];

endmodule

// clock divider
module clk_div(clk_in,clk_out);
// input output
input clk_in;
output reg clk_out;
// count variable and divisor parameter
parameter DIVISOR = 28'd1600;
reg [27:0] count = 28'd0;
// clk_in posedge
always @(posedge clk_in) begin
    // counter
    count <= count + 1'b1;
    // counter wrap-around
    if(count >= (DIVISOR-1))
        count <= 28'd0;
    // final clock division circuit(50% duty cycle)
    clk_out <= (count < DIVISOR/2) ? 1'b1 : 1'b0;   
end
endmodule



