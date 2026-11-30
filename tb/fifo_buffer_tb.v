
`timescale 1ns / 1ps

//==================================================================
// fifo_buffer_tb.v
// Testbench for 16-entry Synchronous FIFO
// -----------------------------------------------------------------
// Description:
//   This testbench verifies the functionality of the FIFO buffer.
//
// Test Cases:
//   1. Reset operation
//   2. Write all 16 FIFO entries
//   3. Full flag verification
//   4. Overflow protection
//   5. Read all 16 entries
//   6. Empty flag verification
//   7. Underflow protection
//   8. Pointer wrap-around verification
//
//==================================================================

module fifo_buffer_tb;

    //==============================================================
    // Testbench Signals
    //==============================================================

    reg clk;
    reg rst_n;

    reg [7:0] wr_data;
    reg wr_en;

    reg rd_en;

    wire [7:0] rd_data;
    wire full;
    wire empty;

    integer i;

    //==============================================================
    // DUT (Device Under Test) Instantiation
    //==============================================================

    fifo dut (

        .clk     (clk),
        .rst_n   (rst_n),

        .wr_data (wr_data),
        .wr_en   (wr_en),
        .full    (full),

        .rd_en   (rd_en),
        .rd_data (rd_data),
        .empty   (empty)

    );

    //==============================================================
    // Clock Generation
    //==============================================================

    // Clock period = 10 ns
    // Frequency = 100 MHz

    initial begin

        clk = 0;

        forever #5 clk = ~clk;

    end

    //==============================================================
    // FIFO WRITE TASK
    //==============================================================

    // Writes one byte into the FIFO.
    // Inputs are driven on the falling clock edge to avoid
    // racing the DUT's rising-edge logic.

    task fifo_write;

        input [7:0] data;

        begin

            @(negedge clk);

            wr_data = data;
            wr_en   = 1'b1;

            @(posedge clk);

            #1;

            wr_en = 1'b0;

        end

    endtask

    //==============================================================
    // FIFO READ TASK
    //==============================================================

    // Reads one byte from the FIFO and compares it with
    // the expected data value.

    task fifo_read;

        input [7:0] expected_data;

        begin

            @(negedge clk);

            rd_en = 1'b1;

            @(posedge clk);

            #1;

            if (rd_data !== expected_data) begin

                $display("ERROR: Read data mismatch!");
                $display("Expected = %h, Actual = %h",
                         expected_data, rd_data);

                $fatal(1, "FIFO READ TEST FAILED");

            end

            else begin

                $display("PASS: Read data = %h", rd_data);

            end

            rd_en = 1'b0;

        end

    endtask

    //==============================================================
    // Main Test Sequence
    //==============================================================

    initial begin

        // Initialize signals

        rst_n   = 1'b0;
        wr_data = 8'b0;
        wr_en   = 1'b0;
        rd_en   = 1'b0;

        $display("---------------------------------------");
        $display("       FIFO VERIFICATION STARTED       ");
        $display("---------------------------------------");

        //==========================================================
        // TEST 1: RESET OPERATION
        //==========================================================

        $display("\nTEST 1: Reset Operation");

        repeat (2) @(posedge clk);

        #1;

        if (empty !== 1'b1) begin

            $fatal(1, "FAIL: FIFO should be empty after reset");

        end

        if (full !== 1'b0) begin

            $fatal(1, "FAIL: FIFO should not be full after reset");

        end

        $display("PASS: FIFO reset successful");

        @(negedge clk);

        rst_n = 1'b1;

        //==========================================================
        // TEST 2: WRITE ALL 16 ENTRIES
        //==========================================================

        $display("\nTEST 2: Writing 16 Entries");

        for (i = 0; i < 16; i = i + 1) begin

            fifo_write(i);

            $display("Written Data = %h", i);

        end

        //==========================================================
        // TEST 3: FULL FLAG VERIFICATION
        //==========================================================

        $display("\nTEST 3: Full Flag Verification");

        #1;

        if (full !== 1'b1) begin

            $fatal(1, "FAIL: FIFO should be FULL after 16 writes");

        end

        $display("PASS: FIFO FULL flag asserted");
        $display("FIFO Capacity = 16 / 16");

        //==========================================================
        // TEST 4: OVERFLOW PROTECTION
        //==========================================================

        $display("\nTEST 4: Overflow Protection");

        // Attempt to write one extra byte when FIFO is full.

        @(negedge clk);

        wr_data = 8'hFF;
        wr_en   = 1'b1;

        @(posedge clk);

        #1;

        wr_en = 1'b0;

        if (full !== 1'b1) begin

            $fatal(1, "FAIL: FIFO overflow protection failed");

        end

        $display("PASS: Extra write blocked when FIFO is full");

        //==========================================================
        // TEST 5: READ ALL 16 ENTRIES
        //==========================================================

        $display("\nTEST 5: Reading 16 Entries");

        for (i = 0; i < 16; i = i + 1) begin

            fifo_read(i);

        end

        //==========================================================
        // TEST 6: EMPTY FLAG VERIFICATION
        //==========================================================

        $display("\nTEST 6: Empty Flag Verification");

        #1;

        if (empty !== 1'b1) begin

            $fatal(1, "FAIL: FIFO should be EMPTY after 16 reads");

        end

        $display("PASS: FIFO EMPTY flag asserted");

        //==========================================================
        // TEST 7: UNDERFLOW PROTECTION
        //==========================================================

        $display("\nTEST 7: Underflow Protection");

        // Attempt to read when FIFO is empty.

        @(negedge clk);

        rd_en = 1'b1;

        @(posedge clk);

        #1;

        rd_en = 1'b0;

        if (empty !== 1'b1) begin

            $fatal(1, "FAIL: FIFO underflow protection failed");

        end

        $display("PASS: Read blocked when FIFO is empty");

        //==========================================================
        // TEST 8: POINTER WRAP-AROUND VERIFICATION
        //==========================================================

        $display("\nTEST 8: Pointer Wrap-Around");

        // Write another 16 bytes.
        // This makes the 5-bit pointers wrap from 31 to 0.

        for (i = 0; i < 16; i = i + 1) begin

            fifo_write(8'hA0 + i);

        end

        if (full !== 1'b1) begin

            $fatal(1, "FAIL: Full flag failed after pointer wrap-around");

        end

        // Read the second set of 16 bytes.

        for (i = 0; i < 16; i = i + 1) begin

            fifo_read(8'hA0 + i);

        end

        if (empty !== 1'b1) begin

            $fatal(1, "FAIL: Empty flag failed after pointer wrap-around");

        end

        $display("PASS: Pointer wrap-around verified");


        //==========================================================
        // TEST 9: SIMULTANEOUS READ AND WRITE
        //==========================================================

        $display("\nTEST 9: Simultaneous Read and Write");

        // First, insert three bytes into the FIFO.

        fifo_write(8'hA1);
        fifo_write(8'hB2);
        fifo_write(8'hC3);

        // Perform read and write during the same clock cycle.
        // A1 should be read while D4 is written.

        @(negedge clk);

        wr_data = 8'hD4;
        wr_en   = 1'b1;
        rd_en   = 1'b1;

        @(posedge clk);

        #1;

        // Disable both operations.

        wr_en = 1'b0;
        rd_en = 1'b0;

        // Verify the data read.

        if (rd_data !== 8'hA1) begin

            $fatal(1, "FAIL: Simultaneous read returned incorrect data");

        end

        $display("PASS: Simultaneous read returned A1");

        // Verify remaining FIFO data in correct order.

        fifo_read(8'hB2);
        fifo_read(8'hC3);
        fifo_read(8'hD4);

        if (empty !== 1'b1) begin

            $fatal(1, "FAIL: FIFO should be empty after final read");

        end

        $display("PASS: Simultaneous read/write verified");


        //==========================================================
        // TEST COMPLETION
        //==========================================================

        $display("\n---------------------------------------");
        $display("       ALL FIFO TESTS PASSED           ");
        $display("---------------------------------------");

        $finish;

    end


endmodule

//==================================================================
// End of FIFO Testbench
//==================================================================
