module stage_mem 
    import riscv_pkg::*, core_pkg::*, mem_pkg::*;
(
    input logic clk_i, rst_i,
    input ctrl_mem_t ctrl_mem_i,
    input ex_mem_t ex_mem_i,
    input logic ready_ds_i,
    input logic dmem_rsp_valid_i,
    input logic dmem_req_ready_i,
    input mem_rsp_t dmem_rsp_i,

    output logic dmem_req_valid_o,
    output logic dmem_rsp_ready_o,
    output mem_req_t dmem_req_o,
    output logic ready_us_o,
    output info_mem_t info_mem_o,
    output mem_wb_t mem_wb_o
);
    
    mem_wb_t mem_wb_d, mem_wb_q;
    wire is_mem_op = ex_mem_i.ctrl_signals.mem_we || ex_mem_i.ctrl_signals.mem_re;
    
    // Data selection and forwarding
    logic load_misaligned, store_misaligned;
    logic [31:0] wdata;
    logic [3:0] be;

    always_comb begin

        // Detect memory operation misalignments
        case (ex_mem_i.ctrl_signals.load_op)
            LOAD_HALF, LOAD_HALFU: load_misaligned = ex_mem_i.result[0];
            LOAD_WORD: load_misaligned = |ex_mem_i.result[1:0];
            default: load_misaligned = 1'b0;
        endcase

        case (ex_mem_i.ctrl_signals.store_op)
            STORE_HALF: store_misaligned = ex_mem_i.result[0];
            STORE_WORD: store_misaligned = |ex_mem_i.result[1:0];
            default: store_misaligned = 1'b0;
        endcase
        
        // Memory write data selection
        wdata = store_format(ex_mem_i.rs2_data, ex_mem_i.ctrl_signals.store_op);
        be = store_be_mask(ex_mem_i.result[1:0], ex_mem_i.ctrl_signals.store_op);

        // RD data selection for forwarding and stall
        info_mem_o.fwd_rd_addr = ex_mem_i.rd_addr;
        info_mem_o.fwd_rd_data = ex_mem_i.result;
    end

    // Assert in misalignment case
    assert property (@(posedge clk_i) disable iff (rst_i) ex_mem_i.valid |-> !(load_misaligned || store_misaligned))
        else $error("misaligned access addr=%h pc=%h", ex_mem_i.result, ex_mem_i.pc);

    // DMEM request
    mem_req_t dmem_req;

    wire dmem_req_accepted = dmem_req_valid_o && dmem_req_ready_i; // DMEM request accepted this cycle
    wire dmem_rsp_accepted = dmem_rsp_valid_i && dmem_rsp_ready_o; // DMEM response accepted this cycle

    wire mem_access_done = !(ex_mem_i.valid && is_mem_op) || dmem_rsp_accepted;
    logic dmem_req_inflight_d, dmem_req_inflight_q;

    wire dmem_we = ex_mem_i.ctrl_signals.mem_we && ex_mem_i.valid && !store_misaligned;

    always_comb begin // can be combinational as it is not streaming and pipeline stage is registered
        dmem_req_valid_o = ex_mem_i.valid && is_mem_op && !dmem_req_inflight_q;
        dmem_req.epoch = 4'd0; // No IDs required for DMEM
        dmem_req.id = 4'd0;
        dmem_req.we = dmem_we;
        dmem_req.be = be;
        dmem_req.addr = ex_mem_i.result;
        dmem_req.wdata = wdata;
    end

    always_comb begin
        dmem_req_inflight_d = dmem_req_inflight_q;

        if (dmem_rsp_accepted) begin
            dmem_req_inflight_d = 1'b0;
        end else if (dmem_req_accepted) begin
            dmem_req_inflight_d = 1'b1;
        end
    end

    always_ff @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            dmem_req_inflight_q <= 1'b0;
        end else begin
            dmem_req_inflight_q <= dmem_req_inflight_d;
        end
    end

    // MEM to WB pipeline register
    always_comb begin
        mem_wb_d = mem_wb_q;
        ready_us_o = 1'b1;
        if (ctrl_mem_i.flush_mem_wb) begin
            mem_wb_d = '0;
        end else if (ready_ds_i) begin
            if (mem_access_done) begin
                mem_wb_d.valid = ex_mem_i.valid;
                mem_wb_d.instr = ex_mem_i.instr;
                mem_wb_d.pc = ex_mem_i.pc;
                mem_wb_d.ctrl_signals = ex_mem_i.ctrl_signals;
                mem_wb_d.rd_addr = ex_mem_i.rd_addr;
                mem_wb_d.rd_data = (ex_mem_i.ctrl_signals.rd_sel == RD_SEL_MEM) ? load_format(dmem_rsp_i.rdata, ex_mem_i.result[1:0], ex_mem_i.ctrl_signals.load_op) : ex_mem_i.result;
            end else begin
                mem_wb_d = '0; // bubble if memory not ready
                ready_us_o = 1'b0;
            end
        end else begin
            ready_us_o = 1'b0;
        end
    end
    
    always_ff @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            mem_wb_q <= '0;
        end else begin
            mem_wb_q <= mem_wb_d;
        end
    end

    assign info_mem_o.fwd_valid = ex_mem_i.valid && ex_mem_i.ctrl_signals.rd_we && !ex_mem_i.ctrl_signals.mem_re && (ex_mem_i.rd_addr != 5'd0);
    assign dmem_req_o = dmem_req;
    assign dmem_rsp_ready_o = ready_ds_i; // backpressure response whilst hold stalled

    assign mem_wb_o = mem_wb_q;
    
endmodule