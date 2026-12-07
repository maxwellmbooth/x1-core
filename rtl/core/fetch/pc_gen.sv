module pc_gen
    import riscv_pkg::*, core_pkg::*;
(
    input logic clk_i, rst_i,
    input logic advance_i,
    input pc_redirect_t pc_redirect_i,
    
    output logic [XLEN-1:0] pc_o,
    output logic [XLEN-1:0] pc_next_o
);
    
    always_comb begin
        pc_next_o = pc_o;
        if (pc_redirect_i.valid) begin
            pc_next_o = pc_redirect_i.target;
        end else if (advance_i) begin // only increment PC if the last request was accepted
            pc_next_o = pc_o + XLEN'(4);
        end
    end

    always_ff @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            pc_o <= PC_RESET;
        end else begin
            pc_o <= pc_next_o;
        end
    end
    
endmodule