// Module: ALUdecoder
// Desc:   Sets the ALU operation
// Inputs: opcode: the top 6 bits of the instruction
//         funct: the funct, in the case of r-type instructions
//         add_rshift_type: selects whether an ADD vs SUB, or an SRA vs SRL
// Outputs: ALUop: Selects the ALU's operation
//

`include "Opcode.vh"
`include "ALUop.vh"

module ALUdec(
  input [6:0]       opcode,
  input [2:0]       funct,
  input             add_rshift_type,
  output reg [3:0]  ALUop
);

// Implement your ALU decoder here, then delete this comment

// R-Type Instruction Logic
wire is_add, is_sub, is_sll, is_slt, is_sltu, is_xor, is_srl, is_sra, is_or, is_and;
assign is_add = (funct == `FNC_ADD_SUB) && (add_rshift_type == `FNC2_ADD);
assign is_sub = (funct == `FNC_ADD_SUB) && (add_rshift_type == `FNC2_SUB);
assign is_sll = (funct == `FNC_SLL);
assign is_slt = (funct == `FNC_SLT);
assign is_sltu = (funct == `FNC_SLTU);
assign is_xor = (funct == `FNC_XOR);
assign is_srl = (funct == `FNC_SRL_SRA) && (add_rshift_type == `FNC2_SRL);
assign is_sra = (funct == `FNC_SRL_SRA) && (add_rshift_type == `FNC2_SRA);
assign is_or = (funct == `FNC_OR);
assign is_and = (funct == `FNC_AND);

// I-Type Instruction Logic 
wire is_addi;
assign is_addi = (funct == `FNC_ADD_SUB);
wire [3:0] alu_op_i, alu_op_r; 
assign alu_op_i = is_addi ? `ALU_ADD 
                : is_sll ? `ALU_SLL 
                : is_slt ? `ALU_SLT 
                : is_sltu ? `ALU_SLTU 
                : is_xor ? `ALU_XOR 
                : is_srl ? `ALU_SRL 
                : is_sra ? `ALU_SRA 
                : is_or ? `ALU_OR 
                : is_and ? `ALU_AND 
                : `ALU_ADD;
assign alu_op_r = is_add ? `ALU_ADD 
                : is_sub ? `ALU_SUB 
                : is_sll ? `ALU_SLL 
                : is_slt ? `ALU_SLT 
                : is_sltu ? `ALU_SLTU 
                : is_xor ? `ALU_XOR 
                : is_srl ? `ALU_SRL 
                : is_sra ? `ALU_SRA 
                : is_or ? `ALU_OR 
                : is_and ? `ALU_AND 
                : `ALU_ADD;

always @(*) begin 
    case (opcode) 
        `OPC_ARI_RTYPE : begin 
            ALUop = alu_op_r;
        end
        `OPC_ARI_ITYPE : begin
            ALUop = alu_op_i;
        end
        `OPC_LUI : begin
            ALUop = `ALU_COPY_B;
        end        
        `OPC_AUIPC : begin
            ALUop = `ALU_ADD;
        end
        `OPC_JAL : begin 
            ALUop = `ALU_ADD;
        end
        `OPC_JALR: begin
            ALUop = `ALU_ADD;
        end
        `OPC_BRANCH : begin
            ALUop = `ALU_ADD;
        end
        `OPC_STORE : begin
            ALUop = `ALU_ADD;
        end
        `OPC_LOAD : begin 
            ALUop = `ALU_ADD;
        end
        `OPC_CSR : begin
            ALUop = `ALU_ADD;
        end
    endcase
end
endmodule
