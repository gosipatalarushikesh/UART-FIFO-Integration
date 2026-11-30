
`timescale 1ns / 1ps

//==================================================================
// uart_tx_tb.v
// Self-Checking UART Transmitter Testbench
//==================================================================

module uart_tx_tb;

    //==============================================================
    // Testbench Signals
    //==============================================================

    reg clk;
    reg rst_n;

    reg tx_enb;
    reg [7:0] data_in;
    reg enb;

    wire tx;
    wire busy;

    integer i;

    //==============================================================
    // DUT Instantiation
    //==============================================================

    uart_tx dut (
        .clk     (clk),
        .rst_n   (rst_n),
        .tx_enb  (tx_enb),
        .data_in (data_in),
        .enb     (enb),
        .tx      (tx),
        .busy    (busy)
    );

    //==============================================================
    // Clock Generation
    // 50 MHz system clock
    // Clock period = 20 ns
    //==============================================================

    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    //==============================================================
    // Baud Enable Generation
    // One-cycle enable pulse every 5208 clock cycles
    //==============================================================

    initial begin
        tx_enb = 0;

        forever begin
            repeat (5208) @(negedge clk);
            tx_enb = 1;
            @(negedge clk);
            tx_enb = 0;
        end
    end

    //==============================================================
    // Task: Generate one baud tick
    //==============================================================

    task baud_tick;
        begin
            @(negedge clk);
            tx_enb = 1;

            @(negedge clk);
            tx_enb = 0;
        end
    endtask

    //==============================================================
    // Task: Check one UART frame
    //==============================================================

    task check_uart_frame;

        input [7:0] test_data;

        begin

            $display("\nTransmitting Data = %h", test_data);

            // Wait until transmitter is idle
            wait (busy == 0);

            // Request transmission
            @(negedge clk);
            data_in = test_data;
            enb = 1;

            @(negedge clk);
            enb = 0;

            // Wait until transmitter accepts the request
            wait (busy == 1);

            // Generate baud ticks and check start bit
            baud_tick();

            if (tx !== 1'b0)
                $fatal(1, "FAIL: Incorrect START bit");

            $display("PASS: START bit");

            // Check eight data bits, LSB first
            for (i = 0; i < 8; i = i + 1) begin

                baud_tick();

                if (tx !== test_data[i]) begin
                    $display("Expected bit = %b, Actual bit = %b",
                             test_data[i], tx);
                    $fatal(1, "FAIL: DATA bit %0d", i);
                end

            end

            $display("PASS: All 8 DATA bits");

            // Check stop bit
            baud_tick();

            if (tx !== 1'b1)
                $fatal(1, "FAIL: Incorrect STOP bit");

            $display("PASS: STOP bit");

            // Stop bit must last one complete bit period.
            // DONE state clears busy on the next baud tick.
            baud_tick();

            if (busy !== 1'b0)
                $fatal(1, "FAIL: BUSY did not deassert");

            if (tx !== 1'b1)
                $fatal(1, "FAIL: TX not idle after frame");

            $display("PASS: BUSY deassertion");
            $display("PASS: UART frame %h verified", test_data);

        end

    endtask

    //==============================================================
    // Main Test Sequence
    //==============================================================

    initial begin

        // Initialize inputs
        rst_n   = 0;
        enb     = 0;
        data_in = 8'h00;

        $display("---------------------------------------");
        $display("   UART TRANSMITTER VERIFICATION       ");
        $display("---------------------------------------");

        // TEST 1: Reset
        repeat (3) @(negedge clk);
        #1;

        if (tx !== 1'b1 || busy !== 1'b0)
            $fatal(1, "FAIL: Reset operation");

        $display("\nTEST 1: PASS - Reset operation");

        rst_n = 1;

        // TEST 2: Transmit A5
        check_uart_frame(8'hA5);

        // TEST 3: Transmit 55
        check_uart_frame(8'h55);

        // TEST 4: Transmit 00
        check_uart_frame(8'h00);

        // Final result
        $display("\n---------------------------------------");
        $display(" ALL UART TX TESTS PASSED ");
        $display("---------------------------------------");

        $finish;

    end

    //==============================================================
    // Simulation Timeout Protection
    //==============================================================

    initial begin
        #5000000;
        $fatal(1, "ERROR: Simulation timeout");
    end

endmodule

//==================================================================
// End of UART TX Testbench
//==================================================================
