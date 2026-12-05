
`timescale 1ns/1ps

module control_unit_tb;

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    logic reg_write;
    logic mem_read;
    logic mem_write;
    logic mem_to_reg;
    logic alu_src;
    logic branch;
    logic jump;
    logic [3:0] alu_control;

    integer pass_count = 0;
    integer total_count = 0;

    localparam ADD  = 4'b0000;
    localparam SUB  = 4'b0001;
    localparam AND_ = 4'b0010;
    localparam OR_  = 4'b0011;
    localparam XOR_ = 4'b0100;
    localparam SLL  = 4'b0101;
    localparam SRL  = 4'b0110;
    localparam SRA  = 4'b0111;
    localparam SLT  = 4'b1000;
    localparam SLTU = 4'b1001;

    control_unit dut (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .alu_src(alu_src),
        .branch(branch),
        .jump(jump),
        .alu_control(alu_control)
    );

    task automatic check_result(
        input logic exp_reg_write,
        input logic exp_mem_read,
        input logic exp_mem_write,
        input logic exp_mem_to_reg,
        input logic exp_alu_src,
        input logic exp_branch,
        input logic exp_jump,
        input logic [3:0] exp_alu_control,
        input string test_name
    );
    begin
        #10;
        total_count++;

        if (
            reg_write   === exp_reg_write  &&
            mem_read    === exp_mem_read   &&
            mem_write   === exp_mem_write  &&
            mem_to_reg  === exp_mem_to_reg &&
            alu_src     === exp_alu_src    &&
            branch      === exp_branch     &&
            jump        === exp_jump       &&
            alu_control === exp_alu_control
        ) begin
            pass_count++;
            $display("PASS: %s", test_name);
        end
        else begin
            $display("FAIL: %s", test_name);
            $display("  Actual: RW=%b MR=%b MW=%b MTR=%b AS=%b BR=%b J=%b ALU=%b",
                reg_write, mem_read, mem_write, mem_to_reg,
                alu_src, branch, jump, alu_control);
            $display("  Expected: RW=%b MR=%b MW=%b MTR=%b AS=%b BR=%b J=%b ALU=%b",
                exp_reg_write, exp_mem_read, exp_mem_write,
                exp_mem_to_reg, exp_alu_src, exp_branch,
                exp_jump, exp_alu_control);
        end
    end
    endtask

    initial begin

        $dumpfile("control_unit.vcd");
        $dumpvars(0, control_unit_tb);

        // =====================================
        // R-TYPE INSTRUCTIONS
        // =====================================

        opcode = 7'b0110011; funct7 = 7'b0000000; funct3 = 3'b000;
        check_result(1,0,0,0,0,0,0,ADD,"R-type ADD");

        opcode = 7'b0110011; funct7 = 7'b0100000; funct3 = 3'b000;
        check_result(1,0,0,0,0,0,0,SUB,"R-type SUB");

        opcode = 7'b0110011; funct7 = 7'b0000000; funct3 = 3'b111;
        check_result(1,0,0,0,0,0,0,AND_,"R-type AND");

        opcode = 7'b0110011; funct7 = 7'b0000000; funct3 = 3'b110;
        check_result(1,0,0,0,0,0,0,OR_,"R-type OR");

        opcode = 7'b0110011; funct7 = 7'b0000000; funct3 = 3'b100;
        check_result(1,0,0,0,0,0,0,XOR_,"R-type XOR");

        opcode = 7'b0110011; funct7 = 7'b0000000; funct3 = 3'b001;
        check_result(1,0,0,0,0,0,0,SLL,"R-type SLL");

        opcode = 7'b0110011; funct7 = 7'b0000000; funct3 = 3'b101;
        check_result(1,0,0,0,0,0,0,SRL,"R-type SRL");

        opcode = 7'b0110011; funct7 = 7'b0100000; funct3 = 3'b101;
        check_result(1,0,0,0,0,0,0,SRA,"R-type SRA");

        opcode = 7'b0110011; funct7 = 7'b0000000; funct3 = 3'b010;
        check_result(1,0,0,0,0,0,0,SLT,"R-type SLT");

        opcode = 7'b0110011; funct7 = 7'b0000000; funct3 = 3'b011;
        check_result(1,0,0,0,0,0,0,SLTU,"R-type SLTU");

        // Invalid R-type encoding
        opcode = 7'b0110011; funct7 = 7'b0000001; funct3 = 3'b000;
        check_result(0,0,0,0,0,0,0,ADD,"Invalid R-type");

        // =====================================
        // I-TYPE INSTRUCTIONS
        // =====================================

        opcode = 7'b0010011; funct7 = 7'b0000000; funct3 = 3'b000;
        check_result(1,0,0,0,1,0,0,ADD,"I-type ADDI");

        opcode = 7'b0010011; funct7 = 7'b0000000; funct3 = 3'b111;
        check_result(1,0,0,0,1,0,0,AND_,"I-type ANDI");

        opcode = 7'b0010011; funct7 = 7'b0000000; funct3 = 3'b001;
        check_result(1,0,0,0,1,0,0,SLL,"I-type SLLI");

        opcode = 7'b0010011; funct7 = 7'b0000000; funct3 = 3'b101;
        check_result(1,0,0,0,1,0,0,SRL,"I-type SRLI");

        opcode = 7'b0010011; funct7 = 7'b0100000; funct3 = 3'b101;
        check_result(1,0,0,0,1,0,0,SRA,"I-type SRAI");

        // Invalid shift encoding
        opcode = 7'b0010011; funct7 = 7'b0100000; funct3 = 3'b001;
        check_result(0,0,0,0,1,0,0,ADD,"Invalid SLLI");

        // =====================================
        // LOAD AND STORE
        // =====================================

        opcode = 7'b0000011; funct7 = 0; funct3 = 3'b010;
        check_result(1,1,0,1,1,0,0,ADD,"LW");

        opcode = 7'b0100011; funct7 = 0; funct3 = 3'b010;
        check_result(0,0,1,0,1,0,0,ADD,"SW");

        // Unsupported load/store sizes
        opcode = 7'b0000011; funct7 = 0; funct3 = 3'b000;
        check_result(0,0,0,0,0,0,0,ADD,"Unsupported LB");

        opcode = 7'b0100011; funct7 = 0; funct3 = 3'b001;
        check_result(0,0,0,0,0,0,0,ADD,"Unsupported SH");

        // =====================================
        // CONDITIONAL BRANCHES
        // =====================================

        opcode = 7'b1100011; funct7 = 0; funct3 = 3'b000;
        check_result(0,0,0,0,0,1,0,SUB,"BEQ");

        opcode = 7'b1100011; funct7 = 0; funct3 = 3'b001;
        check_result(0,0,0,0,0,1,0,SUB,"BNE");

        opcode = 7'b1100011; funct7 = 0; funct3 = 3'b100;
        check_result(0,0,0,0,0,1,0,SUB,"BLT");

        opcode = 7'b1100011; funct7 = 0; funct3 = 3'b101;
        check_result(0,0,0,0,0,1,0,SUB,"BGE");

        opcode = 7'b1100011; funct7 = 0; funct3 = 3'b110;
        check_result(0,0,0,0,0,1,0,SUB,"BLTU");

        opcode = 7'b1100011; funct7 = 0; funct3 = 3'b111;
        check_result(0,0,0,0,0,1,0,SUB,"BGEU");

        // Invalid branch funct3
        opcode = 7'b1100011; funct7 = 0; funct3 = 3'b010;
        check_result(0,0,0,0,0,0,0,SUB,"Invalid branch");

        // =====================================
        // JUMPS
        // =====================================

        // JAL
        opcode = 7'b1101111; funct7 = 0; funct3 = 0;
        check_result(1,0,0,0,0,0,1,ADD,"JAL");

        // JALR
        opcode = 7'b1100111; funct7 = 0; funct3 = 3'b000;
        check_result(1,0,0,0,1,0,1,ADD,"JALR");

        // Invalid JALR
        opcode = 7'b1100111; funct7 = 0; funct3 = 3'b001;
        check_result(0,0,0,0,0,0,0,ADD,"Invalid JALR");

        // =====================================
        // U-TYPE INSTRUCTIONS
        // =====================================

        // LUI
        opcode = 7'b0110111; funct7 = 0; funct3 = 0;
        check_result(1,0,0,0,0,0,0,ADD,"LUI");

        // AUIPC
        opcode = 7'b0010111; funct7 = 0; funct3 = 0;
        check_result(1,0,0,0,0,0,0,ADD,"AUIPC");

        // =====================================
        // INVALID OPCODE
        // =====================================

        opcode = 7'b1111111; funct7 = 0; funct3 = 0;
        check_result(0,0,0,0,0,0,0,ADD,"Invalid opcode");

        // =====================================
        // TEST SUMMARY
        // =====================================

        $display("--------------------------------");
        $display("CONTROL UNIT TEST SUMMARY");
        $display("PASSED: %0d / %0d", pass_count, total_count);
        $display("--------------------------------");

        if (pass_count == total_count)
            $display("CONTROL UNIT TEST PASSED!");
        else
            $fatal(1, "CONTROL UNIT TEST FAILED!");

        $finish;

    end

endmodule
