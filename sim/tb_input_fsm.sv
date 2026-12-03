`timescale 1ns/1ps

module tb_input_fsm;

    // -------------------------
    // DUT signals
    // -------------------------
    logic clk;
    logic rst;

    logic btn_next;
    logic btn_load;

    logic load_a;
    logic load_b;
    logic load_op;
    logic start_exec;

    // -------------------------
    // Instantiate FSM
    // -------------------------
    input_fsm DUT (
        .clk(clk),
        .rst(rst),
        .btn_next(btn_next),
        .btn_load(btn_load),
        .load_a(load_a),
        .load_b(load_b),
        .load_op(load_op),
        .start_exec(start_exec)
    );

    // -------------------------
    // Clock: 100 MHz
    // -------------------------
    initial clk = 0;
    always #5 clk = ~clk;

    // -------------------------
    // Helper tasks
    // -------------------------
    task press_next;
        begin
            btn_next = 1;
            #10;
            btn_next = 0;
            #20;
        end
    endtask

    task press_load;
        begin
            btn_load = 1;
            #10;
            btn_load = 0;
            #20;
        end
    endtask

    // -------------------------
    // Test sequence
    // -------------------------
    initial begin
        $display("=== FSM ONLY TEST START ===");

        // init
        rst = 1;
        btn_next = 0;
        btn_load = 0;

        #20;
        rst = 0;

        // IDLE -> ENTRY_A
        press_next();

        // ENTRY_A: load A
        press_load();

        // ENTRY_A -> ENTRY_B
        press_next();

        // ENTRY_B: load B
        press_load();

        // ENTRY_B -> SELECT_OP
        press_next();

        // SELECT_OP: load opcode
        press_load();

        // EXECUTE happens automatically for 1 cycle
        #40;

        $display("=== FSM ONLY TEST COMPLETE ===");
        $finish;
    end

endmodule
