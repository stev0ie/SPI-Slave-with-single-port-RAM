module wrapper #(
    parameter MEM_DEPTH = 256,
    parameter ADDR_SIZE = 8
) (
    input MOSI, clk, rst_n, SS_n,
    output MISO
);
    wire [9:0] rx_data;
    wire [7:0] tx_data;
    wire tx_valid, rx_valid;

    ram #(
        .MEM_DEPTH(MEM_DEPTH),
        .ADDR_SIZE(ADDR_SIZE)) RAM(
            .din(rx_data), .rx_valid(rx_valid),
            .clk(clk), .rst_n(rst_n),
            .dout(tx_data), .tx_valid(tx_valid)
        );

    SPI SPI_Slave(
        .MOSI(MOSI), .MISO(MISO),
        .SS_n(SS_n), .clk(clk),
        .rst_n(rst_n), .rx_data(rx_data),
        .rx_valid(rx_valid), .tx_data(tx_data),
        .tx_valid(tx_valid)
    );
endmodule