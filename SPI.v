module SPI(
    input clk, rst_n, tx_valid, MOSI, SS_n,
    input [7:0] tx_data,
    output reg MISO, rx_valid,
    output reg [9:0] rx_data
);
parameter IDLE = 3'b000;
parameter CHK_CMD = 3'b001;
parameter WRITE = 3'b011;
parameter READ_DATA = 3'b010;
parameter READ_ADD = 3'b110;



reg rd_addr_exists;
reg [9:0] rx_data_bus;
reg [3:0] counter_StP; // for serial to parallel operations
reg [3:0] counter_PtS; //for parallel to serial operations
reg [2:0] cs, ns;

////////// STATE MEMORY     ////////////
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) cs <= IDLE;
    else cs <= ns;
end


////////// NEXT STATE LOGIC ////////////

always @(*) begin
    case(cs)
        IDLE: begin
            if(!SS_n) ns = CHK_CMD;
            else ns = IDLE;
        end
        CHK_CMD: begin
            if(SS_n) ns = IDLE;
            else if(!(MOSI)) ns = WRITE;
            else if((MOSI) && !(rd_addr_exists)) ns = READ_ADD;
            else ns = READ_DATA;
        end
        READ_ADD: begin
            if(SS_n) ns = IDLE;
            else ns = READ_ADD;
        end
        READ_DATA: begin
            if(SS_n) ns = IDLE;
            else ns = READ_DATA;
        end
        WRITE: begin
            if(SS_n) ns = IDLE;
            else ns = WRITE;
        end
        default: ns = IDLE;
    endcase
end

/////////// OUTPUT LOGIC //////////
always @(posedge clk) begin
    if(!rst_n) begin
        counter_StP <= 0;
        MISO <= 0;
        rx_data <= 'b0;
        rx_valid <= 0;
        rd_addr_exists <= 0;
    end
    else begin
        case(cs)
            IDLE: begin
                counter_StP <= 0;
                counter_PtS <= 0;
                MISO <= 0;
                rx_data <= 'b0;
                rx_valid <= 0;
                rx_data_bus <= 0;
            end
            CHK_CMD: begin
                rx_data_bus[9] <= MOSI;
                counter_StP <= 1;
            end
            WRITE: begin
                if(counter_StP<10) begin
                    rx_data_bus[9-counter_StP] <= MOSI;
                    counter_StP <= counter_StP + 1;
                end else begin
                    rx_valid <= 1; // once all bits are received, valid is HIGH
                    rx_data <= rx_data_bus;
                end
            end
            READ_ADD: begin
                if(counter_StP<10) begin
                    rx_data_bus[9-counter_StP] <= MOSI;
                    counter_StP <= counter_StP + 1;
                end else if(counter_StP == 10)begin
                    rx_valid <= 1; // once all bits are received, valid is HIGH
                    rx_data <= rx_data_bus;
                    rd_addr_exists <= 1;
                end 
            end
            READ_DATA: begin
                if(counter_StP<10) begin
                    rx_data_bus[9-counter_StP] <= MOSI;
                    counter_StP <= counter_StP + 1;
                end else begin //if(counter_StP == 10)
                    rd_addr_exists <= 0;
                    rx_valid <= 1;
                    rx_data <= rx_data_bus;
                    if(counter_PtS < 8 && tx_valid) begin
                        MISO <= tx_data[(7-counter_PtS)];
                        counter_PtS <= counter_PtS + 1;
                    end
                    
                end 
            end
        endcase
    end
    
end

endmodule