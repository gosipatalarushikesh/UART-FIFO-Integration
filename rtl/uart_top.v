
module uart_top (
    input  wire       clk,
    input  wire       rst_n,

    // Serial interface
    input  wire       rx,
    output wire       tx,

    // TX host interface
    input  wire [7:0] tx_data_in,
    input  wire       tx_wr_en,
    output wire      tx_full,
    output wire      tx_empty,

    // RX host interface
    output wire [7:0] rx_data_out,
    input  wire       rx_rd_en,
    output wire       rx_full,
    output wire       rx_empty,

    // Error status
    output reg        rx_overrun,
    output wire       rx_frame_error
);

    // Baud enable signals
    wire rx_enb;
    wire tx_enb;

    // TX FIFO signals
    wire [7:0] tx_fifo_out;
    wire tx_fifo_empty;
    wire tx_fifo_full;
    wire uart_tx_busy;

    reg tx_fifo_rd_en;
    reg tx_load_en;
    reg [1:0] tx_state;

    // RX signals
    wire [7:0] rx_fifo_in;
    wire rx_data_valid;
    wire rx_ready;
    wire rx_frame_error_internal;

    //==============================================================
    // TX controller states
    //==============================================================
    localparam TX_IDLE = 2'd0;
    localparam TX_READ = 2'd1;
    localparam TX_LOAD = 2'd2;
    localparam TX_WAIT = 2'd3;

    //==============================================================
    // 1. Baud Rate Generator
    //==============================================================
    baud_rate_generator baud_gen (
        .clk(clk),
        .rst_n(rst_n),
        .rx_enb(rx_enb),
        .tx_enb(tx_enb)
    );

    //==============================================================
    // 2. TX FIFO
    //==============================================================
    fifo tx_fifo_inst (
        .clk(clk),
        .rst_n(rst_n),
        .wr_data(tx_data_in),
        .wr_en(tx_wr_en),
        .full(tx_fifo_full),
        .rd_en(tx_fifo_rd_en),
        .rd_data(tx_fifo_out),
        .empty(tx_fifo_empty)
    );

    assign tx_full  = tx_fifo_full;
    assign tx_empty = tx_fifo_empty;

    //==============================================================
    // 3. TX FIFO Controller
    //==============================================================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tx_state     <= TX_IDLE;
            tx_fifo_rd_en <= 1'b0;
            tx_load_en    <= 1'b0;
        end
        else begin
            tx_fifo_rd_en <= 1'b0;
            tx_load_en    <= 1'b0;

            case (tx_state)

                TX_IDLE: begin
                    if (!tx_fifo_empty && !uart_tx_busy)
                        tx_state <= TX_READ;
                end

                TX_READ: begin
                    tx_fifo_rd_en <= 1'b1;
                    tx_state <= TX_LOAD;
                end

                TX_LOAD: begin
                    tx_load_en <= 1'b1;
                    tx_state <= TX_WAIT;
                end

                TX_WAIT: begin
                    if (!uart_tx_busy)
                        tx_state <= TX_IDLE;
                end

                default: begin
                    tx_state <= TX_IDLE;
                end

            endcase
        end
    end

    //==============================================================
    // 4. UART Transmitter
    //==============================================================
    uart_tx uart_tx_inst (
        .clk(clk),
        .rst_n(rst_n),
        .tx_enb(tx_enb),
        .data_in(tx_fifo_out),
        .enb(tx_load_en),
        .tx(tx),
        .busy(uart_tx_busy)
    );

    //==============================================================
    // 5. UART Receiver
    //==============================================================
    uart_rx uart_rx_inst (
        .clk(clk),
        .rst_n(rst_n),
        .rx_enb(rx_enb),
        .rx(rx),
        .data_out(rx_fifo_in),
        .data_valid(rx_data_valid),
        .ready(rx_ready),
        .frame_error(rx_frame_error_internal)
    );

    assign rx_frame_error = rx_frame_error_internal;

    //==============================================================
    // 6. RX FIFO
    //==============================================================
    fifo rx_fifo_inst (
        .clk(clk),
        .rst_n(rst_n),
        .wr_data(rx_fifo_in),
        .wr_en(rx_data_valid && !rx_full),
        .full(rx_full),
        .rd_en(rx_rd_en),
        .rd_data(rx_data_out),
        .empty(rx_empty)
    );

    //==============================================================
    // 7. RX Overflow Detection
    //==============================================================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            rx_overrun <= 1'b0;
        else if (rx_data_valid && rx_full)
            rx_overrun <= 1'b1;
    end

endmodule
