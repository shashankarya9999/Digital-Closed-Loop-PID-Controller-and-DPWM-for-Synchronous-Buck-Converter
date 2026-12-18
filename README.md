# Digital-Closed-Loop-PID-Controller-and-DPWM-for-Synchronous-Buck-Converter

An closed-loop digital voltage-mode controller written in Verilog HDL for a synchronous DC-DC buck converter. It implements a discrete PID compensator, a clock divider, a 64-step digital soft-start reference generator, and a counter-comparator Digital Pulse Width Modulator (DPWM) with Forced Continuous Conduction Mode (`FCCM`) support.

#### Block Diagram:

<img width="1605" height="547" alt="image" src="https://github.com/user-attachments/assets/cee4e443-9e54-4454-b400-70da3771ed27" />

<br><br>
#### Technical Specifications:

|Parameter|Specification/Implementation Detail
|:---|:---|
|Control Topology|Digital Voltage-Mode Control|
|Power Stage Interface|Synchronous DC-DC Buck Converter|
|Switching Frequency (f<sub>sw</sub>)|`clk`*/500|
|PID sampling Frequency (f<sub>samp</sub>)|`clk`/4|
|DPWM Resolution|500 counts|
|Input / Output Format|10-bit Signed Fixed-Point `Q1.9`|
|Filter Coefficient Format|13-bit Signed Fixed-Point `Q4.9`|
|Output Clamp Range|[0, 0.9]|
|Effective Max Duty Ratio|92%|
|Soft-Start Ramp|64-step linear steps to ~125 mV scaled reference|

*clk is the on-board system clock

<br>

#### Schematic:

<img width="1522" height="466" alt="image" src="https://github.com/user-attachments/assets/ccf9eb48-5cfa-4300-b3ca-ce612b8b5400" />

<br><br>
#### Modules:
- `main_buck.v` - Top-level module instantiating the clock divider, error generator, digital PID controller, and DPWM modulator
- `clock_divider.v` - Generates two synchronized timing domains from `clk_in`:
    - f_sw = clk_in / 500 (switching frequency)
    - f_samp = clk_in / 4 (PID sampling frequency)
- `error_gen.v`
    - Contains an internal clock divider (clk_div, DIVISOR = 1600) to generate vref_clk.
    - Implements a 64-step monotonic soft-start ramp: increments v_ref by +1 LSB per vref_clk cycle until reaching the steady-state target (10'sb0_001000000 ~ 125mV )
    - computes the sign extended error e[n] = V<sub>ref</sub>[n] - V<sub>fb</sub>[n] in signed Q1.9 format
- `controller.v` — Implements the discrete-time PID difference equation along with the saturation submodule for clamping between 0 and 0.9
- `dpwm.v`
    - Implements a 10-bit sawtooth counter counting from 0 to 499 (500 clock cycles per switching period)
    - Compares Ncon against count to reset the latch when Ncon <= count, generating a pulse width proportional to Ncon / 500
   
#### Simulation Results:

Waveform showing the Q_pwm waveform:

<img width="1541" height="580" alt="image" src="https://github.com/user-attachments/assets/ad241194-8b8a-401b-b4ee-33bf6a3fb199" />

<br><br>
Waveform showing the slow-start of Vref (from 0 to 125mV)

<img width="957" height="627" alt="image" src="https://github.com/user-attachments/assets/56f15d42-b231-44e7-ad48-e148fcb18f75" />








