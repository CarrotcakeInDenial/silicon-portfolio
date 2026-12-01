`include "const.vh"

module Riscv151(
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
    output [31:0] csr

);

wire PCSel, BrUn, RegWEn, memWEn, memREn, CSRSel, CSRWEn, rs1_sel, rs2_sel;
wire [1:0] ASel, BSel, WBSel;
wire [3:0] alusel;
wire [2:0] immsel;
wire [31:0] instr_2, instr_3;
wire BrEq, BrLt;

// Implement your core here, then delete this comment
Riscv151_datapath dpath (
  .clk(clk),
  .reset(reset),
  .dcache_addr(dcache_addr),
  .icache_addr(icache_addr),
  .dcache_we(dcache_we),
  .dcache_re(dcache_re),
  .icache_re(icache_re),
  .dcache_din(dcache_din),
  .dcache_dout(dcache_dout),
  .icache_dout(icache_dout),
  .stall(stall),
  .csr(csr),

  .PCSel(PCSel),
  .BrUn(BrUn),
  .RegWEn(RegWEn),
  .alusel(alusel),
  .WBSel(WBSel),
  .memWEn(memWEn),
  .memREn(memREn),
  .immsel(immsel),
  .ASel(ASel),
  .BSel(BSel),
  .CSRSel(CSRSel),
  .CSRWEn(CSRWEn),
  .rs1_sel(rs1_sel),
  .rs2_sel(rs2_sel),

  .instr_2(instr_2),
  .instr_3(instr_3),
  .BrEq(BrEq),
  .BrLt(BrLt)
);

Riscv151_control ctrl (
  .instr2(instr_2),
  .BrEq(BrEq),
  .BrLt(BrLt),
  .immsel(immsel),
  .alusel(alusel),
  .pcsel(PCSel),
  .BrUn(BrUn),
  .mem_we(memWEn),
  .mem_re(memREn),
  .csr(CSRSel),
  .csr_we(CSRWEn),
  .rs1_sel(rs1_sel),
  .rs2_sel(rs2_sel),

  
  .instr3(instr_3),
  .reg_we(RegWEn),
  .wbsel(WBSel),

  .asel(ASel),
  .bsel(BSel)
);

endmodule
