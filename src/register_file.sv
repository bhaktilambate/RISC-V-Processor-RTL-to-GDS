
module register_file (
    input  logic        clk,
    input  logic        rst_n,

    // Read ports
    input  logic [4:0]  rs1_addr,
    input  logic [4:0]  rs2_addr,

    output logic [31:0] rs1_data,
    output logic [31:0] rs2_data,

    // Write port
    input  logic        reg_write,
    input  logic [4:0]  rd_addr,
    input  logic [31:0] rd_data
);

    // 32 registers, each 32 bits wide
    logic [31:0] registers [0:31];

    integer i;

    // Sequential write and asynchronous reset
    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            for (i = 0; i < 32; i = i + 1)
                registers[i] <= 32'b0;

        end

        else if (reg_write && rd_addr != 5'd0) begin

            registers[rd_addr] <= rd_data;

        end

    end

    // Asynchronous read ports
    always_comb begin

        rs1_data = (rs1_addr == 5'd0)
                   ? 32'b0 : registers[rs1_addr];

        rs2_data = (rs2_addr == 5'd0)
                   ? 32'b0 : registers[rs2_addr];

    end

endmodule
