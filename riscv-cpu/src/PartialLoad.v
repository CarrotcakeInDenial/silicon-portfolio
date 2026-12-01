`include "Opcode.vh"

module PartialLoad (
    input [2:0] funct, 
    input [1:0] bottom_two,
    input [31:0] data_from_mem,
    output reg [31:0] data_to_reg
);

wire [7:0] byte_zero, byte_one, byte_two, byte_three;
wire [15:0] half_zero, half_one, half_two;
wire [15:0] lh;
wire [7:0] lb;

wire signed [31:0] lb_data, lh_data, lw_data;
wire [31:0] lbu_data, lhu_data;

assign byte_zero = data_from_mem[7:0];
assign byte_one = data_from_mem[15:8];
assign byte_two = data_from_mem[23:16];
assign byte_three = data_from_mem[31:24]; 

assign half_zero = data_from_mem[15:0];
assign half_one = data_from_mem[23:8];
assign half_two = data_from_mem[31:16];

assign lb = bottom_two[1] ? (bottom_two[0] ? byte_three : byte_two) : (bottom_two[0] ? byte_one : byte_zero);  
assign lh = bottom_two[1] ? (bottom_two[0] ? half_two : half_two) : (bottom_two[0] ? half_one : half_zero);  
assign lb_data = {{24{lb[7]}},lb};
assign lbu_data = {24'b0,lb};
assign lh_data = {{16{lh[15]}},lh};
assign lhu_data = {16'b0,lh};
assign lw_data = data_from_mem;

always @(*) begin
    case (funct)
        `FNC_LB: begin
            data_to_reg = lb_data;
        end
        `FNC_LBU: begin
            data_to_reg = lbu_data;
        end
        `FNC_LH: begin
            data_to_reg = lh_data;
        end
        `FNC_LHU: begin 
            data_to_reg = lhu_data;
        end
        `FNC_LW: begin
            data_to_reg = lw_data;
        end 
        default : data_to_reg = lw_data;
    endcase
end
endmodule