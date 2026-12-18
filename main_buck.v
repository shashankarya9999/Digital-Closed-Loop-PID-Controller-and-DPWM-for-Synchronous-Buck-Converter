`timescale 1ns / 1ps

module main_buck(
    input wire clk,
    input wire rst,
    input wire signed [9:0] adc,

    output wire Q_PWM,
    output wire FCCM,
    output wire EN,

    output wire f_adc_clock
);

    wire signed [9:0] controller_out;

    wire f_sw;
    wire signed [9:0] Verr;

    // clock generator
    clock_divider CD(.clk_in(clk),.rst(rst),.f_samp(f_adc_clock),.f_sw(f_sw));
    
    //Input Generator -> error signal
    error_gen EG(.v_fb(adc), .con_in(Verr),.clk(clk));
    
    // error_gen -> controller -> DPWM
    // Digital Controller
    controller C(.v_s(Verr),.f_samp(f_adc_clock),.vout(controller_out));

    // dpwm
    dpwm DPWM(.clk(clk),.rst(rst),.fsw(f_sw), .Ncon(controller_out),.FCCM(FCCM),.EN(EN),.Q(Q_PWM));

endmodule
