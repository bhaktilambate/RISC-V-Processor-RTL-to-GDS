
`timescale 1ns/1ps

module program_counter_tb;

    logic clk;
    logic rst_n;
    logic [31:0] next_pc;
    logic [31:0] pc;

    integer pass_count;
    integer total_count;

    // DUT
    program_counter dut (
        .clk     (clk),
        .rst_n   (rst_n),
        .next_pc (next_pc),
        .pc      (pc)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test task
    task check_pc(
        input logic [31:0] expected,
        input string test_name
    );
        begin
            total_count = total_count + 1;

            if (pc === expected) begin
                $display("PASS: %s | PC = %h", test_name, pc);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %s | Expected = %h, Got = %h",
                         test_name, expected, pc);
            end
        end
    endtask

    initial begin

        // WAVEFORM GENERATION
        $dumpfile("program_counter.vcd");
        $dumpvars(0, program_counter_tb);

        pass_count = 0;
        total_count = 0;
        rst_n = 1;
        next_pc = 0;

        // Test 1: Asynchronous reset
        #2;
        rst_n = 0;
        #1;
        check_pc(32'h00000000, "Asynchronous reset");

        // Test 2: First PC update
        @(negedge clk);
        rst_n = 1;
        next_pc = 32'h00000004;
        @(posedge clk);
        #1;
        check_pc(32'h00000004, "First PC update");

        // Test 3: Second PC update
        @(negedge clk);
        next_pc = 32'h00000008;
        @(posedge clk);
        #1;
        check_pc(32'h00000008, "Second PC update");

        // Test 4: Jump to another address
        @(negedge clk);
        next_pc = 32'h00000040;
        @(posedge clk);
        #1;
        check_pc(32'h00000040, "PC jump update");

        // Test 5: Hold current PC
        @(negedge clk);
        next_pc = 32'h00000040;
        @(posedge clk);
        #1;
        check_pc(32'h00000040, "PC hold");

        // Test summary
        $display("--------------------------------");
        $display("PROGRAM COUNTER TEST SUMMARY");
        $display("PASSED: %0d / %0d", pass_count, total_count);
        $display("--------------------------------");

        if (pass_count == total_count)
            $display("PROGRAM COUNTER TEST PASSED!");
        else
            $display("PROGRAM COUNTER TEST FAILED!");

        $finish;
    end

endmodule
