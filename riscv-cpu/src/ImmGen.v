`include "Opcode.vh"

module ImmGen
(
    input [31:0] instr,
    input [2:0] immsel,
    output reg [31:0] imm
);

wire [31:0] i_imm, istar_imm, s_imm, b_imm, u_imm, j_imm, csr_imm;
assign i_imm = {{20{instr[31]}}, instr[31:20]};
assign istar_imm = {{27{1'b0}}, instr[24:20]};
assign s_imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
assign b_imm = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
assign u_imm = {instr[31:12], {12{1'b0}}};
assign j_imm = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
assign csr_imm = {{27{1'b0}}, instr[19:15]};

always @(*) begin
    case (immsel) 
        `IMM_I : imm = i_imm;
        `IMM_ISTAR : imm = istar_imm;
        `IMM_S : imm = s_imm;
        `IMM_B : imm = b_imm;
        `IMM_U : imm = u_imm;
        `IMM_J : imm = j_imm;
        `IMM_CSR : imm = csr_imm;
    endcase
end

// always @(instr_2) begin
//     case(instr_2[6:0]) 
//         `: begin
//             // R
//         end
//         7'b0010011 : begin
//             // I and I*
//             if(func3 == 3'b001 || func3 == 3'b101) begin
//                 // I*
//                 imm_2 = {{27{instr_2[24]}},instr_2[24:20]};
//             end else begin
//                 // I
//                 if(func3 == 3'b011) begin
//                     // sltiu
//                     imm_2 = {{20{1'b0}},instr_2[31:20]};
//                 end else begin
//                     imm_2 = {{20{instr_2[31]}},instr_2[31:20]};
//                 end
//             end
//         end
//         7'b0000011 : begin
//             // I (Load)
//             if(func3 == 3'b100 || func3 == 3'b101) begin
//                 //lbu lhu
//                 imm_2 = {{20{1'b0}},instr_2[31:20]};
//             end else begin
//                 imm_2 = {{20{instr_2[31]}},instr_2[31:20]};
//             end
//         end
//         7'b0100011 : begin
//             // S 
//             imm_2 = {{20{instr_2[31]}},instr_2[31:25],instr_2[11:7]};
//         end
//         7'b1100011 : begin
//             // B
//             if(func3 == 3'b111 || func3 == 3'b110) begin
//                 //bgeu bltu
//                 imm_2 = {{19{1'b0}},instr_2[31],instr_2[7],instr_2[30:25],instr_2[11:8],1'b0};
//             end else begin
//                 imm_2 = {{19{instr_2[31]}},instr_2[31],instr_2[7],instr_2[30:25],instr_2[11:8],1'b0};
//             end
//         end
//         7'b1101111 : begin
//             // J
//             imm_2 = {{11{instr_2[31]}},instr_2[31],instr_2[19:12],instr_2[20],instr_2[30:21],1'b0};
//         end
//         7'b1100111 : begin
//             // I (jalr)
//             imm_2 = {{20{instr_2[31]}},instr_2[31:20]};
//         end
//         7'b0010111 : begin
//             // U
//             imm_2 = {instr_2[31:12],{12{1'b0}}};
//         end
//         7'b1110011 : begin
//             // I (ebreak, ecall)
//             // ebreak: imm == 0
//             // ecall: imm == 1
//             // add sanity check later
//             imm_2 = {{20{instr_2[31]}},instr_2[31:20]};
//         end
//     endcase
// end


endmodule