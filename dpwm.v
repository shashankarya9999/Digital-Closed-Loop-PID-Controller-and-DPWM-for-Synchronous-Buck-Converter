`timescale 1ns / 1ps

// pseudo latch
module pseudo_latch(input S,R,rst,output reg Q);
    always@(posedge S or posedge R or negedge rst)
        begin
            // R (output of comparator) dominated
            if(R | rst)
                Q <= 1'b0;
            else
                Q <= 1'b1;
        end
endmodule

// Comparator and the pseudo latch
// comparator -> pseudo_latch -> I get Q_PWM at its output
module dpwm(input clk, rst,fsw, [9:0] Ncon, output FCCM,EN,Q);

    // Q1.9    
    reg [9:0] count;
    
    //parameter [8:0] N_con=9'd40; 
    
    // input to SR pseudo_latch
    wire R;
    assign FCCM = 1;
    assign EN =1;
    
    // sawtooth wave 
    always@(posedge clk or posedge rst) begin
        
        // reset condition
        if (rst)
            count <= 10'd0;
        
        // Number of counts = fclk/fsw = 500
        else if (count== 10'd499)
            count <= 10'd0;
        
        // default case
        else
            count <= count+1;
    end
    
   //pseudo_latch
   // at start of cycle: count==0 -> fsw = 1 => Q=1
   // then when 0<count<Ncon: R=0|0=0 & S=0 => latch hold previous value
   // now if count >= Ncon -> R=0|1=1 & S=0 => Q=0 for the rest of cycle
   assign R = rst|(Ncon <= count); 
   
   pseudo_latch PL(fsw,R,rst,Q);
    
endmodule