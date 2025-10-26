module uart_top;

    // Clock and reset
    reg clk = 0;
    reg rst = 1;

    // UART interface
    wire baud_tick;
    reg tx_start = 0;
    reg [7:0] tx_data = 8'h00;
    wire tx;
    wire tx_done;

    wire [7:0] rx_data;
    wire rx_done;

    // Clock generation
    always #10 clk = ~clk;  // 50MHz => 20ns period

    // Instantiate baud rate generator
    BR_gen #(
        .clk_freq(50000000),
        .baud_rate(9600)
    ) 
    baud_gen (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick)
    );

    // Instantiate transmitter
    tx_uart #(.CLK_PER_BIT(87)) 
    tx_inst (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .data_in(tx_data),
        .tx(tx),
        .tx_done(tx_done)
    );

    // Instantiate receiver
    rx_uart #(.CLK_PER_BIT(87)) rx_inst (
        .clk(clk),
        .rst(rst),
        .rx(tx),  // Connect tx to rx for loopback test
        .data_out(rx_data),
        .rx_done(rx_done)
    );

    // Simulation sequence
    initial begin
        $dumpfile("uart.vcd");
        $dumpvars(0, uart_top);

        // Reset
        #100;
        rst = 0;

        // Transmit data
        #100;
        tx_data = 8'hA5;  // example byte
        tx_start = 1;
        #20;
        tx_start = 0;

        // Wait for transmission and reception to complete
        wait (tx_done);
        #100000; // wait for rx

        $display("Received Byte: %h", rx_data);

        #1000;
        $finish;
    end

endmodule
