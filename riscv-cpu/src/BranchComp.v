`include "util.vh"
`include "const.vh"

module BranchComp
(
    input [31:0] rs1,
    input [31:0] rs2,

    input BrUn,
    output BrEq,
    output BrLt
);

assign BrEq = (rs1 == rs2);

assign BrLt = (BrUn) ? (rs1 < rs2) : ($signed(rs1) < $signed(rs2));


endmodule