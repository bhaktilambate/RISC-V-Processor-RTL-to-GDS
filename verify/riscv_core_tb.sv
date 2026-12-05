
`timescale 1ns/1ps

module riscv_core_tb;

    logic clk;
    logic rst_n;
    logic monitor_enable;

    logic [31:0] debug_pc;
    logic [31:0] debug_instruction;
    logic debug_reg_write;
    logic [4:0] debug_rd;
    logic [31:0] debug_wb_data;
    logic debug_mem_write;
    logic [31:0] debug_mem_addr;
    logic [31:0] debug_mem_wdata;

    logic [31:0] observed_regs [0:31];
    logic seen_regs [0:31];

    logic store_seen;
    logic [31:0] stored_address;
    logic [31:0] stored_data;

    integer i;
    integer pass_count;
    integer total_count;

    // Clock: 10 ns period
    initial clk = 0;
    always #5 clk = ~clk;

    // CPU instance
    riscv_core dut (
        .clk(clk),
        .rst_n(rst_n),
        .debug_pc(debug_pc),
        .debug_instruction(debug_instruction),
        .debug_reg_write(debug_reg_write),
        .debug_rd(debug_rd),
        .debug_wb_data(debug_wb_data),
        .debug_mem_write(debug_mem_write),
        .debug_mem_addr(debug_mem_addr),
        .debug_mem_wdata(debug_mem_wdata)
    );

    // Monitor register and memory writes
    always @(posedge clk) begin
        if (monitor_enable) begin

            if (debug_reg_write && debug_rd != 0) begin
                observed_regs[debug_rd] = debug_wb_data;
                seen_regs[debug_rd] = 1'b1;

                $display("REGISTER WRITE: x%0d = %h",
                         debug_rd, debug_wb_data);
            end

            if (debug_mem_write) begin
                store_seen = 1'b1;
                stored_address = debug_mem_addr;
                stored_data = debug_mem_wdata;

                $display("MEMORY WRITE: Address=%h Data=%h",
                         debug_mem_addr, debug_mem_wdata);
            end
        end
    end

    // Register checking task
    task automatic check_register(
        input integer reg_num,
        input logic [31:0] expected,
        input string test_name
    );
    begin
        total_count = total_count + 1;

        if (seen_regs[reg_num] &&
            observed_regs[reg_num] === expected) begin

            pass_count = pass_count + 1;
            $display("PASS: %s", test_name);

        end else begin

            $display("FAIL: %s | Expected=%h Actual=%h",
                     test_name, expected, observed_regs[reg_num]);

        end
    end
    endtask

    initial begin

        rst_n = 0;
        monitor_enable = 0;

        store_seen = 0;
        stored_address = 0;
        stored_data = 0;

        pass_count = 0;
        total_count = 0;

        for (i = 0; i < 32; i = i + 1) begin
            observed_regs[i] = 0;
            seen_regs[i] = 0;
        end

        $dumpfile("riscv_core.vcd");
        $dumpvars(0, riscv_core_tb);

        // Reset
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1;
        monitor_enable = 1;

        // Allow the complete program to execute
        repeat (45) @(posedge clk);
        #1;

        $display("");
        $display("==================================");
        $display("       RISCV CPU TEST SUMMARY");
        $display("==================================");

        // Original arithmetic and memory tests
        check_register(1, 32'd5, "ADDI x1 = 5");
        check_register(2, 32'd10, "ADDI x2 = 10");
        check_register(3, 32'd15, "ADD x3 = 15");
        check_register(4, 32'd15, "LW x4 = 15");

        total_count = total_count + 1;

        if (store_seen &&
            stored_address == 32'd0 &&
            stored_data == 32'd15) begin

            pass_count = pass_count + 1;
            $display("PASS: SW memory[0] = 15");

        end else begin
            $display("FAIL: SW memory store");
        end

        // Branch execution tests
        check_register(5, 32'd7, "BEQ taken");
        check_register(6, 32'd8, "BNE taken");
        check_register(7, 32'd9, "BLT taken");
        check_register(8, 32'd10, "BGE taken");
        check_register(9, 32'd11, "BLTU taken");
        check_register(10, 32'd12, "BGEU taken");

        // U-type tests
        check_register(11, 32'h12345000, "LUI");
        check_register(12, 32'h00001060, "AUIPC");

        // Jump tests
        check_register(13, 32'd104, "JAL return address");
        check_register(14, 32'd13, "JAL target executed");
        check_register(15, 32'd128, "JALR base address");
        check_register(16, 32'd120, "JALR return address");
        check_register(17, 32'd17, "JALR target executed");

        // Verify skipped instructions
        total_count = total_count + 1;

        if (!seen_regs[18]) begin
            pass_count = pass_count + 1;
            $display("PASS: Skipped instructions were not executed");
        end else begin
            $display("FAIL: Unexpected write to x18");
        end

        // Final summary
        $display("----------------------------------");
        $display("PASSED: %0d / %0d", pass_count, total_count);
        $display("----------------------------------");

        if (pass_count == total_count)
            $display("RISCV CPU TEST PASSED!");
        else
            $fatal(1, "RISCV CPU TEST FAILED!");

        $finish;

    end

endmodule
