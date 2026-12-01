`include "Opcode.vh"

module  Immdec (
    input [6:0] opcode, 
    input [2:0] func,
    output reg [2:0] immsel
);

    wire is_i, is_istar, is_s, is_b, is_u, is_j, is_csr;
    assign is_i = (opcode == `OPC_JALR) || (opcode == `OPC_LOAD) || ((opcode == `OPC_ARI_ITYPE) && (func[1:0] != 2'b01));
    assign is_istar = (opcode[5:4] == 2'b01) && (func[1:0] == 2'b01);
    assign is_b = (opcode == `OPC_BRANCH);
    assign is_s =  opcode[6:4] == 3'b010; 
    assign is_u = (opcode == `OPC_LUI) || (opcode == `OPC_AUIPC);
    assign is_j = (opcode == `OPC_JAL);
    assign is_csr = (opcode == `OPC_CSR);
    
    always @(*) begin 
        case (opcode) 
            `OPC_LUI: immsel = `IMM_U;
            `OPC_AUIPC: immsel = `IMM_U;
            `OPC_JAL: immsel = `IMM_J;
            `OPC_JALR: immsel = `IMM_I;
            `OPC_BRANCH: immsel = `IMM_B;
            `OPC_STORE: immsel = `IMM_S;
            `OPC_LOAD: immsel = `IMM_I;
            `OPC_ARI_ITYPE: immsel = `IMM_I;
            `OPC_CSR: immsel = `IMM_CSR;
            default: immsel = `IMM_I;
        endcase
    end

endmodule