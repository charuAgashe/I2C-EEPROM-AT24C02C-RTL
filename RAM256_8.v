module RAM256_8(
input clk,
input write_enable,
input [7:0]address,
input[7:0]din,
output reg[7:0]dout
);
reg [7:0] mem[0:255];
always @(posedge clk)begin
if(write_enable)
mem[address]<=din;
dout<=mem[address];
end
endmodule
