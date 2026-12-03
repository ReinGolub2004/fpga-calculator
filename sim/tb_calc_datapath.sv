`timescale 1ns/1ps

module tb_calc_datapath();

    logic clk;
    logic rst;

    logic load_a, load_b, load_op;
    logic [15:0] temp_value;
    logic [3:0]  opcode_in;

    logic [15:0] A, B;
    logic [3:0]  opcode;

    // DUT
    calc_datapath DUT (
        .clk(clk),
        .rst(rst),
        .load_a(load_a),
        .load_b(load_b),
        .load_op(load_op),
        .temp_value(temp_value),
        .opcode_in(opcode_in),
        .A(A),
        .B(B),
        .opcode(opcode)
    );

    // clock
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $display("=== DATAPATH TEST START ===");

        load_a = 0;
        load_b = 0;
        load_op = 0;
        temp_value = 0;
        opcode_in = 0;

        rst = 1;
        #20;
        rst = 0;

        //---------------------------
        // Load A = 12
        //---------------------------
        temp_value = 12;
        load_a = 1;  #10;
        load_a = 0;  #10;

        //---------------------------
        // Load B = 3
        //---------------------------
        temp_value = 3;
        load_b = 1;  #10;
        load_b = 0;  #10;

        //---------------------------
        // Load opcode = 2 (multiply)
        //---------------------------
        opcode_in = 4'd2;
        load_op = 1; #10;
        load_op = 0; #10;

        #20;

        $display("A = %0d", A);
        $display("B = %0d", B);
        $display("opcode = %0d", opcode);

        $display("=== DATAPATH TEST END ===");
        $finish;
    end

endmodule
