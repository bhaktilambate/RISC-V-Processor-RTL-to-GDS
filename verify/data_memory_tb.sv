
`timescale 1ns/1ps

module data_memory_tb;

    logic clk;
    logic mem_read;
    logic mem_write;
    logic [31:0] address;
    logic [31:0] write_data;
    logic [31:0] read_data;

    integer pass_count = 0;
    integer total_count = 0;

    data_memory #(.DEPTH(16)) dut (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task automatic check_result(
        input logic [31:0] expected,
        input string test_name
    );
    begin
        #1;
        total_count++;

        if (read_data === expected) begin
            pass_count++;
            $display("PASS: %s | Data = %h",
                     test_name, read_data);
        end else begin
            $display("FAIL: %s | Expected = %h | Actual = %h",
                     test_name, expected, read_data);
        end
    end
    endtask

    task automatic write_word(
        input logic [31:0] addr,
        input logic [31:0] data
    );
    begin
        @(negedge clk);
        address = addr;
        write_data = data;
        mem_write = 1;
        @(posedge clk);
        #1;
        mem_write = 0;
    end
    endtask

    initial begin
        $dumpfile("data_memory.vcd");
        $dumpvars(0, data_memory_tb);

        mem_read = 0;
        mem_write = 0;
        address = 0;
        write_data = 0;

        // Test 1: Initially empty memory
        address = 0;
        mem_read = 1;
        #1;
        check_result(32'h00000000, "Initial memory value");

        // Test 2: Write and read first word
        write_word(32'h00000000, 32'h12345678);
        mem_read = 1;
        address = 0;
        check_result(32'h12345678, "Write and read address 0");

        // Test 3: Write and read second word
        write_word(32'h00000004, 32'hAABBCCDD);
        mem_read = 1;
        address = 4;
        check_result(32'hAABBCCDD, "Write and read address 4");

        // Test 4: Write and read third word
        write_word(32'h00000008, 32'hDEADBEEF);
        mem_read = 1;
        address = 8;
        check_result(32'hDEADBEEF, "Write and read address 8");

        // Test 5: Read disabled
        mem_read = 0;
        address = 0;
        check_result(32'h00000000, "Read disabled");

        // Test 6: Write disabled - old value must remain
        @(negedge clk);
        mem_write = 0;
        address = 0;
        write_data = 32'hFFFFFFFF;
        @(posedge clk);
        #1;
        mem_read = 1;
        check_result(32'h12345678, "Write disabled");

        // Test 7: Unaligned address
        address = 2;
        check_result(32'h00000000, "Unaligned address");

        // Test 8: Out-of-range address
        address = 32'h00000040;
        check_result(32'h00000000, "Out-of-range address");

        $display("--------------------------------");
        $display("DATA MEMORY TEST SUMMARY");
        $display("PASSED: %0d / %0d", pass_count, total_count);
        $display("--------------------------------");

        if (pass_count == total_count)
            $display("DATA MEMORY TEST PASSED!");
        else
            $fatal(1, "DATA MEMORY TEST FAILED!");

        $finish;
    end

endmodule
