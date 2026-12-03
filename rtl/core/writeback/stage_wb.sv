module stage_wb 
    import riscv_pkg::*, core_pkg::*, mem_pkg::*;
(
    input logic clk_i, rst_i,
    input mem_wb_t mem_wb_i,
    
    output logic [4:0] rd_addr_o,
    output logic [XLEN-1:0] rd_data_o,
    output logic rd_we_o,
    output logic ready_us_o
);

    assign rd_we_o = mem_wb_i.ctrl_signals.rd_we && mem_wb_i.valid;
    assign rd_addr_o = mem_wb_i.rd_addr;
    assign rd_data_o = mem_wb_i.rd_data;

    assign ready_us_o = 1'b1;

endmodule