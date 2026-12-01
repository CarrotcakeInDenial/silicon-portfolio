`include "Opcode.vh"

module Instrdec (
    input [6:0] opcode, 
    output is_noop,
    output is_lui,
    output is_auipc,
    output is_jal,
    output is_jalr,
    output is_branch,
    output is_store, 
    output is_load,
    output is_r,
    output is_i
);

assign is_noop = opcode == `OPC_NOOP;
assign is_lui = opcode == `OPC_LUI;
assign is_auipc = opcode == `OPC_AUIPC;
assign is_jal = opcode == `OPC_JAL;
assign is_jalr = opcode == `OPC_JALR;
assign is_branch = opcode == `OPC_BRANCH;
assign is_store = opcode == `OPC_STORE;
assign is_load = opcode == `OPC_LOAD;
assign is_r = opcode == `OPC_ARI_RTYPE;
assign is_i = opcode == `OPC_ARI_ITYPE;


endmodule