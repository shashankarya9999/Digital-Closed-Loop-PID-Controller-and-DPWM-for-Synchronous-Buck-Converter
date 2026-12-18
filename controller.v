`timescale 1ns / 1ps

`timescale 1ns / 1ps

module saturation(vin,vout);

   input  wire signed [24:0] vin;   // Q7.18
   output reg  signed [22:0] vout;   // Q5.18, clamped to [0, ~0.9]

   parameter signed [24:0] VMAX     = 25'b0000000_111001100110011001; // 0.9 in Q7.18 /// 235,929 in decimal
   parameter signed [22:0] VMAX_OUT = 23'b00000_111001100110011001;   // 0.9 in Q5.18 
   parameter signed [22:0] VMIN_OUT = 23'b00000_000000000000000000;   // 0 in Q5.18
   
   always @(*) begin
       if (vin[24])                 // negative -> clamp to VMIN_OUT
           vout = VMIN_OUT;
           
       else if (vin > VMAX)         // above 0.9 -> clamp to VMAX_OUT
           vout = VMAX_OUT;
           
       else
           vout = vin[22:0];
   end
endmodule 

module controller (v_s,f_samp,vout);

    // Q1.9 input
    input  wire signed [9:0] v_s;
    // sampling clock    
    input  wire f_samp;    
    // Q1.9 output
    output wire signed [9:0] vout;    

    // PID coefficients, Q4.9 
    parameter signed [12:0] b0 = 13'sb0_1001_0000_1111;  //  4.5298 -> 2319 (decimal number)
    parameter signed [12:0] b1 = 13'sb1_0001_0111_0100;  // -7.2725 -> 3724 (decimal number)
    parameter signed [12:0] b2 = 13'sb0_0101_1101_0111;  //  2.9190 -> 1495 (decimal number)

    // a1 = -1 -> +y[n-1], a2 = 0 -> no term
    
    // delayed inputs, Q1.9
    reg signed [9:0]  u1, u2, u3;   
    
    // also in q5.18 so that it gets added in the final output equation
    // y(n-1), Q5.18 
    reg signed [22:0] v_c1;
    
    // Q1.9 * Q4.9 = Q5.18 (10 + 13 = 23 bits)
    wire signed [22:0] m1 = u1 * b0;
    wire signed [22:0] m2 = u2 * b1;
    wire signed [22:0] m3 = u3 * b2;

    // Full-precision sum, Q7.18 (for no overflow)
    wire signed [24:0] y_t = m1 + m2 + m3 + v_c1;

    // Saturated state/output, Q5.18, range [0, 0.9]
    wire signed [22:0] y;
    saturation sat_i (.vin(y_t), .vout(y));

    // Only bits dropped: Q5.18 -> Q1.9 (sign bit + 9 fractional bits, bits 17:9).
    // Bits 21:18 are always 0 because y is saturated to [0, 0.9].
    
    assign vout = {y[22], y[17:9]};
    
    always @(posedge f_samp) begin
        u3   <= u2;
        u2   <= u1;
        u1   <= v_s;
        v_c1 <= y;      
    end

    initial begin
        u1   = 0;
        u2   = 0;
        u3   = 0;
        v_c1 = 0;
    end

endmodule
  