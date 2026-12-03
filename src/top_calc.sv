`timescale 1ns/1ps

module top_calc (
    input  logic        clk,
    input  logic        btnC,   // reset
    input  logic        btnU,   // next
    input  logic        btnD,   // load
    input  logic [15:0] sw,

    output logic [6:0]  seg,
    output logic [3:0]  an,
    output logic [15:0] led
);

    // =====================================================
    // RESET
    // =====================================================
    logic rst;
    assign rst = btnC;

    // =====================================================
    // EDGE DETECTION (CRITICAL)
    // =====================================================
    logic btnU_prev, btnD_prev;
    logic btnU_pulse, btnD_pulse;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            btnU_prev <= 1'b0;
            btnD_prev <= 1'b0;
        end else begin
            btnU_prev <= btnU;
            btnD_prev <= btnD;
        end
    end

    assign btnU_pulse = btnU & ~btnU_prev;
    assign btnD_pulse = btnD & ~btnD_prev;

    // =====================================================
    // FSM -> DATAPATH CONTROL
    // =====================================================
    logic load_a, load_b, load_op, start_exec;

    // =====================================================
    // DATAPATH STORAGE
    // =====================================================
    logic [15:0] A, B;
    logic [3:0]  opcode;
    logic [15:0] temp_value;

    // =====================================================
    // EXEC CORE OUTPUTS
    // =====================================================
    logic [15:0] result;
    logic done, error;

    // =====================================================
    // DISPLAY MODE
    // 0 = show temp_value
    // 1 = show result
    // =====================================================
    logic show_result;

    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            show_result <= 1'b0;
        else if (start_exec)
            show_result <= 1'b1;
    end

    // =====================================================
    // INPUT FSM
    // =====================================================
    input_fsm FSM (
        .clk(clk),
        .rst(rst),
        .btn_next(btnU_pulse),
        .btn_load(btnD_pulse),
        .load_a(load_a),
        .load_b(load_b),
        .load_op(load_op),
        .start_exec(start_exec)
    );

    // =====================================================
    // DATAPATH
    // =====================================================
    calc_datapath DP (
        .clk(clk),
        .rst(rst),
        .load_a(load_a),
        .load_b(load_b),
        .load_op(load_op),
        .temp_value(sw),
        .opcode_in({2'b00, sw[15:14]}),
        .A(A),
        .B(B),
        .opcode(opcode)
    );

    assign temp_value = sw;

    // =====================================================
    // EXECUTION CORE
    // =====================================================
    calc_exec_core_pipelined EX (
        .clk(clk),
        .rst(rst),
        .start(start_exec),
        .opcode(opcode[1:0]),
        .A(A),
        .B(B),
        .result(result),
        .done(done),
        .error(error),
        .busy()
    );

    // =====================================================
    // SEVEN SEG DISPLAY
    // =====================================================
    seven_seg_decimal DISP (
        .clk(clk),
        .rst(rst),
        .value(show_result ? result : temp_value),
        .seg(seg),
        .an(an)
    );

    // =====================================================
    // DEBUG LEDS
    // =====================================================
    assign led[3:0]   = opcode;
    assign led[7:4]   = FSM.state;
    assign led[14]    = done;
    assign led[15]    = error;

endmodule
