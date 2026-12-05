
module alu_tb;

    logic [31:0] a, b;
    logic [3:0] alu_control;
    logic [31:0] result;
    logic zero;

    integer pass_count = 0;

    // Instantiate the ALU
    alu dut (
        .a(a),
        .b(b),
        .alu_control(alu_control),
        .result(result),
        .zero(zero)
    );

    // Task to check ALU operations
    task automatic check_alu(
        input logic [31:0] x,
        input logic [31:0] y,
        input logic [3:0] op,
        input logic [31:0] expected
    );
        begin
            a = x;
            b = y;
            alu_control = op;

            #1;

            if (result !== expected ||
                zero !== (expected == 32'b0)) begin

                $display("FAIL: op=%b A=%h B=%h Expected=%h Got=%h",
                         op, x, y, expected, result);
                $fatal(1, "ALU test failed");

            end
            else begin
                pass_count = pass_count + 1;
                $display("PASS: op=%b Result=%h Zero=%b",
                         op, result, zero);
            end
        end
    endtask

    initial begin

        $display("--------------------------------");
        $display("   RISC-V ALU VERIFICATION");
        $display("--------------------------------");

        // ADD
        check_alu(10, 5, 4'b0000, 15);

        // SUB
        check_alu(10, 5, 4'b0001, 5);

        // AND
        check_alu(10, 5, 4'b0010, 0);

        // OR
        check_alu(10, 5, 4'b0011, 15);

        // XOR
        check_alu(10, 5, 4'b0100, 15);

        // Shift Left Logical
        check_alu(2, 2, 4'b0101, 8);

        // Shift Right Logical
        check_alu(8, 2, 4'b0110, 2);

        // Shift Right Arithmetic
        check_alu(32'h80000000, 1, 4'b0111,
                  32'hC0000000);

        // Set Less Than (signed)
        check_alu(32'hFFFFFFFF, 1, 4'b1000, 1);

        // Set Less Than (unsigned)
        check_alu(32'hFFFFFFFF, 1, 4'b1001, 0);

        // Zero flag
        check_alu(10, 10, 4'b0001, 0);

        $display("--------------------------------");
        $display("PASSED: %0d / 11 TESTS", pass_count);
        $display("--------------------------------");

        $finish;

    end

endmodule
