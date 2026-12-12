module practical_dff_top(
    input wire clk, //100MHz system clock from the basys3 board
    input wire reset, //active high reset signal
    input wire [4:0] button_input, //5bit vector
    output wire [6:0] led_out, // 7bit vector
    output wire [3:0] anode_sel //4bit vector
);

    // Debounced button signals
    wire [4:0] buttons;

    // Current state and next state
    //current 8 bit stored value
    wire [7:0] Q;
    //next val to be loaded into D flip flops
    reg  [7:0] Q_next;

    // Debouncer instantiations
    debouncer db_unit (
        .clk(clk),
        .reset(reset),
        .button_in(button_input),
        .button_out(buttons)
    );


    // 8-bit register made from 8 D flip-flops
    d_type_ff DFF0 (.clk(clk), .reset(reset), .d(Q_next[0]), .q(Q[0]));
    d_type_ff DFF1 (.clk(clk), .reset(reset), .d(Q_next[1]), .q(Q[1]));
    d_type_ff DFF2 (.clk(clk), .reset(reset), .d(Q_next[2]), .q(Q[2]));
    d_type_ff DFF3 (.clk(clk), .reset(reset), .d(Q_next[3]), .q(Q[3]));
    d_type_ff DFF4 (.clk(clk), .reset(reset), .d(Q_next[4]), .q(Q[4]));
    d_type_ff DFF5 (.clk(clk), .reset(reset), .d(Q_next[5]), .q(Q[5]));
    d_type_ff DFF6 (.clk(clk), .reset(reset), .d(Q_next[6]), .q(Q[6]));
    d_type_ff DFF7 (.clk(clk), .reset(reset), .d(Q_next[7]), .q(Q[7]));

  
    // Combinational logic for next-state calculation
    // Button mapping from the handout:
    // UP = buttons[0]
    // LEFT = buttons[1]
    // DOWN = buttons[2]
    // RIGHT = buttons[3]
    // CENTRE = buttons[4]
    always @(*) begin
        // Default: hold current value
        Q_next = Q;

        if (buttons[4]) begin
            // centre button loads decimal 22
            Q_next = 8'd22;
        end
        else if (buttons[0] || buttons[3]) begin
            // up or right increments
            Q_next = Q + 8'd1;
        end
        else if (buttons[1] || buttons[2]) begin
            // left or down decrements
            Q_next = Q - 8'd1;
        end
    end

 
    // seven segment controller
    seven_segment_controller sevenseg_unit (
        .clk(clk),
        .reset(reset),
        .temp(Q),
        .anode_select(anode_sel),
        .LED_out(led_out)
    );

endmodule