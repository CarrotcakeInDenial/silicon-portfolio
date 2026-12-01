`include "Opcode.vh"

module PartialStore (
    input [2:0] funct, 
    input [1:0] bottom_two,
    input [31:0] data_from_reg,
    input we,
    output reg [31:0] data_to_mem,
    output [3:0] mem_write_mask
);

wire [3:0] sb_mask, sh_mask, sw_mask;
assign sb_mask = 4'b0001 << bottom_two;
assign sh_mask = 4'b0011 << bottom_two;
assign sw_mask = 4'b1111;

wire [31:0] sb_data, sh_data, sw_data;
assign sb_data = data_from_reg << (8*bottom_two);
assign sh_data = data_from_reg << (8*bottom_two);
assign sw_data = data_from_reg;

reg [3:0] mask;
assign mem_write_mask = we ? mask : 4'b0000;

always @(*) begin  
    case (funct) 
        `FNC_SW: begin 
            data_to_mem = sw_data;
            mask = sw_mask;
        end
        `FNC_SB: begin
            data_to_mem = sb_data;
            mask = sb_mask;
        end
        `FNC_SH: begin 
            data_to_mem = sh_data;
            mask = sh_mask;
        end
        default : begin 
            data_to_mem = sw_data;
            mask = 4'b0000;
        end
    endcase
end
endmodule