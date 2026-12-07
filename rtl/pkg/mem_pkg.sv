package mem_pkg;
    import riscv_pkg::*;
    
    // PARAMETERS
    localparam logic [31:0] RAM_BASE = 32'h8000_0000;
    localparam int EPOCH_WIDTH = 1;

    // STRUCTS
    // Memory request
    typedef struct packed {
        logic [EPOCH_WIDTH-1:0] epoch;
        logic we;
        logic [3:0] be; 
        logic [XLEN-1:0] addr;
        logic [XLEN-1:0] wdata;
    } mem_req_t;

    // Memory response
    typedef struct packed {
        logic [EPOCH_WIDTH-1:0] epoch;
        logic addr_invalid;
        logic [XLEN-1:0] addr;
        logic [XLEN-1:0] rdata;
    } mem_rsp_t;

    // FUNCTIONS
    // Determine which bits to load based on load instruction and offset
    function automatic logic [XLEN-1:0] load_format (
        input logic [XLEN-1:0] rdata_raw,
        input logic [1:0] offset,
        input load_op_t op
    );
        logic [7:0] byte_lane_data = rdata_raw[offset*8 +: 8];
        logic [15:0] half_lane_data = offset[1] ? rdata_raw[31:16] : rdata_raw[15:0];
        unique case (op)
            LOAD_BYTE: return {{24{byte_lane_data[7]}}, byte_lane_data};
            LOAD_BYTEU: return {24'd0,byte_lane_data};
            LOAD_HALF: return {{16{half_lane_data[15]}}, half_lane_data};
            LOAD_HALFU: return {16'd0, half_lane_data};
            LOAD_WORD: return rdata_raw;
            LOAD_INVALID: return '0;
            default: return '0;
        endcase
    endfunction

    // Determine width of the store and repeat it so different lanes can be enabled
    function automatic logic [XLEN-1:0] store_format (
        input logic [XLEN-1:0] wdata_raw,
        input store_op_t op
    );
        unique case (op)
            STORE_BYTE: return {4{wdata_raw[7:0]}};
            STORE_HALF: return {2{wdata_raw[15:0]}};
            STORE_WORD: return wdata_raw;
            STORE_INVALID: return '0;
            default: return '0;
        endcase
    endfunction

    // Determine which bytes to enable for a store
    function automatic logic [3:0] store_be_mask (
        input logic [1:0] offset,
        input store_op_t op
    );
        unique case (op)
            STORE_BYTE: return 4'b0001 << offset;
            STORE_HALF: return 4'b0011 << offset;
            STORE_WORD: return 4'b1111;
            STORE_INVALID: return 4'b0000;
            default: return 4'b0000;
        endcase
    endfunction
endpackage