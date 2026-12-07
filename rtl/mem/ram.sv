parameter int RAM_ADDR_WIDTH = 16;
parameter int RAM_DATA_WIDTH = 32;
localparam int RAM_DEPTH = 1 << RAM_ADDR_WIDTH;

module ram 
    import riscv_pkg::*, mem_pkg::*;
(
    input logic clk_i, rst_i,
    input logic mem_req_valid_i,
    input logic mem_rsp_ready_i,
    input mem_req_t mem_req_i,
    
    output logic mem_rsp_valid_o,
    output logic mem_req_ready_o,
    output mem_rsp_t mem_rsp_o
);

    logic [RAM_DATA_WIDTH-1:0] mem [0:RAM_DEPTH-1] /* verilator public_flat_rd */;
    
    wire rsp_stalled = mem_rsp_valid_o && !mem_rsp_ready_i;
    wire [RAM_ADDR_WIDTH-1:0] word_addr = mem_req_i.addr[RAM_ADDR_WIDTH+1:2];
    wire addr_invalid = mem_req_i.addr[XLEN-1:RAM_ADDR_WIDTH+2] != RAM_BASE[XLEN-1:RAM_ADDR_WIDTH+2];

    always_ff @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            mem_rsp_valid_o <= 1'b0;
        end else if (!rsp_stalled) begin
            mem_rsp_valid_o <= mem_req_valid_i;

            mem_rsp_o.epoch <= mem_req_i.epoch;
            mem_rsp_o.addr_invalid <= addr_invalid;
            mem_rsp_o.addr <= mem_req_i.addr;
            mem_rsp_o.rdata <= mem[word_addr];
            
            if (mem_req_i.we && mem_req_valid_i && !addr_invalid) begin
                for (int i = 0; i < RAM_DATA_WIDTH/8; i++) begin
                    if (mem_req_i.be[i]) begin
                        mem[word_addr][8*i +: 8] <= mem_req_i.wdata[8*i +: 8];
                    end
                end
            end
        end
    end

    assign mem_req_ready_o = !rsp_stalled;

endmodule