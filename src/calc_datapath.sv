`timescale 1ns/1ps

module calc_datapath #(
    parameter WIDTH = 16
)(
    input  logic                clk,
    input  logic                rst,

    // control signals from input FSM
    input  logic                load_a,
    input  logic                load_b,
    input  logic                load_op,

    // values coming from input FSM
    input  logic [WIDTH-1:0]    temp_value,
    input  logic [3:0]          opcode_in,

    // stored outputs
    output logic [WIDTH-1:0]    A,
    output logic [WIDTH-1:0]    B,
    output logic [3:0]          opcode
);

    // register updates
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            A      <= 0;
            B      <= 0;
            opcode <= 0;
        end else begin
            if (load_a)
                A <= temp_value;

            if (load_b)
                B <= temp_value;

            if (load_op)
                opcode <= opcode_in;
        end
    end

endmodule
