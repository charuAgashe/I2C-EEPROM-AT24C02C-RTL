
`timescale 1ns/1ps

module AT24C02C_model_tb;

reg clk;
reg reset;
reg write_enable;
reg [7:0] mem_addr;
reg [7:0] data_in;
wire [7:0] data_out;

AT24C02C_model uut (
    .clk(clk),
    .reset(reset),
    .write_enable(write_enable),
    .mem_addr(mem_addr),
    .data_in(data_in),
    .data_out(data_out)
);

always #5 clk = ~clk;

initial begin
    clk = 0;
    reset = 1;
    write_enable = 0;
    mem_addr = 8'h10;
    data_in = 8'h00;

    #10;
    reset = 0;

    // Write 0x55 to address 0x10
    #10;
    data_in = 8'h55;
    write_enable = 1;

    #10;
    write_enable = 0;

    // Read the same address
    #10;

    if (data_out == 8'h55)
        $display("PASS: EEPROM data = %h", data_out);
    else
        $display("FAIL: Expected 55, received %h", data_out);

    #10;
    $finish;
end

endmodule

