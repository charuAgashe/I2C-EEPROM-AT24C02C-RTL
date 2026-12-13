module AT24C02C_model (
input clk,
input reset,
input write_enable,
input [7:0] mem_addr,
input [7:0] data_in,
output reg [7:0] data_out
);
reg [7:0] memory [0:255];

always @(posedge clk) begin
if (reset) begin
data_out <= 8'h00;
end
else if (write_enable) begin
memory[mem_addr] <= data_in;
end
else begin
data_out <= memory[mem_addr];
end
end

endmodule

