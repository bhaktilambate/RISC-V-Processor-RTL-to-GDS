
module instruction_memory #(
    parameter DEPTH = 256,
    parameter INIT_FILE = "src/program.hex"
)(
    input  logic [31:0] address,
    output logic [31:0] instruction
);

    localparam INDEX_WIDTH = (DEPTH <= 1) ? 1 : $clog2(DEPTH);

    logic [31:0] memory [0:DEPTH-1];

    integer i;

    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            memory[i] = 32'h00000013;

        if (INIT_FILE != "")
            $readmemh(INIT_FILE, memory);
    end

always @(*) begin
    if (address[1:0] == 2'b00 &&
            (address[31:2] < DEPTH))
            instruction = memory[address[INDEX_WIDTH+1:2]];
        else
            instruction = 32'h00000013;
    end

endmodule
