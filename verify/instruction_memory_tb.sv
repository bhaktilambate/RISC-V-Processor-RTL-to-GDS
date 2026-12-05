
`timescale 1ns/1ps

module instruction_memory_tb;

    logic [31:0] address;
    logic [31:0] instruction;

    integer pass_count = 0;
    integer total_count = 0;

    instruction_memory #(.DEPTH(16)) dut (
        .address(address),
        .instruction(instruction)
    );

    task automatic check_result(
        input logic [31:0] addr,
        input logic [31:0] expected,
        input string test_name
    );
    begin
        address = addr;
        #10;
        total_count++;

        if (instruction === expected) begin
            pass_count++;
            $display("PASS: %s | Instruction = %h",
                     test_name, instruction);
        end else begin
            $display("FAIL: %s | Expected = %h | Actual = %h",
                     test_name, expected, instruction);
        end
    end
    endtask

    initial begin
        $dumpfile("instruction_memory.vcd");
        $dumpvars(0, instruction_memory_tb);

        // Test 1: Default NOP at address 0
        check_result(32'h00000000, 32'h00000013,
                     "Fetch instruction at address 0");

        // Test 2: Default NOP at address 4
        check_result(32'h00000004, 32'h00000013,
                     "Fetch instruction at address 4");

        // Test 3: Default NOP at address 8
        check_result(32'h00000008, 32'h00000013,
                     "Fetch instruction at address 8");

        // Test 4: Unaligned address
        check_result(32'h00000002, 32'h00000013,
                     "Unaligned address returns NOP");

        // Test 5: Address outside memory
        check_result(32'h00000100, 32'h00000013,
                     "Out-of-range address returns NOP");

        // Test 6: Last valid word address
        check_result(32'h0000003C, 32'h00000013,
                     "Last valid address");

        $display("--------------------------------");
        $display("INSTRUCTION MEMORY TEST SUMMARY");
        $display("PASSED: %0d / %0d", pass_count, total_count);
        $display("--------------------------------");

        if (pass_count == total_count)
            $display("INSTRUCTION MEMORY TEST PASSED!");
        else
            $fatal(1, "INSTRUCTION MEMORY TEST FAILED!");

        $finish;
    end

endmodule
