
module control_unit (
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,

    output logic       reg_write,
    output logic       mem_read,
    output logic       mem_write,
    output logic       mem_to_reg,
    output logic       alu_src,
    output logic       branch,
    output logic       jump,
    output logic [3:0] alu_control
);

    localparam OP_RTYPE  = 7'b0110011;
    localparam OP_ITYPE  = 7'b0010011;
    localparam OP_LOAD   = 7'b0000011;
    localparam OP_STORE  = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;
    localparam OP_JAL    = 7'b1101111;
    localparam OP_JALR   = 7'b1100111;
    localparam OP_LUI    = 7'b0110111;
    localparam OP_AUIPC  = 7'b0010111;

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

    always @(*) begin

        // Safe defaults
        reg_write   = 0;
        mem_read    = 0;
        mem_write   = 0;
        mem_to_reg  = 0;
        alu_src     = 0;
        branch      = 0;
        jump        = 0;
        alu_control = ADD;

        case (opcode)

            // R-type instructions
            OP_RTYPE: begin
                case ({funct7, funct3})
                    {7'b0000000, 3'b000}: begin reg_write=1; alu_control=ADD;  end
                    {7'b0100000, 3'b000}: begin reg_write=1; alu_control=SUB;  end
                    {7'b0000000, 3'b111}: begin reg_write=1; alu_control=AND_; end
                    {7'b0000000, 3'b110}: begin reg_write=1; alu_control=OR_;  end
                    {7'b0000000, 3'b100}: begin reg_write=1; alu_control=XOR_; end
                    {7'b0000000, 3'b001}: begin reg_write=1; alu_control=SLL;  end
                    {7'b0000000, 3'b101}: begin reg_write=1; alu_control=SRL;  end
                    {7'b0100000, 3'b101}: begin reg_write=1; alu_control=SRA;  end
                    {7'b0000000, 3'b010}: begin reg_write=1; alu_control=SLT;  end
                    {7'b0000000, 3'b011}: begin reg_write=1; alu_control=SLTU; end
                    default: begin end
                endcase
            end

            // I-type arithmetic instructions
            OP_ITYPE: begin
                alu_src = 1;
                case (funct3)
                    3'b000: begin reg_write=1; alu_control=ADD;  end
                    3'b111: begin reg_write=1; alu_control=AND_; end
                    3'b110: begin reg_write=1; alu_control=OR_;  end
                    3'b100: begin reg_write=1; alu_control=XOR_; end
                    3'b010: begin reg_write=1; alu_control=SLT;  end
                    3'b011: begin reg_write=1; alu_control=SLTU; end
                    3'b001: begin
                        if (funct7 == 7'b0000000) begin
                            reg_write=1;
                            alu_control=SLL;
                        end
                    end
                    3'b101: begin
                        if (funct7 == 7'b0000000) begin
                            reg_write=1;
                            alu_control=SRL;
                        end
                        else if (funct7 == 7'b0100000) begin
                            reg_write=1;
                            alu_control=SRA;
                        end
                    end
                    default: begin end
                endcase
            end

            // Word load (LW only in current memory implementation)
            OP_LOAD: begin
                if (funct3 == 3'b010) begin
                    reg_write  = 1;
                    mem_read   = 1;
                    mem_to_reg = 1;
                    alu_src    = 1;
                    alu_control = ADD;
                end
            end

            // Word store (SW only in current memory implementation)
            OP_STORE: begin
                if (funct3 == 3'b010) begin
                    mem_write = 1;
                    alu_src = 1;
                    alu_control = ADD;
                end
            end

            // Conditional branches
            OP_BRANCH: begin
                case (funct3)
                    3'b000,  // BEQ
                    3'b001,  // BNE
                    3'b100,  // BLT
                    3'b101,  // BGE
                    3'b110,  // BLTU
                    3'b111: begin // BGEU
                        branch = 1;
                    end
                    default: begin end
                endcase
                alu_control = SUB;
            end

            // JAL
            OP_JAL: begin
                reg_write = 1;
                jump = 1;
            end

            // JALR
            OP_JALR: begin
                if (funct3 == 3'b000) begin
                    reg_write = 1;
                    jump = 1;
                    alu_src = 1;
                    alu_control = ADD;
                end
            end

            // LUI
            OP_LUI: begin
                reg_write = 1;
            end

            // AUIPC
            OP_AUIPC: begin
                reg_write = 1;
            end

            default: begin end

        endcase
    end

endmodule
