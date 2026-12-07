module branch_unit 
    import riscv_pkg::*;
(
    input branch_op_t op_i,
    input logic [XLEN-1:0] pc_i,
    input logic [XLEN-1:0] rs1_i,
    input logic [XLEN-1:0] imm_i,
    input logic eq_i, lt_i, ltu_i,

    output logic taken_o,
    output logic [XLEN-1:0] target_o,
    output logic [XLEN-1:0] link_o
);
    logic [XLEN-1:0] base;
    assign base = (op_i == BRANCH_JALR) ? rs1_i : pc_i;
    assign target_o = (base + imm_i) & ~XLEN'(1); // clear bit 0 as required for JALR (already 0 for branches/JAL)
    assign link_o = pc_i + XLEN'(4);

    always_comb begin
        unique case (op_i)
            BRANCH_INVALID: taken_o = 1'b0;
            BRANCH_BEQ: taken_o = eq_i;
            BRANCH_BNE: taken_o = !eq_i;
            BRANCH_BLT: taken_o = lt_i;
            BRANCH_BGE: taken_o = !lt_i;
            BRANCH_BLTU: taken_o = ltu_i;
            BRANCH_BGEU: taken_o = !ltu_i;
            BRANCH_JAL: taken_o = 1'b1;
            BRANCH_JALR: taken_o = 1'b1;
            default: taken_o = 1'b0;
        endcase
    end

endmodule