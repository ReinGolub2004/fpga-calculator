`timescale 1ns/1ps

module seven_seg_decimal (
    input  logic        clk,
    input  logic        rst,
    input  logic [15:0] value,
    output logic [6:0]  seg,
    output logic [3:0]  an
);

    // -------------------------------------------------
    // Refresh counter for multiplexing
    // -------------------------------------------------
    logic [15:0] refresh_cnt;
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            refresh_cnt <= 0;
        else
            refresh_cnt <= refresh_cnt + 1;
    end

    logic [1:0] digit_sel;
    assign digit_sel = refresh_cnt[15:14];

    // -------------------------------------------------
    // Decimal conversion (0-255)
    // -------------------------------------------------
    logic [7:0] val;
    logic [3:0] ones, tens, hundreds;

    always_comb begin
        val      = value[7:0];
        hundreds = val / 100;
        tens     = (val % 100) / 10;
        ones     = val % 10;
    end

    // -------------------------------------------------
    // Digit select
    // -------------------------------------------------
    logic [3:0] digit;

    always_comb begin
        an = 4'b1111; // active LOW

        case (digit_sel)
            2'd0: begin an = 4'b1110; digit = ones;     end
            2'd1: begin an = 4'b1101; digit = tens;     end
            2'd2: begin an = 4'b1011; digit = hundreds; end
            default: begin digit = 0; end
        endcase
    end

    // -------------------------------------------------
    // 7-segment decoder (abcdefg, active LOW)
    // -------------------------------------------------
    always_comb begin
        case (digit)
            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;
            default: seg = 7'b1111111;
        endcase
    end

endmodule
