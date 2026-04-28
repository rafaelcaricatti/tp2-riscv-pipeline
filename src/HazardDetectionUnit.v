module HazardDetectionUnit (
    input [4:0] idex_rs1,
    input [4:0] idex_rs2,
    input [4:0] exmem_rd,

    input [6:0] idex_op,
    input [6:0] exmem_op,

    output reg stall
);

    localparam LW    = 7'b000_0011;
    localparam SW    = 7'b010_0011;
    localparam BEQ   = 7'b110_0011;
    localparam ALUop = 7'b001_0011;

    initial begin
        stall = 1'b0;
    end

    always @(*) begin
        stall = 1'b0;

        // Load-use hazard:
        // A instrução em EX/MEM é um LOAD e o registrador destino coincide com
        // rs1 ou rs2 da instrução em ID/EX que ainda precisa do dado.
        // Exclui x0 pois escritas em x0 são descartadas no RISC-V.
        if (exmem_op == LW &&
            exmem_rd != 5'b00000 &&
            (exmem_rd == idex_rs1 || exmem_rd == idex_rs2))
        begin
            stall = 1'b1;
        end
    end

endmodule
