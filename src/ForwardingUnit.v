module ForwardingUnit (
    input  [4:0] idex_rs1,
    input  [4:0] idex_rs2,
    input  [4:0] exmem_rd,
    input  [4:0] memwb_rd,

    input  [6:0] exmem_op,
    input  [6:0] memwb_op,

    output reg [1:0] forwardA,
    output reg [1:0] forwardB
);

    localparam NO_FORWARD  = 2'b00;
    localparam FROM_MEM    = 2'b01;  // forwarding do EX/MEM (resultado da ALU)
    localparam FROM_WB_ALU = 2'b10;  // forwarding do MEM/WB (resultado de ALU)
    localparam FROM_WB_LD  = 2'b11;  // forwarding do MEM/WB (resultado de load)

    localparam LW    = 7'b000_0011;
    localparam ALUop = 7'b001_0011;

    // Instrução escreve em rd se opcode é LW ou ALUop (addi)
    wire exmem_writes_reg = (exmem_op == LW || exmem_op == ALUop);
    wire memwb_writes_reg = (memwb_op == LW || memwb_op == ALUop);

    initial begin
      forwardA = NO_FORWARD;
      forwardB = NO_FORWARD;
    end

    always @(*) begin
        forwardA = NO_FORWARD;
        forwardB = NO_FORWARD;

        // ─── ForwardA ───────────────────────────────────────────────────────
        // Prioridade 1: EX hazard — instrução 1 atrás (resultado em EX/MEM)
        if (exmem_writes_reg &&
            exmem_rd != 5'b00000 &&
            exmem_rd == idex_rs1)
        begin
            forwardA = FROM_MEM;
        end
        // Prioridade 2: MEM hazard — instrução 2 atrás (resultado em MEM/WB)
        // Cobre tanto resultado de ALU quanto dado de load (após stall)
        else if (memwb_writes_reg &&
                 memwb_rd != 5'b00000 &&
                 memwb_rd == idex_rs1)
        begin
            forwardA = (memwb_op == LW) ? FROM_WB_LD : FROM_WB_ALU;
        end

        // ─── ForwardB ───────────────────────────────────────────────────────
        // Prioridade 1: EX hazard
        if (exmem_writes_reg &&
            exmem_rd != 5'b00000 &&
            exmem_rd == idex_rs2)
        begin
            forwardB = FROM_MEM;
        end
        // Prioridade 2: MEM hazard
        else if (memwb_writes_reg &&
                 memwb_rd != 5'b00000 &&
                 memwb_rd == idex_rs2)
        begin
            forwardB = (memwb_op == LW) ? FROM_WB_LD : FROM_WB_ALU;
        end
    end

endmodule
