`include "Opcode.vh"
`include "const.vh"

module Riscv151_control(
    // Stage 2 
    input [31:0] instr2,
    input BrEq,
    input BrLt, 
    output [2:0] immsel, 
    output [3:0] alusel,
    output pcsel, 
    output BrUn,
    output mem_we,
    output mem_re,
    output csr,
    output csr_we,
    
    // Stage 3 

    input [31:0] instr3,
    output reg_we, 
    output [1:0] wbsel,

    // Forwarding

    output [1:0] asel,
    output [1:0] bsel,
    output rs1_sel,
    output rs2_sel
);

  // Control Logic Stage 2
    wire is_noop2, is_lui2, is_auipc2, is_jal2, is_jalr2, is_branch2, is_store2, is_load2, is_r2, is_i2;
    wire [6:0] opcode2;
    wire [2:0] func2;
    assign func2 = instr2[14:12];
    assign opcode2 = instr2[6:0];
    Instrdec instrdec1 (
        .opcode(opcode2), 
        .is_noop(is_noop2),
        .is_lui(is_lui2),
        .is_auipc(is_auipc2),
        .is_jal(is_jal2),
        .is_jalr(is_jalr2),
        .is_branch(is_branch2),
        .is_store(is_store2), 
        .is_load(is_load2),
        .is_r(is_r2),
        .is_i(is_i2)
    );

    assign mem_re = is_load2;
    ALUdec aludec (
        .opcode(opcode2),
        .funct(func2),
        .add_rshift_type(instr2[30]),
        .ALUop(alusel)
    );

    assign BrUn = instr2[13] & is_branch2;
    wire branch_taken;
    BranchLogic brannchdec (
        .func(func2),
        .is_branch(is_branch2),
        .BrLt(BrLt),
        .BrEq(BrEq),
        .branch_taken(branch_taken)
    );

    assign pcsel = is_jal2 || is_jalr2 || branch_taken;
    assign mem_we = is_store2;
    assign mem_re = is_load2;

    Immdec immdec (
        .opcode(opcode2),
        .func(func2),
        .immsel(immsel)
    );

    assign csr = func2[2];
    assign csr_we = (`OPC_CSR == opcode2) && (instr2[31:20] == `CSR_TOHOST);

  // Contol Logic Stage 3 
    wire is_noop3, is_lui3, is_auipc3, is_jal3, is_jalr3, is_branch3, is_store3, is_load3, is_r3, is_i3;
    wire [6:0] opcode3;
    wire [2:0] func3;
    assign opcode3 = instr3[6:0];
    assign func3 = instr3[14:12];


    Instrdec instrdec2 (
        .opcode(opcode3), 
        .is_noop(is_noop3),
        .is_lui(is_lui3),
        .is_auipc(is_auipc3),
        .is_jal(is_jal3),
        .is_jalr(is_jalr3),
        .is_branch(is_branch3),
        .is_store(is_store3), 
        .is_load(is_load3),
        .is_r(is_r3),
        .is_i(is_i3)
    );

    assign wbsel = is_load3 ? 2'b00 : (is_jal3 | is_jalr3) ? 2'b10 : 2'b01;

  // Forwarding Logic

    wire [4:0] rd, rs1, rs2;
    wire use_pc, uses_rs2;
    assign rd = instr3[11:7];
    assign rs1 = instr2[19:15];
    assign rs2 = instr2[24:20];
    assign use_pc = (opcode2 == `OPC_AUIPC) || (opcode2 == `OPC_JAL) || (opcode2 == `OPC_BRANCH);
    
    assign reg_we = (rd != 5'd0) && !((is_store3) || (is_branch3) || (opcode3 == `OPC_CSR));
    assign asel = use_pc ? 2'b01 : ((rd == rs1 && reg_we) ? 2'b10 : 2'b00);
    assign bsel = (is_r2) && (rd == rs2 && reg_we) ? 2'b10 : is_r2 ? 2'b00 : 2'b01;
    assign rs1_sel = (rd == rs1) && reg_we;
    assign rs2_sel = (rd == rs2) && reg_we;
endmodule