
module register_file_tb;

    logic clk;
    logic rst_n;

    logic [4:0] rs1_addr;
    logic [4:0] rs2_addr;

    logic [31:0] rs1_data;
    logic [31:0] rs2_data;

    logic reg_write;
    logic [4:0] rd_addr;
    logic [31:0] rd_data;

    integer pass_count = 0;

    // Instantiate Register File
    register_file dut (
        .clk(clk),
        .rst_n(rst_n),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .reg_write(reg_write),
        .rd_addr(rd_addr),
        .rd_data(rd_data)
    );

    // Clock generation: 10 ns period
    initial clk = 0;
    always #5 clk = ~clk;

    // Check read port 1
    task automatic check_rs1(
        input logic [4:0] addr,
        input logic [31:0] expected
    );
        begin
            rs1_addr = addr;
            #1;

            if (rs1_data !== expected)
                $fatal(1, "FAIL RS1: addr=%0d expected=%h got=%h",
                       addr, expected, rs1_data);
            else begin
                pass_count++;
                $display("PASS RS1: addr=%0d data=%h",
                         addr, rs1_data);
            end
        end
    endtask

    // Check read port 2
    task automatic check_rs2(
        input logic [4:0] addr,
        input logic [31:0] expected
    );
        begin
            rs2_addr = addr;
            #1;

            if (rs2_data !== expected)
                $fatal(1, "FAIL RS2: addr=%0d expected=%h got=%h",
                       addr, expected, rs2_data);
            else begin
                pass_count++;
                $display("PASS RS2: addr=%0d data=%h",
                         addr, rs2_data);
            end
        end
    endtask

    // Write register on falling clock edge
    task automatic write_reg(
        input logic [4:0] addr,
        input logic [31:0] data
    );
        begin
            @(negedge clk);
            reg_write = 1;
            rd_addr = addr;
            rd_data = data;

            @(posedge clk);
            #1;
            reg_write = 0;
        end
    endtask

    initial begin

        $dumpfile("register_file.vcd");
        $dumpvars(0, register_file_tb);

        $display("--------------------------------");
        $display("REGISTER FILE VERIFICATION");
        $display("--------------------------------");

        // Initialize inputs
        rst_n = 1;
        reg_write = 0;
        rs1_addr = 0;
        rs2_addr = 0;
        rd_addr = 0;
        rd_data = 0;

        // TEST 1: Reset
        #2;
        rst_n = 0;
        #2;

        check_rs1(1, 0);
        check_rs2(2, 0);

        // Release reset
        @(negedge clk);
        rst_n = 1;

        // TEST 2: Write register x1
        write_reg(1, 32'd100);
        check_rs1(1, 32'd100);

        // TEST 3: Write register x2
        write_reg(2, 32'd200);
        check_rs2(2, 32'd200);

        // TEST 4: Read both ports simultaneously
        rs1_addr = 1;
        rs2_addr = 2;
        #1;

        if (rs1_data !== 100 || rs2_data !== 200)
            $fatal(1, "FAIL: Simultaneous read");

        pass_count++;
        $display("PASS: Simultaneous read");

        // TEST 5: x0 must always remain zero
        write_reg(0, 32'd999);
        check_rs1(0, 32'd0);
        check_rs2(0, 32'd0);

        // TEST 6: Write another register
        write_reg(5, 32'h12345678);
        check_rs1(5, 32'h12345678);

        // TEST 7: Disabled write must not modify register
        @(negedge clk);
        reg_write = 0;
        rd_addr = 1;
        rd_data = 32'd999;

        @(posedge clk);
        #1;
        check_rs1(1, 32'd100);

        // TEST 8: Both ports read the same register
        rs1_addr = 5;
        rs2_addr = 5;
        #1;

        if (rs1_data !== 32'h12345678 ||
            rs2_data !== 32'h12345678)
            $fatal(1, "FAIL: Same register read");

        pass_count++;
        $display("PASS: Same register on both ports");

        $display("--------------------------------");
        $display("PASSED: %0d / 9 CHECKS", pass_count);
        $display("--------------------------------");

        $finish;

    end

endmodule
