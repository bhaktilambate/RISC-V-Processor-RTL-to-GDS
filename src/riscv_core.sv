
module riscv_core (
    input logic clk,
    input logic rst_n,

    output logic [31:0] debug_pc,
    output logic [31:0] debug_instruction,
    output logic debug_reg_write,
    output logic [4:0] debug_rd,
    output logic [31:0] debug_wb_data,
    output logic debug_mem_write,
    output logic [31:0] debug_mem_addr,
    output logic [31:0] debug_mem_wdata
);

    logic [31:0] pc, next_pc, pc_plus4;
    logic [31:0] instruction;
    logic [31:0] rs1_data, rs2_data, immediate;
    logic [31:0] alu_input_b, alu_result;
    logic [31:0] memory_read_data, writeback_data;

    logic reg_write, mem_read, mem_write;
    logic mem_to_reg, alu_src, branch, jump;
    logic [3:0] alu_control;
    logic branch_taken;
    logic alu_zero_unused;

    assign pc_plus4 = pc + 32'd4;

    program_counter pc_unit (
        .clk(clk),
        .rst_n(rst_n),
        .next_pc(next_pc),
        .pc(pc)
    );

    instruction_memory #(
        .INIT_FILE("src/program.hex")
    ) instruction_mem (
        .address(pc),
        .instruction(instruction)
    );

    control_unit control (
        .opcode(instruction[6:0]),
        .funct3(instruction[14:12]),
        .funct7(instruction[31:25]),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .alu_src(alu_src),
        .branch(branch),
        .jump(jump),
        .alu_control(alu_control)
    );

    register_file rf (
        .clk(clk),
        .rst_n(rst_n),
        .rs1_addr(instruction[19:15]),
        .rs2_addr(instruction[24:20]),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .reg_write(reg_write),
        .rd_addr(instruction[11:7]),
        .rd_data(writeback_data)
    );

    imm_gen immediate_unit (
        .instruction(instruction),
        .immediate(immediate)
    );

    assign alu_input_b = alu_src ? immediate : rs2_data;

    alu alu_unit (
        .a(rs1_data),
        .b(alu_input_b),
        .alu_control(alu_control),
        .result(alu_result),
        .zero(alu_zero_unused)
    );

    // Branch Condition Evaluation
    always @(*) begin
        branch_taken = 0;

        if (branch) begin
            case (instruction[14:12])
                3'b000: branch_taken = (rs1_data == rs2_data);
                3'b001: branch_taken = (rs1_data != rs2_data);
                3'b100: branch_taken = ($signed(rs1_data) < $signed(rs2_data));
                3'b101: branch_taken = ($signed(rs1_data) >= $signed(rs2_data));
                3'b110: branch_taken = (rs1_data < rs2_data);
                3'b111: branch_taken = (rs1_data >= rs2_data);
                default: branch_taken = 0;
            endcase
        end
    end

    // Next PC Selection
    always @(*) begin
        next_pc = pc_plus4;

        if (jump) begin
            if (instruction[6:0] == 7'b1100111)
                next_pc = (rs1_data + immediate) & 32'hFFFFFFFE;
            else
                next_pc = pc + immediate;
        end
        else if (branch && branch_taken) begin
            next_pc = pc + immediate;
        end
    end

    data_memory data_mem (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(alu_result),
        .write_data(rs2_data),
        .read_data(memory_read_data)
    );

    // Writeback Selection
    always @(*) begin
        if (mem_to_reg)
            writeback_data = memory_read_data;
        else begin
            case (instruction[6:0])
                7'b1101111, 7'b1100111:
                    writeback_data = pc_plus4;

                7'b0110111:
                    writeback_data = immediate;

                7'b0010111:
                    writeback_data = pc + immediate;

                default:
                    writeback_data = alu_result;
            endcase
        end
    end

    // Debug Outputs
    assign debug_pc = pc;
    assign debug_instruction = instruction;
    assign debug_reg_write = reg_write;
    assign debug_rd = instruction[11:7];
    assign debug_wb_data = writeback_data;
    assign debug_mem_write = mem_write;
    assign debug_mem_addr = alu_result;
    assign debug_mem_wdata = rs2_data;

endmodule
