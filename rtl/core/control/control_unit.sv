module control_unit 
    import riscv_pkg::*, core_pkg::*;
(
    input logic [6:0] opcode_i,
    input logic [2:0] funct3_i,
    input logic [6:0] funct7_i,
    
    output ctrl_signals_t ctrl_signals_o,
    output instr_type_t instr_type_o,
    output logic rs1_re_o,
    output logic rs2_re_o,
    output logic eraise_o, 
    output logic illegal_o
);

    function automatic alu_op_t decode_alu_op (
        input logic [2:0] funct3,
        input logic [6:0] funct7,
        input logic is_imm
    );
        unique case (funct3)
            3'b000: return ((funct7[5] && !is_imm)? ALU_SUB : ALU_ADD);
            3'b001: return ALU_SLL;
            3'b010: return ALU_SLT;
            3'b011: return ALU_SLTU;
            3'b100: return ALU_XOR;
            3'b101: return (funct7[5]? ALU_SRA : ALU_SRL);
            3'b110: return ALU_OR;
            3'b111: return ALU_AND;
            default: return ALU_INVALID;
        endcase
    endfunction
    
    function automatic branch_op_t decode_branch_op (
        input logic [2:0] funct3
    );
        unique case(funct3)
            3'b000: return BRANCH_BEQ;
            3'b001: return BRANCH_BNE;
            3'b100: return BRANCH_BLT;
            3'b101: return BRANCH_BGE;
            3'b110: return BRANCH_BLTU;
            3'b111: return BRANCH_BGEU;
            default: return BRANCH_INVALID;
        endcase
    endfunction
    
    function automatic store_op_t decode_store_op (
        input logic [2:0] funct3
    );
        unique case(funct3)
            3'b000: return STORE_BYTE;
            3'b001: return STORE_HALF;
            3'b010: return STORE_WORD;
            default: return STORE_INVALID;
        endcase
    endfunction
    
    function automatic load_op_t decode_load_op (
        input logic [2:0] funct3
    );
        unique case(funct3)
            3'b000: return LOAD_BYTE;
            3'b001: return LOAD_HALF;
            3'b010: return LOAD_WORD;
            3'b100: return LOAD_BYTEU;
            3'b101: return LOAD_HALFU;
            default: return LOAD_INVALID;
        endcase
    endfunction

    always_comb begin
        unique case (opcode_i)
            OP_LOAD: begin
                ctrl_signals_o = '{
                    alu_a_sel: ALU_A_SEL_RS1,
                    alu_b_sel: ALU_B_SEL_IMM,
                    alu_op: ALU_ADD,
                    branch_op: BRANCH_INVALID,
                    store_op: STORE_INVALID,
                    load_op: decode_load_op(funct3_i),
                    rd_sel: RD_SEL_MEM,
                    rd_we: 1'b1,
                    mem_we: 1'b0,
                    mem_re: 1'b1
                };

                instr_type_o = INSTR_I_TYPE;
                
                rs1_re_o = 1'b1;
                rs2_re_o = 1'b0;
                
                eraise_o = 1'b0;
                illegal_o = (decode_load_op(funct3_i) == LOAD_INVALID);
            end
            
            OP_STORE: begin
                ctrl_signals_o = '{
                    alu_a_sel: ALU_A_SEL_RS1,
                    alu_b_sel: ALU_B_SEL_IMM,
                    alu_op: ALU_ADD,
                    branch_op: BRANCH_INVALID,
                    store_op: decode_store_op(funct3_i),
                    load_op: LOAD_INVALID,
                    rd_sel: RD_SEL_ALU,
                    rd_we: 1'b0,
                    mem_we: 1'b1,
                    mem_re: 1'b0
                };

                instr_type_o = INSTR_S_TYPE;

                rs1_re_o = 1'b1;
                rs2_re_o = 1'b1;
                
                eraise_o = 1'b0;
                illegal_o = (decode_store_op(funct3_i) == STORE_INVALID);
            end
            
            OP_ALU_IMM: begin
                ctrl_signals_o = '{
                    alu_a_sel: ALU_A_SEL_RS1,
                    alu_b_sel: ALU_B_SEL_IMM,
                    alu_op: decode_alu_op(funct3_i, funct7_i, 1'b1),
                    branch_op: BRANCH_INVALID,
                    store_op: STORE_INVALID,
                    load_op: LOAD_INVALID,
                    rd_sel: RD_SEL_ALU,
                    rd_we: 1'b1,
                    mem_we: 1'b0,
                    mem_re: 1'b0
                };

                instr_type_o = INSTR_I_TYPE;

                rs1_re_o = 1'b1;
                rs2_re_o = 1'b0;
                
                eraise_o = 1'b0;
                illegal_o = (funct3_i == 3'b001 && funct7_i != 7'h00) || (funct3_i == 3'b101 && funct7_i != 7'h00 && funct7_i != 7'h20);
            end
            
            OP_ALU: begin
                ctrl_signals_o = '{
                    alu_a_sel: ALU_A_SEL_RS1,
                    alu_b_sel: ALU_B_SEL_RS2,
                    alu_op: decode_alu_op(funct3_i, funct7_i, 1'b0),
                    branch_op: BRANCH_INVALID,
                    store_op: STORE_INVALID,
                    load_op: LOAD_INVALID,
                    rd_sel: RD_SEL_ALU,
                    rd_we: 1'b1,
                    mem_we: 1'b0,
                    mem_re: 1'b0
                };

                instr_type_o = INSTR_R_TYPE;

                rs1_re_o = 1'b1;
                rs2_re_o = 1'b1;
                
                eraise_o = 1'b0;
                illegal_o = !(funct7_i == 7'h00 || (funct7_i == 7'h20 && (funct3_i == 3'b000 || funct3_i == 3'b101)));
            end
            
            OP_AUIPC: begin
                ctrl_signals_o = '{
                    alu_a_sel: ALU_A_SEL_PC,
                    alu_b_sel: ALU_B_SEL_IMM,
                    alu_op: ALU_ADD,
                    branch_op: BRANCH_INVALID,
                    store_op: STORE_INVALID,
                    load_op: LOAD_INVALID,
                    rd_sel: RD_SEL_ALU,
                    rd_we: 1'b1,
                    mem_we: 1'b0,
                    mem_re: 1'b0
                };

                instr_type_o = INSTR_U_TYPE;

                rs1_re_o = 1'b0;
                rs2_re_o = 1'b0;
                
                eraise_o = 1'b0;
                illegal_o = 1'b0;
            end
            
            OP_LUI: begin
                ctrl_signals_o = '{
                    alu_a_sel: ALU_A_SEL_RS1,
                    alu_b_sel: ALU_B_SEL_RS2,
                    alu_op: ALU_INVALID,
                    branch_op: BRANCH_INVALID,
                    store_op: STORE_INVALID,
                    load_op: LOAD_INVALID,
                    rd_sel: RD_SEL_IMM,
                    rd_we: 1'b1,
                    mem_we: 1'b0,
                    mem_re: 1'b0
                };

                instr_type_o = INSTR_U_TYPE;

                rs1_re_o = 1'b0;
                rs2_re_o = 1'b0;
                
                eraise_o = 1'b0;
                illegal_o = 1'b0;
            end
            
            OP_BRANCH: begin
                ctrl_signals_o = '{
                    alu_a_sel: ALU_A_SEL_RS1,
                    alu_b_sel: ALU_B_SEL_RS2,
                    alu_op: ALU_INVALID,
                    branch_op: decode_branch_op(funct3_i),
                    store_op: STORE_INVALID,
                    load_op: LOAD_INVALID,
                    rd_sel: RD_SEL_ALU,
                    rd_we: 1'b0,
                    mem_we: 1'b0,
                    mem_re: 1'b0
                };

                instr_type_o = INSTR_B_TYPE;

                rs1_re_o = 1'b1;
                rs2_re_o = 1'b1;
                
                eraise_o = 1'b0;
                illegal_o = 1'b0;
            end
            
            OP_JALR: begin
                ctrl_signals_o = '{
                    alu_a_sel: ALU_A_SEL_RS1,
                    alu_b_sel: ALU_B_SEL_RS2,
                    alu_op: ALU_INVALID,
                    branch_op: BRANCH_JALR,
                    store_op: STORE_INVALID,
                    load_op: LOAD_INVALID,
                    rd_sel: RD_SEL_PC,
                    rd_we: 1'b1,
                    mem_we: 1'b0,
                    mem_re: 1'b0
                };

                instr_type_o = INSTR_I_TYPE;

                rs1_re_o = 1'b1;
                rs2_re_o = 1'b0;
                
                eraise_o = 1'b0;
                illegal_o = 1'b0;
            end
            
            OP_JAL: begin
                ctrl_signals_o = '{
                    alu_a_sel: ALU_A_SEL_RS1,
                    alu_b_sel: ALU_B_SEL_RS2,
                    alu_op: ALU_INVALID,
                    branch_op: BRANCH_JAL,
                    store_op: STORE_INVALID,
                    load_op: LOAD_INVALID,
                    rd_sel: RD_SEL_PC,
                    rd_we: 1'b1,
                    mem_we: 1'b0,
                    mem_re: 1'b0
                };

                instr_type_o = INSTR_J_TYPE;

                rs1_re_o = 1'b0;
                rs2_re_o = 1'b0;

                eraise_o = 1'b0;
                illegal_o = 1'b0;
            end

            OP_MISC_MEM: begin
                ctrl_signals_o = '{
                    alu_a_sel: ALU_A_SEL_RS1,
                    alu_b_sel: ALU_B_SEL_RS2,
                    alu_op: ALU_INVALID,
                    branch_op: BRANCH_INVALID,
                    store_op: STORE_INVALID,
                    load_op: LOAD_INVALID,
                    rd_sel: RD_SEL_ALU,
                    rd_we: 1'b0,
                    mem_we: 1'b0,
                    mem_re: 1'b0
                };

                instr_type_o = INSTR_I_TYPE;

                rs1_re_o = 1'b0;
                rs2_re_o = 1'b0;

                eraise_o = 1'b0;
                illegal_o = 1'b0;
            end

            OP_SYSTEM: begin
                ctrl_signals_o = '0;
                instr_type_o = INSTR_OTHER;

                rs1_re_o = 1'b0;
                rs2_re_o = 1'b0;
                
                eraise_o = 1'b1;
                illegal_o = 1'b0;
            end

            default: begin
                ctrl_signals_o = '0;
                instr_type_o = INSTR_OTHER;

                rs1_re_o = 1'b0;
                rs2_re_o = 1'b0;
                
                eraise_o = 1'b0;
                illegal_o = 1'b1;
            end
            
        endcase

        if (illegal_o) begin
            ctrl_signals_o = '0;
            rs1_re_o = 1'b0;
            rs2_re_o = 1'b0;
        end
    end

endmodule