`timescale 1ns/1ps

module calc_exec_core_pipelined #(
    parameter WIDTH = 16
)(
    input  logic                 clk,
    input  logic                 rst,

    input  logic                 start,
    input  logic [1:0]           opcode,
    input  logic [WIDTH-1:0]     A,
    input  logic [WIDTH-1:0]     B,

    output logic [WIDTH-1:0]     result,
    output logic                 busy,
    output logic                 done,
    output logic                 error
);

    typedef enum logic [1:0] {
        IDLE,
        EXEC_SIMPLE,
        EXEC_DIV,
        DONE
    } state_t;

    state_t state;

    // Division registers
    logic [WIDTH-1:0] dividend;
    logic [WIDTH-1:0] divisor;
    logic [WIDTH-1:0] quotient;
    logic [WIDTH-1:0] remainder;
    logic [$clog2(WIDTH):0] count;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            state     <= IDLE;
            result    <= 0;
            busy      <= 0;
            done      <= 0;
            error     <= 0;
            dividend  <= 0;
            divisor   <= 0;
            quotient  <= 0;
            remainder <= 0;
            count     <= 0;
        end else begin
            done <= 0;

            case (state)

                // --------------------
                IDLE: begin
                    busy <= 0;
                    error <= 0;
                    if (start) begin
                        if (opcode == 2'b11) begin
                            // DIV
                            if (B == 0) begin
                                error <= 1;
                                result <= 0;
                                state <= DONE;
                            end else begin
                                dividend  <= A;
                                divisor   <= B;
                                quotient  <= 0;
                                remainder <= 0;
                                count     <= WIDTH;
                                busy      <= 1;
                                state     <= EXEC_DIV;
                            end
                        end else begin
                            // ADD / SUB / MUL
                            state <= EXEC_SIMPLE;
                        end
                    end
                end

                // --------------------
                EXEC_SIMPLE: begin
                    busy <= 0;
                    unique case (opcode)
                        2'b00: result <= A + B;
                        2'b01: result <= A - B;
                        2'b10: result <= A * B;
                        default: begin
                            result <= 0;
                            error  <= 1;
                        end
                    endcase
                    state <= DONE;
                end

                // --------------------
                EXEC_DIV: begin
                    remainder = {remainder[WIDTH-2:0], dividend[WIDTH-1]};
                    dividend  = {dividend[WIDTH-2:0], 1'b0};

                    if (remainder >= divisor) begin
                        remainder = remainder - divisor;
                        quotient  = {quotient[WIDTH-2:0], 1'b1};
                    end else begin
                        quotient = {quotient[WIDTH-2:0], 1'b0};
                    end

                    count <= count - 1;

                    if (count == 1) begin
                        result <= quotient;
                        busy   <= 0;
                        state  <= DONE;
                    end
                end

                // --------------------
                DONE: begin
                    done  <= 1;
                    state <= IDLE;
                end

            endcase
        end
    end

endmodule
