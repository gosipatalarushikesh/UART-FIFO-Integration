`timescale 1ns/1ps

module tb_uart_rx;

reg clk;
    reg rst_n;
    reg rx;

wire rx_enb;
    wire tx_enb;

wire [7:0] data_out;
    wire data_valid;
    wire ready;
    wire frame_error;

integer pass_count;
    integer error_count;

// Baud rate generator
    baud_rate_generator baud_gen (
        .clk    (clk),
        .rst_n  (rst_n),
        .rx_enb (rx_enb),
        .tx_enb (tx_enb)
    );

// UART receiver
    uart_rx dut (
        .clk         (clk),
        .rst_n       (rst_n),
        .rx_enb      (rx_enb),
        .rx          (rx),
        .data_out    (data_out),
        .data_valid  (data_valid),
        .ready       (ready),
        .frame_error (frame_error)
    );

// 50 MHz clock
    always #10 clk = ~clk;

// Send one UART bit for 16 oversampling intervals
    task send_bit;
        input bit_value;
        integer i;
        begin
            rx = bit_value;
            for (i = 0; i<16; i = i + 1)
                @(posedge rx_enb);
        end
    endtask

// Send UART frame: start + 8 data + stop
    task send_byte;
        input [7:0] data;
        integer i;
        begin
            send_bit(1'b0);

            for (i = 0; i <8; i = i + 1)
                send_bit(data[i]);

send_bit(1'b1);
        end
    endtask

// Check received byte
    task check_byte;
        input [7:0] expected;
        begin
            @(posedge data_valid);
            #1;

if (data_out !== expected) begin
                $display("FAIL: Expected %h, Received %h",
                         expected, data_out);
                error_count = error_count + 1;
                $fatal(1, "UART RX data verification failed");
            end
            else begin
                $display("PASS: Received 0x%h", data_out);
                pass_count = pass_count + 1;
            end
        end
    endtask

// Main test sequence
    initial begin
        clk         = 0;
        rst_n       = 0;
        rx          = 1;
        pass_count  = 0;
        error_count = 0;

$display("==============================================");
        $display("         UART RX VERIFICATION START           ");
        $display("==============================================");

// Reset
        #200;
        rst_n = 1;

        repeat (10) @(posedge clk);

if (!ready)
            $fatal(1, "FAIL: Receiver not ready after reset");

        $display("PASS: Reset operation");

// Normal reception tests
        fork
            begin
                send_byte(8'hA5);
            end
            begin
                check_byte(8'hA5);
            end
        join

fork
            begin
                send_byte(8'hFF);
            end
            begin
                check_byte(8'hFF);
            end
        join

fork
            begin
                send_byte(8'h00);
            end
            begin
                check_byte(8'h00);
            end
        join

fork
            begin
                send_byte(8'h55);
            end
            begin
                check_byte(8'h55);
            end
        join

fork
            begin
                send_byte(8'hAA);
            end
            begin
                check_byte(8'hAA);
            end
        join

// Invalid stop-bit test
        $display("TEST: Invalid stop bit");

        send_bit(1'b0);

send_bit(1'b1);
        send_bit(1'b0);
        send_bit(1'b1);
        send_bit(1'b0);
        send_bit(1'b1);
        send_bit(1'b0);
        send_bit(1'b1);
        send_bit(1'b0);

        send_bit(1'b0);

wait(frame_error);
        #1;

if (data_valid)
            $fatal(1, "FAIL: Invalid frame accepted");

        $display("PASS: Invalid stop bit detected");

// False start test
        $display("TEST: False start bit");

send_bit(1'b0);
        send_bit(1'b1);

        repeat (20) @(posedge rx_enb);

if (data_valid)
            $fatal(1, "FAIL: False start accepted");

        $display("PASS: False start rejected");

// Final report
        $display("==============================================");
        $display("PASS COUNT = %0d", pass_count);
        $display("ERROR COUNT = %0d", error_count);
        $display("ALL UART RX TESTS PASSED");
        $display("==============================================");

$finish;
    end

// Timeout protection
    initial begin
        #200000000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule