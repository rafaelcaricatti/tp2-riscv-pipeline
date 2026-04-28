module BranchUnit (
    input  [31:0] pc_ex,
    input  [31:0] rs1_value,
    input  [31:0] rs2_value,
    input  [31:0] instruction,

    output reg        branch_taken,
    output reg [31:0] branch_target
);

    localparam BEQ = 7'b110_0011;

    wire [6:0] opcode;
    assign opcode = instruction[6:0];

    // Decodificação do imediato B-type (RISC-V):
    // imm = {inst[31], inst[7], inst[30:25], inst[11:8], 1'b0}
    // sign-extended para 32 bits
    wire [31:0] branch_imm;
    assign branch_imm = {
        {20{instruction[31]}},  // sign extension
        instruction[7],         // imm[11]
        instruction[30:25],     // imm[10:5]
        instruction[11:8],      // imm[4:1]
        1'b0                    // imm[0] = sempre 0 (alinhamento)
    };

    always @(*) begin
        // Endereço destino: PC do estágio EX + offset imediato
        branch_target = pc_ex + branch_imm;

        // BEQ: tomado se opcode = BEQ e rs1 == rs2
        if (opcode == BEQ && rs1_value == rs2_value)
            branch_taken = 1'b1;
        else
            branch_taken = 1'b0;
    end

endmodule
