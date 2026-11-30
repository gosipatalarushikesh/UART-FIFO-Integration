
//==================================================================
// fifo_buffer.v
// Reusable Synchronous FIFO Buffer
// -----------------------------------------------------------------
// Description:
//   This module implements a synchronous FIFO (First-In First-Out)
//   memory buffer for UART TX/RX data buffering.
//
// Features:
//   - Synchronous read and write operations
//   - Circular buffer implementation
//   - Independent read/write interfaces
//   - Full and empty status flags
//   - Parameterized memory depth and pointer width
//   - 8-bit data width
//   - Supports all 16 memory locations
//   - Extra pointer bit for full/empty detection
//
// Applications:
//   - UART transmit buffering
//   - UART receive buffering
//   - Streaming data pipelines
//   - Producer-consumer buffering
//
// FIFO Characteristics:
// -----------------------------------------------------------------
//   FIFO Type     : Synchronous FIFO
//   Data Width    : 8 bits
//   FIFO Depth    : 16 entries
//   Address Width : 4 bits
//   Pointer Width : 5 bits (1 extra wrap-around bit)
//
// Notes:
// -----------------------------------------------------------------
//   - Read and write occur on the rising edge of the clock.
//   - FIFO uses circular pointer incrementing.
//   - Lower 4 pointer bits select the memory location.
//   - The most significant pointer bit tracks wrap-around.
//   - All 16 memory locations are available for storage.
//   - Reset is active-low and asynchronous.
//
//==================================================================

module fifo (

    //==============================================================
    // Port Declarations
    //==============================================================

    input wire              clk,        // System clock
    input wire              rst_n,      // Active-low asynchronous reset

    //==============================================================
    // Write Interface
    //==============================================================

    input wire [7:0]        wr_data,    // Data to be written into FIFO
    input wire              wr_en,      // Write enable signal

    output wire             full,       // FIFO full status flag

    //==============================================================
    // Read Interface
    //==============================================================

    input wire              rd_en,      // Read enable signal

    output reg [7:0]        rd_data,    // Data read from FIFO
    output wire             empty       // FIFO empty status flag
);

    //==============================================================
    // FIFO Parameters
    //==============================================================

    localparam DEPTH     = 16;   // Number of FIFO storage locations
    localparam PTR_WIDTH = 5;    // 4 address bits + 1 wrap-around bit

    //==============================================================
    // Internal Memory and Pointers
    //==============================================================

    // FIFO memory array
    reg [7:0] mem [0:DEPTH-1];

    // Write pointer:
    // Lower 4 bits -> Memory address
    // Upper 1 bit  -> Wrap-around indicator
    reg [PTR_WIDTH-1:0] wr_ptr;

    // Read pointer:
    // Lower 4 bits -> Memory address
    // Upper 1 bit  -> Wrap-around indicator
    reg [PTR_WIDTH-1:0] rd_ptr;

    //==============================================================
    // FIFO Status Flag Logic
    //==============================================================

    // EMPTY CONDITION:
    // FIFO is empty when both read and write pointers are equal.
    // This means there is no unread data in the FIFO.
    //
    // Both address bits and wrap-around bits must match.

    assign empty = (wr_ptr == rd_ptr);

    // FULL CONDITION:
    // FIFO is full when:
    //   1. The lower 4 bits of both pointers are equal.
    //   2. The most significant wrap-around bits are different.
    //
    // This indicates that the write pointer has completed
    // one additional circular traversal and caught up with
    // the read pointer.
    //
    // This allows all 16 memory locations to be used.

    assign full = (wr_ptr[PTR_WIDTH-1] != rd_ptr[PTR_WIDTH-1]) &&
                  (wr_ptr[PTR_WIDTH-2:0] == rd_ptr[PTR_WIDTH-2:0]);

    //==============================================================
    // FIFO Write Logic
    //==============================================================
    // Writes data into FIFO memory when:
    //   - Write enable is asserted.
    //   - FIFO is not full.
    //
    // The lower 4 pointer bits select the memory location.
    // The 5-bit write pointer increments after every valid write.
    //
    // Since the pointer is 5 bits wide, it automatically
    // wraps around after reaching 31.

    always @(posedge clk or negedge rst_n) begin

        //----------------------------------------------------------
        // Asynchronous Reset
        //----------------------------------------------------------

        if (!rst_n) begin

            wr_ptr <= 0;

        end

        //----------------------------------------------------------
        // FIFO Write Operation
        //----------------------------------------------------------

        else if (wr_en && !full) begin

            // Store input data in the selected memory location
            mem[wr_ptr[PTR_WIDTH-2:0]] <= wr_data;

            // Increment write pointer
            // Automatically updates the wrap-around bit
            wr_ptr <= wr_ptr + 1'b1;

        end
    end

    //==============================================================
    // FIFO Read Logic
    //==============================================================
    // Reads data from FIFO memory when:
    //   - Read enable is asserted.
    //   - FIFO is not empty.
    //
    // The lower 4 pointer bits select the memory location.
    // The 5-bit read pointer increments after every valid read.
    //
    // Output data is registered and updated on the rising edge
    // of the clock.

    always @(posedge clk or negedge rst_n) begin

        //----------------------------------------------------------
        // Asynchronous Reset
        //----------------------------------------------------------

        if (!rst_n) begin

            rd_ptr  <= 0;
            rd_data <= 8'b0;

        end

        //----------------------------------------------------------
        // FIFO Read Operation
        //----------------------------------------------------------

        else if (rd_en && !empty) begin

            // Read data from the selected memory location
            rd_data <= mem[rd_ptr[PTR_WIDTH-2:0]];

            // Increment read pointer
            // Automatically updates the wrap-around bit
            rd_ptr <= rd_ptr + 1'b1;

        end
    end

endmodule

//==================================================================
// End of FIFO Module
//==================================================================
