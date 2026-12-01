`include "util.vh"
`include "const.vh"

module RegFile
(
    input clk,
    input rst,
    input RegWEn,
    input [4:0] RegWriteIndex,
    input [4:0] RegReadIndex1,
    input [4:0] RegReadIndex2,
    input [31:0] RegWriteData,
    output [31:0] RegReadData1,
    output [31:0] RegReadData2
);

reg [31:0] registers [31:0];

integer i;
always @(posedge rst or posedge clk) begin
    if (rst) begin 
        for(int i=0;i<32;i=i+1) begin
            registers[i] <= 32'd0;
        end
    end 
    else if(RegWEn && (RegWriteIndex != 5'd0)) begin
        // when attempting to write to x0, would simply just not happen.
        registers[RegWriteIndex] <= RegWriteData;
    end
end

assign RegReadData1 = (RegReadIndex1 == 5'd0) ? 32'd0 : registers[RegReadIndex1];
assign RegReadData2 = (RegReadIndex2 == 5'd0) ? 32'd0 : registers[RegReadIndex2];

X0ASSERT: assert property (
        @(posedge clk) disable iff (rst)
	RegWEn |-> ##1 (registers[0] == 32'd0));

endmodule