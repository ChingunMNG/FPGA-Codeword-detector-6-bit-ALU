//
// Moore FSM sequence detector for codeword 10010
// Detects overlapping occurrences of 10010 in serial bit stream
// Moore model: output depends only on current state
// Three block structure: state register, next state logic, output logic
// Reset: synchronous active-high
// Rising edge sensitive

module seq_detector_fsm
    (
        input  wire clk,
        input  wire reset,
        input  wire tick_en,
        input  wire serial_in,
        output wire detect
    );

    // state encoding using parameters
    // 3 bits needed for 6 states
    parameter S0 = 3'b000; // seen nothing
    parameter S1 = 3'b001; // seen 1
    parameter S2 = 3'b010; // seen 10
    parameter S3 = 3'b011; // seen 100
    parameter S4 = 3'b100; // seen 1001
    parameter S5 = 3'b101; // seen 10010 - detect

    // current and next state registers
    reg [2:0] state;
    reg [2:0] next_state;

   
    // BLOCK 1: State register
    // synchronous reset, rising edge sensitive
    always @(posedge clk) begin
        if (reset)
            state <= S0;
        else if (tick_en)
            state <= next_state;
    end

  
    // BLOCK 2: Next state logic
    // combinational block - determines next state
    // based on current state and serial input
    always @(*) begin
        next_state = state; // default: stay in current state
        case (state)
            S0: begin
                if (serial_in == 1'b1)
                    next_state = S1;
                else
                    next_state = S0;
            end
            S1: begin
                if (serial_in == 1'b0)
                    next_state = S2;
                else
                    next_state = S1;
            end
            S2: begin
                if (serial_in == 1'b0)
                    next_state = S3;
                else
                    next_state = S1;
            end
            S3: begin
                if (serial_in == 1'b1)
                    next_state = S4;
                else
                    next_state = S0;
            end
            S4: begin
                if (serial_in == 1'b0)
                    next_state = S5;
                else
                    next_state = S1;
            end
            S5: begin
                if (serial_in == 1'b1)
                    next_state = S1;
                else
                    next_state = S3;
            end
            default: next_state = S0;
        endcase
    end

    
    // BLOCK 3: Output logic
    // Moore machine: output depends only on current state
    // detect is high only when in S5
    assign detect = (state == S5) ? 1'b1 : 1'b0;

endmodule