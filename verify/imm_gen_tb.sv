
`timescale 1ns/1ps

module imm_gen_tb;

    logic [31:0] instruction;
    logic [31:0] immediate;

    integer pass_count = 0;
    integer total_count = 0;

    imm_gen dut (
        .instruction(instruction),
        .immediate(immediate)
    );

    task automatic check_result(
        input logic [31:0] instr,
        input logic [31:0] expected,
        input string test_name
    );
    begin
        instruction = instr;
        #10;
        total_count++;

        if (immediate === expected) begin
            pass_count++;
            $display("PASS: %s | Immediate = %h", test_name, immediate);
        end else begin
            $display("FAIL: %s", test_name);
            $display("Expected: %h | Actual: %h", expected, immediate);
        end
    end
    endtask

    initial begin
        $dumpfile("imm_gen.vcd");
        $dumpvars(0, imm_gen_tb);

        // I-type: positive immediate (+5)
        check_result(
            32'h00500093,
            32'h00000005,
            "I-type positive"
        );

        // I-type: negative immediate (-1)
        check_result(
            32'hFFF00093,
            32'hFFFFFFFF,
            "I-type negative"
        );

        // S-type: positive immediate (+5)
        check_result(
            32'h005002A3,
            32'h00000005,
            "S-type positive"
        );

        // S-type: negative immediate (-1)
        check_result(
            32'hFE000FA3,
            32'hFFFFFFFF,
            "S-type negative"
        );

        // B-type: positive offset (+8)
        check_result(
            32'h00000463,
            32'h00000008,
            "B-type positive"
        );

        // B-type: negative offset (-4)
        check_result(
            32'hFE000EE3,
            32'hFFFFFFFC,
            "B-type negative"
        );

        // U-type: LUI
        check_result(
            32'h12345037,
            32'h12345000,
            "U-type LUI"
        );

        // U-type: AUIPC
        check_result(
            32'hABCDE097,
            32'hABCDE000,
            "U-type AUIPC"
        );

        // J-type: positive offset (+8)
        check_result(
            32'h008000EF,
            32'h00000008,
            "J-type positive"
        );

        // J-type: negative offset (-4)
        check_result(
            32'hFFDFF0EF,
            32'hFFFFFFFC,
            "J-type negative"
        );

        // Unsupported opcode
        check_result(
            32'hFFFFFFFF,
            32'h00000000,
            "Invalid opcode"
        );

        $display("--------------------------------");
        $display("IMMEDIATE GENERATOR TEST SUMMARY");
        $display("PASSED: %0d / %0d", pass_count, total_count);
        $display("--------------------------------");

        if (pass_count == total_count)
            $display("IMM_GEN TEST PASSED!");
        else
            $fatal(1, "IMM_GEN TEST FAILED!");

        $finish;
    end

endmodule
