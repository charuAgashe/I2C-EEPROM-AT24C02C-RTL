
`timescale 1ns/1ps

module I2C_master_tb;

    reg clk;
    reg reset;
    reg start;
    reg read_enable;
    wire eeprom_ack;
    
    wire scl;
    tri1 sda;
    wire ack_received;

    // Connect the testbench to the I2C master
    I2C_master uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .eeprom_ack(eeprom_ack),
        .scl(scl),
        .sda(sda),
        .ack_received(ack_received),
        .read_enable(read_enable)
    );
    AT24C02C_I2C_model eeprom (
        .scl(scl),
        .sda(sda),
        .eeprom_ack(eeprom_ack)
    );

    // Generate clock: 10 ns period
    always #5 clk = ~clk;
    initial begin
    clk = 0;
    reset = 1;
    start = 0;
    read_enable = 1'b0;

    // Reset
    #20;
    reset = 0;

    // -------- WRITE OPERATION --------
    $display("\n--- EEPROM WRITE OPERATION ---");

    #20;
    start = 1;
    #10;
    start = 0;

    // Wait for WRITE transaction to finish
    wait (uut.state == uut.IDLE);
    #20;

    $display("WRITE operation completed.");

    // -------- READ OPERATION --------
    $display("\n--- EEPROM READ OPERATION ---");

    read_enable = 1'b1;
    #20;
    start = 1;
    #10;
    start = 0;

    // Wait for READ transaction to finish
    wait (uut.state == uut.IDLE);
    #20;

    $display("Received Data = %h", uut.received_data);

    if (uut.received_data == 8'h3C)
        $display("READ TEST PASSED!");
    else
        $display("READ TEST FAILED!");

    $display("\nSimulation finished.");
    $finish;
end
 initial begin
    #100000;
    $display("ERROR: Simulation timeout!");
    $finish;
end   
endmodule


