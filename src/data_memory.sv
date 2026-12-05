
module data_memory #(
    parameter DEPTH = 256
)(
    input  logic        clk,
    input  logic        mem_read,
    input  logic        mem_write,
    input  logic [31:0] address,
    input  logic [31:0] write_data,
    output logic [31:0] read_data
);

    localparam ADDR_WIDTH = $clog2(DEPTH);

    logic [31:0] memory [0:DEPTH-1];
    logic [ADDR_WIDTH-1:0] word_index;

    integer i;

    // Convert byte address into word index
    assign word_index = address[ADDR_WIDTH+1:2];

    // Initialize memory
    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            memory[i] = 32'b0;
    end

    // Synchronous write
    always @(posedge clk) begin
        if (mem_write &&
            address[1:0] == 2'b00 &&
            (address >> 2) < DEPTH) begin

            memory[word_index] <= write_data;
        end
    end

    // Asynchronous read
    always @(*) begin
        if (mem_read &&
            address[1:0] == 2'b00 &&
            (address >> 2) < DEPTH) begin

            read_data = memory[word_index];
        end
        else begin
            read_data = 32'b0;
        end
    end

endmodule
