
module alu (
    input  logic [31:0] a,
    input  logic [31:0] b,
    input  logic [3:0]  alu_control,

    output logic [31:0] result,
    output logic        zero
);

    // ALU operation codes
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

    // Combinational ALU logic
always @(*) begin
        result = 32'b0;

        case (alu_control)

            ADD:  result = a + b;
            SUB:  result = a - b;

            AND_: result = a & b;
            OR_:  result = a | b;
            XOR_: result = a ^ b;

            SLL:  result = a << b[4:0];
            SRL:  result = a >> b[4:0];
            SRA:  result = $signed(a) >>> b[4:0];

            SLT:  result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            SLTU: result = (a < b) ? 32'd1 : 32'd0;

            default: result = 32'b0;

        endcase

    end

    // Zero flag
    assign zero = (result == 32'b0);

endmodule
