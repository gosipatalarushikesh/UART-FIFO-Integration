
`timescale 1ns/1ps

module uart_rx (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       rx_enb,
    input  wire       rx,

    output reg  [7:0] data_out,
    output reg        data_valid,
    output reg        ready,
    output reg        frame_error
);

    // FSM states
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;

    // RX synchronizer
    reg rx_sync_1;
    reg rx_sync_2;

    // Sampling counters
    reg [3:0] sample_cnt;
    reg [2:0] bit_cnt;

    // Data shift register
    reg [7:0] shift_reg;

    // Two-flop synchronizer
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_sync_1 <= 1'b1;
            rx_sync_2 <= 1'b1;
        end
        else begin
            rx_sync_1 <= rx;
            rx_sync_2 <= rx_sync_1;
        end
    end

    // UART receiver FSM
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state       <= IDLE;
            sample_cnt  <= 4'd0;
            bit_cnt     <= 3'd0;
            shift_reg   <= 8'd0;
            data_out    <= 8'd0;
            data_valid  <= 1'b0;
            ready       <= 1'b1;
            frame_error <= 1'b0;
        end
        else begin

            // Default pulse outputs
            data_valid  <= 1'b0;
            frame_error <= 1'b0;

            if (rx_enb) begin

                case (state)

                    // Wait for start bit
                    IDLE: begin
                        ready      <= 1'b1;
                        sample_cnt <= 4'd0;
                        bit_cnt    <= 3'd0;

                        if (!rx_sync_2) begin
                            state      <= START;
                            sample_cnt <= 4'd0;
                            ready      <= 1'b0;
                        end
                    end

                    // Validate start bit at its center
                    START: begin
                        if (sample_cnt == 4'd7) begin
                            if (!rx_sync_2) begin
                                state      <= DATA;
                                sample_cnt <= 4'd0;
                                bit_cnt    <= 3'd0;
                            end
                            else begin
                                state      <= IDLE;
                                sample_cnt <= 4'd0;
                                ready      <= 1'b1;
                            end
                        end
                        else begin
                            sample_cnt <= sample_cnt + 1'b1;
                        end
                    end

                    // Receive 8 data bits
                    DATA: begin
                        if (sample_cnt == 4'd7) begin
                            shift_reg <= {rx_sync_2, shift_reg[7:1]};
                        end

                        if (sample_cnt == 4'd15) begin
                            sample_cnt <= 4'd0;

                            if (bit_cnt == 3'd7) begin
                                state <= STOP;
                            end
                            else begin
                                bit_cnt <= bit_cnt + 1'b1;
                            end
                        end
                        else begin
                            sample_cnt <= sample_cnt + 1'b1;
                        end
                    end

                    // Validate stop bit
                    STOP: begin
                        if (sample_cnt == 4'd7) begin
                            if (rx_sync_2) begin
                                data_out   <= shift_reg;
                                data_valid <= 1'b1;
                            end
                            else begin
                                frame_error <= 1'b1;
                            end
                        end

                        if (sample_cnt == 4'd15) begin
                            state       <= IDLE;
                            sample_cnt  <= 4'd0;
                            ready       <= 1'b1;
                        end
                        else begin
                            sample_cnt <= sample_cnt + 1'b1;
                        end
                    end

                    default: begin
                        state      <= IDLE;
                        sample_cnt <= 4'd0;
                        ready      <= 1'b1;
                    end

                endcase
            end
        end
    end

endmodule
