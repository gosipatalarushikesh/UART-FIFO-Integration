//==================================================================
// uart_tx.v
// UART Transmitter Module (corrected)
// -----------------------------------------------------------------
// Frame format 8N1:
//   IDLE  : Logic HIGH
//   START : Logic LOW  (exactly 1 bit time)
//   DATA  : 8 bits, LSB first (1 bit time each)
//   STOP  : Logic HIGH (exactly 1 bit time)
//
// Timing:
//   - Every bit boundary is aligned to a tx_enb pulse
//   - tx_enb must be a single-clock baud-rate enable pulse
//   - busy stays high until the stop bit has lasted a full bit time
//
// State flow:
//   IDLE -> START -> DATA -> STOP -> DONE -> IDLE
//
// Latency note:
//   After enb, the start bit begins on the next tx_enb tick
//   (0 to 1 bit time later). This keeps every bit exactly 1 bit wide.
//==================================================================

module uart_tx (
    input  wire       clk,        // System clock
    input  wire       rst_n,      // Active-low asynchronous reset

    input  wire       tx_enb,     // Baud-rate enable pulse (1 clk wide)
    input  wire [7:0] data_in,    // Parallel input data
    input  wire       enb,        // Transmission start request

    output reg        tx,         // UART serial transmit output
    output reg        busy        // Transmitter busy flag
);

    //==============================================================
    // Internal Registers
    //==============================================================
    reg [2:0] state;              // FSM current state
    reg [7:0] shift_reg;          // Shift register for serialization
    reg [3:0] bit_cnt;            // Counts transmitted data bits

    //==============================================================
    // FSM State Encoding
    //==============================================================
    localparam [2:0] IDLE  = 3'd0,
                     START = 3'd1,
                     DATA  = 3'd2,
                     STOP  = 3'd3,
                     DONE  = 3'd4;

    //==============================================================
    // UART Transmitter FSM
    //==============================================================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state     <= IDLE;
            tx        <= 1'b1;    // UART idle line is HIGH
            busy      <= 1'b0;
            shift_reg <= 8'b0;
            bit_cnt   <= 4'b0;
        end
        else begin
            case (state)

                //--------------------------------------------------
                // IDLE: line high, wait for a request
                //--------------------------------------------------
                IDLE: begin
                    tx   <= 1'b1;
                    busy <= 1'b0;

                    if (enb) begin
                        shift_reg <= data_in;   // latch data
                        busy      <= 1'b1;
                        state     <= START;
                    end
                end

                //--------------------------------------------------
                // START: on the baud tick, begin the start bit (LOW).
                // The start bit lasts until the next tick (DATA state).
                //--------------------------------------------------
                START: begin
                    if (tx_enb) begin
                        tx      <= 1'b0;
                        bit_cnt <= 4'd0;
                        state   <= DATA;
                    end
                end

                //--------------------------------------------------
                // DATA: one bit per tick, LSB first
                //--------------------------------------------------
                DATA: begin
                    if (tx_enb) begin
                        tx        <= shift_reg[0];
                        shift_reg <= {1'b0, shift_reg[7:1]};
                        bit_cnt   <= bit_cnt + 1'b1;

                        if (bit_cnt == 4'd7)
                            state <= STOP;
                    end
                end

                //--------------------------------------------------
                // STOP: this tick ends bit 7 and starts the stop bit
                //--------------------------------------------------
                STOP: begin
                    if (tx_enb) begin
                        tx    <= 1'b1;
                        state <= DONE;
                    end
                end

                //--------------------------------------------------
                // DONE: stop bit has lasted one full bit time
                //--------------------------------------------------
                DONE: begin
                    if (tx_enb) begin
                        busy  <= 1'b0;
                        state <= IDLE;
                    end
                end

                //--------------------------------------------------
                // Safety fallback for invalid states
                //--------------------------------------------------
                default: begin
                    state <= IDLE;
                    tx    <= 1'b1;
                    busy  <= 1'b0;
                end

            endcase
        end
    end

endmodule
