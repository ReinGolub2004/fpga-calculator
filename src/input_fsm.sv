`timescale 1ns/1ps

module input_fsm (
    input  logic clk,
    input  logic rst,

    // user controls
    input  logic btn_next,   // advance state
    input  logic btn_load,   // latch value in this state

    // control outputs to datapath / exec core
    output logic load_a,
    output logic load_b,
    output logic load_op,
    output logic start_exec
);

    // =====================================================
    // State encoding
    // =====================================================
    typedef enum logic [2:0] {
        IDLE      = 3'd0,
        ENTRY_A   = 3'd1,
        ENTRY_B   = 3'd2,
        SELECT_OP = 3'd3,
        EXECUTE   = 3'd4
    } state_t;

    state_t state, next_state;

    // =====================================================
    // State register
    // =====================================================
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            state <= IDLE;
        else
            state <= next_state;
    end

    // =====================================================
    // Next-state logic
    // =====================================================
    always_comb begin
        next_state = state;

        case (state)

            IDLE:
                if (btn_next)
                    next_state = ENTRY_A;

            ENTRY_A:
                if (btn_next)
                    next_state = ENTRY_B;

            ENTRY_B:
                if (btn_next)
                    next_state = SELECT_OP;

            SELECT_OP:
                if (btn_load)
                    next_state = EXECUTE;

            EXECUTE:
                next_state = IDLE;   // single-cycle execution

            default:
                next_state = IDLE;

        endcase
    end

    // =====================================================
    // Output logic
    // =====================================================
    always_comb begin
        // defaults
        load_a     = 0;
        load_b     = 0;
        load_op    = 0;
        start_exec = 0;

        case (state)
            ENTRY_A:   load_a     = btn_load;
            ENTRY_B:   load_b     = btn_load;
            SELECT_OP: load_op    = btn_load;
            EXECUTE:   start_exec = 1'b1;   // one-cycle pulse
            default: ;
        endcase
    end

endmodule
