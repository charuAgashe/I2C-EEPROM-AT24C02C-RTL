`timescale 1ns/1ps
module RAM256_8_tb;
reg clk;
reg write_enable;
reg [7:0]address;
reg [7:0] din;
wire [7:0]dout;
RAM256_8 uut(
.clk(clk),
.write_enable(write_enable),
.address(address),
.din(din),
.dout(dout)
);
always #5 clk=~clk;
initial begin
clk=0;
write_enable=0;
address=0;
din=0;
#10;
write_enable=1;
address=8'h10;
din=8'h55;
#10;
write_enable=0;
#10;
address=8'h10;
#10;
$display("Read data = %h", dout);
#10;
$finish;
end
endmodule

