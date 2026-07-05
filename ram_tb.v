module ram_tb;
    reg [9:0] din;
    reg rx_valid, clk, rst_n;
    wire [7:0] dout;
    wire tx_valid;

    ram DUT (.din(din), .rx_valid(rx_valid), .clk(clk), .rst_n(rst_n), .dout(dout), .tx_valid(tx_valid));

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    

    task  drive(input [9:0] data); begin
        @(negedge clk) din = data; rx_valid = 1;
        @(negedge clk); rx_valid = 0;
    end
    endtask

    initial begin
        // Reset check
        din = 0; rx_valid = 0; rst_n = 0;
        repeat(2) @(negedge clk);
        rst_n = 1; @(negedge clk);

        // Test 1: Write 0xAB to addr 0x01, read it back
        drive({2'b00, 8'h01}); // set wr_addr
        drive({2'b01, 8'hAB}); // write data
        drive({2'b10, 8'h01}); // set rd_addr
        drive({2'b11, 8'h00}); // trigger read
        @(negedge clk);
        if (dout === 8'hAB && tx_valid === 1) $display("PASS T1: dout=0xAB");
        else $display("FAIL T1: dout=0x%02h, tx_valid=%b", dout, tx_valid);

        // Test 2: Write 0xFF to addr 0xFF, read it back
        drive({2'b00, 8'hFF}); // set wr_addr
        drive({2'b01, 8'hFF}); // write data
        drive({2'b10, 8'hFF}); // set rd_addr
        drive({2'b11, 8'h00}); // trigger read
        @(negedge clk);
        if (dout === 8'hFF && tx_valid === 1) $display("PASS T2: dout=0xFF");
        else $display("FAIL T2: dout=0x%02h, tx_valid=%b", dout, tx_valid);

        // Test 3: Overwrite addr 0x01 with 0x55, confirm new value
        drive({2'b00, 8'h01}); // set wr_addr
        drive({2'b01, 8'h55}); // overwrite
        drive({2'b10, 8'h01}); // set rd_addr
        drive({2'b11, 8'h00}); // trigger read
        @(negedge clk);
        if (dout === 8'h55 && tx_valid === 1) $display("PASS T3: dout=0x55 (overwrite)");
        else $display("FAIL T3: dout=0x%02h, tx_valid=%b", dout, tx_valid);

        $display("Done.");
        $stop;
    end

endmodule