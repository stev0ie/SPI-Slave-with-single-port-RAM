module wrapper_tb;
    reg MOSI_tb, clk, rst_n, SS_n;
    wire MISO_tb;
    reg [7:0] captured;

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    wrapper dut (
        .clk(clk),
        .rst_n(rst_n),
        .SS_n(SS_n),
        .MISO(MISO_tb),
        .MOSI(MOSI_tb)
    ); 

        integer i;
    task send_frame(input [9:0] data); begin
        @(negedge clk);
        SS_n = 0;

        for(i = 9; i >= 0; i = i-1) begin
            @(negedge clk);
            MOSI_tb = data[i];
        end
        repeat(4) @(negedge clk); 
        SS_n = 1; MOSI_tb = 0; // go back to idle
    end
    endtask

    integer j;
    integer h;
    task send_frame_read(output [7:0] miso_byte); begin
    @(negedge clk);
    SS_n = 0;

    // Send 10 bits (first two bits 11, rest dont care)
        for(j = 9; j >= 0; j = j-1) begin
            @(negedge clk);
            MOSI_tb = (j >= 8) ? 1 : 0;
        end

        repeat(3) @(negedge clk);// one edge for rx valid, then two more to ensure RAM has time to respond and set MISO

        for(h = 7; h >= 0; h = h-1) begin
            @(negedge clk);
            miso_byte[h] = MISO_tb;
        end

        repeat(2) @(negedge clk);
        SS_n = 1; MOSI_tb = 0;
        end
    endtask

 
    //integer k;
    reg [7:0] miso_byte;
 
    initial begin
        @(negedge clk);
        MOSI_tb=0; SS_n=1; rst_n=0;
        @(negedge clk);
        rst_n=1;
 
        // OP1: Write address 0x42
        @(negedge clk);
        send_frame(10'b00_0100_0010);
        repeat(2) @(negedge clk);
        if(dut.RAM.wr_addr !== 8'h42) $display("FAILED OP1 Write Addr");
        else $display("PASS OP1");


        // OP2: Write data 0xBE to addr 0x42
        @(negedge clk);
        send_frame(10'b01_10111110);
        repeat(2) @(negedge clk);
        if(dut.RAM.mem[8'h42] !== 8'hBE) $display("FAILED OP2 Write Data");
        else $display("PASS OP2");
 
        // OP3: Read address 0x42
        @(negedge clk);
        send_frame(10'b10_0100_0010);
        repeat(2) @(negedge clk);
        if(dut.RAM.rd_addr !== 8'h42) $display("FAILED OP3 Read Addr");
        else $display("PASS OP3");
 
        // OP4: Read data
        send_frame_read(captured);
        repeat(2) @(negedge clk);
        if(captured == 8'hBE) $display("PASS OP4");
        else $display("FAILED OP4");

        $stop;
    end

endmodule