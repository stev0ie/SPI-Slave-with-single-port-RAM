module ram #(
    parameter MEM_DEPTH = 256,
    parameter ADDR_SIZE = 8) (
    input [9:0] din,
    input rx_valid,
    input clk, rst_n,
    output reg [7:0] dout,
    output reg tx_valid
    );
    reg [7:0] mem [MEM_DEPTH-1:0];
    reg [ADDR_SIZE-1:0] rd_addr;
    reg [ADDR_SIZE-1:0] wr_addr;

    always @(posedge clk) begin
        if(!rst_n) begin
            dout <= 0;
            tx_valid <= 0;
            rd_addr <= 0;
            wr_addr <= 0;
        end else begin
            case(din[9:8])
                2'b00: begin
                   if(rx_valid) wr_addr <= din[7:0]; 
                end
                2'b01: begin
                    if(rx_valid) mem[wr_addr] <= din[7:0];
                end
                2'b10: begin
                    if(rx_valid) rd_addr <= din[7:0];
                end
                2'b11: begin
                    if(rx_valid) begin
                        dout <= mem[rd_addr];
                        tx_valid <= 1;
                    end
                end
            endcase
        end
    end


endmodule