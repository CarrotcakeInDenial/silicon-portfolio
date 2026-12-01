`include "const.vh"
`include "Opcode.vh"

module Riscv151_datapath(
    input clk,
    input reset,

    // Memory system ports
    output [31:0] dcache_addr,
    output [31:0] icache_addr,
    output [3:0] dcache_we,
    output dcache_re,
    output icache_re,
    output [31:0] dcache_din,
    input [31:0] dcache_dout,
    input [31:0] icache_dout,
    input stall,
    output [31:0] csr,

    // Control logic ports
    input PCSel,  
    input BrUn,
    input RegWEn,
    input [3:0] alusel,
    input [1:0] WBSel,
    input memWEn,
    input memREn,
    input [2:0] immsel,
    input [1:0] ASel,
    input [1:0] BSel,
    input CSRSel,
    input CSRWEn,
    input rs1_sel,
    input rs2_sel,

    output [31:0] instr_2, 
    output [31:0] instr_3,
    output BrEq,
    output BrLt
);

// Wires and Regs Declaration 
wire [31:0] PC_1, PC_2, PC_3, PC4_1, PC4_3; 
wire [31:0] rs1_2, rs2_2, branch_rs1, branch_rs2;
wire [4:0] read_index_1, read_index_2, reg_write_index;
wire [31:0] a_mux_2, b_mux_2, wb_3;
wire [31:0] alu_result_2;
wire [31:0] imm_2;
wire [31:0] next_csr_2;
wire [31:0] load_data_3, store_data_2;
wire [31:0] next_instr3_2;
wire next_PCSel_3_reg;
wire memWEn_mux;
wire regWEn_mux;

reg [31:0] PC_2_reg, PC_3_reg;
reg [31:0] csr_reg;
reg [31:0] instr_3_reg;
reg [31:0] alu_result_3_reg;
reg PCSel_3_reg;

/////////////////////////////////

// Stage 1
assign PC4_1 = PC_2_reg + 32'd4;
assign PC_1 = PCSel_3_reg ? alu_result_3_reg : (PC4_1);
assign PC_2 = PC_2_reg;
assign icache_addr = PC_1;
assign icache_re = stall ? 1'b0 : 1'b1;

// Stage 2
assign instr_2 = stall ? `INSTR_NOP : icache_dout;
assign dcache_re = memREn;
assign memWEn_mux = PCSel_3_reg ? 1'b0 : memWEn;
assign regWEn_mux = stall ? 1'b0 : RegWEn;
assign read_index_1 = instr_2[19:15];
assign read_index_2 = instr_2[24:20];
assign branch_rs1 = rs1_sel ? wb_3 : rs1_2;
assign branch_rs2 = rs2_sel ? wb_3 : rs2_2;
assign store_data_2 = rs2_sel ? wb_3 : rs2_2;
assign reg_write_index = instr_3[11:7];
assign a_mux_2 = ASel[1] ? (ASel[0] ? rs1_2 : wb_3) : 
                           (ASel[0] ? PC_2: rs1_2);
assign b_mux_2 = BSel[1] ? (BSel[0] ? rs2_2 : wb_3) : 
                           (BSel[0] ? imm_2 : rs2_2); // assume ASel == 2'b00
assign dcache_addr = alu_result_2;
assign next_csr_2 = (CSRSel) ? imm_2 : a_mux_2;
assign csr = csr_reg;
assign next_instr3_2 = (PCSel_3_reg) ? `INSTR_NOP : (instr_2);
assign next_PCSel_3_reg = PCSel_3_reg ? 1'b0 : PCSel;

// Stage 3
assign PC_3 = PC_3_reg;
assign PC4_3 = PC_3 + 32'd4;
assign wb_3 = WBSel[1] ? (WBSel[0] ? alu_result_3_reg : PC4_3) : 
                         (WBSel[0] ? alu_result_3_reg: load_data_3);
assign instr_3 = instr_3_reg;

always @ (posedge clk) begin
    if (reset) begin
        csr_reg <= 32'd0;
        PC_2_reg <= 32'h00001ffc;
        PC_3_reg <= 32'd0;
        alu_result_3_reg <= 32'd0;
        instr_3_reg <= `INSTR_NOP;
        PCSel_3_reg <= 1'b0;
    end
    else begin
        if (!stall) begin 
            if (CSRWEn) csr_reg <= next_csr_2;
            PC_2_reg <= PC_1;
            PC_3_reg <= PC_2;
            alu_result_3_reg <= alu_result_2;
            instr_3_reg <= next_instr3_2;
            PCSel_3_reg <= next_PCSel_3_reg;
        end
    end

end

RegFile regfile (
    .clk(clk),
    .rst(reset),
    .RegWEn(regWEn_mux),
    .RegWriteIndex(reg_write_index),
    .RegReadIndex1(read_index_1),
    .RegReadIndex2(read_index_2),
    .RegWriteData(wb_3),
    .RegReadData1(rs1_2),
    .RegReadData2(rs2_2)
);

BranchComp branchcomp (
    .rs1(branch_rs1),
    .rs2(branch_rs2),
    .BrUn(BrUn),
    .BrLt(BrLt),
    .BrEq(BrEq)
);


ALU alu (
    .A(a_mux_2),
    .B(b_mux_2),
    .ALUop(alusel),
    .Out(alu_result_2)
);

PartialStore partialstore (
    .funct(instr_2[14:12]),
    .bottom_two(alu_result_2[1:0]),
    .data_from_reg(store_data_2),
    .we(memWEn_mux),
    .data_to_mem(dcache_din),
    .mem_write_mask(dcache_we)
);

PartialLoad partialload (
    .funct(instr_3[14:12]),
    .bottom_two(alu_result_3_reg[1:0]),
    .data_from_mem(dcache_dout),
    .data_to_reg(load_data_3)
);

ImmGen immgen (
    .instr(instr_2),
    .immsel(immsel),
    .imm(imm_2)
);

PCRESET: assert property (
        @(posedge clk)
	reset |-> ##1 (PC_2_reg == `PC_RESET));

LB_BITS: assert property (
        @(posedge clk)
	(!stall && (instr_3[6:0] == `OPC_LOAD) && (instr_3[14:12] == `FNC_LB)) |-> ((load_data_3[31:8] == 0) || (load_data_3[31:8] == 24'hFFFFFF)));

LH_BITS: assert property (
        @(posedge clk)
	(!stall && (instr_3[6:0] == `OPC_LOAD) && (instr_3[14:12] == `FNC_LH)) |-> ((load_data_3[31:16] == 0) || (load_data_3[31:16] == 16'hFFFF)));

SB_MASK: assert property (
        @(posedge clk)
	(instr_2[14:12] == `FNC_SB) && memWEn_mux |-> (dcache_we == 4'b0001 << alu_result_2[1:0]));

SH_MASK: assert property (
        @(posedge clk)
	(instr_2[14:12] == `FNC_SH) && memWEn_mux |-> (dcache_we == 4'b0011 << alu_result_2[1:0]));

SW_MASK: assert property (
        @(posedge clk)
	(instr_2[14:12] == `FNC_SW) && memWEn_mux |-> (dcache_we == 4'b1111));


endmodule