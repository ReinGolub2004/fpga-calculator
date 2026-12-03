`timescale 1ns/1ps

module tb_top_calc;

    // =============================
    // DUT signals
    // =============================
    logic        clk;
    logic        btnC;      // reset
    logic        btnU;      // next
    logic        btnD;      // load
    logic [15:0] sw;

    logic [6:0]  seg;
    logic [3:0]  an;
    logic [15:0] led;

    // =============================
    // Instantiate DUT
    // =============================
    top_calc DUT (
        .clk(clk),
        .btnC(btnC),
        .btnU(btnU),
        .btnD(btnD),
        .sw(sw),
        .seg(seg),
        .an(an),
        .led(led)
    );

    // =============================
    // Clock: 100 MHz
    // =============================
    initial clk = 0;
    always #5 clk = ~clk;

    // =============================
    // Button press helpers
    // =============================
    task press_next;
        begin
            btnU = 1;
            #20;
            btnU = 0;
            #50;
        end
    endtask

    task press_load;
        begin
            btnD = 1;
            #20;
            btnD = 0;
            #50;
        end
    endtask

    task reset_system;
        begin
            btnC = 1;
            #50;
            btnC = 0;
            #100;
        end
    endtask

    // =============================
    // Test sequence
    // =============================
    initial begin
        $display("=================================");
        $display(" FINAL CALCULATOR SYSTEM TEST");
        $display("=================================");

        // defaults
        btnC = 0;
        btnU = 0;
        btnD = 0;
        sw   = 0;

        // =================================================
        // TEST 1: 12 * 3 = 36
        // =================================================
        reset_system();

        press_next;          // IDLE -> ENTRY_A
        sw = 12;
        press_load;

        press_next;          // ENTRY_A -> ENTRY_B
        sw = 3;
        press_load;

        press_next;          // ENTRY_B -> SELECT_OP
        sw[15:14] = 2'b10;   // MUL
        press_load;

        #200;

        $display("Test 1 complete: Expected result = 36");

        // =================================================
        // TEST 2: 32 / 4 = 8
        // =================================================
        reset_system();

        press_next;
        sw = 32;
        press_load;

        press_next;
        sw = 4;
        press_load;

        press_next;
        sw[15:14] = 2'b11;   // DIV
        press_load;

        #200;

        $display("Test 2 complete: Expected result = 8");

        // =================================================
        // TEST 3: 67 + 2 = 69
        // =================================================
        reset_system();

        press_next;
        sw = 67;
        press_load;

        press_next;
        sw = 2;
        press_load;

        press_next;
        sw[15:14] = 2'b00;   // ADD
        press_load;

        #200;

        $display("Test 3 complete: Expected result = 69");

        // =================================================
        // END
        // =================================================
        $display("=================================");
        $display(" FINAL TESTBENCH COMPLETE");
        $display("=================================");
        $finish;
    end

endmodule
