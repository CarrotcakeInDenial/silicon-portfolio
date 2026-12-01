`include "Opcode.vh"

module BranchLogic (
    input [2:0] func,
    input is_branch,
    input BrLt,
    input BrEq,
    output branch_taken
);


    wire is_beq, is_bne, is_blt, is_bge, is_bltu, is_bgeu;
    assign is_beq = func == `FNC_BEQ;
    assign is_bne = func == `FNC_BNE;
    assign is_blt = func == `FNC_BLT;
    assign is_bge = func == `FNC_BGE;
    assign is_bltu = func == `FNC_BLTU;
    assign is_bgeu = func == `FNC_BGEU;

    assign branch_taken = is_branch && ((is_beq && BrEq) || (is_bne && !BrEq) || ((is_blt || is_bltu) && BrLt) || ((is_bge || is_bgeu) && !BrLt));
endmodule